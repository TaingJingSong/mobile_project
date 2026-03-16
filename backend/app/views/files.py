import os
import uuid
from fastapi import APIRouter, UploadFile, File, Query
import aiofiles
from app.dependencies import User, get_current_user
from fastapi import Depends
from app.utils.utils import response
from sqlalchemy.orm import Session
from app.dependencies import get_db
from app.models.user import *

router = APIRouter()

UPLOAD_DIR = "uploads"
os.makedirs(UPLOAD_DIR, exist_ok=True)

ALLOWED_EXTENSIONS = {
    "image": ["jpg", "jpeg", "png", "gif", "webp"],
    "document": ["pdf", "doc", "docx", "xls", "xlsx", "ppt", "pptx", "txt"],
    "video": ["mp4", "mov", "avi"],
}
ALL_ALLOWED = [ext for exts in ALLOWED_EXTENSIONS.values() for ext in exts]
MAX_FILE_SIZE = 10 * 1024 * 1024  # 10 MB


def get_extension(filename: str) -> str:
    return filename.rsplit(".", 1)[-1].lower() if "." in filename else ""


def generate_filename(original_filename: str) -> str:
    ext = get_extension(original_filename)
    return f"{uuid.uuid4().hex}.{ext}"


@router.post("/upload", summary="Upload a single file")
async def upload_file(
    db              : Session = Depends(get_db), 
    file            : UploadFile = File(...), 
    folder          : str = Query("", description="Folder to upload file to"),
    user_id         : str | None = Query(None, description="User ID"), 
    class_id        : str | None = Query(None, description="Class ID"), 
    submission_id   : str | None = Query(None, description="Submission ID"),
    assignment_id   : str | None = Query(None, description="Assignment ID"),
    current_user    : User = Depends(get_current_user)
):
    ext = get_extension(file.filename)
    if ext not in ALL_ALLOWED:
        raise response(
            status_code=400,
            message=f"File type '.{ext}' is not allowed. Allowed: {ALL_ALLOWED}",
        )


    contents = await file.read()
    if len(contents) > MAX_FILE_SIZE:
        raise response(status_code=400, message="File size exceeds 10 MB limit")

    saved_filename = generate_filename(file.filename)
    file_path = os.path.join(UPLOAD_DIR, folder, saved_filename)
    os.makedirs(os.path.dirname(file_path), exist_ok=True)

    if folder == "users": 
        user            = db.query(User)
        if user_id != "undefined":
            user = user.filter(User.id == user_id).first()
        else: 
            user = user.filter(User.id == current_user.id).first()
        user.image      = saved_filename
        db.commit()
        db.refresh(user)
    elif folder == "assignments": 
        assignment          = db.query(Assignment).filter(Assignment.class_id == class_id).first()
        assignment.file_url = saved_filename
        db.commit()
        db.refresh(assignment)
    elif folder == "submissions": 
        submission          = db.query(Submission).filter(Submission.id == submission_id, Submission.assignment_id == assignment_id).first()
        submission.file_url = saved_filename
        db.commit()
        db.refresh(submission)

    async with aiofiles.open(file_path, "wb") as f:
        await f.write(contents)

    data = {
        "filename": saved_filename,
        "original_filename": file.filename,
        "content_type": file.content_type,
        "size_bytes": len(contents),
        "url": f"/uploads/{saved_filename}",
    }
    return response(message="Upload file successfully", data=data)

@router.post("/upload/multiple", summary="Upload multiple files")
async def upload_multiple_files(
    files       : list[UploadFile] = File(...), 
    folder      : str = "",
    current_user: User = Depends(get_current_user)
):
    if len(files) > 10:
        raise response(status_code=400, message="Cannot upload more than 10 files at once")

    results = []
    for file in files:
        ext = get_extension(file.filename)
        if ext not in ALL_ALLOWED:
            raise response(
                status_code=400,
                message=f"File '{file.filename}' has unsupported type '.{ext}'",
            )

        contents = await file.read()
        if len(contents) > MAX_FILE_SIZE:
            raise response(
                status_code=400,
                message=f"File '{file.filename}' exceeds 10 MB limit",
            )

        saved_filename = generate_filename(file.filename)
        file_path = os.path.join(UPLOAD_DIR, folder, saved_filename)
        os.makedirs(os.path.dirname(file_path), exist_ok=True)

        async with aiofiles.open(file_path, "wb") as f:
            await f.write(contents)

        results.append({
            "filename": saved_filename,
            "original_filename": file.filename,
            "content_type": file.content_type,
            "size_bytes": len(contents),
            "url": f"/uploads/{saved_filename}",
        })

    if folder == "assignments": 
        pass

    data = {"uploaded": results, "count": len(results)}
    return response(message="Upload file successfully", data=data)


@router.delete("/delete/{filename}", summary="Delete a file by filename")
def delete_file(filename: str, current_user: User = Depends(get_current_user)):
    # Prevent path traversal attacks
    if "/" in filename or "\\" in filename or ".." in filename:
        raise response(status_code=400, message="Invalid filename")

    file_path = os.path.join(UPLOAD_DIR, filename)

    if not os.path.exists(file_path):
        raise response(status_code=404, message=f"File '{filename}' not found")

    os.remove(file_path)

    return response(message="Delete file successfully", data={"deleted": True, "filename": filename})