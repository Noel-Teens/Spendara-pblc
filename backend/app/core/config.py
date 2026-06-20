from pydantic_settings import BaseSettings
from typing import Optional


class Settings(BaseSettings):
    # App Settings
    APP_ENV: str = "development"
    APP_PORT: int = 8000

    # JWT / Auth
    JWT_SECRET_KEY: str  # Dedicated secret for signing JWTs (generate a random 64-char string)
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24  # 24 hours

    # Supabase Settings
    SUPABASE_URL: str
    SUPABASE_ANON_KEY: str
    SUPABASE_SERVICE_ROLE_KEY: str

    # Database
    DATABASE_URL: str

    # AI (Groq + Llama 3.3) — optional until Phase 5+
    GROQ_API_KEY: Optional[str] = None
    GROQ_MODEL: str = "llama-3.3-70b-versatile"

    # OCR — optional until Phase 5+
    OCR_ENGINE: str = "paddleocr"

    # Firebase — optional until push-notification phase
    FIREBASE_PROJECT_ID: Optional[str] = None
    FIREBASE_CLIENT_EMAIL: Optional[str] = None
    FIREBASE_PRIVATE_KEY: Optional[str] = None

    # SMTP for Emails
    SMTP_USERNAME: Optional[str] = None
    SMTP_PASSWORD: Optional[str] = None
    SMTP_HOST: str = "smtp.gmail.com"
    SMTP_PORT: int = 587
    SMTP_FROM_EMAIL: Optional[str] = None
    SMTP_FROM_NAME: str = "Spendara App"

    class Config:
        env_file = ".env"
        case_sensitive = True


settings = Settings()
