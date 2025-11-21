import torch
import os
from transformers import ElectraTokenizerFast, ElectraForSequenceClassification

# 모델 저장된 폴더 위치 설정
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODEL_PATH = os.path.join(BASE_DIR, "kc_electra_emotion_model_final")

# ELECTRA 기반 토크나이저 & 모델 로드
tokenizer = ElectraTokenizerFast.from_pretrained(MODEL_PATH, local_files_only=True)
model = ElectraForSequenceClassification.from_pretrained(MODEL_PATH, local_files_only=True)

model.eval()

# 감정 라벨 매핑 (model.py와 100% 동일하게 유지해야 함)
emotion_map = {
    0: "기쁨",
    1: "분노",
    2: "슬픔",
    3: "놀람",
    4: "중립",
    5: "불만"
}

def predict_emotion(text: str):
    encoding = tokenizer(
        text,
        return_tensors="pt",
        truncation=True,
        padding=True
    )

    with torch.no_grad():
        outputs = model(**encoding)

    logits = outputs.logits
    predicted_class = torch.argmax(logits, dim=-1).item()

    return emotion_map.get(predicted_class, "알 수 없음")
