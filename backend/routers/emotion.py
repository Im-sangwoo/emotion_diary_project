from fastapi import APIRouter
from pydantic import BaseModel
import os
import requests

router = APIRouter(prefix="/emotion")

# 🔥 너 모델 이름은 그대로 유지 (절대 바꾸지 말 것)
MODEL_NAME = "sangwo0/kc_electra_emotion_model_final"

# 🔥 HuggingFace Inference API (Router API 절대 쓰지 말 것)
HF_API_URL = f"https://api-inference.huggingface.co/models/{MODEL_NAME}"

HF_TOKEN = os.getenv("HF_TOKEN")

headers = {
    "Authorization": f"Bearer {HF_TOKEN}"
}

class EmotionAnalyze(BaseModel):
    content: str

@router.post("/analyze")
def analyze_emotion(req: EmotionAnalyze):

    try:
        payload = {"inputs": req.content}

        # HuggingFace 모델 호출
        response = requests.post(
            HF_API_URL,
            headers=headers,
            json=payload,
            timeout=60
        )

        print("🔥 HF RAW:", response.text)

        result = response.json()

        # 모델이 빈 결과(HTML/에러/503 등) 반환할 경우
        if not isinstance(result, list) or len(result) == 0:
            raise ValueError("HF returned empty result")

        # 가장 높은 score 찾기
        top = max(result, key=lambda x: x["score"])

        return {
            "primary_emotion": top.get("label", "중립"),
            "score": float(top.get("score", 0))
        }

    except Exception as e:
        print("Emotion API Error:", e)
        return {"primary_emotion": "중립", "score": 0}