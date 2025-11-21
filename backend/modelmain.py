import torch
from transformers import AutoTokenizer, AutoModelForSequenceClassification

MODEL_NAME = "BM-K/KoMiniLM"

LABELS = ["기쁨", "분노", "슬픔", "놀람", "중립", "불만"]

tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME)
model = AutoModelForSequenceClassification.from_pretrained(MODEL_NAME)
model.eval()

def predict_emotion(text: str) -> str:
    inputs = tokenizer(
        text,
        return_tensors="pt",
        truncation=True,
        padding=True,
        max_length=128,
    )

    with torch.no_grad():
        logits = model(**inputs).logits
        idx = int(torch.argmax(logits, dim=1).item())

    return LABELS[idx]
