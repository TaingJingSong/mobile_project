from app.models.user import ClassRole
from sqlalchemy.orm import selectinload
from fastapi.encoders import jsonable_encoder
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from sqlalchemy import func, case
from typing import List, Optional
from app.database import get_db
from app.schemas.schemas import *
from app.models.user import *
from app.utils.utils import response, generate_invite_code
from app.dependencies import User, get_current_user
from app.id_generator import generate_id

router = APIRouter()

@router.get("/list-classes")
def list_classes(
    current_user    : User = Depends(get_current_user),
    day_of_week     : Optional[Weekday] = None,
    skip            : int = 0,
    limit           : int = 20,
    db              : Session = Depends(get_db),
):
    try: 
        query = db.query(Class)

        if not current_user.is_superuser:
            query = query.filter(Class.members.any(ClassMember.user_id == current_user.id))
            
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

@router.get("/list-own-classes")
def list_own_classes(
    current_user    : User = Depends(get_current_user),
    day_of_week     : Optional[Weekday] = None,
    skip            : int = 0,
    limit           : int = 20,
    db              : Session = Depends(get_db),
):
    try: 
        query = db.query(Class).filter(Class.members.any(ClassMember.user_id == current_user.id, ClassMember.role == ClassRole.OWNER))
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

@router.get("/class/{class_id}")
def get_class(class_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        class_ = db.query(Class).options(
            selectinload(Class.subject), 
            selectinload(Class.members).selectinload(ClassMember.member_user), 
            selectinload(Class.schedules)
        ).filter(Class.id == class_id).first()
        if not class_:
            return response(status_code=404, message="Class not found")
        return response(data=ClassOut.model_validate(class_).model_dump(mode='json'))
    except Exception as e:
        return response(status_code=400, message=str(e))

@router.patch("/class/{class_id}/members/{user_id}/role")
def change_role(
    payload         : ChangeRole,   
    db              : Session = Depends(get_db),
    current_user    : User = Depends(get_current_user)
):
    # 1. Check current user role
    current_membership = db.query(ClassMember).filter(
        ClassMember.class_id == payload.class_id,
        ClassMember.user_id == current_user.id
    ).first()
    
    if not current_membership or current_membership.role != ClassRole.OWNER:
        return response(status_code=403, message="Only OWNER can change roles")
    
    # 2. Find target member
    target = db.query(ClassMember).filter(
        ClassMember.class_id == payload.class_id,
        ClassMember.user_id == payload.user_id
    ).first()
    if not target:
        return response(status_code=404, message="User not found")
    
    # 3. Prevent changing OWNER accidentally
    if target.role == ClassRole.OWNER:
        return response(status_code=400, message="Cannot change role of OWNER")
    
    # 4. Update role
    target.role = payload.new_role
    db.commit()
    return response(message=f"{target.user_id} promoted/demoted to {payload.new_role.value}")

@router.post('/class')
def create_class(
    payload         : ClassCreateMobile, 
    db              : Session = Depends(get_db), 
    current_user    : User = Depends(get_current_user)
):
    try:
        new_class = Class(
            id          = generate_id(db, 'classes'),
            name        = payload.name,
            description = payload.description,
            invite_code = generate_invite_code()
        )
        db.add(new_class)
        db.flush() 

        new_membership = ClassMember(
            id          = generate_id(db, 'class_members'), 
            class_id    = new_class.id,
            user_id     = current_user.id,
            role        = ClassRole.OWNER
        )
        db.add(new_membership)

        if payload.subject:
            new_subject = Subject(
                id          = generate_id(db, 'subjects'),
                class_id    = new_class.id, 
                name        = payload.subject.name,
                description = payload.subject.description
            )
            db.add(new_subject)
            db.flush()

            if payload.schedules:
                for sched in payload.schedules:
                    new_schedule = Schedule(
                        id          = generate_id(db, 'schedules'),
                        class_id    = new_class.id,
                        day_of_week = sched.day_of_week,
                        start_time  = sched.start_time,
                        end_time    = sched.end_time,
                        room        = sched.room
                    )
                    db.add(new_schedule)

        db.commit()
        db.refresh(new_class)
        return response(data=ClassOut.model_validate(new_class).model_dump(mode='json'))

    except Exception as e:
        db.rollback()
        return response(status_code=400, message=str(e))

@router.post('/class/join-class/{invite_code}')
def join_class(invite_code: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try:
        class_ = db.query(Class).filter(Class.invite_code == invite_code).first()
        if not class_:
            return response(status_code=404, message="Class not found")

        cm = db.query(ClassMember).filter(ClassMember.member_class.has(invite_code = invite_code), ClassMember.member_user.has(id = current_user.id)).first()
        if cm: 
            return response(status_code=400, message="You already member of class")
        new_membership = ClassMember(
            id          =generate_id(db, 'class_members'), 
            class_id    =class_.id,
            user_id     =current_user.id,
            role        =ClassRole.MEMBER
        )
        db.add(new_membership)
        db.commit()
        db.refresh(class_)
        return response(data=ClassOut.model_validate(class_).model_dump(mode='json'), message='Assign to class successfully')
    except Exception as e:
        db.rollback()
        raise response(status_code=400, message=str(e))

@router.get("/my-assignments-by-class", response_model=list[AssignmentsByClassOut])
def my_assignments_by_class(
    current_user=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Returns all assignments for the current user, grouped by class.
 
    Only includes classes the user is a member of.
    Each assignment includes the user's own submission (or null if not submitted).
 
    Ordered by class name, then by assignment due_date ascending.
    """
    # 1. Find all classes the current user belongs to
    memberships = (
        db.query(ClassMember)
        .filter(ClassMember.user_id == current_user.id)
        .all()
    )
    class_ids = [m.class_id for m in memberships]
 
    if not class_ids:
        return response(data=[])
 
    # 2. Load those classes
    classes = (
        db.query(Class)
        .filter(Class.id.in_(class_ids))
        .order_by(Class.name)
        .all()
    )
 
    # 3. Load all assignments for those classes in one query
    assignments = (
        db.query(Assignment)
        .filter(Assignment.class_id.in_(class_ids))
        .order_by(Assignment.due_date)
        .all()
    )
 
    # 4. Load the user's submissions for those assignments in one query
    assignment_ids = [a.id for a in assignments]
    submissions = (
        db.query(Submission)
        .filter(
            Submission.assignment_id.in_(assignment_ids),
            Submission.user_id == current_user.id,
        )
        .all()
    )
    # Map assignment_id → submission for O(1) lookup
    sub_map: dict[str, Submission] = {s.assignment_id: s for s in submissions}
 
    # 5. Group assignments by class_id
    from collections import defaultdict
    assignments_by_class: dict[str, list[Assignment]] = defaultdict(list)
    for a in assignments:
        assignments_by_class[a.class_id].append(a)
 
    # 6. Build response
    result = []
    for cls in classes:
        cls_assignments = assignments_by_class.get(cls.id, [])
        result.append(
            AssignmentsByClassOut(
                class_id   = cls.id,
                class_name = cls.name,
                year       = str(cls.year),
                semester   = cls.semester,
                assignments=[
                    MyAssignmentOut(
                        id          = a.id,
                        title       = a.title,
                        description = a.description,
                        due_date    = a.due_date,
                        file_url    = a.file_url,
                        submission  = MySubmissionOut.model_validate(sub_map[a.id])
                                      if a.id in sub_map else None,
                    )
                    for a in cls_assignments
                ],
            )
        )
 
    return response(data=[item.model_dump(mode='json') for item in result])

@router.get("/attendance/summary")
def get_overall_attendances(
    class_id        : str,
    current_user    : User = Depends(get_current_user),
    db              : Session = Depends(get_db),
): 
    try: 
        attendances = db.query(
            func.sum(case((Attendance.status == 'PRESENT', 1), else_=0)).label('present'),
            func.sum(case((Attendance.status == 'ABSENT', 1), else_=0)).label('absent'),
            func.sum(case((Attendance.status == 'LATE', 1), else_=0)).label('late'),
            func.sum(case((Attendance.status == 'PERMISSION', 1), else_=0)).label('permission'),
        ).filter(
            Attendance.class_id == class_id,
            Attendance.user_id == current_user.id,
        ).first()

        attendance_dict = dict(attendances._mapping) if attendances else {
            "present": 0, "absent": 0, "late": 0, "permission": 0
        }

        return response(data=attendance_dict)

    except Exception as e:
        return response(status_code=400, message=str(e))