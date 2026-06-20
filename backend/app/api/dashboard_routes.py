from fastapi import APIRouter, Depends, HTTPException
from uuid import UUID
from app.schemas.schemas import DashboardSummary, SuccessResponse
from app.services.dashboard_service import DashboardService
from app.core.dependencies import get_current_user

router = APIRouter(prefix="/dashboard", tags=["Dashboard"])


@router.get("/summary", response_model=SuccessResponse)
async def get_dashboard_summary(current_user: dict = Depends(get_current_user)):
    """Get dashboard summary for the current month."""
    try:
        summary = await DashboardService.get_dashboard_summary(
            user_id=UUID(current_user["user_id"])
        )
        
        return {
            "success": True,
            "data": summary
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/categories", response_model=SuccessResponse)
async def get_category_breakdown(
    month: int = None,
    year: int = None,
    current_user: dict = Depends(get_current_user)
):
    """Get expense breakdown by category."""
    try:
        breakdown = await DashboardService.get_category_breakdown(
            user_id=UUID(current_user["user_id"]),
            month=month,
            year=year
        )
        
        return {
            "success": True,
            "data": {"categories": breakdown}
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/trend", response_model=SuccessResponse)
async def get_monthly_trend(
    months: int = 6,
    current_user: dict = Depends(get_current_user)
):
    """Get monthly spending trend."""
    try:
        trend = await DashboardService.get_monthly_trend(
            user_id=UUID(current_user["user_id"]),
            months=months
        )
        
        return {
            "success": True,
            "data": {"trend": trend}
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
