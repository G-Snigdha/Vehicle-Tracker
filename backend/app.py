"""Wrapper module exposing the FastAPI app from backend.main.

Keep this file small so `uvicorn backend.app:app` works as a canonical
import path. The real implementation lives in `backend/main.py`.
"""

from backend.main import app  # re-export the app




