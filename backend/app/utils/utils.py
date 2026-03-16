from passlib.context import CryptContext
from fastapi.responses import JSONResponse
from typing import Any, List, Optional
import uuid

# Setup the hashing context
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def hash_password(password: str) -> str:
    return pwd_context.hash(password)

def verify_password(plain_password: str, hashed_password: str) -> bool:
    return pwd_context.verify(plain_password, hashed_password)

def response(
    data: Optional[Any] = None,
    message: str = "",
    error: Optional[List[str]] = None,
    status_code: int = 200
) -> JSONResponse:
    if error is None:
        error = []

    return JSONResponse(
        status_code=status_code,
        content={
            "ok": 200 <= status_code < 300,
            "status_code": status_code,
            "message": message,
            "error": error,
            "data": data,
        }
    )

def generate_invite_code():
    return str(uuid.uuid4()).upper()[:6]