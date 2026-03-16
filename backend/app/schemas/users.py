from pydantic import BaseModel, EmailStr
from datetime import datetime, time
from typing import List, Optional
from app.schemas.roles import RoleOut, RoleUpdate

# --- USER SCHEMAS ---
class UserBase(BaseModel):
    username    : str
    phone: str | None = None
    first_name: str | None = None
    last_name: str | None = None
    gender: str | None = None
    image: str | None = None
    telegram: str | None = None
    is_active: bool = True

class UserCreate(UserBase):
    password: str 

class UserUpdate(UserBase):
    password: str | None = None

class UserLogin(BaseModel):
    username: str
    password: str

class UserRead(UserBase):
    id: str
    
    class Config:
        from_attributes = True

class UserFullProfile(UserRead):
    class_memberships: List[dict]

class UserOut(UserBase):
    id: str
    roles: List[RoleOut] = []
    class Config:
        from_attributes = True
