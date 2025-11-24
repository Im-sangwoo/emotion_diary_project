from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from database import get_db        # ← 수정됨
from models import Diary         
from schemas.diary import DiaryCreate, DiaryUpdate
from schemas.emotion import EmotionAnalyze      
from pydantic import BaseModel


router = APIRouter()

class DiaryCreateRequest(BaseModel):
    user_id: int
    title: str | None = None
    content: str


@router.post("/diaries/analyze_and_save")
def analyze_and_save(req: DiaryCreateRequest, db: Session = Depends(get_db)):
    from datetime import datetime

    # 1) 일기 임시 저장
    diary = Diary(
        user_id=req.user_id,
        title=req.title or "",
        content=req.content,
        primary_emotion="분석 중",
        score=0.0,
        created_at=datetime.utcnow()
    )
    db.add(diary)
    db.commit()
    db.refresh(diary)

    # 2) 키워드 기반 감정 분석
    text = req.content.lower()

    if any(k in text for k in ["슬프", "우울", "눈물", "힘들"]):
        emotion, score = "슬픔", 0.92
    elif any(k in text for k in ["기쁘", "행복", "좋았", "웃음", "설렘"]):
        emotion, score = "기쁨", 0.88
    elif any(k in text for k in ["화나", "짜증", "빡치", "불만", "열받"]):
        emotion, score = "분노", 0.90
    elif any(k in text for k in ["무서", "두렵", "불안", "걱정"]):
        emotion, score = "불안", 0.85
    else:
        emotion, score = "중립", 0.50

    # 3) 저장된 일기에 감정 반영
    diary.primary_emotion = emotion
    diary.score = score
    db.commit()
    db.refresh(diary)

    return {
        "id": diary.id,
        "primary_emotion": emotion,
        "score": score,
        "content": diary.content,
        "created_at": diary.created_at,
    }

    
@router.post("/diaries")
def create_diary(req: DiaryCreate, db: Session = Depends(get_db)):
    import re

    clean = req.content.strip()

    # =============================
    # 🚨 입력 검증 로직 (그대로 유지)
    # =============================

    if len(clean) < 3:
        raise HTTPException(
            status_code=400,
            detail="내용이 너무 짧습니다. 최소 3글자 이상 작성해주세요."
        )

    if clean.isdigit():
        raise HTTPException(
            status_code=400,
            detail="숫자만 입력된 경우 감정 분석이 불가능합니다. 문장을 작성해주세요."
        )

    if re.fullmatch(r"[^A-Za-z가-힣0-9]+", clean):
        raise HTTPException(
            status_code=400,
            detail="특수문자만 포함된 내용은 감정 분석이 어렵습니다. 문장을 작성해주세요."
        )

    if re.fullmatch(r"(.)\1{3,}", clean):
        raise HTTPException(
            status_code=400,
            detail="동일 문자가 반복된 입력은 감정 분석이 어렵습니다. 문장을 작성해주세요."
        )

    # =============================
    # ❌ 감정 분석 삭제 (이 부분이 문제였다)
    # =============================

    # emotion_result = analyze_emotion(EmotionAnalyze(content=req.content))
    # emotion = emotion_result["primary_emotion"]

    # =============================
    # ✔ DB 저장 (감정은 Flutter에서 분석 후 처리)
    # =============================
    new_diary = Diary(
        user_id=req.user_id,
        title=req.title,
        content=req.content,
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
        emotion_result = analyze_emotion(EmotionAnalyze(content=req.content))
        diary.primary_emotion = emotion_result["primary_emotion"]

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
    from datetime import datetime,date, time

    today = date.today()

    start = datetime.combine(today, time(0, 0, 0))   # 00:00:00

    end   = datetime.combine(today, time(23, 59, 59)) # 23:59:59

    diaries = db.query(Diary).filter(
        Diary.user_id == user_id,
        Diary.created_at >= start,
        Diary.created_at <= end,
    ).all()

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
