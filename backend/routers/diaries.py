from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from database import get_db
from models import Diary
from schemas.diary import DiaryCreate, DiaryUpdate
from schemas.emotion import EmotionAnalyze
from routers.emotion import analyze_emotion  # HF API 호출

router = APIRouter()


# 🔥 일기 생성
@router.post("/diaries")
def create_diary(req: DiaryCreate, db: Session = Depends(get_db)):
    # HuggingFace 감정 분석 실행
    emotion_result = analyze_emotion(EmotionAnalyze(content=req.content))
    emotion = emotion_result["primary_emotion"]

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


# 🔥 일기 목록 조회 (Flutter에서 GET /diaries 요청 대비)
@router.get("/diaries")
def list_diaries(db: Session = Depends(get_db)):
    diaries = db.query(Diary).order_by(Diary.id.desc()).all()
    return diaries


# 🔥 특정 일기 조회
@router.get("/diaries/{diary_id}")
def get_diary(diary_id: int, db: Session = Depends(get_db)):
    diary = db.query(Diary).filter(Diary.id == diary_id).first()
    return diary


# 🔥 일기 수정
@router.put("/diaries/{diary_id}")
def update_diary(diary_id: int, req: DiaryUpdate, db: Session = Depends(get_db)):
    diary = db.query(Diary).filter(Diary.id == diary_id).first()

    if diary is None:
        raise HTTPException(status_code=404, detail="Diary not found")

    if req.title is not None:
        diary.title = req.title

    if req.content is not None:
        diary.content = req.content
        
        # 수정 시 감정도 다시 분석
        emotion_result = analyze_emotion(EmotionAnalyze(content=req.content))
        diary.primary_emotion = emotion_result["primary_emotion"]

    db.commit()
    db.refresh(diary)

    return {
        "message": "Diary updated",
        "id": diary.id,
        "primary_emotion": diary.primary_emotion
    }


# 🔥 일기 삭제
@router.delete("/diaries/{diary_id}")
def delete_diary(diary_id: int, db: Session = Depends(get_db)):
    diary = db.query(Diary).filter(Diary.id == diary_id).first()

    if diary is None:
        raise HTTPException(status_code=404, detail="Diary not found")

    db.delete(diary)
    db.commit()

    return {"message": "Diary deleted"}


# 🔥 오늘 감정 통계
@router.get("/emotion/today/{user_id}")
def get_today_emotion(user_id: int, db: Session = Depends(get_db)):
    from datetime import date

    today = date.today()

    diaries = db.query(Diary).filter(
        Diary.user_id == user_id,
        Diary.created_at >= today.strftime("%Y-%m-%d 00:00:00"),
        Diary.created_at <= today.strftime("%Y-%m-%d 23:59:59"),
    ).all()

    if not diaries:
        return {"emotion": None, "message": "오늘 작성된 일기가 없습니다."}

    # 감정 카운트
    emotion_count = {}
    for d in diaries:
        emotion_count[d.primary_emotion] = emotion_count.get(d.primary_emotion, 0) + 1

    today_emotion = max(emotion_count, key=emotion_count.get)

    return {
        "today_emotion": today_emotion,
        "emotion_count": emotion_count,
        "total_diaries_today": len(diaries)
    }
