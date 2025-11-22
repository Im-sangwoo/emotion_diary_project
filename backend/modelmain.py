import os
from fastapi import APIRouter
import requests
from pydantic import BaseModel

router = APIRouter(prefix="/emotion")

# 새로운 HuggingFace Router API
HF_API_URL = "https://router.huggingface.co/models/sangwo0/kc_electra_emotion_model_final"

# 환경변수에서 HF_TOKEN 읽기
HF_TOKEN = os.getenv("HF_TOKEN")

headers = {"Authorization": f"Bearer {HF_TOKEN}"}

LABELS = ["기쁨", "분노", "슬픔", "놀람", "중립", "불만"]

class EmotionAnalyze(BaseModel):
    content: str

@router.post("/analyze")
def analyze_emotion(req: EmotionAnalyze):
    payload = {"inputs": req.content}

    # timeout 추가 (필수: HF response 느려서 Railway timeout 방지)
    response = requests.post(HF_API_URL, headers=headers, json=payload, timeout=10)
    result = response.json()

    try:
        top = result[0][0]
        return {
            "primary_emotion": top["label"],
            "score": float(top["score"])
        }
    except:
        return {"primary_emotion": "중립", "score": 0}