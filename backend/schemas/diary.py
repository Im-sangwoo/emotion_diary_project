from pydantic import BaseModel


class DiaryCreate(BaseModel):
    user_id: int
    title: str
    content: str

class DiaryUpdate(BaseModel):
    title: str | None = None
    content: str | None = None
