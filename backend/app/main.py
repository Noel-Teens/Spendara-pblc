import logging
from fastapi import FastAPI, Request, status
from fastapi.responses import JSONResponse
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from app.api import auth_routes, expense_routes, dashboard_routes, category_routes, ai_routes, recurring_routes
from app.core.config import settings
from app.services.ocr_service import OCRService
from app.services.ai_service import AIService

# ── Logging ──────────────────────────────────────────────────────────
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)-7s | %(name)s | %(message)s",
)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="Spendara API",
    description="AI-Powered Household Expense Management Platform",
    version="1.0.0"
)

@app.on_event("startup")
async def startup_event():
    """Pre-load heavy AI and OCR models into memory during server boot."""
    logger.info("Pre-loading AI and OCR models into memory (this may take a moment)...")
    
    # Pre-loading PaddleOCR (heavy)
    try:
        OCRService()._initialize_ocr()
    except Exception as e:
        logger.error(f"Failed to pre-load PaddleOCR: {e}")
        
    # Pre-loading Groq Client
    try:
        AIService()._initialize_client()
    except Exception as e:
        logger.error(f"Failed to pre-load Groq AI Client: {e}")
        
    logger.info("Model pre-loading complete! Server is fully ready to accept scans.")

# CORS Configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Configure appropriately for production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# Include routers
app.include_router(auth_routes.router)
app.include_router(expense_routes.router)
app.include_router(dashboard_routes.router)
app.include_router(category_routes.router)
app.include_router(ai_routes.router)
app.include_router(recurring_routes.router)


@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request: Request, exc: RequestValidationError):
    exc_str = f'{exc}'.replace('\n', ' ').replace('   ', ' ')
    logger.error(f"{request}: {exc_str}")
    logger.error(f"Body: {exc.body}")
    # SECURITY: Never return the full body to the client as it may contain passwords or PII.
    return JSONResponse(
        status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
        content={"detail": exc.errors()},
    )


@app.get("/")
async def root():
    return {
        "message": "Welcome to Spendara API",
        "version": "1.0.0",
        "status": "running"
    }


@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "environment": settings.APP_ENV
    }


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=settings.APP_PORT)
