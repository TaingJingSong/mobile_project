from app.utils.utils import response
from sqlalchemy.orm import selectinload
from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from jose import JWTError, jwt
from sqlalchemy.orm import Session
from app.database import get_db
from app.models.user import *
from app.config import settings
from datetime import datetime, timezone

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="v1/auth/token")

def get_current_user(
    token: str = Depends(oauth2_scheme),
    db: Session = Depends(get_db),
) -> User:
    """
    Accepts two token formats:

    Format 1 — Your own JWT (issued by email login):
        Header.Payload.Signature  (three dot-separated base64 segments)
        Decoded with SECRET_KEY → extracts username from 'sub' claim.

    Format 2 — Opaque UserToken string (issued by Google / Telegram login):
        A random urlsafe string stored in the user_tokens table.
        Looked up directly in the DB → checks expiry.

    Both formats are valid Bearer tokens and work with all existing
    Depends(get_current_user) endpoints transparently.
    """

    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )

    is_jwt = token.count(".") == 2

    if is_jwt:
        try:
            payload  = jwt.decode(token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM])
            username = payload.get("sub")
            if username is None:
                raise credentials_exception
        except JWTError:
            raise credentials_exception

        user = db.query(User).filter(User.username == username).first()
        if user is None:
            raise credentials_exception

        token_record = db.query(UserToken).filter(UserToken.token == token).first()
        if token_record and token_record.expires_at < datetime.utcnow():
            raise HTTPException(status_code=401, detail="Token expired or revoked")

        user.is_superuser = check_is_superuser(db, user.id)

        return user

    else:
        token_record = db.query(UserToken).filter(
            UserToken.token == token,
        ).first()

        if token_record is None:
            raise credentials_exception

        if token_record.expires_at < datetime.utcnow():
            raise HTTPException(status_code=401, detail="Token expired or revoked")

        user = db.query(User).filter(User.id == token_record.user_id).first()
        if user is None:
            raise credentials_exception

        user.is_superuser = check_is_superuser(db, user.id)

        return user

def check_is_superuser(db: Session, user_id: str) -> bool:
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        return False 

    return any(role.is_superuser for role in user.roles)