# Vehicle Tracker (real-time dashboard)

This small project demonstrates a realtime vehicle-tracking dashboard. The backend is a tiny FastAPI app exposing `/location` which returns simulated latitude/longitude values. The frontend is a single static `index.html` that uses Leaflet to show a map and polls the backend every few seconds.

How to run

1. Create and activate a Python environment (recommended):

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r backend/requirements.txt
```

2. Start the backend (from project root):

```bash
uvicorn backend.app:app --reload --host 127.0.0.1 --port 8000
```

3. Serve the frontend (recommended) from the `frontend` folder so CORS and relative requests work. From project root run:

```bash
cd frontend
python3 -m http.server 8001
```

Then open `http://127.0.0.1:8001` in your browser. The frontend will poll `http://127.0.0.1:8000/location` every 3 seconds and update the marker.

Quick test

```bash
curl http://127.0.0.1:8000/location
```

Notes
- The backend currently returns a simulated path. Replace that logic with real telemetry or a database as needed.
- CORS is enabled for convenience in development; lock it down for production.
