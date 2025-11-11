from fastapi import FastAPI
from pydantic import BaseModel
from transformers import AutoTokenizer, ElectraForSequenceClassification
import torch

app = FastAPI(title="KC-ELECTRA Emotion API")

# ✅ 학습된 모델 폴더 불러오기
MODEL_PATH = "./kc_electra_emotion_model"

tokenizer = AutoTokenizer.from_pretrained(MODEL_PATH)
model = ElectraForSequenceClassification.from_pretrained(MODEL_PATH)

class TextRequest(BaseModel):
    text: str

@app.post("/analyze")
def analyze(request: TextRequest):
    text = request.text

    inputs = tokenizer(text, return_tensors="pt", truncation=True, padding=True)

    with torch.no_grad():
        output = model(**inputs)
        pred = torch.argmax(output.logits, dim=1).item()

    # ✅ label_map이 학습 레이블과 동일할 때만 맞음
    label_map = {0: "부정", 1: "중립", 2: "긍정"}
    sentiment = label_map.get(pred, "Unknown")

    return {"input_text": text, "sentiment": sentiment}

@app.get("/")
def home():
    return {"message": "✅ KC-ELECTRA Emotion API is running!"}
