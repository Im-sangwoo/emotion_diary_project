from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from google.oauth2 import id_token
from google.auth.transport import requests
from jose import jwt
import time
from sqlalchemy.orm import Session

from database import get_db
from models import User   # 네가 보여준 User 모델
import traceback

router = APIRouter(prefix="/auth")

GOOGLE_CLIENT_ID = "117522615292-kqffqtbb54t6rplh86avnps6m90i19mu.apps.googleusercontent.com"

JWT_SECRET = "secret123"
JWT_ALGORITHM = "HS256"


class GoogleLogin(BaseModel):
    id_token: str


@router.post("/google")
async def google_login(payload: GoogleLogin, db: Session = Depends(get_db)):

    print("➤ /auth/google 요청 도착")

    # 1) id_token 검증 단계
    try:
        print("➤ Google Token 검증 시작")

        id_info = id_token.verify_oauth2_token(
            payload.id_token,
            requests.Request(),
            GOOGLE_CLIENT_ID
        )

        print("✔ Google Token 검증 성공")
        print("id_info:", id_info)

    except Exception as e:
        print("❌ Google Token 검증 실패:", e)
        traceback.print_exc()
        raise HTTPException(status_code=401, detail=f"Google token invalid: {str(e)}")

    # 2) 유저 정보 추출
    try:
        google_email = id_info["email"]
        google_name = id_info.get("name", "사용자")
        picture = id_info.get("picture")
    except Exception as e:
        print("❌ id_info 파싱 실패:", e)
        raise HTTPException(status_code=500, detail="Failed to parse id_info")

    # 3) DB 조회/생성
    try:
        user = db.query(User).filter(User.email == google_email).first()

        if not user:
            print("➤ 신규 유저 생성:", google_email)
            user = User(
                name=google_name,
                email=google_email,
                profile_image=picture
            )
            db.add(user)
            db.commit()
            db.refresh(user)
    except Exception as e:
        print("❌ DB 처리 중 오류:", e)
        traceback.print_exc()
        raise HTTPException(status_code=500, detail=f"DB error: {str(e)}")

    # 4) JWT 발급
    try:
        jwt_payload = {
            "user_id": user.id,
            "email": user.email,
            "exp": int(time.time()) + (60 * 60 * 24),
        }

        token = jwt.encode(jwt_payload, JWT_SECRET, algorithm=JWT_ALGORITHM)

    except Exception as e:
        print("❌ JWT 생성 중 오류:", e)
        traceback.print_exc()
        raise HTTPException(status_code=500, detail="JWT creation failed")

    # 성공 응답
    return {
        "jwt_token": token,
        "user": {
            "id": user.id,
            "name": user.name,
            "email": user.email,
            "profile_image": user.profile_image
        }
    }
