"""
router.py — Telegram authentication endpoints.

Flows implemented:
  A. Login Widget  → POST /auth/telegram/widget-login   (login with linked account)
  B. Login Widget  → POST /auth/telegram/link           (link widget to existing session)
  C. Bot webhook   → POST /auth/telegram/webhook        (handles /link, /login, /unlink, /status)
  D. Link token    → POST /auth/telegram/bot-link-token (step 1: generate token for bot flow)
  E. Profile       → GET  /auth/telegram/me             (view linked Telegram profile)
  F. Unlink        → DELETE /auth/telegram/unlink       (remove Telegram link)
"""

import secrets
from datetime import datetime, timedelta

from fastapi import APIRouter, Depends, Header, HTTPException, Request
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.user import User, UserToken, TelegramProfile
from app.dependencies import get_current_user
from app.schemas.telegram import (
    TelegramWidgetData, TelegramLinkRequest, TelegramUpdate,
    TelegramLoginResponse, TelegramProfileOut, LinkTokenResponse,
)
from app.telegram_util import (
    verify_widget_data, verify_webhook_secret,
    parse_auth_date, generate_link_token,
)
import app.utils.bot as bot

router = APIRouter()

TOKEN_TTL_DAYS = 7

def _issue_token(user: User, db: Session) -> UserToken:
    """Create and persist a new UserToken for the given user."""
    record = UserToken(
        user_id    = user.id,
        token      = secrets.token_urlsafe(32),
        expires_at = datetime.utcnow() + timedelta(days=TOKEN_TTL_DAYS),
    )
    db.add(record)
    db.commit()
    db.refresh(record)
    return record


def _upsert_profile(
    user: User,
    tg_data: dict,
    db: Session,
    clear_token: bool = False,
) -> TelegramProfile:
    """Create or update the TelegramProfile for a user from verified widget data."""
    profile = db.query(TelegramProfile).filter_by(user_id=user.id).first()
    now = datetime.utcnow()

    if profile is None:
        profile = TelegramProfile(
            user_id     = user.id,
            telegram_id = int(tg_data["id"]),
            linked_at   = now,
        )
        db.add(profile)

    profile.telegram_id   = int(tg_data["id"])
    profile.username      = tg_data.get("username")
    profile.first_name    = tg_data.get("first_name")
    profile.last_name     = tg_data.get("last_name")
    profile.photo_url     = tg_data.get("photo_url")
    profile.auth_date     = parse_auth_date(tg_data["auth_date"])
    profile.last_login_at = now

    if clear_token:
        profile.link_token     = None
        profile.link_token_exp = None

    db.commit()
    db.refresh(profile)
    return profile


# ══════════════════════════════════════════════════════════════
# A. WIDGET LOGIN  —  user clicks "Login with Telegram" on web
#    Requires the Telegram account to already be linked.
# ══════════════════════════════════════════════════════════════
@router.post("/widget-login", response_model=TelegramLoginResponse)
def widget_login(payload: TelegramWidgetData, db: Session = Depends(get_db)):
    """
    Authenticate via the Telegram Login Widget.
    The Telegram account must already be linked to a school account.
    """
    clean = verify_widget_data(payload.model_dump())

    profile = db.query(TelegramProfile).filter_by(
        telegram_id=int(clean["id"])
    ).first()

    if not profile:
        raise HTTPException(
            status_code=404,
            detail=(
                "No school account is linked to this Telegram profile. "
                "Log in with your email first, then link your Telegram account."
            )
        )

    user = db.query(User).filter_by(id=profile.user_id).first()
    if not user or not user.is_active:
        raise HTTPException(status_code=403, detail="Account is inactive")

    # Refresh profile metadata + last_login
    _upsert_profile(user, clean, db)

    token = _issue_token(user, db)
    return TelegramLoginResponse(
        access_token=token.token,
        expires_at=token.expires_at,
        user_id=user.id,
        email=user.email,
    )


# ══════════════════════════════════════════════════════════════
# B. WIDGET LINK  —  logged-in user links their Telegram account
#    via the widget (web admin panel)
# ══════════════════════════════════════════════════════════════
@router.post("/link", response_model=TelegramProfileOut)
def link_via_widget(
    payload: TelegramLinkRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Links the Telegram account (from widget data) to the currently
    authenticated user. Fails if the Telegram ID is already linked
    to a different account.
    """
    clean = verify_widget_data(payload.widget_data.model_dump())
    tg_id = int(clean["id"])

    # Check if this Telegram ID is already used by another account
    existing = db.query(TelegramProfile).filter_by(telegram_id=tg_id).first()
    if existing and existing.user_id != current_user.id:
        raise HTTPException(
            status_code=409,
            detail="This Telegram account is already linked to a different school account."
        )

    profile = _upsert_profile(current_user, clean, db)
    return profile


# ══════════════════════════════════════════════════════════════
# C. BOT WEBHOOK  —  receives all messages sent to the bot
# ══════════════════════════════════════════════════════════════
@router.post("/webhook", status_code=200)
async def telegram_webhook(
    request: Request,
    x_telegram_bot_api_secret_token: str = Header(None),
    db: Session = Depends(get_db),
):
    """
    Telegram Bot webhook. Handles commands:
      /start   — welcome message
      /link <email>  — generate & send a one-time link token
      /login   — issue a session token for an already-linked account
      /unlink  — remove Telegram link from the account
      /status  — show current link status
    """
    verify_webhook_secret(x_telegram_bot_api_secret_token)

    body = await request.json()
    update = TelegramUpdate.model_validate(body)

    msg = update.message
    if not msg or not msg.from_ or not msg.text:
        return {"ok": True}

    tg_user   = msg.from_
    chat_id   = msg.chat.id
    text      = msg.text.strip()
    tg_id     = tg_user.id
    tg_name   = tg_user.first_name or "there"

    # ── /start ────────────────────────────────────────────────
    if text.startswith("/start"):
        await bot.send_message(chat_id, (
            f"👋 Hello <b>{tg_name}</b>! Welcome to the School Bot.\n\n"
            "To connect your Telegram to your school account:\n"
            "1️⃣ Send <code>/link your@email.com</code>\n"
            "2️⃣ You'll receive a link token — paste it in the admin panel\n\n"
            "Once linked, use <code>/login</code> to get a one-time sign-in token."
        ))
        return {"ok": True}

    # ── /status ───────────────────────────────────────────────
    if text.startswith("/status"):
        profile = db.query(TelegramProfile).filter_by(telegram_id=tg_id).first()
        if profile:
            user = db.query(User).filter_by(id=profile.user_id).first()
            await bot.send_message(chat_id, (
                f"✅ <b>Linked</b>\n"
                f"Account: <code>{user.email if user else 'unknown'}</code>\n"
                f"Linked on: {profile.linked_at.strftime('%d %b %Y')}"
            ))
        else:
            await bot.send_message(chat_id,
                "❌ <b>Not linked.</b>\nSend <code>/link your@email.com</code> to connect your account."
            )
        return {"ok": True}

    # ── /link <email> ─────────────────────────────────────────
    if text.startswith("/link"):
        parts = text.split(maxsplit=1)
        if len(parts) < 2 or "@" not in parts[1]:
            await bot.send_message(chat_id,
                "⚠️ Usage: <code>/link your@email.com</code>"
            )
            return {"ok": True}

        email = parts[1].strip().lower()
        user  = db.query(User).filter_by(email=email).first()

        if not user:
            await bot.send_message(chat_id,
                f"❌ No account found for <code>{email}</code>.\n"
                "Make sure you registered with this email first."
            )
            return {"ok": True}

        # Check the Telegram ID isn't already linked to a DIFFERENT account
        existing = db.query(TelegramProfile).filter_by(telegram_id=tg_id).first()
        if existing and existing.user_id != user.id:
            await bot.send_message(chat_id,
                "⚠️ Your Telegram is already linked to a different account.\n"
                "Send <code>/unlink</code> first."
            )
            return {"ok": True}

        # Check the target account doesn't already have a DIFFERENT Telegram linked
        already = db.query(TelegramProfile).filter_by(user_id=user.id).first()
        if already and already.telegram_id != tg_id:
            await bot.send_message(chat_id,
                "⚠️ That school account already has a different Telegram linked."
            )
            return {"ok": True}

        # Generate / refresh link token
        token, expiry = generate_link_token()

        if not already:
            profile = TelegramProfile(
                user_id     = user.id,
                telegram_id = tg_id,
                username    = tg_user.username,
                first_name  = tg_user.first_name,
                last_name   = tg_user.last_name,
                auth_date   = datetime.utcnow(),
                link_token  = token,
                link_token_exp = expiry,
            )
            db.add(profile)
        else:
            already.link_token     = token
            already.link_token_exp = expiry

        db.commit()

        await bot.send_message(chat_id, (
            f"🔗 <b>Link token generated</b> for <code>{email}</code>\n\n"
            f"Your token (valid 10 min):\n<code>{token}</code>\n\n"
            "Paste this in the admin panel under <b>Profile → Link Telegram</b>."
        ))
        return {"ok": True}

    # ── /login ────────────────────────────────────────────────
    if text.startswith("/login"):
        profile = db.query(TelegramProfile).filter_by(telegram_id=tg_id).first()
        if not profile:
            await bot.send_message(chat_id,
                "❌ Not linked yet. Send <code>/link your@email.com</code> first."
            )
            return {"ok": True}

        user = db.query(User).filter_by(id=profile.user_id).first()
        if not user or not user.is_active:
            await bot.send_message(chat_id, "❌ Your account is inactive.")
            return {"ok": True}

        profile.last_login_at = datetime.utcnow()
        token_record = _issue_token(user, db)

        await bot.send_message(chat_id, (
            f"🎟 <b>Login token</b> (valid 7 days)\n\n"
            f"<code>{token_record.token}</code>\n\n"
            "Use this as your <code>Authorization: Bearer &lt;token&gt;</code> header, "
            "or paste it in the admin panel login screen."
        ))
        return {"ok": True}

    # ── /unlink ───────────────────────────────────────────────
    if text.startswith("/unlink"):
        profile = db.query(TelegramProfile).filter_by(telegram_id=tg_id).first()
        if not profile:
            await bot.send_message(chat_id, "ℹ️ Your Telegram is not linked to any account.")
            return {"ok": True}

        db.delete(profile)
        db.commit()
        await bot.send_message(chat_id, "✅ Your Telegram has been unlinked from your school account.")
        return {"ok": True}

    # ── Unknown command ───────────────────────────────────────
    await bot.send_message(chat_id, (
        "🤔 Unknown command. Available commands:\n"
        "/link &lt;email&gt; — Link your school account\n"
        "/login — Get a login token\n"
        "/unlink — Remove your Telegram link\n"
        "/status — Check link status"
    ))
    return {"ok": True}


# ══════════════════════════════════════════════════════════════
# D. BOT LINK TOKEN CONFIRM  —  frontend calls this to confirm
#    a pending bot link token (completes the bot /link flow)
# ══════════════════════════════════════════════════════════════
@router.post("/confirm-bot-link", response_model=TelegramProfileOut)
def confirm_bot_link(
    link_token: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Called by the admin panel after the user pastes the token they
    received from the bot. Confirms the link for the current session user.
    """
    profile = db.query(TelegramProfile).filter_by(link_token=link_token).first()

    if not profile:
        raise HTTPException(status_code=404, detail="Invalid or already-used link token")

    if profile.link_token_exp and datetime.utcnow() > profile.link_token_exp:
        raise HTTPException(status_code=400, detail="Link token has expired. Send /link again in the bot.")

    if profile.user_id != current_user.id:
        raise HTTPException(
            status_code=403,
            detail="This token belongs to a different account. Make sure you sent /link with your own email."
        )

    profile.link_token     = None
    profile.link_token_exp = None
    profile.linked_at      = datetime.utcnow()
    db.commit()
    db.refresh(profile)
    return profile


# ══════════════════════════════════════════════════════════════
# E. GET TELEGRAM PROFILE  —  view current user's linked profile
# ══════════════════════════════════════════════════════════════
@router.get("/me", response_model=TelegramProfileOut)
def get_telegram_profile(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    profile = db.query(TelegramProfile).filter_by(user_id=current_user.id).first()
    if not profile:
        raise HTTPException(status_code=404, detail="No Telegram account linked")
    return profile


# ══════════════════════════════════════════════════════════════
# F. UNLINK  —  remove Telegram from the current user's account
# ══════════════════════════════════════════════════════════════
@router.delete("/unlink", status_code=204)
def unlink_telegram(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    profile = db.query(TelegramProfile).filter_by(user_id=current_user.id).first()
    if not profile:
        raise HTTPException(status_code=404, detail="No Telegram account linked")
    db.delete(profile)
    db.commit()