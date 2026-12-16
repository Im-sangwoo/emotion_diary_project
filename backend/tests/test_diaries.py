"""Run from backend with python -m unittest discover -s tests (httpx==0.27.2)."""
import sys
import unittest
from types import ModuleType
from unittest.mock import patch

from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import Session, declarative_base
from sqlalchemy.pool import StaticPool

database = ModuleType("database")
database.Base = declarative_base()


def get_db():
    with Session(engine) as session:
        yield session


database.get_db = get_db
engine = create_engine("sqlite://", poolclass=StaticPool,
                       connect_args={"check_same_thread": False})
with patch.dict(sys.modules, {"database": database}):
    from routers import diaries, emotion

app = FastAPI()
app.include_router(diaries.router)
app.include_router(emotion.router)


class DiaryTests(unittest.TestCase):
    def setUp(self):
        database.Base.metadata.drop_all(engine)
        database.Base.metadata.create_all(engine)
        self.client = TestClient(app)
        self.addCleanup(self.client.close)
        self.entry = dict(user_id=1, title="오늘", content="행복한 하루")

    def test_edit_reclassifies(self):
        result = self.client.post("/diaries/analyze_and_save", json=self.entry).json()
        self.assertEqual(result["primary_emotion"], "기쁨")
        url = "/diaries/" + str(result["id"])
        self.assertEqual(self.client.put(url, json={"content": "걱정이 된다"}).status_code, 200)
        self.assertEqual(self.client.get(url).json()["score"], 0.85)
        self.assertEqual(self.client.get("/emotion/today/1").json()["today_emotion"], "불안")
        self.assertEqual(self.client.put(url, json={"content": "   "}).status_code, 400)
        self.assertEqual(self.client.get(url).json()["content"], "걱정이 된다")

    def test_invalid_entries(self):
        for path in ("/diaries", "/diaries/analyze_and_save", "/emotion/analyze_and_save"):
            for text in ("  ", "1234", "!!!", "가가가가"):
                response = self.client.post(path, json=dict(self.entry, content=text))
                self.assertEqual(response.status_code, 400)
        self.assertEqual(self.client.get("/diaries?user_id=1").json(), [])

    def test_weekly(self):
        for text in ("행복한 하루", "너무 슬프다"):
            self.client.post("/emotion/analyze_and_save", json=dict(self.entry, content=text))
        path = "/emotion/stats/weekly?user_id="
        self.assertEqual(self.client.get(path+"1").json()["emotions"], ["기쁨", "슬픔"])
        self.assertEqual(self.client.get(path+"2").json()["days"], [])

    def test_missing(self):
        self.assertEqual(self.client.get("/diaries/999").status_code, 404)
