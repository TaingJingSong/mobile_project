from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
from app.database import get_db
from app.schemas.schemas import SubjectCreate, SubjectUpdate, SubjectOut
from app.models.user import Subject
from app.utils.utils import response
from app.dependencies import User, get_current_user

router = APIRouter()


@router.get("/")
def list_subjects(skip: int = 0, limit: int = 20, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        return response(data=[SubjectOut.model_validate(item).model_dump(mode='json') for item in db.query(Subject).offset(skip).limit(limit).all()])
    except Exception as e:
        return response(status_code=400, message=str(e))


@router.post("/")
def create_subject(payload: SubjectCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        subject = Subject(**payload.model_dump())
        db.add(subject)
        db.commit()
        db.refresh(subject)
        return response(data=SubjectOut.model_validate(subject).model_dump(mode='json'))
    except Exception as e:
        return response(status_code=400, message=str(e))


@router.get("/{subject_id}")
def get_subject(subject_id: int, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        subject = db.query(Subject).filter(Subject.id == subject_id).first()
        if not subject:
            return response(status_code=404, message="Subject not found")
        return response(data=SubjectOut.model_validate(subject).model_dump(mode='json'))
    except Exception as e:
        return response(status_code=400, message=str(e))


@router.patch("/{subject_id}")
def update_subject(subject_id: int, payload: SubjectUpdate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        subject = db.query(Subject).filter(Subject.id == subject_id).first()
        if not subject:
            return response(status_code=404, message="Subject not found")
        for k, v in payload.model_dump(exclude_unset=True).items():
            setattr(subject, k, v)
        db.commit()
        db.refresh(subject)
        return response(data=SubjectOut.model_validate(subject).model_dump(mode='json'))
    except Exception as e:
        return response(status_code=400, message=str(e))


@router.delete("/{subject_id}")
def delete_subject(subject_id: int, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    try: 
        subject = db.query(Subject).filter(Subject.id == subject_id).first()
        if not subject:
            return response(status_code=404, message="Subject not found")
        db.delete(subject)
        db.commit()
        return response(data=None, message="Subject deleted successfully")
    except Exception as e:
        return response(status_code=400, message=str(e))