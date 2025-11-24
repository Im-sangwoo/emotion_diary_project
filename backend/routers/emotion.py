from fastapi import APIRouter
from pydantic import BaseModel
import os
import requests
import json

router = APIRouter(prefix="/emotion")

# 🔥 HF Router 엔드포인트 (공식 안내대로)
HF_API_URL = "https://router.huggingface.co/route"

MODEL_NAME = "sangwo0/kc_electra_emotion_model_final"
HF_TOKEN = os.getenv("HF_TOKEN")

headers = {
    "Authorization": f"Bearer {HF_TOKEN}",
    "Content-Type": "application/json",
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
def get_today_emotion():
    return {
        "emotion": "기쁨",
        "emoji": "😊"
    }
