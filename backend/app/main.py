from pathlib import Path
from uuid import uuid4

from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(
    title="Mengបកប្រែរឿង API",
    version="0.1.0",
    description="FastAPI backend foundation for the Mengបកប្រែរឿង app (Stage 1).",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

BASE_DIR = Path(__file__).resolve().parent.parent
UPLOAD_DIR = BASE_DIR / "uploads"
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

MAX_UPLOAD_BYTES = 500 * 1024 * 1024  # 500 MB
ALLOWED_VIDEO_EXTENSIONS = {".mp4", ".mov", ".mkv", ".avi", ".webm", ".m4v", ".3gp"}


def _validate_video_upload(file: UploadFile) -> str:
    ext = Path(file.filename or "").suffix.lower()
    ctype = (file.content_type or "").lower()

    is_video_mime = ctype.startswith("video/")
    is_generic_mime = ctype in ("", "application/octet-stream")
    is_allowed_ext = ext in ALLOWED_VIDEO_EXTENSIONS

    if is_allowed_ext and (is_video_mime or is_generic_mime):
        return ext
    if is_video_mime and not ext:
        return ".mp4"
    raise HTTPException(
        status_code=415,
        detail=f"Unsupported file type (ext='{ext or 'none'}', content_type='{ctype or 'none'}'). Please upload a video file.",
    )


@app.get("/")
async def root():
    return {"message": "Mengបកប្រែរឿង API is running", "docs": "/docs", "health": "/health"}


@app.get("/health")
async def health():
    return {
        "status": "ok",
        "service": "Mengបកប្រែរឿង FastAPI",
        "version": app.version,
    }


@app.post("/api/v1/media/upload")
async def upload_media(file: UploadFile = File(...)):
    suffix = _validate_video_upload(file)
    target = UPLOAD_DIR / f"{uuid4().hex}{suffix}"
    total = 0

    try:
        with target.open("wb") as output:
            while chunk := await file.read(1024 * 1024):
                total += len(chunk)
                if total > MAX_UPLOAD_BYTES:
                    raise HTTPException(status_code=413, detail="Video exceeds 500 MB limit.")
                output.write(chunk)
        if total == 0:
            raise HTTPException(status_code=400, detail="Uploaded video file is empty.")
    except HTTPException:
        target.unlink(missing_ok=True)
        raise
    except Exception as exc:
        target.unlink(missing_ok=True)
        raise HTTPException(status_code=500, detail=f"Upload failed: {exc}") from exc
    finally:
        await file.close()

    return {
        "status": "uploaded",
        "file_id": target.stem,
        "stored_filename": target.name,
        "filename": Path(file.filename or target.name).name,
        "size_bytes": total,
        "message": "Upload complete. Media processing will be added in a later stage.",
    }
