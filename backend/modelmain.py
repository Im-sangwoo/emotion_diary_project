from fastapi import FastAPI
from pydantic import BaseModel
from transformers import ElectraTokenizerFast, ElectraForSequenceClassification
import torch

app = FastAPI()

LABELS = ["기쁨", "분노", "슬픔", "놀람", "중립", "불만"]

# 모델 저장된 위치 (model.py와 동일해야 함)
MODEL_PATH = r"./kc_electra_emotion_model_final"

# 로컬 경로에서만 로드하도록 설정 (HuggingFace 다운로드 막기)
tokenizer = ElectraTokenizerFast.from_pretrained(MODEL_PATH, local_files_only=True)
model = ElectraForSequenceClassification.from_pretrained(MODEL_PATH, local_files_only=True)


class InputText(BaseModel):
    text: str


@app.post("/predict")
def predict(input: InputText):
    inputs = tokenizer(
        input.text,
        return_tensors="pt",
        truncation=True,
        padding=True,
        max_length=128
    )

    with torch.no_grad():
        outputs = model(**inputs)
        logits = outputs.logits
        pred_idx = torch.argmax(logits, dim=1).item()

    return {"input": input.text, "emotion": LABELS[pred_idx]}
