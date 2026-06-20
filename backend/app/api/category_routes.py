from fastapi import APIRouter, Depends, HTTPException
from uuid import UUID
from app.schemas.schemas import CategoryCreate, SuccessResponse
from app.services.category_service import CategoryService
from app.core.dependencies import get_current_user
from app.core.exceptions import NotFoundException

router = APIRouter(prefix="/categories", tags=["Categories"])


@router.get("/", response_model=SuccessResponse)
async def get_categories(current_user: dict = Depends(get_current_user)):
    """Get all categories for the current user."""
    try:
        categories = await CategoryService.get_categories(
            user_id=UUID(current_user["user_id"])
        )
        
        return {
            "success": True,
            "data": {"categories": categories}
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/", response_model=SuccessResponse)
async def create_category(
    category_data: CategoryCreate,
    current_user: dict = Depends(get_current_user)
):
    """Create a new category."""
    try:
        result = await CategoryService.create_category(
            user_id=UUID(current_user["user_id"]),
            name=category_data.name,
            color=category_data.color
        )
        
        return {
            "success": True,
            "data": {"category_id": result["id"]}
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.put("/{category_id}", response_model=SuccessResponse)
async def update_category(
    category_id: str,
    update_data: CategoryCreate,
    current_user: dict = Depends(get_current_user)
):
    """Update a category."""
    try:
        result = await CategoryService.update_category(
            category_id=UUID(category_id),
            user_id=UUID(current_user["user_id"]),
            update_data=update_data.model_dump()
        )
        
        return {
            "success": True,
            "data": {"category": result}
        }
    except NotFoundException as e:
        raise HTTPException(status_code=404, detail=e.detail)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/{category_id}", response_model=SuccessResponse)
async def delete_category(
    category_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Delete a category."""
    try:
        await CategoryService.delete_category(
            category_id=UUID(category_id),
            user_id=UUID(current_user["user_id"])
        )
        
        return {
            "success": True,
            "data": {"message": "Category deleted successfully"}
        }
    except NotFoundException as e:
        raise HTTPException(status_code=404, detail=e.detail)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
