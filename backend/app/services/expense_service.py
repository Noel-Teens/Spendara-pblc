from app.core.supabase_client import supabase
from app.core.exceptions import NotFoundException, ValidationException
from uuid import UUID
import logging

logger = logging.getLogger(__name__)


class ExpenseService:
    @staticmethod
    async def create_expense(user_id: UUID, expense_data: dict) -> dict:
        """Create a new expense."""
        try:
            expense_with_user = {**expense_data, "user_id": str(user_id)}
            result = supabase.table("expenses").insert(expense_with_user).execute()
            
            return result.data[0]
        except Exception as e:
            raise ValidationException(f"Failed to create expense: {str(e)}")
    
    @staticmethod
    async def get_expenses(
        user_id: UUID,
        filters: dict = None,
        limit: int = 50,
        offset: int = 0,
    ) -> list:
        """Get expenses for a user with optional filters and pagination."""
        try:
            query = supabase.table("expenses").select("*").eq("user_id", str(user_id))

            if filters:
                if filters.get("category_id"):
                    query = query.eq("category_id", str(filters["category_id"]))
                if filters.get("start_date"):
                    query = query.gte("date", filters["start_date"])
                if filters.get("end_date"):
                    query = query.lte("date", filters["end_date"])
                if filters.get("q"):
                    q = filters["q"].replace(",", " ")
                    or_cond = f"merchant.ilike.%{q}%,notes.ilike.%{q}%"
                    try:
                        amount_val = float(q)
                        or_cond += f",amount.eq.{amount_val}"
                    except ValueError:
                        pass
                    import re
                    if re.match(r'^\d{4}-\d{2}-\d{2}$', q):
                        or_cond += f",date.eq.{q}"
                    query = query.or_(or_cond)

            # Pagination
            query = query.order("date", desc=True).range(offset, offset + limit - 1)

            result = query.execute()
            return result.data
        except Exception as e:
            logger.exception("Failed to fetch expenses for user %s", user_id)
            raise ValidationException(f"Failed to fetch expenses: {str(e)}")
    
    @staticmethod
    async def get_expense_by_id(expense_id: UUID, user_id: UUID) -> dict:
        """Get a specific expense by ID."""
        try:
            result = supabase.table("expenses").select("*").eq("id", str(expense_id)).eq("user_id", str(user_id)).execute()
            
            if not result.data:
                raise NotFoundException("Expense not found")
            
            return result.data[0]
        except NotFoundException:
            raise
        except Exception as e:
            raise ValidationException(f"Failed to fetch expense: {str(e)}")
    
    @staticmethod
    async def update_expense(expense_id: UUID, user_id: UUID, update_data: dict) -> dict:
        """Update an expense."""
        try:
            # Check if expense exists and belongs to user
            existing = await ExpenseService.get_expense_by_id(expense_id, user_id)
            
            # Update
            result = supabase.table("expenses").update(update_data).eq("id", str(expense_id)).execute()
            
            return result.data[0]
        except NotFoundException:
            raise
        except Exception as e:
            raise ValidationException(f"Failed to update expense: {str(e)}")
    
    @staticmethod
    async def delete_expense(expense_id: UUID, user_id: UUID) -> bool:
        """Delete an expense."""
        try:
            # Check if expense exists and belongs to user
            existing = await ExpenseService.get_expense_by_id(expense_id, user_id)
            
            # Delete
            supabase.table("expenses").delete().eq("id", str(expense_id)).execute()
            return True
        except NotFoundException:
            raise
        except Exception as e:
            raise ValidationException(f"Failed to delete expense: {str(e)}")
