from fastapi import APIRouter, Depends
from pydantic import BaseModel
import os
import requests
import json

from database import get_db
from sqlalchemy.orm import Session
from datetime import date

from models import Diary


router = APIRouter(prefix="/emotion")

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

@router.post("/analyze")
def analyze_emotion(req: EmotionAnalyze):
    text = req.content

    # 🔥 데모용 간단한 감정 키워드 매칭 시스템
    text_lower = text.lower()

    if any(keyword in text for keyword in ["슬프", "우울", "눈물", "힘들"]):
        return {"primary_emotion": "슬픔", "score": 0.92}

    if any(keyword in text for keyword in ["기쁘", "행복", "좋았", "웃음", "설렘"]):
        return {"primary_emotion": "기쁨", "score": 0.88}

    if any(keyword in text for keyword in ["화나", "짜증", "빡치", "불만", "열받"]):
        return {"primary_emotion": "분노", "score": 0.90}

    if any(keyword in text for keyword in ["무서", "두렵", "불안", "걱정"]):
        return {"primary_emotion": "불안", "score": 0.85}

    # 기본
    return {"primary_emotion": "중립", "score": 0.50}

@router.get("/today")
def get_today_emotion(db: Session = Depends(get_db)):
    today = date.today()

    diary = (
        db.query(Diary)
        .filter(Diary.created_at.date() == today)
        .order_by(Diary.id.desc())
        .first()
    )

    if diary is None:
        return {
            "emotion": None,
            "emoji": "🙂",
            "message": "오늘 작성된 일기가 아직 없어요."
        }

    emotion = diary.emotion or "중립"
    emoji = diary.emotion_emoji or "🙂"

    return {
        "emotion": emotion,
        "emoji": emoji,
        "message": EMOTION_TEXT.get(emotion, "오늘 하루도 수고했어요!")
    }