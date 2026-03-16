from pydantic import BaseModel


class SubjectCreate(BaseModel):
    name            : str
    image           : str
    description     : str