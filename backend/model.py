from transformers import AutoTokenizer, ElectraForSequenceClassification, Trainer, TrainingArguments
from datasets import load_dataset

# === CSV에서 데이터 읽기 ===
dataset = load_dataset('csv', data_files={'train': 'train.csv'})

# === 토크나이저 및 모델 준비(KcELECTRA 2022 최신 버전) ===
MODEL_NAME = "beomi/KcELECTRA-base-v2022"

tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME)
model = ElectraForSequenceClassification.from_pretrained(MODEL_NAME, num_labels=3)

# === 텍스트 토큰화 함수 ===
def tokenize_fn(batch):
    return tokenizer(
        batch['sentence'],
        truncation=True,
        padding='max_length',
        max_length=128
    )

# 데이터 토크나이징
tokenized = dataset.map(tokenize_fn, batched=True)
tokenized.set_format('torch', columns=['input_ids', 'attention_mask', 'label'])

# === 학습 설정 ===
training_args = TrainingArguments(
    output_dir='./results',
    save_strategy='epoch',
    logging_dir='./logs',
    num_train_epochs=5,
    per_device_train_batch_size=5,
    logging_steps=10,
)

# === Trainer 생성 ===
trainer = Trainer(
    model=model,
    args=training_args,
    train_dataset=tokenized['train']
)

# === 학습 시작 ===
trainer.train()

# === 학습된 모델 저장 ===
SAVE_PATH = "./kc_electra_emotion_model"
model.save_pretrained(SAVE_PATH)
tokenizer.save_pretrained(SAVE_PATH)

print("✅ 모델 학습 완료 및 저장 완료!")
