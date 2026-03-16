from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy.orm import Session
from app.database import get_db
from app.models.user import User
from app.utils.auth_utils import create_access_token
from app.utils.utils import verify_password 
from datetime import datetime, timedelta, timezone
from app.models.user import UserToken
from app.config import settings
from app.id_generator import generate_id

router = APIRouter()

@router.post("/token")
def login(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    user = db.query(User).filter(User.username == form_data.username).first()
    
    if not user or not verify_password(form_data.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect username or password"
        )

    access_token = create_access_token(data={"sub": str(user.username)})
    
    db_token = UserToken(
        id=generate_id(db, "user_tokens"),
        user_id=user.id,
        token=access_token,
        expires_at=datetime.now(timezone.utc) + timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES) 
    )
    db.add(db_token)
    db.commit()
    
    return {"access_token": access_token, "token_type": "bearer"}

