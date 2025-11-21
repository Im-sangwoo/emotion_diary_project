from fastapi import FastAPI, Depends
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session

from routers import diaries, emotion, auth_google
from database import get_db
from models import Diary


app = FastAPI(title="Emotion Diary API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# 라우터 등록
app.include_router(diaries.router)
app.include_router(emotion.router)
app.include_router(auth_google.router)


@app.get("/")
def home():
    return {"message": "Emotion API Running"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("backend.emotion_api.main:app", host="0.0.0.0", port=8000, reload=True)

@app.get("/diaries")
def get_diaries(db: Session = Depends(get_db)):
    diaries = db.query(Diary).all()
    return diaries

