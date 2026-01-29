from pydantic import BaseModel, EmailStr, Field
from typing import Optional, List
from datetime import datetime

# ============= User Schemas =============

class UserBase(BaseModel):
    email: EmailStr
    username: str
    full_name: Optional[str] = None

class UserCreate(UserBase):
    password: str = Field(..., min_length=6)

class UserLogin(BaseModel):
    username: str
    password: str

class UserUpdate(BaseModel):
    email: Optional[EmailStr] = None
    username: Optional[str] = None
    full_name: Optional[str] = None

class PasswordChange(BaseModel):
    current_password: str
    new_password: str = Field(..., min_length=6)

class User(UserBase):
    id: int
    is_active: bool
    is_verified: bool
    created_at: datetime

    class Config:
        from_attributes = True

class UserInDB(User):
    hashed_password: str

# ============= Token Schemas =============

class Token(BaseModel):
    access_token: str
    token_type: str

class TokenData(BaseModel):
    username: Optional[str] = None

# ============= Favorite Schemas =============

class FavoriteCreate(BaseModel):
    restaurant_id: str

class Favorite(BaseModel):
    id: int
    user_id: int
    restaurant_id: str
    created_at: datetime

    class Config:
        from_attributes = True

# ============= Collection Schemas =============

class CollectionBase(BaseModel):
    name: str
    description: Optional[str] = None
    icon: Optional[str] = None
    color: Optional[int] = None

class CollectionCreate(CollectionBase):
    pass

class CollectionUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    icon: Optional[str] = None
    color: Optional[int] = None

class Collection(CollectionBase):
    id: int
    user_id: int
    created_at: datetime
    updated_at: datetime
    restaurant_count: int = 0

    class Config:
        from_attributes = True

# ============= Collection Item Schemas =============

class CollectionItemCreate(BaseModel):
    restaurant_id: str

class CollectionItem(BaseModel):
    id: int
    collection_id: int
    restaurant_id: str
    added_at: datetime

    class Config:
        from_attributes = True

# ============= Visit History Schemas =============

class VisitHistoryBase(BaseModel):
    restaurant_id: str
    visit_date: datetime
    personal_rating: Optional[float] = Field(None, ge=0, le=5)
    notes: Optional[str] = None
    photos: Optional[str] = None

class VisitHistoryCreate(VisitHistoryBase):
    pass

class VisitHistoryUpdate(BaseModel):
    visit_date: Optional[datetime] = None
    personal_rating: Optional[float] = Field(None, ge=0, le=5)
    notes: Optional[str] = None
    photos: Optional[str] = None

class VisitHistory(VisitHistoryBase):
    id: int
    user_id: int
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True

# ============= Recent Pick Schemas =============

class RecentPickCreate(BaseModel):
    restaurant_id: str

class RecentPick(BaseModel):
    id: int
    user_id: int
    restaurant_id: str
    picked_at: datetime

    class Config:
        from_attributes = True

# ============= Statistics Schemas =============

class Statistics(BaseModel):
    total_visits: int
    unique_restaurants: int
    favorite_cuisines: List[dict]
    favorite_districts: List[dict]
    price_range_distribution: List[dict]

# ============= Response Schemas =============

class MessageResponse(BaseModel):
    message: str

class ErrorResponse(BaseModel):
    detail: str
