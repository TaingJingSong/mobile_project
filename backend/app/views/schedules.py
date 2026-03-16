from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
from app.database import get_db
from app.schemas.schemas import ScheduleCreate, ScheduleUpdate, ScheduleOut
from app.models.user import Schedule
from app.dependencies import User, get_current_user
from app.utils.utils import response

router = APIRouter()


@router.get("/")
def list_schedules(
    class_id: int | None = None,
    subject_id: int | None = None,
    skip: int = 0,
    limit: int = 50,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try: 
        q = db.query(Schedule)
        if class_id:
            q = q.filter(Schedule.class_id == class_id)
        if subject_id:
            q = q.filter(Schedule.subject_id == subject_id)
        return response(data=[ScheduleOut.model_validate(item).model_dump(mode='json') for item in q.offset(skip).limit(limit).all()])
    except Exception as e:
        return response(status_code=400, message=str(e))


@router.post("/")
def create_schedule(payload: ScheduleCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        schedule = Schedule(**payload.model_dump())
        db.add(schedule)
        db.commit()
        db.refresh(schedule)
        return response(data=ScheduleOut.model_validate(schedule).model_dump(mode='json'))
    except Exception as e:
        return response(status_code=400, message=str(e))


@router.get("/{schedule_id}")
def get_schedule(schedule_id: int, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        schedule = db.query(Schedule).filter(Schedule.id == schedule_id).first()
        if not schedule:
            return response(status_code=404, message="Schedule not found")
        return response(data=ScheduleOut.model_validate(schedule).model_dump(mode='json'))
    except Exception as e:
        return response(status_code=400, message=str(e))


@router.patch("/{schedule_id}")
def update_schedule(schedule_id: int, payload: ScheduleUpdate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    schedule = db.query(Schedule).filter(Schedule.id == schedule_id).first()
    if not schedule:
        raise HTTPException(status_code=404, detail="Schedule not found")
    for k, v in payload.model_dump(exclude_unset=True).items():
        setattr(schedule, k, v)
    db.commit()
    db.refresh(schedule)
    return response(data=schedule)


@router.delete("/{schedule_id}", status_code=204)
def delete_schedule(schedule_id: int, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    schedule = db.query(Schedule).filter(Schedule.id == schedule_id).first()
    if not schedule:
        raise HTTPException(status_code=404, detail="Schedule not found")
    db.delete(schedule)
    db.commit()
    return response(data=None, message="Schedule deleted successfully", status_code=status.HTTP_200_OK)