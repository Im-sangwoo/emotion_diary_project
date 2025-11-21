import torch
from transformers import AutoTokenizer, AutoModelForSequenceClassification

# HuggingFace에 업로드한 모델 경로
MODEL_NAME = "sangwo0/kc_electra_emotion_model_final"

# 감정 라벨 (너 모델에 맞게 유지)
LABELS = ["기쁨", "분노", "슬픔", "놀람", "중립", "불만"]

# HuggingFace에서 모델 불러오기 (토큰 필요 없음: Public 모델)
tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME)
model = AutoModelForSequenceClassification.from_pretrained(MODEL_NAME)
model.eval()


def predict_emotion(text: str) -> str:
    """텍스트를 입력받아 감정 라벨 반환"""
    inputs = tokenizer(
        text,
        return_tensors="pt",
        truncation=True,
        padding=True,
        max_length=128
    )

    with torch.no_grad():
        logits = model(**inputs).logits
        idx = int(torch.argmax(logits, dim=1).item())

    return LABELS[idx]
