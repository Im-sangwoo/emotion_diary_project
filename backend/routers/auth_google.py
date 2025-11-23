from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from google.oauth2 import id_token
from google.auth.transport import requests
from jose import jwt
import time
from sqlalchemy.orm import Session

from backend.emotion_api.database import get_db
from backend.emotion_api.models import User

import traceback

router = APIRouter(prefix="/auth")

GOOGLE_CLIENT_ID = "117522615292-kqffqtbb54t6rplh86avnps6m90i19mu.apps.googleusercontent.com"

JWT_SECRET = "secret123"
JWT_ALGORITHM = "HS256"


class GoogleLogin(BaseModel):
    id_token: str


@router.post("/google")
async def google_login(payload: GoogleLogin, db: Session = Depends(get_db)):
    try:
        # 1. Google Token 검증
        id_info = id_token.verify_oauth2_token(
            payload.id_token,
            requests.Request(),
            GOOGLE_CLIENT_ID
        )

        google_email = id_info["email"]
        google_name = id_info.get("name", "사용자")    # 이름 없는 경우 대비
        picture = id_info.get("picture")

        # 2. DB에서 email 기반으로 유저 조회 (google_id 대신 email 사용)
        user = db.query(User).filter(User.email == google_email).first()

        # 3. 신규 유저라면 생성
        if not user:
            user = User(
                name=google_name,
                email=google_email,
                profile_image=picture
            )
            db.add(user)
            db.commit()
            db.refresh(user)

        # 4. JWT 발급
        jwt_payload = {
            "user_id": user.id,    # 여기에 user.id 포함해야 Flutter가 user_id 저장 가능
            "email": user.email,
            "exp": int(time.time()) + (60 * 60 * 24),
        }

        token = jwt.encode(jwt_payload, JWT_SECRET, algorithm=JWT_ALGORITHM)

        # 5. 최종 응답 (🔥 user.id 반드시 포함)
        return {
            "jwt_token": token,
            "user": {
                "id": user.id,              # ← Flutter가 필요함
                "name": user.name,
                "email": user.email,
                "profile_image": user.profile_image
            }
        }
    except Exception as e:
        print("🔥 Google Login Error:")
        print(e)
        traceback.print_exc()
        raise HTTPException(status_code=401, detail="Invalid Google token")
