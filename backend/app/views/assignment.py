from turtle import title
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List, Optional
from app.database import get_db
from app.schemas.schemas import (
    AssignmentCreate, AssignmentUpdate, AssignmentOut,
    SubmissionCreate, SubmissionUpdate, SubmissionOut,
)
from app.models.user import Assignment, Submission
from app.id_generator import generate_id
from app.utils.utils import response

router = APIRouter()

@router.get("/", response_model=List[AssignmentOut])
def list_assignments(
    class_id    : Optional[str] = None,
    skip        : int = 0,
    limit       : int = 20,
    db          : Session = Depends(get_db),
):
    q = db.query(Assignment)
    if class_id:
        q = q.filter(Assignment.class_id == class_id)
    return q.offset(skip).limit(limit).all()


@router.post("/", response_model=AssignmentOut, status_code=201)
def create_assignment(payload: AssignmentCreate, db: Session = Depends(get_db)):
    assignment = Assignment(
        id          = generate_id(db, "assignments"),
        class_id    = payload.class_id, 
        title       = payload.title, 
        description = payload.description, 
        due_date    = payload.due_date,
        file_url    = payload.file_url,
    )
    db.add(assignment)
    db.commit()
    db.refresh(assignment)
    return response(message="Create assignment successfully", data=AssignmentOut.model_validate(assignment).model_dump(mode='json'))


@router.get("/{assignment_id}", response_model=AssignmentOut)
def get_assignment(assignment_id: str, db: Session = Depends(get_db)):
    assignment = db.query(Assignment).filter(Assignment.id == assignment_id).first()
    if not assignment:
        return response(status_code=404, message="Assignment not found")
    return response(message="Get assignment successfully", data=AssignmentOut.model_validate(assignment).model_dump(mode='json'))


@router.patch("/{assignment_id}", response_model=AssignmentOut)
def update_assignment(assignment_id: str, payload: AssignmentUpdate, db: Session = Depends(get_db)):
    assignment = db.query(Assignment).filter(Assignment.id == assignment_id).first()
    if not assignment:
        return response(status_code=404, message="Assignment not found")
    for k, v in payload.model_dump(exclude_unset=True).items():
        setattr(assignment, k, v)
    db.commit()
    db.refresh(assignment)
    return response(message="Update assignment successfully", data=AssignmentOut.model_validate(assignment).model_dump(mode='json'))


@router.delete("/{assignment_id}", status_code=204)
def delete_assignment(assignment_id: str, db: Session = Depends(get_db)):
    assignment = db.query(Assignment).filter(Assignment.id == assignment_id).first()
    if not assignment:
        return response(status_code=404, message="Assignment not found")
    db.delete(assignment)
    db.commit()


# ── Submissions (nested under assignment) ─
@router.get("/{assignment_id}/submissions", response_model=List[SubmissionOut])
def list_submissions(assignment_id: str, db: Session = Depends(get_db)):
    data = db.query(Submission).filter(Submission.assignment_id == assignment_id).all()
    return response(message="Get submissions successfully", data=[SubmissionOut.model_validate(item).model_dump(mode='json') for item in data])


@router.post("/{assignment_id}/submissions", response_model=SubmissionOut, status_code=201)
def create_submission(assignment_id: str, payload: SubmissionCreate, db: Session = Depends(get_db)):
    if not db.query(Assignment).filter(Assignment.id == assignment_id).first():
        return response(status_code=404, message="Assignment not found")
    existing = db.query(Submission).filter(
        Submission.assignment_id == assignment_id,
        Submission.user_id == payload.user_id
    ).first()
    if existing:
        return response(status_code=400, message="Submission already exists for this user")
    submission = Submission(
        id = generate_id(db, "submissions"),
        **payload.model_dump()
    )
    db.add(submission)
    db.commit()
    db.refresh(submission)
    return response(message="Create submission successfully", data=SubmissionOut.model_validate(submission).model_dump(mode='json'))


@router.get("/{assignment_id}/submissions/{submission_id}", response_model=SubmissionOut)
def get_submission(assignment_id: str, submission_id: str, db: Session = Depends(get_db)):
    submission = db.query(Submission).filter(
        Submission.id == submission_id,
        Submission.assignment_id == assignment_id
    ).first()
    if not submission:
        return response(status_code=404, message="Submission not found")
    return response(message="Get submission successfully", data=SubmissionOut.model_validate(submission).model_dump(mode='json'))


@router.patch("/{assignment_id}/submissions/{submission_id}", response_model=SubmissionOut)
def update_submission(
    assignment_id: str, submission_id: str,
    payload: SubmissionUpdate, db: Session = Depends(get_db)
):
    submission = db.query(Submission).filter(
        Submission.id == submission_id,
        Submission.assignment_id == assignment_id
    ).first()
    if not submission:
        return response(status_code=404, message="Submission not found")
    for k, v in payload.model_dump(exclude_unset=True).items():
        setattr(submission, k, v)
    db.commit()
    db.refresh(submission)
    return response(message="Update submission successfully", data=SubmissionOut.model_validate(submission).model_dump(mode='json'))


@router.delete("/{assignment_id}/submissions/{submission_id}", status_code=204)
def delete_submission(assignment_id: str, submission_id: str, db: Session = Depends(get_db)):
    submission = db.query(Submission).filter(
        Submission.id == submission_id,
        Submission.assignment_id == assignment_id
    ).first()
    if not submission:
        return response(status_code=404, message="Submission not found")
    db.delete(submission)
    db.commit()