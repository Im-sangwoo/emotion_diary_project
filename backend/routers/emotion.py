from datetime import datetime, date, time
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from backend.database import get_db
from backend.models import Diary

router = APIRouter(prefix="/emotion", tags=["Emotion"])

@router.get("/today/{user_id}")
def get_today_emotion(user_id: int, db: Session = Depends(get_db)):
    today = date.today()
    start_datetime = datetime.combine(today, time.min)
    end_datetime = datetime.combine(today, time.max)

    diaries = db.query(Diary).filter(
        Diary.user_id == user_id,
        Diary.created_at.between(start_datetime, end_datetime)
    ).all()

    if not diaries:
        return {"message": "해당 날짜에는 작성된 일기가 없습니다."}

    emotion_counts = {}
    for diary in diaries:
        emotion = diary.primary_emotion
        emotion_counts[emotion] = emotion_counts.get(emotion, 0) + 1

    dominant_emotion = max(emotion_counts, key=emotion_counts.get)

    return {
        "date": today.strftime("%Y-%m-%d"),
        "emotion": dominant_emotion,
        "counts": emotion_counts,
        "diary_count": len(diaries)
    }
