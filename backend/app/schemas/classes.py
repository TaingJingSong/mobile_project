from pydantic import BaseModel
from typing import Optional
from datetime import datetime
from app.schemas.users import UserOut

class ClassBase(BaseModel):
    name: str
    image: Optional[str] = None
    teacher_id: int
    description: Optional[str] = None
    year: int
    semester: Optional[str] = None
    latlng: Optional[str] = None

class ClassCreate(ClassBase):
    pass

class ClassUpdate(BaseModel):
    name: Optional[str] = None
    image: Optional[str] = None
    description: Optional[str] = None
    year: Optional[int] = None
    semester: Optional[str] = None
    latlng: Optional[str] = None

class ClassOut(ClassBase):
    id: int
    created_at: datetime
    updated_at: datetime
    class Config:
        from_attributes = True

class ClassMemberCreate(BaseModel):
    user_id: int

class ClassMemberOut(BaseModel):
    id: int
    class_id: int
    user_id: int
    joined_at: datetime
    member_user: UserOut
    class Config:
        from_attributes = True