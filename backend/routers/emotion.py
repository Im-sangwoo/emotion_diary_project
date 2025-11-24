from fastapi import APIRouter, Depends
from pydantic import BaseModel
import os
import requests
import json

from database import get_db
from sqlalchemy import func
from datetime import date, timedelta
from sqlalchemy.orm import Session


from models import Diary


router = APIRouter(prefix="/emotion")


class DiaryCreateRequest(BaseModel):
    user_id: int
    title: str | None = None
    content: str

# 🔥 HF Router 엔드포인트 (공식 안내대로)
HF_API_URL = "https://router.huggingface.co/route"

MODEL_NAME = "sangwo0/kc_electra_emotion_model_final"
HF_TOKEN = os.getenv("HF_TOKEN")

headers = {
    "Authorization": f"Bearer {HF_TOKEN}",
    "Content-Type": "application/json",
}


EMOTION_TEXT = {
    "기쁨": "전반적으로 밝은 하루를 보내고 계시네요!",
    "슬픔": "감정이 많이 지치셨네요. 오늘 하루 힘들었죠?",
    "분노": "화가 나는 일이 있었군요. 감정을 잘 다독여주세요.",
    "불안": "마음이 많이 불안하신가요? 천천히 숨을 고르세요.",
    "중립": "평온한 하루를 보냈어요.",
}
class EmotionAnalyze(BaseModel):
    content: str

@router.post("/analyze_and_save")
def analyze_and_save(req: DiaryCreateRequest, db: Session = Depends(get_db)):
    content = req.content
    title = req.title or ""

    # 1️⃣ 일기 먼저 저장 (초기 emotion = "분석 중")
    diary = Diary(
        content=content,
        title=title,
        primary_emotion="분석 중",
        score=0.0,
        created_at=datetime.utcnow()
    )
    db.add(diary)
    db.commit()
    db.refresh(diary)

    # 2️⃣ 감정 분석 (데모 버전 키워드 매칭)
    text = content.lower()

    if any(k in content for k in ["슬프", "우울", "눈물", "힘들"]):
        emotion, score = "슬픔", 0.92
    elif any(k in content for k in ["기쁘", "행복", "좋았", "웃음", "설렘"]):
        emotion, score = "기쁨", 0.88
    elif any(k in content for k in ["화나", "짜증", "빡치", "불만", "열받"]):
        emotion, score = "분노", 0.90
    elif any(k in content for k in ["무서", "두렵", "불안", "걱정"]):
        emotion, score = "불안", 0.85
    else:
        emotion, score = "중립", 0.50

    # 3️⃣ DB에 감정 업데이트
    diary.primary_emotion = emotion
    diary.score = score
    db.commit()
    db.refresh(diary)

    # 4️⃣ Flutter로 반환
    return {
        "id": diary.id,
        "primary_emotion": emotion,
        "score": score,
        "content": diary.content,
        "created_at": diary.created_at,
    }

@router.get("/stats/weekly")
def get_weekly_emotion_stats(db: Session = Depends(get_db)):
    today = date.today()
    start = today - timedelta(days=6)

    rows = (
        db.query(Diary.created_at, Diary.emotion)
        .filter(func.date(Diary.created_at) >= start)
        .order_by(Diary.created_at.asc())
        .all()
    )

    return {
        "days": [str(r.created_at.date()) for r in rows],
        "emotions": [r.emotion for r in rows]
    }