from pydantic import BaseModel


class EmotionAnalyze(BaseModel):
    content: str