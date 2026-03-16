from fastapi import Query
from sqlalchemy.orm import selectinload
from fastapi.encoders import jsonable_encoder
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func, and_
from typing import List, Optional
from app.database import get_db
from app.schemas.schemas import (
    ClassCreate, ClassUpdate, ClassOut,
    ClassMemberCreate, ClassMemberOut,
    ScheduleOut,
)
from app.models.user import *
from app.utils.utils import response
from app.dependencies import User, get_current_user
from app.id_generator import generate_id

router = APIRouter()

@router.get("/")
def list_classes(
    current_user    : User = Depends(get_current_user),
    day_of_week     : Optional[Weekday] = None,
    skip            : int = 0,
    limit           : int = 20,
    db              : Session = Depends(get_db),
):
    try: 
        query = db.query(Class)
        if day_of_week: 
            query = query.filter(Class.schedules.any(Schedule.day_of_week == day_of_week))
        query = query.options(
            selectinload(Class.subject),
            selectinload(Class.members).selectinload(ClassMember.member_user), 
            selectinload(Class.schedules)
        ).offset(skip).limit(limit).all()

        return response(
            data=[ClassOut.model_validate(item).model_dump(mode='json') for item in query]
        )
    except Exception as e:
        return response(status_code=400, message=str(e))

@router.post("/")
def create_class(payload: ClassCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        class_ = Class(**payload.model_dump())
        db.add(class_)
        db.commit()
        db.refresh(class_)
        return response(data=ClassOut.model_validate(class_).model_dump(mode='json'))
    except Exception as e:
        return response(status_code=400, message=str(e))


@router.get("/{class_id}")
def get_class(class_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        class_ = db.query(Class).options(
            selectinload(Class.members).selectinload(ClassMember.member_user), 
            selectinload(Class.schedules)
        ).filter(Class.id == class_id).first()
        if not class_:
            return response(status_code=404, message="Class not found")
        return response(data=ClassOut.model_validate(class_).model_dump(mode='json'))
    except Exception as e:
        return response(status_code=400, message=str(e))

@router.patch("/{class_id}")
def update_class(
    class_id: str,
    payload: ClassUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        class_ = db.query(Class).filter(Class.id == class_id).first()
        if not class_:
            return response(status_code=404, message="Class not found")

        simple_fields = ['name', 'description', 'year', 'semester', 'latlng']
        for field in simple_fields:
            value = getattr(payload, field, None)
            if value is not None:
                setattr(class_, field, value)

        payload_days = []
        for schedule_data in payload.schedules or []:
            payload_days.append(schedule_data.day_of_week)
            
            existing_schedule = db.query(Schedule).filter(
                and_(
                    Schedule.class_id == class_id,
                    Schedule.day_of_week == schedule_data.day_of_week
                )
            ).first()
            
            if existing_schedule:
                for k, v in schedule_data.model_dump(exclude_unset=True).items():
                    if k != "id":
                        setattr(existing_schedule, k, v)
            else:
                new_schedule = Schedule(
                    id=generate_id(db, "schedules"),
                    class_id=class_.id,
                    **schedule_data.model_dump(exclude={"id", "class_id"})
                )
                db.add(new_schedule)

        db.query(Schedule).filter(
            Schedule.class_id == class_id,
            ~Schedule.day_of_week.in_(payload_days)
        ).delete(synchronize_session=False)

        db.commit()
        db.refresh(class_)

        return response(data=ClassOut.model_validate(class_).model_dump(mode='json'))

    except Exception as e:
        db.rollback()  # Always rollback on error
        return response(status_code=400, message=str(e))


@router.delete("/{class_id}", status_code=204)
def delete_class(class_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        class_ = db.query(Class).filter(Class.id == class_id).first()
        if not class_:
            return response(status_code=404, message="Class not found")
        db.query(ClassMember).filter(ClassMember.class_id == class_id).delete(synchronize_session=False)
        db.query(Schedule).filter(Schedule.class_id == class_id).delete(synchronize_session=False)
        db.query(Subject).filter(Subject.class_id == class_id).delete(synchronize_session=False)
        db.query(Assignment).filter(Assignment.class_id == class_id).delete(synchronize_session=False)
        db.delete(class_)
        db.commit()
        return response(data="Class deleted successfully")
    except Exception as e:
        return response(status_code=400, message=str(e))


# ── Members ──────────────────────────────
@router.get("/{class_id}/members")
def list_members(class_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        cm_query = db.query(ClassMember).filter(ClassMember.class_id == class_id).all()
        return response(data=[ClassMemberOut.model_validate(item).model_dump(mode='json') for item in cm_query])
    except Exception as e:
        return response(status_code=400, message=str(e))


@router.post("/{class_id}/members")
def add_member(class_id: str, payload: ClassMemberCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        exists = db.query(ClassMember).filter(
            ClassMember.class_id == class_id,
            ClassMember.user_id == payload.user_id
        ).first()
        if exists:
            return response(status_code=400, message="User already a member")
        member = ClassMember(id=generate_id(db, "class_members"), class_id=class_id, user_id=payload.user_id)
        if not member: 
            return response(status_code=404, message="Member not found")
        db.add(member)
        db.commit()
        db.refresh(member)
        return response(data=ClassMemberOut.model_validate(member).model_dump(mode='json'))
    except Exception as e:
        return response(status_code=400, message=str(e))


@router.delete("/{class_id}/members/{user_id}", status_code=204)
def remove_member(class_id: str, user_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        member = db.query(ClassMember).filter(
            ClassMember.class_id == class_id,
            ClassMember.user_id == user_id
        ).first()

        if not member:
            return response(status_code=404, message="Member not found")

        member_data = ClassMemberOut.model_validate(member).model_dump(mode='json')

        db.delete(member)
        db.commit()

        return response(data=member_data)

    except Exception as e:
        return response(status_code=400, message=str(e))

@router.put("/{class_id}/member/{member_id}")
def promote_member(
    class_id    : str, 
    member_id   : str, 
    role        : str = Query(...),
    db          : Session = Depends(get_db), 
    current_user: User = Depends(get_current_user)
):
    try: 
        member = db.query(ClassMember).filter(
            ClassMember.class_id == class_id,
            ClassMember.user_id == member_id
        ).first()
        if not member:
            return response(status_code=404, message="Member not found")
        member.role = role
        db.commit()
        db.refresh(member)
        return response(data=ClassMemberOut.model_validate(member).model_dump(mode='json'))
    except Exception as e:
        return response(status_code=400, message=str(e))

@router.get("/{class_id}/schedules")
def list_class_schedules(class_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        query = db.query(Schedule).filter(Schedule.class_id == class_id).all()
        return response(data=[ScheduleOut.model_validate(item).model_dump(mode='json') for item in query])
    except Exception as e:
        return response(status_code=400, message=str(e))