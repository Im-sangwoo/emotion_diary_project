import torch
from transformers import ElectraTokenizerFast, ElectraForSequenceClassification


LABELS = ["기쁨", "분노", "슬픔", "놀람", "중립", "불만"]
MODEL_PATH = "./kc_electra_emotion_model_final"


tokenizer = ElectraTokenizerFast.from_pretrained(MODEL_PATH, local_files_only=True)
model = ElectraForSequenceClassification.from_pretrained(MODEL_PATH, local_files_only=True)
model.eval()


def predict_emotion(text: str) -> str:
    inputs = tokenizer(text, return_tensors="pt", truncation=True, padding=True, max_length=128)
    with torch.no_grad():
        logits = model(**inputs).logits
        idx = int(torch.argmax(logits, dim=1).item())
    return LABELS[idx]