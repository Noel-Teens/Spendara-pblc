"""
AI Service for Spendara
Handles: receipt parsing, spending insights, chat assistant, budget recommendations.
Uses Groq with Llama 3.3 70B for intelligent text analysis.

SECURITY:
  - Never queries the `users` table (contains password_hash).
  - Only selects safe columns from `expenses`: amount, merchant, date, category_id.
  - Never sends user_id, email, password_hash, or API keys to the LLM.
  - All expense data is scoped to the authenticated user_id passed from route handlers.
"""
import asyncio
import logging
import json
from typing import Dict, Optional, List
from datetime import datetime, timedelta
from uuid import UUID
from app.core.config import settings
from app.core.supabase_client import supabase

logger = logging.getLogger(__name__)


class AIService:
    """Service for AI-powered features using Groq + Llama 3.3"""
    
    _instance = None
    _client = None
    _async_client = None
    # In-memory insights cache: { user_id_str: { "insights": [...], "generated_at": datetime } }
    _insights_cache: Dict[str, dict] = {}
    
    def __new__(cls):
        if cls._instance is None:
            cls._instance = super(AIService, cls).__new__(cls)
        return cls._instance
    
    def _initialize_client(self):
        """Lazy initialization of Groq clients.
        
        Does NOT raise on failure — caller should check self._client after calling.
        """
        if self._client is not None:
            return  # Already initialized

        if not settings.GROQ_API_KEY:
            logger.warning("GROQ_API_KEY not configured — AI features will use fallback mode")
            return

        try:
            from groq import Groq, AsyncGroq
            self._client = Groq(
                api_key=settings.GROQ_API_KEY,
                timeout=30.0,
            )
            self._async_client = AsyncGroq(
                api_key=settings.GROQ_API_KEY,
                timeout=30.0,
            )
            logger.info("Groq AI clients initialized successfully with Llama 3.3")
        except Exception as e:
            logger.error(f"Failed to initialize Groq AI: {e}")
            # Don't raise — let the caller fall back to regex parsing

    # ─── Generic LLM Call ─────────────────────────────────────────────

    def _sync_llm_call(
        self,
        system_prompt: str,
        user_prompt: str,
        temperature: float = 0.3,
        max_tokens: int = 1024,
    ) -> str:
        """Synchronous Groq API call. Returns raw response text."""
        response = self._client.chat.completions.create(
            model=settings.GROQ_MODEL,
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt},
            ],
            temperature=temperature,
            max_tokens=max_tokens,
        )
        return response.choices[0].message.content.strip()

    def _sync_llm_chat(
        self,
        messages: List[dict],
        temperature: float = 0.4,
        max_tokens: int = 1024,
    ) -> str:
        """Synchronous Groq API call with full message history."""
        response = self._client.chat.completions.create(
            model=settings.GROQ_MODEL,
            messages=messages,
            temperature=temperature,
            max_tokens=max_tokens,
        )
        return response.choices[0].message.content.strip()

    async def _async_llm_call(
        self,
        system_prompt: str,
        user_prompt: str,
        temperature: float = 0.3,
        max_tokens: int = 1024,
    ) -> str:
        """Async wrapper around the synchronous Groq SDK."""
        loop = asyncio.get_event_loop()
        return await loop.run_in_executor(
            None,
            self._sync_llm_call,
            system_prompt,
            user_prompt,
            temperature,
            max_tokens,
        )

    async def _async_llm_chat(
        self,
        messages: List[dict],
        temperature: float = 0.4,
        max_tokens: int = 1024,
    ) -> str:
        """Async wrapper for multi-message conversation."""
        loop = asyncio.get_event_loop()
        return await loop.run_in_executor(
            None,
            self._sync_llm_chat,
            messages,
            temperature,
            max_tokens,
        )

    # ─── Safe Expense Context Builder ─────────────────────────────────
    # SECURITY: Only selects safe columns. Never queries the `users` table.

    async def _build_safe_expense_context(
        self, user_id: UUID, months: int = 3
    ) -> str:
        """
        Build a sanitized expense summary for LLM context.
        
        SECURITY:
          - Only queries `expenses` table with explicit column selection.
          - Joins `categories` for names only.
          - Never includes user_id, email, password_hash, or any PII.
        
        Returns a text summary suitable for LLM prompts.
        """
        now = datetime.now()
        start_date = now - timedelta(days=months * 30)

        # Explicit column selection — NEVER SELECT *
        result = supabase.table("expenses").select(
            "amount, merchant, date, category_id, categories(name)"
        ).eq(
            "user_id", str(user_id)
        ).gte(
            "date", start_date.strftime("%Y-%m-%d")
        ).order(
            "date", desc=True
        ).limit(500).execute()

        expenses = result.data
        if not expenses:
            return "No expenses recorded in the selected period."

        # Aggregate by category
        category_totals: Dict[str, float] = {}
        category_counts: Dict[str, int] = {}
        monthly_totals: Dict[str, float] = {}
        total_amount = 0.0

        for exp in expenses:
            cat_name = (exp.get("categories") or {}).get("name", "Uncategorized")
            amount = float(exp.get("amount", 0))
            date_str = exp.get("date", "")
            month_key = date_str[:7] if date_str else "unknown"

            category_totals[cat_name] = category_totals.get(cat_name, 0) + amount
            category_counts[cat_name] = category_counts.get(cat_name, 0) + 1
            monthly_totals[month_key] = monthly_totals.get(month_key, 0) + amount
            total_amount += amount

        # Build text summary (no PII)
        lines = [
            f"Period: Last {months} months (from {start_date.strftime('%Y-%m-%d')} to {now.strftime('%Y-%m-%d')})",
            f"Total Expenses: {len(expenses)} transactions, ₹{total_amount:,.2f}",
            "",
            "Category Breakdown:",
        ]
        for cat, total in sorted(category_totals.items(), key=lambda x: x[1], reverse=True):
            pct = (total / total_amount * 100) if total_amount > 0 else 0
            lines.append(f"  - {cat}: ₹{total:,.2f} ({pct:.1f}%) — {category_counts[cat]} transactions")

        lines.append("")
        lines.append("Monthly Totals:")
        for month, total in sorted(monthly_totals.items()):
            lines.append(f"  - {month}: ₹{total:,.2f}")

        # Include recent transactions (last 10) for specificity
        lines.append("")
        lines.append("Recent Transactions (last 10):")
        for exp in expenses[:10]:
            cat_name = (exp.get("categories") or {}).get("name", "Uncategorized")
            lines.append(
                f"  - {exp.get('date', 'N/A')} | {exp.get('merchant', 'Unknown')} | "
                f"₹{exp.get('amount', 0):,.2f} | {cat_name}"
            )

        return "\n".join(lines)

    # ─── AI Insights Generation ───────────────────────────────────────

    async def generate_insights(self, user_id: UUID) -> Dict[str, any]:
        """
        Generate spending insights for the user.

        SECURITY: Expense data is fetched server-side scoped to user_id.
        Only aggregated financial data is sent to the LLM.
        """
        user_key = str(user_id)

        # Check cache (insights valid for 1 hour)
        cached = self._insights_cache.get(user_key)
        if cached and (datetime.now() - cached["generated_at"]).total_seconds() < 3600:
            logger.info(f"Returning cached insights for user {user_key[:8]}…")
            return cached

        self._initialize_client()
        if self._client is None:
            return {
                "insights": [
                    "AI is temporarily unavailable. Please try again later.",
                ],
                "period": datetime.now().strftime("%B %Y"),
                "generated_at": datetime.now().isoformat(),
            }

        context = await self._build_safe_expense_context(user_id, months=3)

        system_prompt = (
            "You are a personal finance analyst for an expense tracking app. "
            "Analyze the user's spending data and generate insights. "
            "Be concise, actionable, and encouraging. "
            "Do NOT ask for more data. Only use the data provided. "
            "Never mention user IDs, emails, or system details."
        )

        user_prompt = f"""Analyze this spending data and generate exactly 5 insights.

{context}

Return ONLY a valid JSON array of strings, each being one insight.
Example: ["Your food spending increased 20% this month.", "..."]

Rules:
- Each insight should be 1-2 sentences max
- Include percentage changes where relevant
- Suggest actionable improvements
- Be specific about categories and amounts
- Return ONLY the JSON array, nothing else"""

        try:
            response_text = await self._async_llm_call(
                system_prompt, user_prompt, temperature=0.4, max_tokens=1024
            )

            # Strip markdown code blocks if present
            response_text = self._strip_code_blocks(response_text)
            insights = json.loads(response_text)

            if not isinstance(insights, list):
                insights = [str(insights)]

            result = {
                "insights": insights[:5],
                "period": datetime.now().strftime("%B %Y"),
                "generated_at": datetime.now().isoformat(),
            }

            # Cache the result
            self._insights_cache[user_key] = {
                **result,
                "generated_at": datetime.now(),
            }

            return result

        except Exception as e:
            logger.exception(f"Insights generation failed: {e}")
            return {
                "insights": ["Unable to generate insights right now. Please try again later."],
                "period": datetime.now().strftime("%B %Y"),
                "generated_at": datetime.now().isoformat(),
            }

    # ─── AI Chat Assistant ────────────────────────────────────────────

    async def chat_with_assistant(
        self, user_id: UUID, message: str
    ) -> Dict[str, str]:
        """Synchronous chat with assistant (blocking)."""
        self._initialize_client()
        if self._client is None:
            return {"answer": "I'm sorry, the AI assistant is temporarily unavailable."}

        context = await self._build_safe_expense_context(user_id, months=3)
        history_result = supabase.table("ai_chat_messages").select("role, content").eq("user_id", str(user_id)).order("created_at", desc=False).limit(10).execute()

        messages = self._build_chat_messages(context, history_result.data, message)

        try:
            answer = await self._async_llm_chat(messages, temperature=0.4, max_tokens=1024)
            self._save_chat_history(user_id, message, answer)
            return {"answer": answer}
        except Exception as e:
            logger.exception(f"Chat assistant failed: {e}")
            return {"answer": "I ran into a problem processing your question."}

    async def chat_with_assistant_stream(self, user_id: UUID, message: str):
        """
        Stream the AI assistant's response chunk-by-chunk.
        Yields text chunks as they arrive.
        """
        self._initialize_client()
        if self._async_client is None:
            yield "I'm sorry, the AI assistant is currently offline."
            return

        context = await self._build_safe_expense_context(user_id, months=3)
        history_result = supabase.table("ai_chat_messages").select("role, content").eq("user_id", str(user_id)).order("created_at", desc=False).limit(10).execute()

        messages = self._build_chat_messages(context, history_result.data, message)

        try:
            stream = await self._async_client.chat.completions.create(
                model=settings.GROQ_MODEL,
                messages=messages,
                temperature=0.4,
                max_tokens=1024,
                stream=True,
            )

            full_answer = ""
            async for chunk in stream:
                content = chunk.choices[0].delta.content or ""
                if content:
                    full_answer += content
                    yield content

            # Persistence (Background insertion)
            self._save_chat_history(user_id, message, full_answer)

        except Exception as e:
            logger.exception(f"Streaming chat failed: {e}")
            yield " [Error: Connection interrupted. Please try again.]"

    def _build_chat_messages(self, context: str, history: List[dict], user_message: str) -> List[dict]:
        """Helper to build a unified message history for Groq."""
        messages = [{
            "role": "system",
            "content": (
                "You are Spendara AI, a friendly and helpful personal finance assistant. "
                f"USER'S EXPENSE DATA:\n{context}"
            ),
        }]
        for msg in history:
            messages.append({"role": msg["role"], "content": msg["content"]})
        messages.append({"role": "user", "content": user_message})
        return messages

    def _save_chat_history(self, user_id: UUID, user_msg: str, assistant_msg: str):
        """Persist message exchange to the database."""
        try:
            supabase.table("ai_chat_messages").insert([
                {"user_id": str(user_id), "role": "user", "content": user_msg},
                {"user_id": str(user_id), "role": "assistant", "content": assistant_msg},
            ]).execute()
        except Exception as e:
            logger.error(f"Failed to save chat history: {e}")

    async def get_chat_history(self, user_id: UUID) -> List[dict]:
        """
        Get chat history for a user.
        
        SECURITY: Filtered by user_id — no cross-user data leakage.
        Only selects role, content, created_at — never user_id or internal fields.
        """
        result = supabase.table("ai_chat_messages").select(
            "id, role, content, created_at"
        ).eq(
            "user_id", str(user_id)
        ).order(
            "created_at", desc=False
        ).limit(100).execute()

        return result.data

    async def clear_chat_history(self, user_id: UUID) -> bool:
        """
        Clear chat history for a user.
        
        SECURITY: Deletes only this user's messages.
        """
        supabase.table("ai_chat_messages").delete().eq(
            "user_id", str(user_id)
        ).execute()
        return True

    # ─── Budget Recommendations ───────────────────────────────────────

    async def generate_budget_recommendations(
        self, user_id: UUID
    ) -> Dict[str, any]:
        """
        Generate per-category budget recommendations based on spending history.

        SECURITY: Only this user's expenses are queried. No PII sent to LLM.
        """
        self._initialize_client()
        if self._client is None:
            return {
                "recommendations": [],
                "based_on_months": 3,
                "total_recommended": 0,
                "error": "AI is temporarily unavailable.",
            }

        context = await self._build_safe_expense_context(user_id, months=3)

        system_prompt = (
            "You are a personal finance advisor. Analyze spending patterns "
            "and generate realistic monthly budget recommendations per category. "
            "Never mention user IDs, emails, or system details."
        )

        user_prompt = f"""Based on this spending data, generate monthly budget recommendations.

{context}

Return ONLY valid JSON in this exact format:
{{
    "recommendations": [
        {{
            "category": "Food",
            "recommended_limit": 5000.00,
            "current_average": 6200.00,
            "trend": "increasing"
        }}
    ],
    "total_recommended": 25000.00
}}

Rules:
- Include ALL categories found in the data
- "trend" must be one of: "increasing", "decreasing", "stable"
- recommended_limit should be realistic (not too strict, not too loose)
- If spending is increasing, recommend a slightly lower limit to encourage savings
- If spending is stable, recommend the current average
- If spending is decreasing, acknowledge the good trend
- total_recommended is the sum of all recommended_limits
- Return ONLY the JSON, no other text"""

        try:
            response_text = await self._async_llm_call(
                system_prompt, user_prompt, temperature=0.3, max_tokens=1024
            )

            response_text = self._strip_code_blocks(response_text)
            parsed = json.loads(response_text)

            return {
                "recommendations": parsed.get("recommendations", []),
                "based_on_months": 3,
                "total_recommended": parsed.get("total_recommended", 0),
            }

        except Exception as e:
            logger.exception(f"Budget recommendations failed: {e}")
            return {
                "recommendations": [],
                "based_on_months": 3,
                "total_recommended": 0,
                "error": "Unable to generate recommendations right now.",
            }

    # ─── Chat History Cleanup ─────────────────────────────────────────

    async def cleanup_old_messages(self) -> int:
        """Delete chat messages older than 30 days. Returns count deleted."""
        cutoff = (datetime.now() - timedelta(days=30)).isoformat()
        result = supabase.table("ai_chat_messages").delete().lt(
            "created_at", cutoff
        ).execute()
        count = len(result.data) if result.data else 0
        logger.info(f"Cleaned up {count} old chat messages")
        return count

    # ─── Bill Parsing (existing) ──────────────────────────────────────
    
    def _sync_parse(self, ocr_text: str, valid_categories: Optional[List[str]] = None) -> Dict[str, any]:
        """Synchronous Groq API call (runs in thread pool to avoid blocking)."""
        categories_str = "one of: Groceries, Food, Transport, Shopping, Utilities, Medical, Entertainment, Other"
        if valid_categories:
            categories_str = f"one of: {', '.join(valid_categories)}"

        # Construct prompt for Llama 3.3 with STRONG emphasis on TOTAL amount
        prompt = f"""You are an expert receipt parser. Extract the following information from this receipt text:

RECEIPT TEXT:
{ocr_text}

Extract and return ONLY valid JSON in this exact format:
{{
    "merchant": "store/restaurant name",
    "amount": 99.99,
    "date": "YYYY-MM-DD",
    "category": "{categories_str}",
    "confidence": 0.95,
    "line_items": [
        {{"name": "item name", "price": 9.99}},
        ...
    ]
}}

⚠️ CRITICAL RULES - FOLLOW EXACTLY:

1. 💰 AMOUNT EXTRACTION (MOST IMPORTANT):
   - ALWAYS extract the GRAND TOTAL / FINAL TOTAL / TOTAL amount
   - NEVER use SUBTOTAL or sub-total
   - Look for these keywords in PRIORITY order:
     * "Grand Total" or "Grand total" → HIGHEST PRIORITY
     * "Total" or "TOTAL" → HIGH PRIORITY  
     * "Amount Due" or "Amount due"
     * "Balance Due" or "Balance due"
   - The TOTAL always INCLUDES tax/service charges
   - SUBTOTAL is BEFORE tax - DO NOT USE IT
   
   EXAMPLE SCENARIO:
   Text shows:
     Subtotal: 3000
     Tax: 150
     Total: 3150
   CORRECT answer: "amount": 3150
   WRONG answer: "amount": 3000

2. 🏷️ CATEGORY CLASSIFICATION:
   - Restaurant / Hotel dining / Food delivery → "Food"
   - Grocery store / Supermarket → "Groceries"
   - Taxi / Uber / Fuel → "Transport"
   - Pharmacy / Hospital → "Medical"

3. CONFIDENCE SCORE:
   - Clear printed receipt with all fields visible → 0.85-0.95
   - Good quality but some fields unclear → 0.70-0.84
   - Poor quality or missing fields → 0.40-0.69
   - Very poor quality / mostly unreadable → 0.20-0.39

4. Date must be in YYYY-MM-DD format
5. Return ONLY the JSON, no other text
"""
        
        response = self._client.chat.completions.create(
            model=settings.GROQ_MODEL,
            messages=[
                {
                    "role": "system",
                    "content": "You are an expert receipt parser. You extract structured data from receipt text and return ONLY valid JSON."
                },
                {
                    "role": "user",
                    "content": prompt
                }
            ],
            temperature=0.1,
            max_tokens=1024,
        )
        
        return response

    async def parse_bill_data(self, ocr_text: str, text_lines: List[str], valid_categories: Optional[List[str]] = None) -> Dict[str, any]:
        """
        Parse OCR text to extract structured bill/receipt data
        
        Args:
            ocr_text: Raw OCR extracted text
            text_lines: Individual text lines from OCR
            valid_categories: Optional list of valid category names

            
        Returns:
            Dict containing:
                - merchant: Store/restaurant name
                - amount: Total amount
                - date: Transaction date
                - category: Suggested expense category
                - confidence: Overall confidence score (0-1)
                - line_items: Optional list of items purchased
        """
        try:
            self._initialize_client()
            
            # If client unavailable, use basic fallback parsing
            if self._client is None:
                logger.info("Groq client unavailable — using fallback parser")
                return self._fallback_parse(ocr_text, text_lines, valid_categories)
            
            # Run sync Groq API call in a thread pool so we don't block the
            # async event loop (the Groq SDK is synchronous).
            loop = asyncio.get_event_loop()
            response = await loop.run_in_executor(
                None, self._sync_parse, ocr_text, valid_categories
            )
            
            # Parse JSON response
            response_text = response.choices[0].message.content.strip()
            
            # Remove markdown code blocks if present
            response_text = self._strip_code_blocks(response_text)
            
            parsed_data = json.loads(response_text)
            
            # Log raw AI response for debugging
            logger.info(f"Raw AI response: {parsed_data}")
            
            # Validate and clean data
            result = {
                'success': True,
                'merchant': parsed_data.get('merchant'),
                'amount': float(parsed_data.get('amount', 0)) if parsed_data.get('amount') else None,
                'date': self._validate_date(parsed_data.get('date')),
                'category': parsed_data.get('category'),
                'confidence': min(1.0, max(0.0, float(parsed_data.get('confidence', 0.5)))),  # Clamp between 0-1
                'line_items': parsed_data.get('line_items', [])
            }
            
            logger.info(f"AI parsing successful - Merchant: {result['merchant']}, Amount: {result['amount']}, Confidence: {result['confidence']}")
            return result
            
        except json.JSONDecodeError as e:
            logger.error(f"AI returned invalid JSON: {e}")
            return self._fallback_parse(ocr_text, text_lines, valid_categories)
        except Exception as e:
            logger.exception(f"AI parsing failed: {e}")
            # Fallback to basic parsing
            return self._fallback_parse(ocr_text, text_lines, valid_categories)

    # ─── Helpers ──────────────────────────────────────────────────────

    @staticmethod
    def _strip_code_blocks(text: str) -> str:
        """Remove markdown code-fence wrappers (```json ... ```)."""
        if text.startswith('```'):
            lines = text.split('\n')
            inner = []
            for line in lines[1:]:
                if line.strip() == '```':
                    break
                inner.append(line)
            return '\n'.join(inner)
        return text
    
    def _fallback_parse(self, ocr_text: str, text_lines: List[str], valid_categories: Optional[List[str]] = None) -> Dict[str, any]:
        """
        Basic regex-based parsing when AI is unavailable
        """
        import re
        
        result = {
            'success': True,
            'merchant': None,
            'amount': None,
            'date': None,
            'category': 'Other',
            'confidence': 0.3,
            'line_items': []
        }
        
        # Try to extract amount - PRIORITY: Grand Total > Total > Amount Due (NEVER subtotal)
        # Add more aggressive patterns to catch total amounts
        amount_patterns = [
            r'grand\s*total[:\s]*₹?\$?([\d,]+\.?\d*)',
            r'total[:\s]*₹?\$?([\d,]+\.?\d*)',
            r'amount\s*due[:\s]*₹?\$?([\d,]+\.?\d*)',
            r'balance\s*due[:\s]*₹?\$?([\d,]+\.?\d*)',
            r'net\s*payable[:\s]*₹?\$?([\d,]+\.?\d*)',
            r'to\s*pay[:\s]*₹?\$?([\d,]+\.?\d*)',
            r'cash\s*received[:\s]*₹?\$?([\d,]+\.?\d*)',
            r'change\s*due[:\s]*₹?\$?([\d,]+\.?\d*)',
            r'[₹\$]([\d,]+\.?\d*)\s*(?:only)?',
        ]
        
        # First pass: look for explicit total indicators
        total_amount = None
        for pattern in amount_patterns:
            match = re.search(pattern, ocr_text, re.IGNORECASE)
            if match:
                try:
                    amount_str = match.group(1).replace(',', '')
                    total_amount = float(amount_str)
                    # If it's grand total, use immediately (highest priority)
                    if 'grand' in pattern.lower():
                        result['amount'] = total_amount
                        break
                except (ValueError, IndexError):
                    pass
        
        # If no grand total found, use first total match
        if result['amount'] is None and total_amount is not None:
            result['amount'] = total_amount
        
        # Try to extract date
        date_patterns = [
            r'(\d{4}-\d{2}-\d{2})',
            r'(\d{2}/\d{2}/\d{4})',
            r'(\d{2}-\d{2}-\d{4})',
        ]
        
        for pattern in date_patterns:
            match = re.search(pattern, ocr_text)
            if match:
                date_str = match.group(1)
                result['date'] = self._validate_date(date_str)
                break
        
        # First non-empty line is often the merchant
        for line in text_lines:
            line = line.strip()
            if len(line) > 3 and not line.isdigit():
                result['merchant'] = line
                break
        
        # Simple category heuristic with improved food detection
        merchant_lower = (result['merchant'] or '').lower()
        ocr_text_lower = ocr_text.lower()
        
        # Check for food-related keywords first
        is_food = any(word in ocr_text_lower for word in [
            'restaurant', 'cafe', 'hotel', 'food', 'pizza', 'burger', 'meal', 
            'dining', 'lunch', 'dinner', 'breakfast', 'cuisine', 'menu',
            'dish', 'order', 'table', 'waiter', 'chef'
        ])
        
        if is_food or any(word in merchant_lower for word in ['restaurant', 'cafe', 'food', 'pizza', 'hotel', 'diner']):
            result['category'] = 'Food'
        elif any(word in merchant_lower for word in ['grocery', 'mart', 'supermarket', 'store']):
            result['category'] = 'Groceries'
        elif any(word in merchant_lower for word in ['uber', 'taxi', 'fuel', 'gas', 'transport']):
            result['category'] = 'Transport'
        elif any(word in merchant_lower for word in ['pharma', 'medical', 'clinic', 'hospital']):
            result['category'] = 'Medical'
            
        # If valid_categories provided, ensure it's in the list
        if valid_categories:
            valid_lower = [c.lower() for c in valid_categories]
            if result['category'].lower() not in valid_lower:
                # Try to find a partial match or default to Other
                matched = False
                for vc in valid_categories:
                    if result['category'].lower() in vc.lower() or vc.lower() in result['category'].lower():
                        result['category'] = vc
                        matched = True
                        break
                if not matched:
                    result['category'] = 'Other' if 'other' in valid_lower or 'Other' in valid_categories else valid_categories[0]
        
        logger.info(f"Fallback parsing - Merchant: {result['merchant']}, Amount: {result['amount']}")
        return result
    
    def _validate_date(self, date_str: Optional[str]) -> Optional[str]:
        """Validate and normalize date string to YYYY-MM-DD format"""
        if not date_str:
            return None
        
        formats = [
            '%Y-%m-%d',
            '%m/%d/%Y',
            '%d-%m-%Y',
            '%m-%d-%Y',
            '%Y/%m/%d',
        ]
        
        for fmt in formats:
            try:
                dt = datetime.strptime(date_str, fmt)
                return dt.strftime('%Y-%m-%d')
            except ValueError:
                continue
        
        return None  # Return None if no format matches
