from transformers import ElectraForSequenceClassification, AutoTokenizer
import torch

model_path = "./kc_electra_emotion_model_final"  # zip 풀린 폴더명

print("📌 모델 로딩 중...")
tokenizer = AutoTokenizer.from_pretrained(model_path)
model = ElectraForSequenceClassification.from_pretrained(model_path)
print("✅ 모델 로드 완료")

text = "슬펐다"

inputs = tokenizer(text, return_tensors="pt")

with torch.no_grad():
    outputs = model(**inputs)

probs = torch.softmax(outputs.logits, dim=-1)

LABELS = ["기쁨", "분노", "슬픔", "놀람", "중립", "불만"]

pred_label = LABELS[probs.argmax().item()]

print("🎯 예측 감정:", pred_label)
print("🔢 Softmax:", probs)
