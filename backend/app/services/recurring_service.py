from app.core.supabase_client import supabase
from app.core.exceptions import NotFoundException, ValidationException
from uuid import UUID
from datetime import datetime
import logging

logger = logging.getLogger(__name__)

class RecurringService:
    @staticmethod
    async def create_rule(user_id: UUID, rule_data: dict) -> dict:
        try:
            # ensure date is string if it's a date object
            if "next_due_date" in rule_data and hasattr(rule_data["next_due_date"], "isoformat"):
                rule_data["next_due_date"] = rule_data["next_due_date"].isoformat()
            
            # format category_id if present
            if "category_id" in rule_data and rule_data["category_id"]:
                rule_data["category_id"] = str(rule_data["category_id"])

            rule_with_user = {**rule_data, "user_id": str(user_id)}
            result = supabase.table("recurring_expenses").insert(rule_with_user).execute()
            return result.data[0]
        except Exception as e:
            raise ValidationException(f"Failed to create recurring rule: {str(e)}")

    @staticmethod
    async def get_rules(user_id: UUID) -> list:
        try:
            result = supabase.table("recurring_expenses").select("*").eq("user_id", str(user_id)).execute()
            return result.data
        except Exception as e:
            logger.exception("Failed to fetch recurring rules for user %s", user_id)
            raise ValidationException(f"Failed to fetch recurring rules: {str(e)}")
            
    @staticmethod
    async def delete_rule(rule_id: UUID, user_id: UUID) -> bool:
        try:
            supabase.table("recurring_expenses").delete().eq("id", str(rule_id)).eq("user_id", str(user_id)).execute()
            return True
        except Exception as e:
            raise ValidationException(f"Failed to delete recurring rule: {str(e)}")

    @staticmethod
    async def sync_user_rules(user_id: UUID):
        try:
            from dateutil.relativedelta import relativedelta
            from datetime import date
            
            today = date.today()
            
            # Fetch active rules for user where next_due_date <= today
            result = supabase.table("recurring_expenses").select("*").eq("user_id", str(user_id)).eq("active", True).lte("next_due_date", today.isoformat()).execute()
            
            rules = result.data
            if not rules:
                return {"synced": 0}
                
            synced_count = 0
            
            for rule in rules:
                current_due_date = date.fromisoformat(rule["next_due_date"])
                
                # Loop to catch up if multiple intervals have passed
                while current_due_date <= today:
                    # 1. Action (Log Expense OR Notify)
                    if rule["auto_log_expense"] and not rule["is_variable_amount"]:
                        expense_data = {
                            "user_id": str(user_id),
                            "category_id": rule.get("category_id"),
                            "amount": rule["amount"],
                            "merchant": rule["merchant"],
                            "date": current_due_date.isoformat(),
                            "notes": f"Auto-generated recurring expense"
                        }
                        supabase.table("expenses").insert(expense_data).execute()
                    else:
                        notification_data = {
                            "user_id": str(user_id),
                            "title": "Variable Bill Due",
                            "message": f"Your bill for {rule['merchant']} is due for manual entry.",
                            "type": "bill_reminder"
                        }
                        supabase.table("notifications").insert(notification_data).execute()
                    
                    # 2. Advance date
                    interval_val = rule.get("interval_value", 1)
                    interval_unit = rule.get("interval_unit", "months")
                    freq = rule.get("frequency", "monthly")
                    
                    if freq == 'daily':
                        current_due_date += relativedelta(days=1)
                    elif freq == 'weekly':
                        current_due_date += relativedelta(weeks=1)
                    elif freq == 'monthly':
                        current_due_date += relativedelta(months=1)
                    elif freq == 'yearly':
                        current_due_date += relativedelta(years=1)
                    elif freq == 'custom':
                        if interval_unit == 'days':
                            current_due_date += relativedelta(days=interval_val)
                        elif interval_unit == 'weeks':
                            current_due_date += relativedelta(weeks=interval_val)
                        elif interval_unit == 'months':
                            current_due_date += relativedelta(months=interval_val)
                        elif interval_unit == 'years':
                            current_due_date += relativedelta(years=interval_val)
                        else:
                            current_due_date += relativedelta(months=1)
                    else:
                        current_due_date += relativedelta(months=1)
                        
                    synced_count += 1
                
                # 3. Update the rule's next_due_date in DB
                supabase.table("recurring_expenses").update({
                    "next_due_date": current_due_date.isoformat()
                }).eq("id", rule["id"]).execute()
                
            return {"synced": synced_count}
        except Exception as e:
            logger.exception("Failed to sync recurring rules for user %s", user_id)
            raise ValidationException(f"Failed to sync recurring rules: {str(e)}")
