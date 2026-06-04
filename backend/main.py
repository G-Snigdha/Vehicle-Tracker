import asyncio
import json
import math
import random
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
import uvicorn

app = FastAPI(title="Real-time Vehicle Tracker")

# Allow frontend access during development
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# In-memory vehicle store
vehicles = {}
BASE_LAT = 12.9716
BASE_LON = 77.5946
NUM_VEHICLES = 3
for i in range(1, NUM_VEHICLES + 1):
    vehicles[str(i)] = {
        "id": str(i),
        "lat": BASE_LAT + random.uniform(-0.01, 0.01),
        "lon": BASE_LON + random.uniform(-0.01, 0.01),
        "speed": random.uniform(5, 15),
        "heading": random.uniform(0, 360)
    }

class ConnectionManager:
    def __init__(self):
        self.active_connections: list[WebSocket] = []

    async def connect(self, websocket: WebSocket):
        await websocket.accept()
        self.active_connections.append(websocket)

    def disconnect(self, websocket: WebSocket):
        try:
            self.active_connections.remove(websocket)
        except ValueError:
            pass

    async def broadcast(self, message: str):
        to_remove = []
        for conn in list(self.active_connections):
            try:
                await conn.send_text(message)
            except Exception:
                to_remove.append(conn)
        for r in to_remove:
            self.disconnect(r)

manager = ConnectionManager()

def move_vehicle(v, seconds=1):
    km_per_degree = 111.0
    distance_km = (v["speed"] * (seconds / 3600.0))
    rad = math.radians(v["heading"])
    dlat = (distance_km * math.cos(rad)) / km_per_degree
    dlon = (distance_km * math.sin(rad)) / (km_per_degree * math.cos(math.radians(v["lat"])) + 1e-9)
    v["lat"] += dlat
    v["lon"] += dlon
    v["heading"] = (v["heading"] + random.uniform(-10, 10)) % 360

async def vehicle_simulator():
    while True:
        for v in vehicles.values():
            move_vehicle(v, seconds=1)
            v["speed"] = max(0.5, v["speed"] + random.uniform(-0.5, 0.5))
        payload = {"type": "positions", "vehicles": list(vehicles.values())}
        msg = json.dumps(payload)
        await manager.broadcast(msg)
        await asyncio.sleep(1)

@app.on_event("startup")
async def startup_event():
    asyncio.create_task(vehicle_simulator())

@app.get("/vehicles")
async def get_vehicles():
    return {"vehicles": list(vehicles.values())}

@app.get("/vehicle/{vehicle_id}")
async def get_vehicle(vehicle_id: str):
    v = vehicles.get(vehicle_id)
    if v:
        return v
    return {"error": "not found"}, 404

@app.websocket("/ws")
async def websocket_endpoint(websocket: WebSocket):
    await manager.connect(websocket)
    try:
        while True:
            # keep connection alive
            await asyncio.sleep(60)
    except WebSocketDisconnect:
        manager.disconnect(websocket)

if __name__ == "__main__":
    uvicorn.run("backend.main:app", host="0.0.0.0", port=8000, reload=True)
