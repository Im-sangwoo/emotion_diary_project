from fastapi import APIRouter
import requests
from pydantic import BaseModel

router = APIRouter(prefix="/emotion")

HF_API_URL = "https://api-inference.huggingface.co/models/sangwo0/kc_electra_emotion_model_final"
HF_TOKEN = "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"  # 여기에 너의 토큰 넣기

headers = {"Authorization": f"Bearer {HF_TOKEN}"}

LABELS = ["기쁨", "분노", "슬픔", "놀람", "중립", "불만"]

class EmotionAnalyze(BaseModel):
    content: str

@router.post("/analyze")
def analyze_emotion(req: EmotionAnalyze):
    payload = {"inputs": req.content}

    response = requests.post(HF_API_URL, headers=headers, json=payload)
    result = response.json()

    # HuggingFace 결과 예시:
    # [[{"label": "기쁨", "score": 0.98}, ...]]
    try:
        top = result[0][0]  # 가장 높은 감정 하나 가져오기
        return {
            "primary_emotion": top["label"],
            "score": float(top["score"])
        }
    except Exception as e:
        print("HuggingFace API error:", e)
        return {"primary_emotion": "중립", "score": 0}
