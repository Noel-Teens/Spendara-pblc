from app.core.supabase_client import supabase
from app.core.security import (
    get_password_hash,
    verify_password,
    validate_password,
    create_access_token,
    AuthConfig,
)
from app.core.exceptions import ValidationException, UnauthorizedException
from datetime import timedelta, datetime, timezone
import random
import string
import logging

logger = logging.getLogger(__name__)

from app.services.email_service import EmailService


class AuthService:
    @staticmethod
    async def register(email: str, password: str) -> dict:
        """Register a new user."""
        # Validate password strength before anything else
        validate_password(password)

        try:
            # Check if user already exists
            existing_user = supabase.table("users").select("id").eq("email", email).execute()

            if existing_user.data:
                raise ValidationException("Email already registered")

            # Hash password
            hashed_password = get_password_hash(password)

            # Create user record
            user_data = {
                "email": email,
                "password_hash": hashed_password
            }

            result = supabase.table("users").insert(user_data).execute()

            # Create access token
            access_token = create_access_token(
                data={"sub": result.data[0]["id"], "email": email},
                expires_delta=timedelta(minutes=AuthConfig.ACCESS_TOKEN_EXPIRE_MINUTES),
            )

            logger.info("User registered: %s", email)

            return {
                "user_id": result.data[0]["id"],
                "email": email,
                "access_token": access_token
            }

        except (ValidationException, UnauthorizedException):
            raise
        except Exception as e:
            logger.exception("Registration failed for %s", email)
            raise ValidationException(f"Registration failed: {str(e)}")

    @staticmethod
    async def login(email: str, password: str) -> dict:
        """Authenticate user and return token."""
        try:
            # Get user by email
            user_result = supabase.table("users").select("*").eq("email", email).execute()

            if not user_result.data:
                raise UnauthorizedException("Invalid email or password")

            user = user_result.data[0]

            # Verify password using shared utility
            if not verify_password(password, user["password_hash"]):
                raise UnauthorizedException("Invalid email or password")

            # Create access token
            access_token = create_access_token(
                data={"sub": user["id"], "email": user["email"]},
                expires_delta=timedelta(minutes=AuthConfig.ACCESS_TOKEN_EXPIRE_MINUTES),
            )

            logger.info("User logged in: %s", email)

            return {
                "user_id": user["id"],
                "email": user["email"],
                "access_token": access_token
            }

        except UnauthorizedException:
            raise
        except Exception as e:
            logger.exception("Login failed for %s", email)
            raise UnauthorizedException(f"Login failed: {str(e)}")

    @staticmethod
    async def get_me(user_id: str) -> dict:
        """Fetch current user profile."""
        try:
            result = supabase.table("users").select("id, email, created_at").eq("id", user_id).execute()
            if not result.data:
                raise UnauthorizedException("User not found")
            return result.data[0]
        except UnauthorizedException:
            raise
        except Exception as e:
            logger.exception("Failed to get profile for %s", user_id)
            raise ValidationException(f"Profile fetch failed: {str(e)}")

    @staticmethod
    async def change_password(user_id: str, old_password: str, new_password: str) -> dict:
        """Change user password."""
        validate_password(new_password)
        try:
            user_result = supabase.table("users").select("*").eq("id", user_id).execute()
            if not user_result.data:
                raise UnauthorizedException("User not found")

            user = user_result.data[0]
            if not verify_password(old_password, user["password_hash"]):
                raise UnauthorizedException("Incorrect current password")

            hashed_password = get_password_hash(new_password)
            supabase.table("users").update({"password_hash": hashed_password}).eq("id", user_id).execute()
            
            logger.info("Password changed for user %s", user_id)
            return {"message": "Password updated successfully"}
        except (ValidationException, UnauthorizedException):
            raise
        except Exception as e:
            logger.exception("Password change failed for %s", user_id)
            raise ValidationException(f"Password change failed: {str(e)}")

    @staticmethod
    async def forgot_password(email: str) -> dict:
        """Generate reset code and send email."""
        try:
            user_result = supabase.table("users").select("id").eq("email", email).execute()
            
            # We don't want to throw an error if the email doesn't exist to prevent account enumeration
            if not user_result.data:
                return {"message": "If that email exists, a reset code was sent."}

            user_id = user_result.data[0]["id"]
            
            # Generate 6 digit code
            reset_code = ''.join(random.choices(string.digits, k=6))
            expires_at = (datetime.now(timezone.utc) + timedelta(minutes=15)).isoformat()
            
            # Clear old tokens for this user
            supabase.table("password_reset_tokens").delete().eq("user_id", user_id).execute()
            
            # Insert new token
            supabase.table("password_reset_tokens").insert({
                "user_id": user_id,
                "reset_code": reset_code,
                "expires_at": expires_at
            }).execute()

            # Send Email
            await EmailService.send_password_reset_email(email, reset_code)
            
            return {"message": "If that email exists, a reset code was sent."}
        except Exception as e:
            logger.exception("Forgot password failed for %s", email)
            raise ValidationException(f"Forgot password failed: {str(e)}")

    @staticmethod
    async def reset_password(email: str, reset_code: str, new_password: str) -> dict:
        """Validate reset code and change password."""
        validate_password(new_password)
        try:
            # Find user
            user_result = supabase.table("users").select("id").eq("email", email).execute()
            if not user_result.data:
                raise ValidationException("Invalid code or email")
                
            user_id = user_result.data[0]["id"]
            
            # Find token
            token_result = supabase.table("password_reset_tokens").select("*").eq("user_id", user_id).eq("reset_code", reset_code).execute()
            if not token_result.data:
                raise ValidationException("Invalid or expired reset code")
                
            token = token_result.data[0]
            
            # Check expiration
            expires_at = datetime.fromisoformat(token["expires_at"].replace('Z', '+00:00'))
            if datetime.now(timezone.utc) > expires_at:
                # Delete expired token
                supabase.table("password_reset_tokens").delete().eq("id", token["id"]).execute()
                raise ValidationException("Reset code has expired")
                
            # Valid code! Hash and save new password
            hashed_password = get_password_hash(new_password)
            supabase.table("users").update({"password_hash": hashed_password}).eq("id", user_id).execute()
            
            # Clean up token
            supabase.table("password_reset_tokens").delete().eq("id", token["id"]).execute()
            
            logger.info("Password reset via recovery code for %s", email)
            return {"message": "Password has been successfully reset"}
        except ValidationException:
            raise
        except Exception as e:
            logger.exception("Reset password failed for %s", email)
            raise ValidationException(f"Reset password failed: {str(e)}")


