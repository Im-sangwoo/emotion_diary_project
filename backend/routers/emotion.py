from fastapi import APIRouter
from pydantic import BaseModel
import os
import requests

router = APIRouter(prefix="/emotion")

# Hugging Face Router API
HF_API_URL = "https://router.huggingface.co/route"

# 환경변수에서 토큰 불러오기 (Railway에 HF_TOKEN 추가해야 함)
HF_TOKEN = os.getenv("HF_TOKEN")

headers = {
    "Authorization": f"Bearer {HF_TOKEN}",
    "Content-Type": "application/json"
}

class EmotionAnalyze(BaseModel):
    content: str

@router.post("/analyze")
def analyze_emotion(req: EmotionAnalyze):
    payload = {
        "model": "sangwo0/kc_electra_emotion_model_final",  # 모델 이름
        "inputs": req.content
    }

    try:
        response = requests.post(HF_API_URL, headers=headers, json=payload, timeout=20)
        result = response.json()

        # HF Router는 아래 형태로 결과 반환
        # [
        #     [
        #         {"label": "긍정", "score": 0.92},
        #         {"label": "중립", "score": 0.07},
        #         {"label": "부정", "score": 0.01}
        #     ]
        # ]
        top = result[0][0]

        return {
            "primary_emotion": top.get("label", "중립"),
            "score": float(top.get("score", 0))
        }

    except Exception as e:
        print("Emotion API Error:", e)
        return {"primary_emotion": "중립", "score": 0}
