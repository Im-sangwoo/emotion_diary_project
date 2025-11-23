FROM python:3.12

WORKDIR /app

# backend 전체 복사
COPY backend ./backend

# requirements.txt 가 emotion_api 안에 있음
WORKDIR /app/backend/emotion_api

RUN pip install --no-cache-dir -r requirements.txt

# FastAPI 실행 경로는 emotion_api 폴더 기준
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
