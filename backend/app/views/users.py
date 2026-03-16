import email_validator
import email_validator.validate_email
from sqlalchemy.orm import selectinload, Session
from sqlalchemy import and_
from app.schemas.schemas import UserOut
from fastapi import APIRouter, Depends
from app.database import get_db
from app.dependencies import get_current_user
from app.models.user import *
from app.schemas.schemas import *
from app.utils.utils import hash_password, response, verify_password
from app.utils.auth_utils import create_access_token
from fastapi import status, HTTPException
from datetime import datetime, timedelta, timezone
from app.config import settings
from app.id_generator import generate_id
from fastapi import status

router = APIRouter()

@router.get("/me")
def get_me(
    db          : Session = Depends(get_db), 
    current_user: User = Depends(get_current_user)
):
    user = db.query(User)\
        .options(selectinload(User.roles))\
        .filter(User.id == current_user.id).first()
        
    return response(data=UserOut.model_validate(user).model_dump(mode="json"), message="User fetched successfully", status_code=status.HTTP_200_OK)

@router.post("/register", status_code=status.HTTP_201_CREATED)
def register_user(user_data: UserCreate, db: Session = Depends(get_db)):
    db_user = db.query(User).filter(User.username == user_data.username).first()
    if db_user:
        return response(message="Username already registered", status_code=status.HTTP_400_BAD_REQUEST)
    db_user = db.query(User).filter(User.email == user_data.email).all()
    if db_user: 
        return response(message="Email already registered", status_code=status.HTTP_400_BAD_REQUEST)

    hashed_pwd = hash_password(user_data.password)

    new_user = User(
        id              = generate_id(db, 'users'),
        username        = user_data.username,
        email           = user_data.email,
        first_name      = user_data.first_name, 
        last_name       = user_data.last_name, 
        hashed_password = hashed_pwd,
        phone           = user_data.phone,
        gender          = user_data.gender,
        telegram        = user_data.telegram,
        is_active       = user_data.is_active
    )

    try: 
        db.add(new_user)
        db.commit()
        db.refresh(new_user)
        
        return response(data=UserOut.from_orm(new_user).model_dump(), message="User registered successfully", status_code=status.HTTP_201_CREATED)
    except Exception as e:
        db.rollback()
        return response(data=None, message=str(e), status_code=status.HTTP_500_INTERNAL_SERVER_ERROR)

@router.post("/login", status_code=status.HTTP_200_OK)
def login_user(user_data: UserLogin, db: Session = Depends(get_db)):
    user = db.query(User).filter((User.username == user_data.username) | (User.email == user_data.username)).first()
    
    if not user or not verify_password(user_data.password, user.hashed_password):
        return response(data=None, message="Incorrect username or password", status_code=status.HTTP_401_UNAUTHORIZED)

    if user and not user.google_profile and not user.hashed_password:
        return response(status_code=400, message="This account is linked with Google Sign-In. Please use Google login or set a password in settings.")

    if user and not user.is_active: 
        return response(status_code=400, message="Your account is not active. Please contact the administrator.")

    access_token = create_access_token(data={"sub": user.username}, expires_delta=timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES))
    
    new_token = UserToken(
        id          = generate_id(db, 'user_tokens'),
        user_id     = user.id,
        token       = access_token,
        expires_at  = datetime.now(timezone.utc) + timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    )
    
    try: 
        t_query = db.query(UserToken).filter(UserToken.user_id == user.id).first()
        if t_query:
            db.delete(t_query)
            db.commit()
        db.add(new_token)
        db.commit()
        db.refresh(new_token)
        
        return response(data={"access_token": access_token, "token_type": "bearer"}, message="User logged in successfully", status_code=status.HTTP_200_OK)
    except Exception as e:
        db.rollback()
        return response(data=None, message=str(e), status_code=status.HTTP_500_INTERNAL_SERVER_ERROR)

@router.post("/logout", status_code=204)
def logout(db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    record = db.query(UserToken).filter(UserToken.user_id == current_user.id).first()
    if record:
        db.delete(record)
        db.commit()

    return response(data=None, message="User logged out successfully", status_code=status.HTTP_200_OK)

@router.get("/")
def list(
    db           : Session = Depends(get_db),
    current_user : User = Depends(get_current_user),
    search       : str | None = None,
):
    try:
        query = db.query(User)\
            .options(selectinload(User.roles))\
            .filter(User.id != current_user.id)

        if search:
            term = f"%{search.lower()}%"
            query = query.filter(
                (User.email.ilike(term))      |
                (User.first_name.ilike(term)) |
                (User.last_name.ilike(term))  |
                (User.username.ilike(term))
            )

        users = query.limit(20).all()
        return response(
            data=[UserOut.model_validate(u).model_dump(mode='json') for u in users],
            message='Retrieved users successfully'
        )
    except Exception as e:
        return response(data=None, message=str(e), status_code=status.HTTP_500_INTERNAL_SERVER_ERROR)

@router.patch("/{user_id}")
def update_user(
    user_id         : str, 
    payload         : UserUpdate, 
    db              : Session = Depends(get_db), 
    current_user    : User = Depends(get_current_user), 
): 
    try: 
        user = db.query(User).filter(User.id == user_id).first()
        if not user:
            return response(data=None, message="User not found", status_code=status.HTTP_404_NOT_FOUND)
        db_user = db.query(User).filter(and_(User.username == payload.username, User.id != user_id)).first()
        if db_user:
            return response(message="Username already registered", status_code=status.HTTP_400_BAD_REQUEST)
        db_user = db.query(User).filter(and_(User.email == payload.email, User.id != user_id)).all()
        if db_user and payload.email not in ['', None]: 
            return response(message="Email already registered", status_code=status.HTTP_400_BAD_REQUEST)
        
        user.first_name     = payload.first_name if payload.first_name is not None else user.first_name
        user.last_name      = payload.last_name if payload.last_name is not None else user.last_name
        user.username       = payload.username if payload.username is not None else user.username
        user.email          = payload.email if payload.email is not None else user.email
        user.phone          = payload.phone if payload.phone is not None else user.phone
        user.gender         = payload.gender if payload.gender is not None else user.gender
        user.date_of_birth  = payload.date_of_birth if payload.date_of_birth is not None else user.date_of_birth
        user.is_active      = payload.is_active if payload.is_active is not None else user.is_active

        db.commit()
        db.refresh(user)
        
        return response(data=UserOut.from_orm(user).model_dump(mode="json"), message="User updated successfully", status_code=status.HTTP_200_OK)
    except Exception as e: 
        return response(data=None, message=str(e), status_code=status.HTTP_500_INTERNAL_SERVER_ERROR)

@router.post("/update-password")
def update_password(
    user_id         : str,
    body            : UpdatePasswordRequest,
    db              : Session = Depends(get_db)
):
    """
    Update or set password for both normal users and Google-only users.
    
    Logic:
    1. Fetch user by ID
    2. If user has password:
        - Verify old password
        - Update to new password
    3. If user has no password (Google-only):
        - Just set new password
    """
    user = db.query(User).filter(User.id == user_id).first()
    if not user or not user.is_active:
        return response(status_code=404, message="User not found or inactive")
    
    if user.hashed_password:
        if not body.old_password:
            return response(status_code=404, message="Old password required")
        if not verify_password(body.old_password, user.hashed_password):
            return response(status_code=404, message="Old password is incorrect")
    
    if body.new_password != body.confirm_password:
        return response(status_code=404, message="Passwords do not match")
    
    user.hashed_password = hash_password(body.new_password)
    db.commit()
    db.refresh(user)
    
    return response(
        data=None,
        message="Password updated successfully",
        status_code=status.HTTP_200_OK
    )

@router.delete("/{user_id}")
def delete_user(user_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        return response(status_code=404, message="User not found")

    db.query(ClassMember).filter(ClassMember.user_id == user_id).delete(synchronize_session=False)
    db.delete(user)
    db.commit()
    return response(data="User deleted successfully")

@router.get("/check_is_google_signin")
def check_is_google_signin(
    db          : Session = Depends(get_db), 
    current_user: User = Depends(get_current_user)
):
    google_profile = db.query(GoogleProfile).filter(GoogleProfile.user_id == current_user.id).first()
    user = db.query(User).filter(User.id == current_user.id, User.hashed_password == "").first()
    
    return response(data={"is_google_signin": google_profile is not None, "is_set_password": user is None}, message="Check is google signin successfully")