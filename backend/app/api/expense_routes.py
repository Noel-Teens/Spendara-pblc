from fastapi import APIRouter, Depends, HTTPException, Query, File, UploadFile, Form
from typing import Optional
from datetime import datetime
from uuid import UUID
import logging
from app.schemas.schemas import ExpenseCreate, ExpenseUpdate, ExpenseResponse, SuccessResponse, BillScanResponse
from app.services.expense_service import ExpenseService
from app.services.category_service import CategoryService
from app.services.ocr_service import OCRService
from app.services.ai_service import AIService
from app.core.dependencies import get_current_user
from app.core.exceptions import NotFoundException, ValidationException

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/expenses", tags=["Expenses"])


@router.post("/", response_model=SuccessResponse)
async def create_expense(
    expense_data: ExpenseCreate,
    current_user: dict = Depends(get_current_user)
):
    """Create a new expense."""
    try:
        result = await ExpenseService.create_expense(
            user_id=UUID(current_user["user_id"]),
            expense_data=expense_data.model_dump(mode='json')
        )
        
        return {
            "success": True,
            "data": {"expense_id": result["id"]}
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/", response_model=SuccessResponse)
async def get_expenses(
    category_id: Optional[str] = None,
    start_date: Optional[str] = None,
    end_date: Optional[str] = None,
    q: Optional[str] = None,
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    current_user: dict = Depends(get_current_user)
):
    """Get expenses for the current user (paginated)."""
    try:
        filters = {}
        if category_id:
            filters["category_id"] = category_id
        if start_date:
            filters["start_date"] = start_date
        if end_date:
            filters["end_date"] = end_date
        if q:
            filters["q"] = q

        expenses = await ExpenseService.get_expenses(
            user_id=UUID(current_user["user_id"]),
            filters=filters,
            limit=limit,
            offset=offset,
        )

        return {
            "success": True,
            "data": {"expenses": expenses}
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/{expense_id}", response_model=SuccessResponse)
async def get_expense(
    expense_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Get a specific expense by ID."""
    try:
        expense = await ExpenseService.get_expense_by_id(
            expense_id=UUID(expense_id),
            user_id=UUID(current_user["user_id"])
        )
        
        return {
            "success": True,
            "data": {"expense": expense}
        }
    except NotFoundException as e:
        raise HTTPException(status_code=404, detail=e.detail)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.put("/{expense_id}", response_model=SuccessResponse)
async def update_expense(
    expense_id: str,
    expense_data: ExpenseUpdate,
    current_user: dict = Depends(get_current_user)
):
    """Update an expense."""
    try:
        update_dict = expense_data.model_dump(exclude_unset=True, mode='json')
        
        result = await ExpenseService.update_expense(
            expense_id=UUID(expense_id),
            user_id=UUID(current_user["user_id"]),
            update_data=update_dict
        )
        
        return {
            "success": True,
            "data": {"expense": result}
        }
    except NotFoundException as e:
        raise HTTPException(status_code=404, detail=e.detail)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/{expense_id}", response_model=SuccessResponse)
async def delete_expense(
    expense_id: str,
    current_user: dict = Depends(get_current_user)
):
    """Delete an expense."""
    try:
        await ExpenseService.delete_expense(
            expense_id=UUID(expense_id),
            user_id=UUID(current_user["user_id"])
        )
        
        return {
            "success": True,
            "data": {"message": "Expense deleted successfully"}
        }
    except NotFoundException as e:
        raise HTTPException(status_code=404, detail=e.detail)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/scan", response_model=SuccessResponse)
async def scan_receipt(
    file: UploadFile = File(..., description="Receipt/bill image to scan"),
    current_user: dict = Depends(get_current_user)
):
    """
    Scan a receipt/bill image and extract structured data.
    Returns parsed merchant, amount, date, category with confidence scores.
    User must confirm/edit before saving as expense.
    """
    try:
        # Validate file type
        allowed_types = ["image/jpeg", "image/jpg", "image/png", "image/webp"]
        if file.content_type not in allowed_types:
            raise ValidationException(f"Invalid file type. Allowed types: {allowed_types}")
        
        # Read image bytes
        image_bytes = await file.read()
        
        # Validate file size (max 10MB)
        if len(image_bytes) > 10 * 1024 * 1024:
            raise ValidationException("Image size must be less than 10MB")
        
        # Step 1: Extract text using OCR
        ocr_service = OCRService()
        ocr_result = await ocr_service.extract_text_from_image(image_bytes)
        
        if not ocr_result.get('success'):
            raise HTTPException(status_code=500, detail=f"OCR failed: {ocr_result.get('error', 'Unknown error')}")
        
        # Fetch user categories to aid AI parsing
        categories = await CategoryService.get_categories(user_id=UUID(current_user["user_id"]))
        valid_categories = [cat["name"] for cat in categories]
        
        # Step 2: Parse extracted text with AI
        ai_service = AIService()
        parsed_data = await ai_service.parse_bill_data(
            ocr_text=ocr_result.get('raw_text', ''),
            text_lines=ocr_result.get('text_lines', []),
            valid_categories=valid_categories
        )
        
        # Step 3: Return parsed data for user confirmation
        response_data = {
            "merchant": parsed_data.get('merchant'),
            "amount": parsed_data.get('amount'),
            "date": parsed_data.get('date'),
            "category": parsed_data.get('category'),
            "confidence": parsed_data.get('confidence', 0.0),
            "line_items": parsed_data.get('line_items', []),
            "ocr_text": ocr_result.get('raw_text', ''),
        }
        
        return {
            "success": True,
            "data": response_data
        }
        
    except ValidationException:
        raise  # Already an HTTPException with proper status & detail
    except Exception as e:
        logger.exception(f"Receipt scanning failed: {e}")
        raise HTTPException(status_code=500, detail=f"Scanning failed: {str(e)}")
