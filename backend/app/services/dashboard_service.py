from app.core.supabase_client import supabase
from app.core.exceptions import ValidationException
from uuid import UUID
from datetime import datetime, timedelta
from typing import List


class DashboardService:
    @staticmethod
    async def get_dashboard_summary(user_id: UUID) -> dict:
        """Get dashboard summary for the current month."""
        try:
            # Get current month's start and end dates
            now = datetime.now()
            start_of_month = now.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
            
            # Fetch expenses for current month
            result = supabase.table("expenses").select("*").eq("user_id", str(user_id)).gte("date", str(start_of_month)).execute()
            expenses = result.data
            
            # Calculate metrics
            monthly_total = sum(expense["amount"] for expense in expenses)
            expense_count = len(expenses)
            daily_average = monthly_total / now.day if now.day > 0 else 0
            
            # Get top category
            category_totals = {}
            for expense in expenses:
                cat_id = str(expense.get("category_id", "unknown"))
                category_totals[cat_id] = category_totals.get(cat_id, 0) + expense["amount"]
            
            top_category_id = max(category_totals, key=category_totals.get) if category_totals else None
            
            # Get category name if exists
            top_category_name = None
            if top_category_id:
                cat_result = supabase.table("categories").select("name").eq("id", top_category_id).execute()
                if cat_result.data:
                    top_category_name = cat_result.data[0]["name"]
            
            return {
                "monthly_total": monthly_total,
                "top_category": top_category_name,
                "daily_average": daily_average,
                "expense_count": expense_count
            }
            
        except Exception as e:
            raise ValidationException(f"Failed to fetch dashboard summary: {str(e)}")
    
    @staticmethod
    async def get_category_breakdown(user_id: UUID, month: int = None, year: int = None) -> List[dict]:
        """Get expense breakdown by category."""
        try:
            if month is None or year is None:
                now = datetime.now()
                month = now.month
                year = now.year
            
            # Get first and last day of the month
            start_date = datetime(year, month, 1)
            if month == 12:
                end_date = datetime(year + 1, 1, 1) - timedelta(days=1)
            else:
                end_date = datetime(year, month + 1, 1) - timedelta(days=1)
            
            # Fetch expenses with category info
            result = supabase.table("expenses").select("""
                amount,
                categories (
                    name,
                    color
                )
            """).eq("user_id", str(user_id)).gte("date", str(start_date)).lte("date", str(end_date)).execute()
            
            expenses = result.data
            
            # Group by category
            category_totals = {}
            for expense in expenses:
                cat_data = expense.get("categories", {})
                cat_name = cat_data.get("name", "Uncategorized")
                cat_color = cat_data.get("color", "#9CA3AF")
                
                if cat_name not in category_totals:
                    category_totals[cat_name] = {
                        "name": cat_name,
                        "color": cat_color,
                        "total": 0
                    }
                
                category_totals[cat_name]["total"] += expense["amount"]
            
            return list(category_totals.values())
            
        except Exception as e:
            raise ValidationException(f"Failed to fetch category breakdown: {str(e)}")
    
    @staticmethod
    async def get_monthly_trend(user_id: UUID, months: int = 6) -> List[dict]:
        """Get monthly spending trend for the last N months."""
        try:
            now = datetime.now()
            trends = []
            
            for i in range(months - 1, -1, -1):
                # Calculate month
                month_offset = now.month - i
                year = now.year
                if month_offset <= 0:
                    month_offset += 12
                    year -= 1
                
                # Get first and last day of the month
                start_date = datetime(year, month_offset, 1)
                if month_offset == 12:
                    end_date = datetime(year + 1, 1, 1) - timedelta(days=1)
                else:
                    end_date = datetime(year, month_offset + 1, 1) - timedelta(days=1)
                
                # Fetch total for the month
                result = supabase.table("expenses").select("amount").eq("user_id", str(user_id)).gte("date", str(start_date)).lte("date", str(end_date)).execute()
                
                total = sum(expense["amount"] for expense in result.data)
                
                trends.append({
                    "month": f"{year}-{month_offset:02d}",
                    "total": total
                })
            
            return trends
            
        except Exception as e:
            raise ValidationException(f"Failed to fetch monthly trend: {str(e)}")
