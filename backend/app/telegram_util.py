"""
telegram_utils.py

Security utilities for verifying Telegram authentication data.

Both the Login Widget and Bot callbacks sign their data using HMAC-SHA256
keyed with SHA256(BOT_TOKEN). This module handles verification for both flows.
"""

import hashlib
import hmac
import time
from typing import Optional
from datetime import datetime, timezone

from fastapi import HTTPException


# ── Config (loaded from environment) ─────────────────────────
import os
BOT_TOKEN   = os.getenv("TELEGRAM_BOT_TOKEN", "")
MAX_AGE_SEC = int(os.getenv("TELEGRAM_AUTH_MAX_AGE", "86400"))  # 24 hours default


def _secret_key() -> bytes:
    """
    HMAC key = SHA-256(bot_token)
    This is Telegram's specified derivation for Login Widget verification.
    """
    return hashlib.sha256(BOT_TOKEN.encode()).digest()


# ─────────────────────────────────────────────────────────────
# 1. LOGIN WIDGET  (web callback)
#    Telegram sends: id, first_name, last_name?, username?,
#                    photo_url?, auth_date, hash
# ─────────────────────────────────────────────────────────────
def verify_widget_data(data: dict) -> dict:
    """
    Verifies the payload sent by the Telegram Login Widget.
    Raises HTTPException(400) on invalid signature or expired auth.

    Returns the cleaned data dict (without 'hash' key).
    """
    received_hash = data.get("hash", "")
    check_data    = {k: v for k, v in data.items() if k != "hash"}

    # Build check string: sorted "key=value" lines joined by \n
    check_string = "\n".join(f"{k}={v}" for k, v in sorted(check_data.items()))

    expected_hash = hmac.new(
        _secret_key(),
        check_string.encode(),
        hashlib.sha256
    ).hexdigest()

    if not hmac.compare_digest(expected_hash, received_hash):
        raise HTTPException(status_code=400, detail="Telegram signature is invalid")

    # Check auth_date freshness
    auth_date = int(check_data.get("auth_date", 0))
    if time.time() - auth_date > MAX_AGE_SEC:
        raise HTTPException(status_code=400, detail="Telegram auth data has expired")

    return check_data


# ─────────────────────────────────────────────────────────────
# 2. BOT WEBHOOK  (bot-flow login command)
#    We trust updates that arrive at our webhook URL — Telegram
#    authenticates the webhook endpoint itself using the secret_token
#    header set during setWebhook. No additional HMAC needed per-update,
#    but we still validate the secret header here.
# ─────────────────────────────────────────────────────────────
WEBHOOK_SECRET = os.getenv("TELEGRAM_WEBHOOK_SECRET", "")

def verify_webhook_secret(header_value: Optional[str]) -> None:
    """
    Validates the X-Telegram-Bot-Api-Secret-Token header Telegram sends
    to our webhook URL (set via setWebhook secret_token param).
    """
    if not WEBHOOK_SECRET:
        return  # Secret not configured — skip (dev mode)
    if not header_value or not hmac.compare_digest(header_value, WEBHOOK_SECRET):
        raise HTTPException(status_code=403, detail="Invalid webhook secret")


# ─────────────────────────────────────────────────────────────
# HELPERS
# ─────────────────────────────────────────────────────────────
def parse_auth_date(auth_date_value) -> datetime:
    """Converts a unix timestamp (int or str) to a UTC datetime."""
    return datetime.fromtimestamp(int(auth_date_value), tz=timezone.utc).replace(tzinfo=None)


def generate_link_token() -> tuple[str, datetime]:
    """Generates a secure 32-byte hex link token that expires in 10 minutes."""
    import secrets
    from datetime import timedelta
    token  = secrets.token_hex(32)
    expiry = datetime.utcnow() + timedelta(minutes=10)
    return token, expiry