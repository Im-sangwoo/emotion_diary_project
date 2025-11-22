FROM python:3.10-slim

WORKDIR /app

# backend 전체 복사
COPY ./backend /app

# 패키지 설치
RUN pip install --no-cache-dir -r requirements.txt

# Uvicorn 기본 포트는 Railway에서 지정해주는 $PORT
ENV PORT=8000

EXPOSE 8000

CMD ["uvicorn", "emotion_api.main:app", "--host", "0.0.0.0", "--port", "8000"]
