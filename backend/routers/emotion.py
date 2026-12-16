import re
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
import os
from sqlalchemy.orm import Session
from datetime import datetime, timedelta

from database import get_db
from models import Diary

router = APIRouter(prefix="/emotion")


# ----------------------------
# Request 모델
# ----------------------------
def validate_content(content: str) -> str:
    clean = content.strip()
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

    return clean


class DiaryCreateRequest(BaseModel):
    user_id: int
    title: str | None = None
    content: str


# ----------------------------
# 데모 감정 분석
# ----------------------------
def simple_emotion_analysis(text: str):
    if any(k in text for k in ["슬프", "우울", "눈물", "힘들"]):
        return "슬픔", 0.92
    elif any(k in text for k in ["기쁘", "행복", "좋았", "웃음", "설렘"]):
        return "기쁨", 0.88
    elif any(k in text for k in ["화나", "짜증", "빡치", "불만", "열받"]):
        return "분노", 0.90
    elif any(k in text for k in ["무서", "두렵", "불안", "걱정"]):
        return "불안", 0.85
    else:
        return "중립", 0.50


# ----------------------------
# 1) 감정 분석 + 일기 저장 API
# ----------------------------
@router.post("/analyze_and_save")
def analyze_and_save(req: DiaryCreateRequest, db: Session = Depends(get_db)):
    content = validate_content(req.content)
    emotion, score = simple_emotion_analysis(content)
    diary = Diary(
        user_id=req.user_id,
        content=content,
        title=req.title or "",
        primary_emotion=emotion,
        score=score,
    )
    db.add(diary)
    db.commit()
    db.refresh(diary)

    return {
        "id": diary.id,
        "primary_emotion": emotion,
        "score": score,
        "content": diary.content,
        "created_at": diary.created_at,
    }


# ----------------------------
# 2) 최근 7일 감정 통계 API
# ----------------------------
@router.get("/stats/weekly")
def get_weekly_emotion_stats(user_id: int, db: Session = Depends(get_db)):

    today = datetime.utcnow().date()
    start = today - timedelta(days=6)  # 6일 전 ~ 오늘까지 = 7일

    # 해당 유저의 최근 7일 일기들만 조회
    diaries = (
        db.query(Diary)
        .filter(
            Diary.user_id == user_id,
            Diary.created_at >= datetime.combine(start, datetime.min.time()),
            Diary.created_at < datetime.combine(today + timedelta(days=1), datetime.min.time()),
        )
        .order_by(Diary.created_at.asc(), Diary.id.asc())
        .all()
    )

    # 일기 없으면 빈 배열들 반환
    if not diaries:
        return {
            "days": [],
            "emotions": [],
            "scores": [],
        }

    days = []
    emotions = []
    scores = []

    for d in diaries:
        days.append(d.created_at.strftime("%Y-%m-%d"))
        emotions.append(d.primary_emotion or "분석 전")
        # score가 None인 경우(예전 데이터, 분석 전 등) 0.0으로 처리
        scores.append(float(d.score) if d.score is not None else 0.0)

    return {
        "days": days,
        "emotions": emotions,
        "scores": scores,
    }
