from fastapi import FastAPI
from pydantic import BaseModel
from transformers import AutoTokenizer, ElectraForSequenceClassification
import torch

app = FastAPI(title="KC-ELECTRA Emotion API")

# ✅ 학습된 모델 로드
tokenizer = AutoTokenizer.from_pretrained("./kc_electra_emotion_model")
model = ElectraForSequenceClassification.from_pretrained("./kc_electra_emotion_model")

# ✅ 요청 형식
class DiaryRequest(BaseModel):
    user_id: int
    title: str
    content: str

@app.post("/diary/create")
def create_diary(data: DiaryRequest):
    # ✅ 1) 감정 분석
    inputs = tokenizer(
        data.content,
        return_tensors="pt",
        truncation=True,
        padding=True
    )

    with torch.no_grad():
        output = model(**inputs)
        pred = torch.argmax(output.logits, dim=1).item()

    label_map = {0: "부정", 1: "중립", 2: "긍정"}
    sentiment = label_map[pred]

    # ✅ 2) DB 저장 생략 — 바로 결과만 반환
    return {
        "sentiment": sentiment,
        "message": "감정 분석 완료!",
        "user_id": data.user_id,
        "title": data.title,
        "content": data.content
    }

@app.get("/")
def home():
    return {"message": "Emotion API is running !"}
