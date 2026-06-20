from fastapi import APIRouter, Depends, BackgroundTasks
from app.core.dependencies import get_current_user
from app.schemas.schemas import RecurringExpenseCreate, RecurringExpenseResponse, RecurringExpenseUpdate, SuccessResponse
from app.services.recurring_service import RecurringService
from typing import List
from uuid import UUID

router = APIRouter(prefix="/api/recurring", tags=["recurring"])

@router.post("", response_model=SuccessResponse)
async def create_recurring_rule(
    rule_data: RecurringExpenseCreate,
    current_user: dict = Depends(get_current_user)
):
    rule = await RecurringService.create_rule(
        user_id=UUID(current_user["user_id"]),
        rule_data=rule_data.model_dump(exclude_unset=True)
    )
    return SuccessResponse(data={"rule": rule})

@router.get("", response_model=SuccessResponse)
async def get_recurring_rules(
    current_user: dict = Depends(get_current_user)
):
    rules = await RecurringService.get_rules(UUID(current_user["user_id"]))
    return SuccessResponse(data={"rules": rules})

@router.delete("/{rule_id}", response_model=SuccessResponse)
async def delete_recurring_rule(
    rule_id: UUID,
    current_user: dict = Depends(get_current_user)
):
    await RecurringService.delete_rule(rule_id, UUID(current_user["user_id"]))
    return SuccessResponse(data={"message": "Deleted successfully"})

@router.post("/sync", response_model=SuccessResponse)
async def sync_recurring_rules(
    background_tasks: BackgroundTasks,
    current_user: dict = Depends(get_current_user)
):
    # Run the sync in the background so dashboard load is instant
    background_tasks.add_task(RecurringService.sync_user_rules, UUID(current_user["user_id"]))
    return SuccessResponse(data={"message": "Sync queued successfully"})
