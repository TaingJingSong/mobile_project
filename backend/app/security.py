from fastapi import HTTPException
from app.models.user import User

def check_user_role_permission(user: User, permission: str):
    if user.role.name not in permission:
        raise HTTPException(status_code=403, detail="Permission denied")