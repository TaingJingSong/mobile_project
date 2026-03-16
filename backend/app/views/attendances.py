from fastapi import Query
from sqlalchemy.orm import selectinload
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import List, Optional
from datetime import date
from app.database import get_db
from app.schemas.schemas import *
from app.models.user import *
from app.dependencies import User, get_current_user
from app.utils.utils import response
from app.id_generator import generate_id, generate_bulk_ids

router = APIRouter()

@router.get("/")
def list_attendances(
    class_id    : Optional[str] = None,
    user_id     : Optional[str] = None,
    schedule_id : Optional[str] = None,
    status      : Optional[str] = None,
    skip        : int = 0,
    limit       : int = 50,
    db          : Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    q = db.query(Attendance)\
        .options(selectinload(Attendance.student))
    if class_id:
        q = q.filter(Attendance.class_id == class_id)
    if user_id:
        q = q.filter(Attendance.user_id == user_id)
    if schedule_id:
        q = q.filter(Attendance.schedule_id == schedule_id)
    if status:
        q = q.filter(Attendance.status == status)
    return response(data=[AttendanceOut.model_validate(item).model_dump(mode='json') for item in q.offset(skip).limit(limit).all()])


@router.post("/")
def create_attendance(payload: AttendanceCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    attendance = Attendance(**payload.model_dump())
    db.add(attendance)  
    db.commit()
    db.refresh(attendance)
    return response(data=AttendanceOut.model_validate(attendance).model_dump(mode='json'))

@router.post("/bulk")
def bulk_create_attendances(
    payload     : List[AttendanceCreate],
    date        : str = Query(..., regex="^\d{4}-\d{2}-\d{2}$"),
    db          : Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    if not payload:
        return response(status_code=400, message="No attendances to add")

    now = datetime.now()
    current_time = now.time()
    date_obj = datetime.strptime(date, "%Y-%m-%d").date() if date else now.date()

    print('date_obj', date_obj)


    class_query = db.query(Class).filter(Class.id == payload[0].class_id).first()
    if not class_query:
        return response(status_code=404, message="Class not found")

    schedule_query = db.query(Schedule).filter(
        Schedule.id == payload[0].schedule_id,
        Schedule.class_id == payload[0].class_id
    ).first()

    if not schedule_query:
        return response(status_code=404, message="Schedule not found")

    # Check if class is already take attendance
    attendance_query = db.query(Attendance).filter(
        Attendance.class_id             == payload[0].class_id,
        Attendance.schedule_id          == payload[0].schedule_id,
        func.date(Attendance.date)== date_obj
    ).first()

    if attendance_query:
        return response(status_code=400, message="Attendance already taken for this class and schedule")

    # if (
    #     schedule_query.day_of_week != now.weekday() + 1
    #     or current_time < schedule_query.start_time
    #     or current_time > schedule_query.end_time
    # ):
    #     return response(status_code=400, message="You can only take attendance during class time")

    ids = generate_bulk_ids(db, "attendances", len(payload))

    attendances = []
    for i, attendance in enumerate(payload):
        data = Attendance(
            id=ids[i],
            **attendance.model_dump()
        )
        attendances.append(data)

    db.add_all(attendances)
    db.commit()

    return response(
        data=[AttendanceOut.model_validate(a).model_dump(mode="json") for a in attendances]
    )

@router.get("/{attendance_id}")
def get_attendance(attendance_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    attendance = db.query(Attendance).filter(Attendance.id == attendance_id).first()
    if not attendance:
        return response(status_code=404, message="Attendance record not found")
    return response(data=AttendanceOut.model_validate(attendance).model_dump(mode='json'))


@router.patch("/{attendance_id}", response_model=AttendanceOut)
def update_attendance(attendance_id: str, payload: AttendanceUpdate, db: Session = Depends(get_db)):
    attendance = db.query(Attendance).filter(Attendance.id == attendance_id).first()
    if not attendance:
        return response(status_code=404, message="Attendance record not found")
    for k, v in payload.model_dump(exclude_unset=True).items():
        setattr(attendance, k, v)
    db.commit()
    db.refresh(attendance)
    return response(data=AttendanceOut.model_validate(attendance).model_dump(mode='json'))


@router.delete("/{attendance_id}", status_code=204)
def delete_attendance(attendance_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    attendance = db.query(Attendance).filter(Attendance.id == attendance_id).first()
    if not attendance:
        return response(status_code=404, message="Attendance record not found")
    db.delete(attendance)
    db.commit()
    return response(data=None, message="Attendance record deleted successfully", status_code=200)