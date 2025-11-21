from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from backend.database import get_db
from backend.models import Diary
from backend.schemas.diary import DiaryCreate, DiaryUpdate
from backend.modelmain import predict_emotion

router = APIRouter()


@router.post("/diaries")
def create_diary(req: DiaryCreate, db: Session = Depends(get_db)):
    emotion = predict_emotion(req.content)

    new_diary = Diary(
        user_id=req.user_id,
        title=req.title,
        content=req.content,
        primary_emotion=emotion
    )

    db.add(new_diary)
    db.commit()
    db.refresh(new_diary)

    return {
        "message": "Diary saved",
        "id": new_diary.id,
        "emotion": emotion
    }


@router.get("/diaries/{diary_id}")
def get_diary(diary_id: int, db: Session = Depends(get_db)):
    diary = db.query(Diary).filter(Diary.id == diary_id).first()
    return diary


@router.put("/diaries/{diary_id}")
def update_diary(diary_id: int, req: DiaryUpdate, db: Session = Depends(get_db)):
    diary = db.query(Diary).filter(Diary.id == diary_id).first()

    if diary is None:
        raise HTTPException(status_code=404, detail="Diary not found")

    if req.title is not None:
        diary.title = req.title

    if req.content is not None:
        diary.content = req.content
        diary.primary_emotion = predict_emotion(req.content)

    db.commit()
    db.refresh(diary)

    return {
        "message": "Diary updated",
        "id": diary.id,
        "primary_emotion": diary.primary_emotion
    }


@router.delete("/diaries/{diary_id}")
def delete_diary(diary_id: int, db: Session = Depends(get_db)):
    diary = db.query(Diary).filter(Diary.id == diary_id).first()

    if diary is None:
        raise HTTPException(status_code=404, detail="Diary not found")

    db.delete(diary)
    db.commit()

    return {"message": "Diary deleted"}