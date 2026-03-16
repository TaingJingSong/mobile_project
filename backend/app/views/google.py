import email.mime.image
import email.mime.image
import email.mime.image
import email.mime.image
import os
import secrets
from datetime import datetime, timedelta

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.user   import User, UserToken
from app.models.user import GoogleProfile
from app.dependencies import get_current_user
from app.id_generator import generate_id

from app.utils.token_verifier import verify_google_id_token
from app.schemas.google import GoogleSignInRequest, GoogleAuthResponse, GoogleProfileOut
from app.utils.utils import response

router = APIRouter()

TOKEN_TTL_DAYS = int(os.getenv("TOKEN_TTL_DAYS", "7"))


# ── Helpers ───────────────────────────────────────────────────

def _issue_token(user: User, db: Session) -> UserToken:
    # Delete existing tokens
    db.query(UserToken).filter_by(user_id=user.id).delete()
    db.commit()
    
    record = UserToken(
        id         = generate_id(db, "user_tokens"),
        user_id    = user.id,
        token      = secrets.token_urlsafe(32),
        expires_at = datetime.utcnow() + timedelta(days=TOKEN_TTL_DAYS),
    )
    db.add(record)
    db.commit()
    db.refresh(record)
    return record


def _upsert_google_profile(user: User, payload: dict, db: Session) -> GoogleProfile:
    """Create or update the GoogleProfile for a user from a verified token payload."""
    profile = db.query(GoogleProfile).filter_by(user_id=user.id).first()
    now = datetime.utcnow()

    if profile is None:
        profile = GoogleProfile(
            user_id        = user.id,
            google_id      = payload["sub"],
            email          = payload["email"],
            name           = payload.get("name"),
            picture_url    = payload.get("picture"),
            email_verified = bool(payload.get("email_verified", False)),
            linked_at      = now,
        )
        db.add(profile)
    else:
        # Keep Google profile metadata fresh
        profile.name           = payload.get("name")
        profile.picture_url    = payload.get("picture")
        profile.email_verified = bool(payload.get("email_verified", False))

    profile.last_login_at = now
    db.commit()
    db.refresh(profile)
    return profile

def format_google_picture_url(url: str, size: int = 500):
    if not url:
        return None
    if "=s" in url:
        return url.split("=s")[0] + f"=s{size}-c"
    return url

def _auto_create_user(email: str, name: str | None, picture: str, db: Session) -> User:
    """Create a new User from a Google sign-in (no password)."""
    user = User(
        id              = generate_id(db, "users"),
        username        = email.split("@")[0],
        first_name      = email.split("@")[0],
        image           = format_google_picture_url(picture),
        email           = email,
        hashed_password = "",   
        is_active       = True,
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return user


@router.post("", response_model=GoogleAuthResponse)
async def google_sign_in(
    body: GoogleSignInRequest,
    db:   Session = Depends(get_db),
):
    """
    Verify a Google ID token from the Flutter app.

    Logic:
      1. Verify the ID token cryptographically (no Google SDK)
      2. Find GoogleProfile by google_id
           → found: update metadata, issue token
      3. Find User by email
           → found: link Google profile, issue token
      4. Neither found: auto-create User + GoogleProfile, issue token
    """
    # 1. Verify
    payload = await verify_google_id_token(body.id_token)

    google_id = payload["sub"]
    email     = payload["email"].lower().strip()
    name      = payload.get("name")
    picture   = payload.get("picture")

    is_new_user = False

    profile = db.query(GoogleProfile).filter_by(google_id=google_id).first()

    if profile:
        user = db.query(User).filter_by(id=profile.user_id).first()
        if not user or not user.is_active:
            raise response(status_code=400, message="Account linked to this Google profile is inactive or deleted.")
        _upsert_google_profile(user, payload, db)

    else:
        user = db.query(User).filter(User.email == email).first()

        if user:
            if not user.is_active:
                raise response(status_code=400, message="An account with this email exists but is inactive.")
            _upsert_google_profile(user, payload, db)

        else:
            user        = _auto_create_user(email, name, picture, db)
            is_new_user = True
            _upsert_google_profile(user, payload, db)

    token_record = _issue_token(user, db)

    return GoogleAuthResponse(
        access_token = token_record.token,
        expires_at   = token_record.expires_at,
        user_id      = user.id,
        email        = user.email,
        name         = name,
        picture_url  = picture,
        is_new_user  = is_new_user,
    )


@router.post("/link", response_model=GoogleProfileOut)
async def link_google(
    body:         GoogleSignInRequest,
    current_user: User    = Depends(get_current_user),
    db:           Session = Depends(get_db),
):
    """
    Link a Google account to an already authenticated user.
    Used in Profile → "Connect Google" flow.
    """
    payload   = await verify_google_id_token(body.id_token)
    google_id = payload["sub"]

    # Check this google_id isn't already linked elsewhere
    existing = db.query(GoogleProfile).filter_by(google_id=google_id).first()
    if existing and existing.user_id != current_user.id:
        raise response(status_code=400, message="This Google account is already linked to a different school account.")

    # Check this user doesn't already have a different Google linked
    own_profile = db.query(GoogleProfile).filter_by(user_id=current_user.id).first()
    if own_profile and own_profile.google_id != google_id:
        raise response(status_code=400, message="Your account already has a different Google account linked. Unlink it first before linking a new one.")

    profile = _upsert_google_profile(current_user, payload, db)
    return response(status_code=200, message="Google account linked successfully.", data=GoogleProfileOut.model_validate(profile).model_dump(mode='json'))


@router.delete("/unlink", status_code=204)
def unlink_google(
    current_user: User    = Depends(get_current_user),
    db:           Session = Depends(get_db),
):
    profile = db.query(GoogleProfile).filter_by(user_id=current_user.id).first()
    if not profile:
        raise response(404, "No Google account is linked.")

    # Prevent locking out if Google is the only auth method and no password is set
    if not current_user.hashed_password:
        raise response(status_code=400, message="Cannot unlink Google — your account has no password set. Set a password first so you can still log in.")

    db.delete(profile)
    db.commit()
    return response(status_code=204, message="Google account unlinked successfully.")


# ══════════════════════════════════════════════════════════════
# GET /auth/google/me
# ══════════════════════════════════════════════════════════════
@router.get("/me", response_model=GoogleProfileOut)
def get_google_profile(
    current_user: User    = Depends(get_current_user),
    db:           Session = Depends(get_db),
):
    profile = db.query(GoogleProfile).filter_by(user_id=current_user.id).first()
    if not profile:
        raise response(status_code=404, message="No Google account linked.")
    return response(status_code=200, message="Google account retrieved successfully.", data=GoogleProfileOut.model_validate(profile).model_dump(mode='json'))