from fastapi import FastAPI
from app.models.user import User
from app.register import *
from app.views.users import router as user_router
from app.views.auth import router as auth_router
from app.views.subject import router as subject_router
from app.views.roles import router as role_router
from app.views.classes import router as class_router
from app.views.schedules import router as schedule_router
from app.views.attendances import router as attendance_router
from app.views.files import router as file_router
from app.views.assignment import router as assignment_router
from app.views.mobile import router as mobile_router
from app.router_id_config import router as id_config_router
from app.views.telegram_router import router as telegram_router
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles
from fastapi.middleware.cors import CORSMiddleware
from app.views.google import router as google_router
import logging

app = FastAPI(title="Edu Backend API", description="Edu Backend API", version="1.0.0")

version = "v1"

app.mount("/uploads", StaticFiles(directory="uploads"), name="uploads")

app.include_router(google_router, prefix=f"/{version}/auth/google", tags=["Google Auth"])
app.include_router(user_router, prefix=f"/{version}/users", tags=["Users"])
app.include_router(auth_router, prefix=f"/{version}/auth", tags=["Authentication"])
app.include_router(subject_router, prefix=f"/{version}/subject", tags=["Subject"])
app.include_router(role_router, prefix=f"/{version}/role", tags=["Role"])
app.include_router(class_router, prefix=f"/{version}/class", tags=["Class"])
app.include_router(schedule_router, prefix=f"/{version}/schedule", tags=["Schedule"])
app.include_router(attendance_router, prefix=f"/{version}/attendance", tags=["Attendance"])
app.include_router(assignment_router, prefix=f"/{version}/assignment", tags=["Assignment"])
app.include_router(file_router, prefix=f"/{version}/file", tags=["File"])
app.include_router(mobile_router, prefix=f"/{version}/m", tags=["Mobile"])
app.include_router(id_config_router, prefix=f"/{version}/id-config", tags=["ID Configuration"])
app.include_router(telegram_router, prefix=f"/{version}/auth/telegram", tags=["Telegram Auth"])

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

logger = logging.getLogger("uvicorn")
logger.setLevel(logging.INFO)

@app.get("/", response_class=HTMLResponse)
def read_root():
    return """
    <html>
        <head>
            <title>Edu Backend API</title>
            <style>
                body { 
                    font-family: Arial, sans-serif; 
                    display: flex; 
                    justify-content: center; 
                    align-items: center; 
                    height: 100vh; 
                    margin: 0; 
                    background-color: #f0f2f5;
                }
                .card {
                    background: white;
                    padding: 2rem;
                    border-radius: 12px;
                    box-shadow: 0 4px 6px rgba(0,0,0,0.1);
                    text-align: center;
                }
                .btn {
                    display: inline-block;
                    margin-top: 20px;
                    padding: 10px 20px;
                    background-color: #007bff;
                    color: white;
                    text-decoration: none;
                    border-radius: 5px;
                    font-weight: bold;
                }
                .btn:hover { background-color: #0056b3; }
            </style>
        </head>
        <body>
            <div class="card">
                <h1>EduManagement Backend System</h1>
                <a href="/docs" class="btn">Explore API Documentation</a>
            </div>
        </body>
    </html>
    """