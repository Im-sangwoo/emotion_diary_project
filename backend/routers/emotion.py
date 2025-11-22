import os
from fastapi import APIRouter
import requests
from pydantic import BaseModel

router = APIRouter(prefix="/emotion")

HF_API_URL = "https://api-inference.huggingface.co/models/sangwo0/kc_electra_emotion_model_final"
HF_TOKEN = os.getenv("HF_TOKEN")

headers = {"Authorization": f"Bearer {HF_TOKEN}"}

# HuggingFace LABEL_0 ~ LABEL_5 → 너의 감정 라벨 매핑
LABELS = ["기쁨", "분노", "슬픔", "놀람", "중립", "불만"]

class EmotionAnalyze(BaseModel):
    content: str

@router.post("/analyze")
def analyze_emotion(req: EmotionAnalyze):
    payload = {"inputs": req.content}

    response = requests.post(
        HF_API_URL,
        headers=headers,
        json=payload,
        timeout=15
    )
    result = response.json()

    try:
        top = result[0][0]   # 예: {"label": "LABEL_2", "score": 0.82}

        raw_label = top["label"]              # "LABEL_2"
        idx = int(raw_label.split("_")[1])    # 2
        mapped_emotion = LABELS[idx]          # LABEL_2 → "슬픔"

        return {
            "primary_emotion": mapped_emotion,
            "score": float(top["score"])
        }

    except Exception as e:
        print("Emotion error:", e)
        return {"primary_emotion": "중립", "score": 0}
