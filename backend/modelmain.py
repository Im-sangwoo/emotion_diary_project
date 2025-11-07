from fastapi import FastAPI
from pydantic import BaseModel
from transformers import AutoTokenizer, ElectraForSequenceClassification
import torch

app = FastAPI(title="KC-ELECTRA Emotion API")

# ✅ 학습한 모델 불러오기
tokenizer = AutoTokenizer.from_pretrained("./kc_electra_emotion_model")
model = ElectraForSequenceClassification.from_pretrained("./kc_electra_emotion_model")

class TextRequest(BaseModel):
    text: str

@app.post("/analyze")
def analyze(request: TextRequest):
    text = request.text

    inputs = tokenizer(text, return_tensors="pt", truncation=True, padding=True)
    with torch.no_grad():
        output = model(**inputs)
        pred = torch.argmax(output.logits, dim=1).item()

    label_map = {0: "부정", 1: "중립", 2: "긍정"}
    sentiment = label_map[pred]

    return {"text": text, "sentiment": sentiment}

@app.get("/")
def home():
    return {"message": "Emotion API is running!"}
