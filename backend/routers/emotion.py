from fastapi import APIRouter
import requests
from pydantic import BaseModel
import os

router = APIRouter()

HF_API_URL = "https://router.huggingface.co/models/sangwo0/kc_electra_emotion_model_final"
HF_TOKEN = os.getenv("HF_TOKEN")

headers = {"Authorization": f"Bearer {HF_TOKEN}"}

class EmotionAnalyze(BaseModel):
    content: str

@router.post("/emotion/analyze")
def analyze_emotion(req: EmotionAnalyze):
    payload = {"inputs": req.content}

    try:
        response = requests.post(HF_API_URL, headers=headers, json=payload, timeout=10)
        result = response.json()

        # 결과 구조: [[{"label": "...", "score": 0.xx}, ...]]
        top = result[0][0]

        return {
            "primary_emotion": top["label"],
            "score": float(top["score"])
        }

    except Exception:
        return {"primary_emotion": "중립", "score": 0}
