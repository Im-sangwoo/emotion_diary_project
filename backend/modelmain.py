import os
import torch
from transformers import ElectraTokenizerFast, ElectraForSequenceClassification

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODEL_PATH = os.path.join(BASE_DIR, "kc_electra_emotion_model_final")

LABELS = ["기쁨", "분노", "슬픔", "놀람", "중립", "불만"]

tokenizer = ElectraTokenizerFast.from_pretrained(MODEL_PATH, local_files_only=True)
model = ElectraForSequenceClassification.from_pretrained(MODEL_PATH, local_files_only=True)
model.eval()


def predict_emotion(text: str) -> str:
    inputs = tokenizer(text, return_tensors="pt", truncation=True, padding=True, max_length=128)
    with torch.no_grad():
        logits = model(**inputs).logits
        idx = int(torch.argmax(logits, dim=1).item())
    return LABELS[idx]