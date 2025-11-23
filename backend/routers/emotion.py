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
    payload = {
        "model": MODEL_NAME,
        "inputs": req.content,
    }

    try:
        response = requests.post(
            HF_API_URL,
            headers=headers,
            json=payload,
            timeout=60,
        )

        print("🔥 HF RAW:", response.text)

        # JSON 파싱 단계에서 한번 더 안전하게
        try:
            result = response.json()
        except json.JSONDecodeError as e:
            print("❌ JSON Decode Error:", e)
            return {"primary_emotion": "중립", "score": 0}

        # ---- 응답 형태 케이스별 처리 ----
        # 1) 에러 형태: {"error": "..."}
        if isinstance(result, dict) and "error" in result:
            print("❌ HF Router Error:", result["error"])
            return {"primary_emotion": "중립", "score": 0}

        # 2) [[{label, score}, ...]] 형태 (네가 처음 주석으로 적어둔 구조)
        if (
            isinstance(result, list)
            and len(result) > 0
            and isinstance(result[0], list)
            and len(result[0]) > 0
            and isinstance(result[0][0], dict)
        ):
            candidates = result[0]

        # 3) [{label, score}, ...] 형태
        elif (
            isinstance(result, list)
            and len(result) > 0
            and isinstance(result[0], dict)
            and "score" in result[0]
        ):
            candidates = result

        # 어떤 것도 아니면 에러 처리
        else:
            print("❌ Unexpected HF result format:", result)
            return {"primary_emotion": "중립", "score": 0}

        # score 가장 높은 label 선택
        top = max(candidates, key=lambda x: x.get("score", 0))

        return {
            "primary_emotion": top.get("label", "중립"),
            "score": float(top.get("score", 0)),
        }

    except Exception as e:
        print("Emotion API Error:", e)
        return {"primary_emotion": "중립", "score": 0}
