from pydantic import BaseModel, EmailStr, field_validator
from typing import Optional
from datetime import date as dt_date, datetime
from uuid import UUID


# Auth Schemas
class UserRegister(BaseModel):
    email: EmailStr
    password: str


class UserLogin(BaseModel):
    email: EmailStr
    password: str


class UserResponse(BaseModel):
    id: UUID
    email: str
    created_at: datetime
    
    class Config:
        from_attributes = True


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserResponse


class ChangePasswordRequest(BaseModel):
    old_password: str
    new_password: str


class ForgotPasswordRequest(BaseModel):
    email: EmailStr


class ResetPasswordRequest(BaseModel):
    email: EmailStr
    reset_code: str
    new_password: str


# Expense Schemas
class ExpenseCreate(BaseModel):
    amount: float
    category_id: UUID
    merchant: str
    date: dt_date  # DATE column in DB, sent as YYYY-MM-DD from mobile
    payment_method: Optional[str] = None
    notes: Optional[str] = None

    @field_validator("amount")
    @classmethod
    def amount_must_be_positive(cls, v: float) -> float:
        if v <= 0:
            raise ValueError("Expense amount must be greater than zero")
        return v


class ExpenseUpdate(BaseModel):
    amount: Optional[float] = None
    category_id: Optional[UUID] = None
    merchant: Optional[str] = None
    date: Optional[dt_date] = None  # DATE column in DB
    payment_method: Optional[str] = None
    notes: Optional[str] = None

    @field_validator("amount")
    @classmethod
    def amount_must_be_positive(cls, v: Optional[float]) -> Optional[float]:
        if v is not None and v <= 0:
            raise ValueError("Expense amount must be greater than zero")
        return v


class ExpenseResponse(BaseModel):
    id: UUID
    user_id: UUID
    amount: float
    category_id: UUID
    merchant: str
    date: datetime
    payment_method: Optional[str]
    notes: Optional[str]
    created_at: datetime
    
    class Config:
        from_attributes = True


# Category Schemas
class CategoryCreate(BaseModel):
    name: str
    color: str


class CategoryResponse(BaseModel):
    id: UUID
    user_id: Optional[UUID]
    name: str
    color: str
    
    class Config:
        from_attributes = True


# Dashboard Schemas
class DashboardSummary(BaseModel):
    monthly_total: float
    top_category: Optional[str]
    daily_average: float
    expense_count: int


# AI Schemas
class ChatRequest(BaseModel):
    message: str


class ChatMessageResponse(BaseModel):
    id: str
    role: str
    content: str
    created_at: datetime


class ChatResponse(BaseModel):
    answer: str


class InsightsResponse(BaseModel):
    insights: list[str]
    period: str
    generated_at: datetime


class BudgetRecommendation(BaseModel):
    category: str
    recommended_limit: float
    current_average: float
    trend: str  # 'increasing', 'decreasing', 'stable'


class BudgetRecommendationsResponse(BaseModel):
    recommendations: list[BudgetRecommendation]
    based_on_months: int
    total_recommended: float


# Bill Scan Schema
class BillScanResponse(BaseModel):
    merchant: str
    amount: float
    date: datetime
    category: str
    confidence: float


# Generic Response
class SuccessResponse(BaseModel):
    success: bool = True
    data: dict


# Recurring Expense Schemas
class RecurringExpenseCreate(BaseModel):
    amount: float
    category_id: Optional[UUID] = None
    merchant: str
    frequency: str  # 'monthly', 'yearly', 'custom'
    interval_value: int = 1
    interval_unit: str = 'months'
    is_variable_amount: bool = False
    auto_log_expense: bool = True
    next_due_date: dt_date

    @field_validator("amount")
    @classmethod
    def amount_must_be_positive(cls, v: float) -> float:
        if v <= 0:
            raise ValueError("Amount must be greater than zero")
        return v


class RecurringExpenseUpdate(BaseModel):
    amount: Optional[float] = None
    category_id: Optional[UUID] = None
    merchant: Optional[str] = None
    frequency: Optional[str] = None
    interval_value: Optional[int] = None
    interval_unit: Optional[str] = None
    is_variable_amount: Optional[bool] = None
    auto_log_expense: Optional[bool] = None
    next_due_date: Optional[dt_date] = None
    active: Optional[bool] = None

    @field_validator("amount")
    @classmethod
    def amount_must_be_positive(cls, v: Optional[float]) -> Optional[float]:
        if v is not None and v <= 0:
            raise ValueError("Amount must be greater than zero")
        return v


class RecurringExpenseResponse(BaseModel):
    id: UUID
    user_id: UUID
    amount: float
    category_id: Optional[UUID] = None
    merchant: str
    frequency: str
    interval_value: int
    interval_unit: str
    is_variable_amount: bool
    auto_log_expense: bool
    next_due_date: dt_date
    active: bool
    created_at: datetime
    
    class Config:
        from_attributes = True
