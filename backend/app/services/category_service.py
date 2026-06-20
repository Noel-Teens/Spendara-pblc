from app.core.supabase_client import supabase
from app.core.exceptions import NotFoundException, ValidationException
from uuid import UUID
import logging

logger = logging.getLogger(__name__)


class CategoryService:
    @staticmethod
    async def get_categories(user_id: UUID) -> list:
        """Get all categories for a user (including default categories).
        
        Deduplicates categories by name, preferring user-defined categories 
        over global defaults if names collide.
        """
        try:
            # Get user-specific categories
            user_cats = supabase.table("categories").select("*").eq("user_id", str(user_id)).execute()
            # Get global default categories (user_id is NULL, is_default is TRUE)
            default_cats = supabase.table("categories").select("*").eq("is_default", True).is_("user_id", "null").execute()
            
            # Combine and deduplicate by name
            # Process user categories first so they take precedence in our map
            name_to_cat = {}
            for cat in user_cats.data:
                name = cat["name"]
                if name not in name_to_cat:
                    name_to_cat[name] = cat
            
            # Add defaults only if the name isn't already taken by a user category
            for cat in default_cats.data:
                name = cat["name"]
                if name not in name_to_cat:
                    name_to_cat[name] = cat
            
            return list(name_to_cat.values())
        except Exception as e:
            raise ValidationException(f"Failed to fetch categories: {str(e)}")

    @staticmethod
    async def create_category(user_id: UUID, name: str, color: str) -> dict:
        """Create a new category."""
        try:
            category_data = {
                "user_id": str(user_id),
                "name": name,
                "color": color
            }

            result = supabase.table("categories").insert(category_data).execute()
            logger.info("Category created: %s for user %s", name, user_id)
            return result.data[0]
        except Exception as e:
            raise ValidationException(f"Failed to create category: {str(e)}")

    @staticmethod
    async def update_category(category_id: UUID, user_id: UUID, update_data: dict) -> dict:
        """Update a category."""
        try:
            existing = supabase.table("categories").select("*").eq("id", str(category_id)).eq("user_id", str(user_id)).execute()

            if not existing.data:
                raise NotFoundException("Category not found")

            result = supabase.table("categories").update(update_data).eq("id", str(category_id)).execute()
            return result.data[0]
        except NotFoundException:
            raise
        except Exception as e:
            raise ValidationException(f"Failed to update category: {str(e)}")

    @staticmethod
    async def delete_category(category_id: UUID, user_id: UUID) -> bool:
        """Delete a category.

        Before deleting, reassigns all expenses that used this category to the
        default "Other" category (edge_cases.md §4.2).
        """
        try:
            # Check if category exists and belongs to user
            existing = supabase.table("categories").select("*").eq("id", str(category_id)).eq("user_id", str(user_id)).execute()

            if not existing.data:
                raise NotFoundException("Category not found")

            # Find the default "Other" category to reassign expenses
            other_cat = (
                supabase.table("categories")
                .select("id")
                .eq("name", "Other")
                .eq("is_default", True)
                .is_("user_id", "null")
                .execute()
            )

            if other_cat.data:
                other_id = other_cat.data[0]["id"]
                # Reassign all expenses from deleted category → "Other"
                supabase.table("expenses").update(
                    {"category_id": other_id}
                ).eq("category_id", str(category_id)).eq("user_id", str(user_id)).execute()
                logger.info("Reassigned expenses from category %s to 'Other'", category_id)

            supabase.table("categories").delete().eq("id", str(category_id)).execute()
            logger.info("Category %s deleted by user %s", category_id, user_id)
            return True
        except NotFoundException:
            raise
        except Exception as e:
            logger.exception("Failed to delete category %s", category_id)
            raise ValidationException(f"Failed to delete category: {str(e)}")

