import os
from fastapi import APIRouter
import requests
from pydantic import BaseModel

router = APIRouter(prefix="/emotion")

HF_API_URL = "https://router.huggingface.co/route"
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
        "model": "sangwo0/kc_electra_emotion_model_final",   # 모델 이름
        "inputs": req.content
    }

    try:
        response = requests.post(HF_API_URL, headers=headers, json=payload, timeout=20)

        # Router는 리스트를 그대로 반환함
        result = response.json()
        top = result[0][0]

        return {
            "primary_emotion": top.get("label", "중립"),
            "score": float(top.get("score", 0))
        }

    except Exception as e:
        print("Emotion error:", e)
        return {"primary_emotion": "중립", "score": 0}
