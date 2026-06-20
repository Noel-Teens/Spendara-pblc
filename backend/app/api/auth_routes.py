from fastapi import APIRouter, HTTPException
from app.schemas.schemas import (
    UserRegister, UserLogin, TokenResponse, SuccessResponse, UserResponse,
    ChangePasswordRequest, ForgotPasswordRequest, ResetPasswordRequest
)
from app.services.auth_service import AuthService
from app.core.exceptions import ValidationException, UnauthorizedException
from app.core.dependencies import get_current_user
from fastapi import Depends

router = APIRouter(prefix="/auth", tags=["Authentication"])


@router.post("/register", response_model=SuccessResponse)
async def register(user_data: UserRegister):
    """Register a new user."""
    try:
        result = await AuthService.register(
            email=user_data.email,
            password=user_data.password
        )
        
        return {
            "success": True,
            "data": {
                "user_id": result["user_id"],
                "email": result["email"],
                "access_token": result["access_token"]
            }
        }
    except ValidationException as e:
        raise e
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/login", response_model=SuccessResponse)
async def login(credentials: UserLogin):
    """Authenticate user and return access token."""
    try:
        result = await AuthService.login(
            email=credentials.email,
            password=credentials.password
        )
        
        return {
            "success": True,
            "data": {
                "user_id": result["user_id"],
                "email": result["email"],
                "access_token": result["access_token"],
                "token_type": "bearer"
            }
        }
    except UnauthorizedException as e:
        raise e
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/me", response_model=SuccessResponse)
async def get_me(current_user: dict = Depends(get_current_user)):
    """Get current user details."""
    try:
        user_id = current_user["user_id"]
        result = await AuthService.get_me(user_id=user_id)
        return {"success": True, "data": result}
    except UnauthorizedException as e:
        raise e
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.put("/password", response_model=SuccessResponse)
async def change_password(request: ChangePasswordRequest, current_user: dict = Depends(get_current_user)):
    """Change user password."""
    try:
        user_id = current_user["user_id"]
        result = await AuthService.change_password(
            user_id=user_id,
            old_password=request.old_password,
            new_password=request.new_password
        )
        return {"success": True, "data": result}
    except (ValidationException, UnauthorizedException) as e:
        raise e
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/forgot-password", response_model=SuccessResponse)
async def forgot_password(request: ForgotPasswordRequest):
    """Request a password reset email."""
    try:
        result = await AuthService.forgot_password(email=request.email)
        return {"success": True, "data": result}
    except ValidationException as e:
        raise e
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/reset-password", response_model=SuccessResponse)
async def reset_password(request: ResetPasswordRequest):
    """Reset password using email code."""
    try:
        result = await AuthService.reset_password(
            email=request.email,
            reset_code=request.reset_code,
            new_password=request.new_password
        )
        return {"success": True, "data": result}
    except ValidationException as e:
        raise e
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
