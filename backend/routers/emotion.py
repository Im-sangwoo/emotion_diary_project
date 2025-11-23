from fastapi import APIRouter
from pydantic import BaseModel
from transformers import AutoTokenizer, ElectraForSequenceClassification
import torch

router = APIRouter(prefix="/emotion")

# 로컬 모델 경로
MODEL_PATH = "emotion_api/kc_electra_emotion_model_final"

# 서버 시작 시 1번만 모델 로딩
tokenizer = AutoTokenizer.from_pretrained(MODEL_PATH)
model = ElectraForSequenceClassification.from_pretrained(MODEL_PATH)
model.eval()

# 학습할 때 사용한 라벨 순서 넣기
LABELS = ["부정", "중립", "긍정"]  # 필요하면 바꿔줄게

class EmotionAnalyze(BaseModel):
    content: str

@router.post("/analyze")
def analyze_emotion(req: EmotionAnalyze):

    try:
        # 입력 문장 토큰화
        inputs = tokenizer(
            req.content,
            return_tensors="pt",
            truncation=True,
            padding=True,
            max_length=128
        )

        # 모델 추론
        with torch.no_grad():
            outputs = model(**inputs)
            logits = outputs.logits
            probs = torch.softmax(logits, dim=-1)[0]

        # 예측 감정
        top_idx = torch.argmax(probs).item()
        primary_emotion = LABELS[top_idx]
        score = float(probs[top_idx])

        return {
            "primary_emotion": primary_emotion,
            "score": score
        }

    except Exception as e:
        print("Emotion Error:", e)
        return {"primary_emotion": "중립", "score": 0}
