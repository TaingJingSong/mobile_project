from pydantic import BaseModel
from typing import Optional

class RoleBase(BaseModel):
    name: str
    is_superuser: bool = False

class RoleCreate(RoleBase):
    pass

class RoleUpdate(BaseModel):
    name: Optional[str] = None
    is_superuser: Optional[bool] = None

class RoleOut(RoleBase):
    id: str
    class Config:
        from_attributes = True