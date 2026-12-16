from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from database import get_db        # ← 수정됨
from models import Diary
from schemas.diary import DiaryCreate, DiaryUpdate
from .emotion import analyze_and_save, simple_emotion_analysis, validate_content

router = APIRouter()
router.add_api_route("/diaries/analyze_and_save", analyze_and_save, methods=["POST"])


@router.post("/diaries")
def create_diary(req: DiaryCreate, db: Session = Depends(get_db)):
    clean = validate_content(req.content)
    new_diary = Diary(
        user_id=req.user_id,
        title=req.title,
        content=clean,
        primary_emotion="분석 전"
    )

    db.add(new_diary)
    db.commit()
    db.refresh(new_diary)

    return {
        "message": "Diary saved",
        "id": new_diary.id,
        "emotion": "분석 전"
    }


@router.get("/diaries/{diary_id}")
def get_diary(diary_id: int, db: Session = Depends(get_db)):
    diary = db.query(Diary).filter(Diary.id == diary_id).first()
    if diary is None:
        raise HTTPException(status_code=404, detail='Diary not found')
    return diary


@router.put("/diaries/{diary_id}")
def update_diary(diary_id: int, req: DiaryUpdate, db: Session = Depends(get_db)):
    diary = db.query(Diary).filter(Diary.id == diary_id).first()

    if diary is None:
        raise HTTPException(status_code=404, detail="Diary not found")

    if req.content is not None:
        diary.content = validate_content(req.content)
        diary.primary_emotion, diary.score = simple_emotion_analysis(diary.content)

    if req.title is not None:
        diary.title = req.title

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


@router.get("/emotion/today/{user_id}")
def get_today_emotion(user_id: int, db: Session = Depends(get_db)):
    from datetime import datetime, timedelta

    start = datetime.utcnow().replace(hour=0, minute=0, second=0, microsecond=0)
    diaries = db.query(Diary).filter(
        Diary.user_id == user_id,
        Diary.created_at >= start,
        Diary.created_at < start + timedelta(days=1),
    ).order_by(Diary.created_at.desc(), Diary.id.desc()).all()

    if not diaries:
        return {"emotion": None, "message": "오늘 작성된 일기가 없습니다."}

    emotion_count = {}
    for d in diaries:
        emotion_count[d.primary_emotion] = emotion_count.get(d.primary_emotion, 0) + 1

    today_emotion = max(emotion_count, key=emotion_count.get)

    return {
        "today_emotion": today_emotion,
        "emotion_count": emotion_count,
        "total_diaries_today": len(diaries)
    }

@router.get("/diaries")
def get_all_diaries(user_id: int, db: Session = Depends(get_db)):
    diaries = db.query(Diary).filter(Diary.user_id == user_id).order_by(Diary.id.desc()).all()
    return diaries
