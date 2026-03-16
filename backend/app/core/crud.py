"""
crud.py

Reusable CRUD helpers that inject string IDs before every insert.
Each create_* function calls generate_id() to get the next ID,
then constructs and persists the model instance.

Import these in your routers instead of calling model constructors directly.
"""

from datetime import datetime, timedelta
from sqlalchemy.orm import Session
import secrets

from app.models.user import (
    User, UserToken, Role,
    Class, ClassMember, Subject, Schedule,
    Attendance, Assignment, Submission,
)
from app.id_generator import generate_id


# ── Users ─────────────────────────────────────────────────────
def create_user(db: Session, username: str, hashed_password: str, **kwargs) -> User:
    user = User(
        id=generate_id("users", db),
        username=username,
        hashed_password=hashed_password,
        **kwargs,
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return user


def create_token(db: Session, user_id: str, ttl_days: int = 7) -> UserToken:
    token = UserToken(
        id=generate_id("user_tokens", db),
        user_id=user_id,
        token=secrets.token_urlsafe(32),
        expires_at=datetime.utcnow() + timedelta(days=ttl_days),
    )
    db.add(token)
    db.commit()
    db.refresh(token)
    return token


# ── Roles ─────────────────────────────────────────────────────
def create_role(db: Session, name: str, display_name: str, **kwargs) -> Role:
    role = Role(
        id=generate_id("roles", db),
        name=name,
        display_name=display_name,
        **kwargs,
    )
    db.add(role)
    db.commit()
    db.refresh(role)
    return role

# ── Classes ───────────────────────────────────────────────────
def create_class(db: Session, name: str, teacher_id: str, year: int, **kwargs) -> Class:
    cls = Class(
        id=generate_id("classes", db),
        name=name,
        teacher_id=teacher_id,
        year=str(year),
        **kwargs,
    )
    db.add(cls)
    db.commit()
    db.refresh(cls)
    return cls


def create_class_member(db: Session, class_id: str, user_id: str) -> ClassMember:
    member = ClassMember(
        id=generate_id("class_members", db),
        class_id=class_id,
        user_id=user_id,
    )
    db.add(member)
    db.commit()
    db.refresh(member)
    return member


# ── Subjects ──────────────────────────────────────────────────
def create_subject(db: Session, name: str, **kwargs) -> Subject:
    subject = Subject(
        id=generate_id("subjects", db),
        name=name,
        **kwargs,
    )
    db.add(subject)
    db.commit()
    db.refresh(subject)
    return subject


# ── Schedules ─────────────────────────────────────────────────
def create_schedule(db: Session, class_id: str, subject_id: str, **kwargs) -> Schedule:
    schedule = Schedule(
        id=generate_id("schedules", db),
        class_id=class_id,
        subject_id=subject_id,
        **kwargs,
    )
    db.add(schedule)
    db.commit()
    db.refresh(schedule)
    return schedule


# ── Attendance ────────────────────────────────────────────────
def create_attendance(db: Session, class_id: str, user_id: str, schedule_id: str, status: str, **kwargs) -> Attendance:
    att = Attendance(
        id=generate_id("attendances", db),
        class_id=class_id,
        user_id=user_id,
        schedule_id=schedule_id,
        status=status,
        **kwargs,
    )
    db.add(att)
    db.commit()
    db.refresh(att)
    return att


# ── Assignments ───────────────────────────────────────────────
def create_assignment(db: Session, class_id: str, title: str, due_date: datetime, **kwargs) -> Assignment:
    asgn = Assignment(
        id=generate_id("assignments", db),
        class_id=class_id,
        title=title,
        due_date=due_date,
        **kwargs,
    )
    db.add(asgn)
    db.commit()
    db.refresh(asgn)
    return asgn


# ── Submissions ───────────────────────────────────────────────
def create_submission(db: Session, assignment_id: str, user_id: str, file_url: str, **kwargs) -> Submission:
    sub = Submission(
        id=generate_id("submissions", db),
        assignment_id=assignment_id,
        user_id=user_id,
        file_url=file_url,
        **kwargs,
    )
    db.add(sub)
    db.commit()
    db.refresh(sub)
    return sub


# ── Telegram Profile ──────────────────────────────────────────
def create_telegram_profile(db: Session, user_id: str, telegram_id: int, auth_date: datetime, **kwargs) -> TelegramProfile:
    profile = TelegramProfile(
        id=generate_id("telegram_profiles", db),
        user_id=user_id,
        telegram_id=telegram_id,
        auth_date=auth_date,
        **kwargs,
    )
    db.add(profile)
    db.commit()
    db.refresh(profile)
    return profile