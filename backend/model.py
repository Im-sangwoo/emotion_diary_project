from transformers import AutoTokenizer, AutoModelForSequenceClassification, TrainingArguments, Trainer
import pandas as pd
from sklearn.model_selection import train_test_split
from datasets import Dataset

LABELS = ["기쁨", "분노", "슬픔", "놀람", "중립", "불만"]
label2id = {label: idx for idx, label in enumerate(LABELS)}

MODEL_NAME = "beomi/KcELECTRA-base-v2022"

print("✅ CSV 로드 중...")
df = pd.read_csv("train.csv")
df["label"] = df["label"].map(label2id)

train_df, val_df = train_test_split(df, test_size=0.1, random_state=42)

train_dataset = Dataset.from_pandas(train_df)
val_dataset = Dataset.from_pandas(val_df)

tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME)
model = AutoModelForSequenceClassification.from_pretrained(MODEL_NAME, num_labels=len(LABELS))

def tokenize(batch):
    return tokenizer(batch["text"], truncation=True, padding="max_length", max_length=128)

train_dataset = train_dataset.map(tokenize, batched=True)
val_dataset = val_dataset.map(tokenize, batched=True)

training_args = TrainingArguments(
    output_dir="./kc_electra_emotion_model",
    num_train_epochs=3,
    per_device_train_batch_size=16,
    per_device_eval_batch_size=16,
    save_strategy="epoch",
    logging_steps=20,
)

trainer = Trainer(
    model=model,
    args=training_args,
    train_dataset=train_dataset,
    eval_dataset=val_dataset,
)

print("🚀 학습 시작!")
trainer.train()

SAVE_DIR = "./kc_electra_emotion_model_final"
trainer.save_model(SAVE_DIR)
tokenizer.save_pretrained(SAVE_DIR)

print(f"🎉 모델 저장 완료! 경로: {SAVE_DIR}")
