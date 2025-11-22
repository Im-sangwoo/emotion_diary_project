FROM python:3.10-slim

WORKDIR /app

# backend 코드만 복사
COPY ./backend /app

# 패키지 설치
RUN pip install --no-cache-dir -r requirements.txt

# Railway가 주는 포트 사용
CMD ["sh", "-c", "uvicorn emotion_api.main:app --host 0.0.0.0 --port $PORT"]