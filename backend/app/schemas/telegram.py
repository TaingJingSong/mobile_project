from pydantic import BaseModel
from typing import Optional
from datetime import datetime


# ── Widget callback payload (from Telegram JS widget) ─────────
class TelegramWidgetData(BaseModel):
    id:         int
    first_name: str
    last_name:  Optional[str] = None
    username:   Optional[str] = None
    photo_url:  Optional[str] = None
    auth_date:  int
    hash:       str


# ── Link request (authenticated user links their Telegram) ────
class TelegramLinkRequest(BaseModel):
    """
    Sent by the frontend after a user completes the Widget flow
    while already logged in with email/password.
    """
    widget_data: TelegramWidgetData


# ── Bot webhook update (minimal subset we need) ───────────────
class TelegramUser(BaseModel):
    id:         int
    is_bot:     bool = False
    first_name: str
    last_name:  Optional[str] = None
    username:   Optional[str] = None

class TelegramChat(BaseModel):
    id:   int
    type: str

class TelegramMessage(BaseModel):
    message_id: int
    from_:      Optional[TelegramUser] = None
    chat:       TelegramChat
    text:       Optional[str] = None

    class Config:
        populate_by_name = True
        fields = {"from_": "from"}

class TelegramUpdate(BaseModel):
    update_id: int
    message:   Optional[TelegramMessage] = None


# ── Responses ─────────────────────────────────────────────────
class TelegramProfileOut(BaseModel):
    id:           int
    telegram_id:  int
    username:     Optional[str]
    first_name:   Optional[str]
    last_name:    Optional[str]
    photo_url:    Optional[str]
    linked_at:    datetime
    last_login_at:Optional[datetime]
    class Config: from_attributes = True


class TelegramLoginResponse(BaseModel):
    access_token: str
    token_type:   str = "bearer"
    expires_at:   datetime
    user_id:      int
    email:        str


class LinkTokenResponse(BaseModel):
    link_token: str
    expires_in_seconds: int = 600
    instruction: str