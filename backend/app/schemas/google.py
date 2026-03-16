# app/routers/google_auth/schemas.py
from pydantic import BaseModel
from typing import Optional
from datetime import datetime


class GoogleSignInRequest(BaseModel):
    """
    Payload sent by the Flutter app after google_sign_in succeeds.
    The Flutter client calls authentication.getIdToken() and sends it here.
    The backend verifies the token directly with Google — no secret needed.
    """
    id_token: str


class GoogleAuthResponse(BaseModel):
    """Returned to Flutter after successful verification."""
    access_token: str
    token_type:   str = "bearer"
    expires_at:   datetime
    user_id:      str
    email:        str
    name:         Optional[str]    = None
    picture_url:  Optional[str]    = None
    is_new_user:  bool             = False   # True if auto-registered this call


class GoogleProfileOut(BaseModel):
    id:            int
    google_id:     str
    email:         str
    name:          Optional[str]
    picture_url:   Optional[str]
    email_verified:bool
    linked_at:     datetime
    last_login_at: Optional[datetime]

    class Config:
        from_attributes = True