from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.database import get_db
from app.schemas.schemas import *
from app.models.user import Role
from app.dependencies import User, get_current_user
from app.utils.utils import response

router = APIRouter()

@router.get("/")
def list_roles(db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    query = db.query(Role).all()
    return response(data=[RoleOut.model_validate(item).model_dump(mode='json') for item in query])


@router.post("/")
def create_role(payload: RoleCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    if db.query(Role).filter(Role.name == payload.name).first():
        return HTTPException(status_code=400, message="Role already exists")
    role = Role(**payload.model_dump())
    db.add(role)
    db.commit()
    db.refresh(role)
    return response(data=RoleOut.model_validate(role).model_dump(mode='json'), message="Role created successfully", status_code=status.HTTP_201_CREATED)


@router.get("/{role_id}")
def get_role(role_id: int, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    role = db.query(Role).filter(Role.id == role_id).first()
    if not role:
        return response(status_code=404, message="Role not found")
    return role


@router.patch("/{role_id}")
def update_role(role_id: str, payload: RoleUpdate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    role = db.query(Role).filter(Role.id == role_id).first()
    if not role:
        return response(status_code=404, message="Role not found")
    for k, v in payload.model_dump(exclude_unset=True).items():
        setattr(role, k, v)
    db.commit()
    db.refresh(role)
    return role


@router.delete("/{role_id}", status_code=204)
def delete_role(role_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    role = db.query(Role).filter(Role.id == role_id).first()
    if not role:
        return response(status_code=404, message="Role not found")
    db.delete(role)
    db.commit()

@router.post("/{user_id}/roles/{role_id}")
def assign_role(
    user_id: str,
    role_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        user = db.query(User).filter(User.id == user_id).first()
        if not user:
            return response(status_code=404, message="User not found")

        role = db.query(Role).filter(Role.id == role_id).first()
        if not role:
            return response(status_code=404, message="Role not found")

        user.roles.clear()

        user.roles.append(role)

        db.commit()
        db.refresh(user)

        return response(
            data=UserOut.model_validate(user).model_dump(mode="json"),
            message="Role assigned successfully",
            status_code=status.HTTP_200_OK
        )

    except Exception as e:
        db.rollback()
        return response(
            data=None,
            message=str(e),
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR
        )


@router.delete("/{user_id}/roles/{role_id}")
def remove_role(user_id: str, role_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        return response(status_code=404, message="User not found")
    role = db.query(Role).filter(Role.id == role_id).first()
    if not role:
        return response(status_code=404, message="Role not found")
    if role in user.roles:
        user.roles.remove(role)
        db.commit()
        db.refresh(user)
    return user