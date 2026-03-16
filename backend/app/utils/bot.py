"""
bot.py — Thin async wrapper for sending Telegram Bot API messages.
Used by the webhook handler to reply to users.
"""

import os
import httpx

BOT_TOKEN = os.getenv("TELEGRAM_BOT_TOKEN", "")
BASE_URL  = f"https://api.telegram.org/bot{BOT_TOKEN}"


async def send_message(chat_id: int, text: str, parse_mode: str = "HTML") -> None:
    """Fire-and-forget message send. Silently ignores errors (non-critical)."""
    if not BOT_TOKEN:
        return
    try:
        async with httpx.AsyncClient(timeout=8) as client:
            await client.post(f"{BASE_URL}/sendMessage", json={
                "chat_id":    chat_id,
                "text":       text,
                "parse_mode": parse_mode,
            })
    except Exception:
        pass  # Never crash the webhook handler due to a reply failure


async def set_webhook(webhook_url: str, secret_token: str = "") -> dict:
    """Register the webhook URL with Telegram (call once on startup)."""
    async with httpx.AsyncClient(timeout=10) as client:
        payload = {"url": webhook_url}
        if secret_token:
            payload["secret_token"] = secret_token
        r = await client.post(f"{BASE_URL}/setWebhook", json=payload)
        return r.json()


async def set_commands() -> None:
    """Register bot commands so they show in the Telegram UI."""
    if not BOT_TOKEN:
        return
    commands = [
        {"command": "start",  "description": "Get started"},
        {"command": "link",   "description": "Link your school account — /link your@email.com"},
        {"command": "login",  "description": "Get a one-time login token"},
        {"command": "unlink", "description": "Disconnect your Telegram from your account"},
        {"command": "status", "description": "Check your link status"},
    ]
    async with httpx.AsyncClient(timeout=8) as client:
        await client.post(f"{BASE_URL}/setMyCommands", json={"commands": commands})