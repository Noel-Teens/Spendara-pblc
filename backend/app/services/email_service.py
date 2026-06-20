import logging
from fastapi_mail import FastMail, MessageSchema, ConnectionConfig, MessageType
from app.core.config import settings
from pydantic import EmailStr

logger = logging.getLogger(__name__)

# Configure FastAPI-Mail
def get_mail_config() -> ConnectionConfig | None:
    if not settings.SMTP_USERNAME or not settings.SMTP_PASSWORD:
        return None
        
    return ConnectionConfig(
        MAIL_USERNAME=settings.SMTP_USERNAME,
        MAIL_PASSWORD=settings.SMTP_PASSWORD,
        MAIL_FROM=settings.SMTP_FROM_EMAIL or settings.SMTP_USERNAME,
        MAIL_PORT=settings.SMTP_PORT,
        MAIL_SERVER=settings.SMTP_HOST,
        MAIL_FROM_NAME=settings.SMTP_FROM_NAME,
        MAIL_STARTTLS=True,
        MAIL_SSL_TLS=False,
        USE_CREDENTIALS=True,
        VALIDATE_CERTS=True
    )

class EmailService:
    @staticmethod
    async def send_password_reset_email(email: str, reset_code: str) -> bool:
        """
        Sends an email containing the 6-digit password reset code.
        If SMTP is not configured, logs the code to the terminal instead.
        """
        conf = get_mail_config()
        
        # HTML template for the email
        html_content = f"""
        <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #e0e0e0; border-radius: 8px;">
            <h2 style="color: #2E7D32;">Spendara Password Reset</h2>
            <p>You recently requested to reset your password for your Spendara account. Use the following 6-digit code to proceed:</p>
            
            <div style="background-color: #f4f4f4; padding: 16px; border-radius: 6px; text-align: center; margin: 24px 0;">
                <span style="font-size: 32px; font-weight: bold; letter-spacing: 4px; color: #333;">{reset_code}</span>
            </div>
            
            <p>This code is valid for <strong>15 minutes</strong>.</p>
            <p style="color: #666; font-size: 14px;">If you did not request a password reset, please ignore this email or contact support if you have concerns.</p>
            
            <hr style="border: none; border-top: 1px solid #eee; margin: 24px 0;" />
            <p style="color: #888; font-size: 12px; text-align: center;">Spendara App &copy; {settings.SMTP_FROM_NAME}</p>
        </div>
        """

        if not conf:
            # Fallback / Development mode when SMTP is missing
            logger.warning(
                "\n" + "="*50 +
                f"\n[DEV MODE] SMTP not configured." +
                f"\nSimulating email to: {email}" +
                f"\nYour Spendara reset code is: {reset_code}" +
                "\n" + "="*50
            )
            return True

        message = MessageSchema(
            subject="Spendara Password Reset Code",
            recipients=[email],  # List of recipients
            body=html_content,
            subtype=MessageType.html
        )
        
        try:
            fm = FastMail(conf)
            await fm.send_message(message)
            logger.info("Password reset email successfully sent to %s", email)
            return True
        except Exception as e:
            logger.error("Failed to send email to %s: %s", email, str(e))
            return False
