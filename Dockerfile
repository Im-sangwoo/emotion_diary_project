FROM python:3.12

WORKDIR /app

COPY backend ./backend

RUN pip install --no-cache-dir -r backend/emotion_api/requirements.txt

ENV PYTHONPATH="/app/backend"

CMD ["uvicorn", "--factory", "emotion_api.main:app", "--host", "0.0.0.0", "--port", "8000"]
