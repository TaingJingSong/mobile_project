from app.models.user import ClassRole
from pydantic import computed_field
from pydantic import ConfigDict, Field
from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime, time, date
from sqlalchemy.ext.hybrid import hybrid_property
import os
from app.models.user import Weekday


# ──────────────────────────────────────────
# Role
# ──────────────────────────────────────────
class RoleBase(BaseModel):
    name        : str
    is_superuser: bool = False

class RoleCreate(RoleBase):
    pass

class RoleUpdate(BaseModel):
    name        : Optional[str] = None
    is_superuser: Optional[bool] = None

class RoleOut(RoleBase):
    id: str
    model_config = ConfigDict(from_attributes=True)

class ChangeRole(BaseModel): 
    class_id    : str
    user_id     : str
    new_role    : ClassRole

    model_config = {
        "arbitrary_types_allowed": True
    }

# ──────────────────────────────────────────
# User
# ──────────────────────────────────────────
class UserBase(BaseModel):
    username        : str
    email           : str
    phone           : Optional[str] = None
    first_name      : Optional[str] = None
    last_name       : Optional[str] = None
    gender          : Optional[str] = None
    image           : Optional[str] = None
    telegram        : Optional[str] = None
    date_of_birth   : Optional[date] = None
    is_active       : bool = True

class UserRead(UserBase): 
    id: str

    model_config = ConfigDict(from_attributes=True)
    
class UserLogin(BaseModel):
    username: str
    password: str

class UserCreate(UserBase):
    password: str
    roles   : Optional[List[RoleOut]] = []

class UserUpdate(BaseModel):
    username        : Optional[str] = None
    first_name      : Optional[str] = None
    last_name       : Optional[str] = None
    gender          : Optional[str] = None
    email           : Optional[str] = None
    phone           : Optional[str] = None
    date_of_birth   : Optional[date] = None
    telegram        : Optional[str] = None
    is_active       : Optional[bool] = None
    password        : Optional[str] = None
    image           : Optional[str] = None

    model_config    = ConfigDict(from_attributes=True)

class UpdatePasswordRequest(BaseModel):
    old_password: str | None = Field(default=None, description="Required if user has existing password")
    new_password: str = Field(..., min_length=6)
    confirm_password: str = Field(..., min_length=6)

class UserOut(UserBase):
    id: str
    roles: List[RoleOut] = []
    email: Optional[str] = None

    @computed_field
    @property
    def full_name(self) -> str:
        return f"{self.first_name or ''} {self.last_name or ''}".strip()
    
    @computed_field
    @property
    def image_link(self) -> Optional[str]:
        if not self.image: return None
        if self.image.startswith(("http://", "https://")): 
            return self.image
        return f"{os.getenv('APP_URL')}/uploads/users/{self.image}" if self.image else None
    
    model_config = ConfigDict(from_attributes=True)


# ──────────────────────────────────────────
# UserToken
# ──────────────────────────────────────────
class UserTokenOut(BaseModel):
    id: str
    user_id: str
    token: str
    created_at: datetime
    expires_at: datetime
    model_config = ConfigDict(from_attributes=True)


# ──────────────────────────────────────────
# Auth
# ──────────────────────────────────────────
class LoginRequest(BaseModel):
    username: str
    password: str

class LoginResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    expires_at: datetime
    user: UserOut

# ──────────────────────────────────────────
# Subject
# ──────────────────────────────────────────
class SubjectBase(BaseModel):
    name: str
    description: Optional[str] = None

class SubjectCreate(SubjectBase):
    pass

class SubjectUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None

class SubjectOut(SubjectBase):
    id: str
    created_at: datetime
    updated_at: datetime
    model_config = ConfigDict(from_attributes=True)

# ──────────────────────────────────────────
# Schedule
# ──────────────────────────────────────────
class ScheduleBase(BaseModel):
    class_id: str | None = None
    day_of_week: Weekday
    start_time: time
    end_time: time
    room: Optional[str] = None

class ScheduleCreate(ScheduleBase):
    pass

class ScheduleUpdate(BaseModel):
    day_of_week: Optional[Weekday] = None
    start_time: Optional[time] = None
    end_time: Optional[time] = None
    room: Optional[str] = None

class ScheduleOut(ScheduleBase):
    id: str
    created_at: datetime
    updated_at: datetime
    subject: SubjectOut
    subject: Optional[SubjectOut] = None
    model_config = ConfigDict(from_attributes=True)

# ──────────────────────────────────────────
# Class
# ──────────────────────────────────────────
class ClassBase(BaseModel):
    name        : str
    description : Optional[str] = None
    year        : Optional[int] = None
    semester    : Optional[str] = None
    latlng      : Optional[str] = None
    invite_code : Optional[str] = None

class ClassCreate(ClassBase):
    pass

class ClassCreateMobile(ClassBase): 
    id          : Optional[str] = None
    schedules   : Optional[List[ScheduleCreate]] = []
    subject     : SubjectCreate

class ClassUpdate(BaseModel):
    name        : Optional[str] = None
    description : Optional[str] = None
    year        : Optional[int] = None
    semester    : Optional[str] = None
    latlng      : Optional[str] = None
    schedules   : Optional[List[ScheduleCreate]] = []

# ──────────────────────────────────────────
# ClassMember
# ──────────────────────────────────────────
class ClassMemberCreate(BaseModel):
    user_id: str

class ClassMemberOut(BaseModel):
    id: str
    class_id: str
    user_id: str
    joined_at: datetime
    member_user: UserOut
    role: str | None

    model_config = ConfigDict(from_attributes=True)

# ──────────────────────────────────────────
# Attendance
# ──────────────────────────────────────────
class AttendanceBase(BaseModel):
    class_id    : str
    user_id     : str
    schedule_id : str
    date        : Optional[datetime] = None
    status      : str  # "present", "absent", "permission", "late"
    remark      : Optional[str] = None
    latlng      : Optional[str] = None

class AttendanceCreate(AttendanceBase):
    pass

class AttendanceUpdate(BaseModel):
    status: Optional[str] = None
    remark: Optional[str] = None
    latlng: Optional[str] = None

class AttendanceOut(AttendanceBase):
    id          : str
    created_at  : datetime
    student     : UserOut
    model_config = ConfigDict(from_attributes=True)


# ──────────────────────────────────────────
# Assignment
# ──────────────────────────────────────────
class AssignmentBase(BaseModel):
    class_id        : str
    title           : str
    description     : Optional[str] = None
    due_date        : datetime
    file_url        : Optional[str] = None

class AssignmentCreate(AssignmentBase):
    pass

class AssignmentUpdate(BaseModel):
    title           : Optional[str] = None
    description     : Optional[str] = None
    due_date        : Optional[datetime] = None
    file_url        : Optional[str] = None

class AssignmentOut(AssignmentBase):
    id: str
    
    @computed_field
    @property
    def file_link(self) -> str | None: 
        if not self.file_url: return None
        if self.file_url.startswith(("http://", "https://")): 
            return self.file_url
        return f"{os.getenv('APP_URL')}/uploads/assignments/{self.file_url}" if self.file_url else None

    model_config = ConfigDict(from_attributes=True)

class ClassOut(ClassBase):
    id              : str
    image_link      : Optional[str] = None
    members         : List[ClassMemberOut] = []
    schedules       : List[ScheduleOut] = []
    subject         : Optional[List[SubjectOut]] = None
    assignments     : Optional[List[AssignmentOut]] = None
    attendances     : Optional[List[AttendanceOut]] = None
    created_at      : datetime
    updated_at      : datetime

    model_config = ConfigDict(from_attributes=True)

# ──────────────────────────────────────────
# Submission
# ──────────────────────────────────────────
class SubmissionBase(BaseModel):
    assignment_id   : str
    user_id         : str
    file_url        : Optional[str] = None
    description     : Optional[str] = None

class SubmissionCreate(SubmissionBase):
    pass

class SubmissionUpdate(BaseModel):
    file_url: Optional[str] = None
    description: Optional[str] = None

class SubmissionOut(SubmissionBase):
    id: str
    submitted_at: Optional[datetime] = None
    member: Optional[UserOut] = None
    model_config = ConfigDict(from_attributes=True)

    @computed_field
    @property
    def file_link(self) -> str | None: 
        if not self.file_url: return None
        if self.file_url.startswith(("http://", "https://")): 
            return self.file_url
        return f"{os.getenv('APP_URL')}/uploads/submissions/{self.file_url}" if self.file_url else None

class MySubmissionOut(BaseModel):
    id:           str
    file_url:     Optional[str] = None
    submitted_at: Optional[datetime] = None
 
    model_config = ConfigDict(from_attributes=True)

    @computed_field
    @property
    def file_link(self) -> str | None: 
        if not self.file_url: return None
        if self.file_url.startswith(("http://", "https://")): 
            return self.file_url
        return f"{os.getenv('APP_URL')}/uploads/submissions/{self.file_url}" if self.file_url else None
 
class MyAssignmentOut(BaseModel):
    id:          str
    title:       Optional[str] = None
    description: Optional[str] = None
    due_date:    Optional[datetime] = None
    file_url:    Optional[str] = None
    submission:  Optional[MySubmissionOut] = None  # current user's submission
 
    class Config:
        from_attributes = True
 
 
class AssignmentsByClassOut(BaseModel):
    class_id:    str
    class_name:  Optional[str] = None
    year:        Optional[str] = None
    semester:    Optional[str] = None
    assignments: list[MyAssignmentOut]
 