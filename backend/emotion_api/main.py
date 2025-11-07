from fastapi import FastAPI, Depends
from sqlalchemy.orm import Session
from emotion_api.database import get_db
from emotion_api.models import User, Diary

app = FastAPI(title="Emotion Diary API")

@app.get("/")
def home():
    return {"message": "Emotion Diary API is running!"}

@app.get("/users")
def get_users(db: Session = Depends(get_db)):
    users = db.query(User).all()
    return users

@app.get("/diaries")
def get_diaries(db: Session = Depends(get_db)):
    diaries = db.query(Diary).all()
    return diaries
