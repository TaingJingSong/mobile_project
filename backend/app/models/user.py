from sqlalchemy import UniqueConstraint
from sqlalchemy import Column, Integer, String, Boolean, ForeignKey, Table, Time, DateTime, Enum, BigInteger
from sqlalchemy.orm import relationship
from app.database import Base
from datetime import datetime
from enum import IntEnum
from sqlalchemy import Date

class Weekday(IntEnum):
    MONDAY = 1
    TUESDAY = 2
    WEDNESDAY = 3
    THURSDAY = 4
    FRIDAY = 5
    SATURDAY = 6
    SUNDAY = 7

class ClassRole(Enum): 
    OWNER       = 'OWNER'
    ADMIN       = 'ADMIN'
    MEMBER      = 'MEMBER'

class AppRole(Enum): 
    SUPERUSER = 'SUPERUSER'
    USER      = 'USER'

# Association Table remains the same
user_roles = Table(
    "user_roles",
    Base.metadata,
    Column("user_id", String(64), ForeignKey("users.id"), primary_key=True),
    Column("role_id", String(64), ForeignKey("roles.id"), primary_key=True),
)

class Role(Base):
    __tablename__   = "roles"
    id              = Column(String(64),  primary_key=True)

    name            = Column(String, unique=True, index=True, nullable=False)
    is_superuser    = Column(Boolean, default=False, nullable=False)
    
    users           = relationship("User", secondary=user_roles, back_populates="roles")

class User(Base):
    __tablename__   = "users"
    id              = Column(String(64),  primary_key=True)

    first_name      = Column(String, nullable=True)
    last_name       = Column(String, nullable=True)
    username        = Column(String, unique=True, index=True, nullable=False)
    email           = Column(String, nullable=True)
    hashed_password = Column(String, nullable=False)
    phone           = Column(String, index=True, nullable=True)
    telegram        = Column(String, index=True, nullable=True)
    date_of_birth   = Column(Date, nullable=True)
    image           = Column(String)
    gender          = Column(String)
    is_active       = Column(Boolean, default=True, nullable=False)
    
    roles           = relationship("Role", secondary=user_roles, back_populates="users")
    telegram_profile = relationship("TelegramProfile", back_populates="user", uselist=False, cascade="all, delete-orphan")
    google_profile = relationship("GoogleProfile", back_populates="user", uselist=False, cascade="all, delete-orphan")
    tokens = relationship("UserToken", back_populates="owner", cascade="all, delete-orphan")
    class_memberships = relationship("ClassMember", back_populates="member_user", cascade="all, delete-orphan")
    attendance_checkins = relationship("AttendanceCheckin", back_populates="user", cascade="all, delete-orphan")
    submission = relationship("Submission", back_populates="member", cascade="all, delete-orphan")

class UserToken(Base):
    __tablename__ = "user_tokens"
    id              = Column(String(64),  primary_key=True)
    user_id         = Column(String(64), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)

    token           = Column(String, unique=True, index=True, nullable=False)
    created_at      = Column(DateTime, default=datetime.utcnow)
    expires_at      = Column(DateTime, nullable=False)

    owner = relationship("User", back_populates="tokens")

class Class(Base): 
    __tablename__   = "classes"
    id              = Column(String(64),  primary_key=True)

    name            = Column(String, index=True, nullable=False)
    image           = Column(String)
    description     = Column(String, nullable=True)
    year            = Column(Integer, nullable=True)
    semester        = Column(String, nullable=True)
    latlng          = Column(String, nullable=True)
    invite_code     = Column(String)
    created_at      = Column(DateTime, default=datetime.utcnow)
    updated_at      = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    members         = relationship("ClassMember", back_populates="member_class")
    schedules       = relationship("Schedule", back_populates="class_")
    attendances     = relationship("Attendance", back_populates="class_")
    subject         = relationship("Subject", back_populates="class_")
    assignments     = relationship("Assignment", back_populates="class_")

class ClassMember(Base):
    __tablename__   = "class_members"
    id              = Column(String(64),  primary_key=True)
    class_id        = Column(String(64), ForeignKey("classes.id", ondelete="CASCADE"), nullable=False)
    user_id         = Column(String(64), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    role            = Column(String, default=ClassRole.MEMBER, nullable=True)

    joined_at       = Column(DateTime, default=datetime.utcnow)

    member_class    = relationship("Class", back_populates="members")
    member_user     = relationship("User", back_populates="class_memberships")

class Subject(Base):
    __tablename__   = "subjects"
    id              = Column(String(64),  primary_key=True)
    class_id        = Column(String(64), ForeignKey("classes.id", ondelete="CASCADE"), nullable=False)

    name            = Column(String, index=True, nullable=False)
    description     = Column(String, nullable=True)
    created_at      = Column(DateTime, default=datetime.utcnow)
    updated_at      = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    class_          = relationship("Class", back_populates="subject")

class Schedule(Base): 
    __tablename__   = "schedules"
    id              = Column(String(64),  primary_key=True)
    class_id        = Column(String(64), ForeignKey("classes.id", ondelete="CASCADE"), nullable=False)

    day_of_week     = Column(Enum(Weekday), nullable=False)
    start_time      = Column(Time, nullable=False)
    end_time        = Column(Time, nullable=False)
    room            = Column(String, nullable=True) 
    created_at      = Column(DateTime, default=datetime.utcnow)
    updated_at      = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    class_          = relationship("Class", back_populates="schedules")

class Attendance(Base):
    __tablename__ = "attendances"
    id          = Column(String(64), primary_key=True, index=True)
    class_id    = Column(String(64), ForeignKey("classes.id", ondelete="CASCADE"), nullable=False)
    user_id     = Column(String(64), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    schedule_id = Column(String(64), ForeignKey("schedules.id", ondelete="CASCADE"), nullable=False)
    
    date        = Column(DateTime, default=datetime.utcnow, index=True)
    status      = Column(String, nullable=False) # "present", "absent", "permission", "late"
    remark      = Column(String, nullable=True)  # For "Permission" notes
    latlng      = Column(String, nullable=True)  # Store where they were when they checked in
    
    created_at  = Column(DateTime, default=datetime.utcnow)
    class_      = relationship("Class", back_populates="attendances")
    student     = relationship("User")

class Assignment(Base):
    __tablename__ = "assignments"
    id          = Column(String(64), primary_key=True, index=True)
    class_id    = Column(String(64), ForeignKey("classes.id", ondelete="CASCADE"), nullable=False)

    title       = Column(String, nullable=False)
    description = Column(String, nullable=True)
    due_date    = Column(DateTime, nullable=False)
    file_url    = Column(String, nullable=True) # For the teacher's instructions/template
    created_at  = Column(DateTime, default=datetime.utcnow)
    
    # Track submissions
    submissions = relationship("Submission", back_populates="assignment")
    class_ = relationship("Class", back_populates="assignments")

class Submission(Base):
    __tablename__ = "submissions"
    id            = Column(String(64), primary_key=True, index=True)
    assignment_id = Column(String(64), ForeignKey("assignments.id", ondelete="CASCADE"), nullable=False)
    user_id       = Column(String(64), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)

    file_url      = Column(String, nullable=True) 
    description   = Column(String, nullable=True)
    submitted_at  = Column(DateTime, default=datetime.utcnow)
    
    assignment    = relationship("Assignment", back_populates="submissions")
    member        = relationship("User", back_populates="submission")

class TelegramProfile(Base):
    """
    Stores the Telegram identity linked to a User account.
    One user → one Telegram profile (OneToOne via user_id unique constraint).
    Created only when an existing user explicitly links their Telegram account.
    """
    __tablename__ = "telegram_profiles"

    id              = Column(String(64),    primary_key=True, index=True)
    user_id         = Column(String(64),    ForeignKey("users.id", ondelete="CASCADE"), nullable=False, unique=True)
    telegram_id     = Column(BigInteger, nullable=False, unique=True, index=True)  # Telegram's numeric user ID
    username        = Column(String,     nullable=True,  index=True)   # @handle (can change)
    first_name      = Column(String,     nullable=True)
    last_name       = Column(String,     nullable=True)
    photo_url       = Column(String,     nullable=True)
    auth_date       = Column(DateTime,   nullable=False)               # When Telegram last authenticated
    linked_at       = Column(DateTime,   default=datetime.utcnow, nullable=False)
    last_login_at   = Column(DateTime,   nullable=True)

    # Bot-flow: one-time link token generated when user types /link <email>
    link_token      = Column(String,     nullable=True, unique=True, index=True)
    link_token_exp  = Column(DateTime,   nullable=True)

    user = relationship("User", back_populates="telegram_profile")

class GoogleProfile(Base):
    """
    GoogleProfile — stores the Google identity linked to a school User.

    Rules:
    - One user → at most one Google profile (unique user_id)
    - One google_id → at most one profile (unique google_id)
    - On first sign-in:
        email matches existing User  → link to that user
        no match                     → auto-create a new User then link
    """
    __tablename__ = "google_profiles"

    id             = Column(Integer,     primary_key=True, autoincrement=True)
    user_id        = Column(String(20),  ForeignKey("users.id", ondelete="CASCADE"),
                            nullable=False, unique=True, index=True)

    # Fields from Google's ID token
    google_id      = Column(String(128), nullable=False, unique=True, index=True)
    email          = Column(String(255), nullable=False, index=True)
    name           = Column(String(255), nullable=True)
    picture_url    = Column(String(512), nullable=True)
    email_verified = Column(Boolean,     nullable=False, default=False)

    linked_at      = Column(DateTime,    nullable=False, default=datetime.utcnow)
    last_login_at  = Column(DateTime,    nullable=True)

    user = relationship("User", back_populates="google_profile")

class AttendanceSession(Base):
    __tablename__   = "attendance_sessions"

    id              = Column(String(64), primary_key=True)
    class_id        = Column(String(64), ForeignKey("classes.id", ondelete="CASCADE"))
    schedule_id     = Column(String(64), ForeignKey("schedules.id", ondelete="CASCADE"))
    started_by      = Column(String(64), ForeignKey("users.id", ondelete="CASCADE"))

    started_at      = Column(DateTime, default=datetime.utcnow)
    expires_at      = Column(DateTime)

    is_active       = Column(Boolean, default=True)

    attendance_checkins = relationship("AttendanceCheckin", back_populates="session")

class AttendanceCheckin(Base):
    __tablename__   = "attendance_checkins"

    id              = Column(String(64), primary_key=True)
    session_id      = Column(String(64), ForeignKey("attendance_sessions.id", ondelete="CASCADE"))
    user_id         = Column(String(64), ForeignKey("users.id", ondelete="CASCADE"))

    checked_at      = Column(DateTime, default=datetime.utcnow)

    session         = relationship("AttendanceSession", back_populates="attendance_checkins")
    user            = relationship("User", back_populates="attendance_checkins")

    __table_args__ = (
        UniqueConstraint("session_id", "user_id", name="uq_session_user"),
    )

# Documents table
# class Document(Base):
#     __abstract__  = True
#     id            = Column(String(64), primary_key=True, default=lambda: str(uuid.uuid4()))
#     file_name     = Column(String, nullable=False)
#     created_at    = Column(DateTime, default=datetime.utcnow)

# class AssignmentDocument(Document): 
#     __tablename__ = "assignment_documents"

#     assignment_id = Column(String(64), ForeignKey("assignments.id"), nullable=False)

#     assignment    = relationship("Assignment", back_populates="documents")

# class SubmissionDocument(Document): 
#     __tablename__ = "submission_documents"

#     submission_id = Column(String(64), ForeignKey("submissions.id"), nullable=False)

#     submission    = relationship("Submission", back_populates="documents")