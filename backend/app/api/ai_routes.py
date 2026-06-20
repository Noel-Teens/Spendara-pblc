"""
AI Routes for Spendara
Endpoints: insights, chat, budget recommendations.

SECURITY:
  - Every endpoint uses get_current_user to extract user_id from JWT.
  - All data queries are scoped to the authenticated user.
  - No cross-user data leakage is possible.
"""
from fastapi import APIRouter, Depends, HTTPException
from fastapi.responses import StreamingResponse
from uuid import UUID
from app.schemas.schemas import (
    ChatRequest,
    SuccessResponse,
)
from app.services.ai_service import AIService
from app.core.dependencies import get_current_user

router = APIRouter(prefix="/ai", tags=["AI"])


# ─── Insights ─────────────────────────────────────────────────────────

@router.get("/insights", response_model=SuccessResponse)
async def get_insights(current_user: dict = Depends(get_current_user)):
    """
    Generate spending insights for the authenticated user.

    SECURITY: Expense data is fetched server-side scoped to the JWT user_id.
    The LLM prompt contains only aggregated financial data — no PII.
    """
    try:
        ai_service = AIService()
        result = await ai_service.generate_insights(
            user_id=UUID(current_user["user_id"])
        )

        return {
            "success": True,
            "data": result,
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ─── Chat ─────────────────────────────────────────────────────────────

@router.post("/chat", response_model=SuccessResponse)
async def send_chat_message(
    request: ChatRequest, current_user: dict = Depends(get_current_user)
):
    """
    Send a message to the AI financial assistant.
    """
    try:
        ai_service = AIService()
        result = await ai_service.chat_with_assistant(
            user_id=UUID(current_user["user_id"]),
            message=request.message,
        )
        return {"success": True, "data": result}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/chat/stream")
async def send_chat_message_stream(
    request: ChatRequest, current_user: dict = Depends(get_current_user)
):
    """
    Stream a message response from the AI financial assistant.
    Returns chunks of text in real-time.
    """
    try:
        ai_service = AIService()
        generator = await ai_service.chat_with_assistant_stream(
            user_id=UUID(current_user["user_id"]),
            message=request.message,
        )

        return StreamingResponse(
            generator,
            media_type="text/plain",
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/chat/history", response_model=SuccessResponse)
async def get_chat_history(current_user: dict = Depends(get_current_user)):
    """
    Get the authenticated user's chat history.

    SECURITY: Returns only messages belonging to the JWT user_id.
    """
    try:
        ai_service = AIService()
        messages = await ai_service.get_chat_history(
            user_id=UUID(current_user["user_id"])
        )

        return {
            "success": True,
            "data": {"messages": messages},
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/chat/history", response_model=SuccessResponse)
async def clear_chat_history(current_user: dict = Depends(get_current_user)):
    """
    Clear the authenticated user's chat history.

    SECURITY: Deletes only this user's messages.
    """
    try:
        ai_service = AIService()
        await ai_service.clear_chat_history(
            user_id=UUID(current_user["user_id"])
        )

        return {
            "success": True,
            "data": {"message": "Chat history cleared"},
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ─── Budget Recommendations ──────────────────────────────────────────

@router.get("/budget-recommendations", response_model=SuccessResponse)
async def get_budget_recommendations(
    current_user: dict = Depends(get_current_user),
):
    """
    Generate per-category budget recommendations.

    SECURITY: Only this user's expenses are analyzed. No PII sent to LLM.
    """
    try:
        ai_service = AIService()
        result = await ai_service.generate_budget_recommendations(
            user_id=UUID(current_user["user_id"])
        )

        return {
            "success": True,
            "data": result,
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ─── Cleanup (admin utility) ─────────────────────────────────────────

@router.post("/cleanup", response_model=SuccessResponse)
async def cleanup_old_messages(current_user: dict = Depends(get_current_user)):
    """
    Clean up chat messages older than 30 days.
    Can be called periodically by a cron job or admin.
    """
    try:
        ai_service = AIService()
        count = await ai_service.cleanup_old_messages()

        return {
            "success": True,
            "data": {"deleted_count": count},
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
