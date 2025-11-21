from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from google.oauth2 import id_token
from google.auth.transport import requests
from jose import jwt
import time

router = APIRouter(prefix="/auth")

GOOGLE_CLIENT_ID = "117522615292-kqffqtbb54t6rplh86avnps6m90i19mu.apps.googleusercontent.com"

JWT_SECRET = "secret123"
JWT_ALGORITHM = "HS256"


class GoogleLogin(BaseModel):
    id_token: str


@router.post("/google")
async def google_login(payload: GoogleLogin):
    try:
        id_info = id_token.verify_oauth2_token(
            payload.id_token,
            requests.Request(),
            GOOGLE_CLIENT_ID
        )

        google_id = id_info["sub"]
        email = id_info["email"]

        jwt_payload = {
            "google_id": google_id,
            "email": email,
            "exp": int(time.time()) + (60 * 60 * 24),
        }

        token = jwt.encode(jwt_payload, JWT_SECRET, algorithm=JWT_ALGORITHM)

        return {
            "jwt_token": token,  # Flutter가 기대하는 키
            "user": {
                "google_id": google_id,
                "email": email
            }
        }

    except Exception as e:
        print("Google token verify error:", e)
        raise HTTPException(status_code=401, detail="Invalid Google token")
