from fastapi import FastAPI, HTTPException, Depends, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy.orm import Session
from datetime import timedelta
from typing import List
import uvicorn

import models
import schemas
import crud
import auth
from database import engine, get_db

# Create database tables
models.Base.metadata.create_all(bind=engine)

# Initialize FastAPI app
app = FastAPI(
    title="Restaurant Picker API",
    description="Backend API for Random Restaurant Picker with Authentication",
    version="1.0.0"
)

# CORS middleware - Allow Flutter app to connect
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify your Flutter app's URL
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ============= Root Endpoint =============

@app.get("/")
def read_root():
    return {
        "message": "Restaurant Picker API",
        "version": "1.0.0",
        "status": "running"
    }

# ============= Authentication Endpoints =============

@app.post("/auth/signup", response_model=schemas.Token, status_code=status.HTTP_201_CREATED)
def signup(user: schemas.UserCreate, db: Session = Depends(get_db)):
    """Register a new user"""
    # Check if email already exists
    db_user = auth.get_user_by_email(db, email=user.email)
    if db_user:
        raise HTTPException(
            status_code=400,
            detail="Email already registered"
        )
    
    # Check if username already exists
    db_user = auth.get_user_by_username(db, username=user.username)
    if db_user:
        raise HTTPException(
            status_code=400,
            detail="Username already taken"
        )
    
    # Create user
    db_user = auth.create_user(db=db, user=user)
    
    # Create access token
    access_token_expires = timedelta(minutes=auth.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = auth.create_access_token(
        data={"sub": db_user.username}, expires_delta=access_token_expires
    )
    
    return {"access_token": access_token, "token_type": "bearer"}

@app.post("/auth/login", response_model=schemas.Token)
def login(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    """Login with username and password"""
    user = auth.authenticate_user(db, form_data.username, form_data.password)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect username or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    access_token_expires = timedelta(minutes=auth.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = auth.create_access_token(
        data={"sub": user.username}, expires_delta=access_token_expires
    )
    
    return {"access_token": access_token, "token_type": "bearer"}

# ============= User Endpoints =============

@app.get("/users/me", response_model=schemas.User)
def read_users_me(current_user: models.User = Depends(auth.get_current_active_user)):
    """Get current user info"""
    return current_user

@app.put("/users/me", response_model=schemas.User)
def update_user(
    user_update: schemas.UserUpdate,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Update current user's profile"""
    # Check if new email is already taken
    if user_update.email and user_update.email != current_user.email:
        existing_user = auth.get_user_by_email(db, email=user_update.email)
        if existing_user:
            raise HTTPException(status_code=400, detail="Email already registered")
        current_user.email = user_update.email
    
    # Check if new username is already taken
    if user_update.username and user_update.username != current_user.username:
        existing_user = auth.get_user_by_username(db, username=user_update.username)
        if existing_user:
            raise HTTPException(status_code=400, detail="Username already taken")
        current_user.username = user_update.username
    
    # Update full name
    if user_update.full_name is not None:
        current_user.full_name = user_update.full_name
    
    db.commit()
    db.refresh(current_user)
    return current_user

@app.post("/users/me/change-password")
def change_password(
    password_change: schemas.PasswordChange,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Change current user's password"""
    # Verify current password
    if not auth.verify_password(password_change.current_password, current_user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Current password is incorrect"
        )
    
    # Update to new password
    current_user.hashed_password = auth.get_password_hash(password_change.new_password)
    db.commit()
    
    return {"message": "Password changed successfully"}

# ============= Favorites Endpoints =============

@app.get("/favorites", response_model=List[schemas.Favorite])
def get_favorites(
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Get all favorites for current user"""
    return crud.get_favorites(db, user_id=current_user.id)

@app.post("/favorites/{restaurant_id}", response_model=schemas.Favorite, status_code=status.HTTP_201_CREATED)
def add_favorite(
    restaurant_id: str,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Add restaurant to favorites"""
    return crud.create_favorite(db, user_id=current_user.id, restaurant_id=restaurant_id)

@app.delete("/favorites/{restaurant_id}", status_code=status.HTTP_204_NO_CONTENT)
def remove_favorite(
    restaurant_id: str,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Remove restaurant from favorites"""
    success = crud.delete_favorite(db, user_id=current_user.id, restaurant_id=restaurant_id)
    if not success:
        raise HTTPException(status_code=404, detail="Favorite not found")
    return None

@app.get("/favorites/{restaurant_id}/check")
def check_favorite(
    restaurant_id: str,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Check if restaurant is in favorites"""
    is_fav = crud.is_favorite(db, user_id=current_user.id, restaurant_id=restaurant_id)
    return {"is_favorite": is_fav}

# ============= Collections Endpoints =============

@app.get("/collections", response_model=List[schemas.Collection])
def get_collections(
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Get all collections for current user"""
    return crud.get_collections(db, user_id=current_user.id)

@app.post("/collections", response_model=schemas.Collection, status_code=status.HTTP_201_CREATED)
def create_collection(
    collection: schemas.CollectionCreate,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Create a new collection"""
    return crud.create_collection(db, collection=collection, user_id=current_user.id)

@app.get("/collections/{collection_id}", response_model=schemas.Collection)
def get_collection(
    collection_id: int,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Get a specific collection"""
    collection = crud.get_collection(db, collection_id=collection_id, user_id=current_user.id)
    if not collection:
        raise HTTPException(status_code=404, detail="Collection not found")
    return collection

@app.put("/collections/{collection_id}", response_model=schemas.Collection)
def update_collection(
    collection_id: int,
    collection_update: schemas.CollectionUpdate,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Update a collection"""
    collection = crud.update_collection(db, collection_id=collection_id, user_id=current_user.id, collection_update=collection_update)
    if not collection:
        raise HTTPException(status_code=404, detail="Collection not found")
    return collection

@app.delete("/collections/{collection_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_collection(
    collection_id: int,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Delete a collection"""
    success = crud.delete_collection(db, collection_id=collection_id, user_id=current_user.id)
    if not success:
        raise HTTPException(status_code=404, detail="Collection not found")
    return None

@app.post("/collections/{collection_id}/items/{restaurant_id}", response_model=schemas.CollectionItem, status_code=status.HTTP_201_CREATED)
def add_to_collection(
    collection_id: int,
    restaurant_id: str,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Add restaurant to collection"""
    item = crud.add_to_collection(db, collection_id=collection_id, user_id=current_user.id, restaurant_id=restaurant_id)
    if not item:
        raise HTTPException(status_code=404, detail="Collection not found")
    return item

@app.delete("/collections/{collection_id}/items/{restaurant_id}", status_code=status.HTTP_204_NO_CONTENT)
def remove_from_collection(
    collection_id: int,
    restaurant_id: str,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Remove restaurant from collection"""
    success = crud.remove_from_collection(db, collection_id=collection_id, user_id=current_user.id, restaurant_id=restaurant_id)
    if not success:
        raise HTTPException(status_code=404, detail="Collection or item not found")
    return None

@app.get("/collections/{collection_id}/restaurants")
def get_collection_restaurants(
    collection_id: int,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Get all restaurant IDs in a collection"""
    restaurant_ids = crud.get_collection_restaurants(db, collection_id=collection_id, user_id=current_user.id)
    return {"restaurant_ids": restaurant_ids}

# ============= Visit History Endpoints =============

@app.get("/visits", response_model=List[schemas.VisitHistory])
def get_visit_history(
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Get all visit history for current user"""
    return crud.get_visit_history(db, user_id=current_user.id)

@app.get("/visits/restaurant/{restaurant_id}", response_model=List[schemas.VisitHistory])
def get_restaurant_visits(
    restaurant_id: str,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Get visit history for a specific restaurant"""
    return crud.get_restaurant_visits(db, user_id=current_user.id, restaurant_id=restaurant_id)

@app.post("/visits", response_model=schemas.VisitHistory, status_code=status.HTTP_201_CREATED)
def create_visit(
    visit: schemas.VisitHistoryCreate,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Log a new visit"""
    return crud.create_visit(db, visit=visit, user_id=current_user.id)

@app.put("/visits/{visit_id}", response_model=schemas.VisitHistory)
def update_visit(
    visit_id: int,
    visit_update: schemas.VisitHistoryUpdate,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Update a visit"""
    visit = crud.update_visit(db, visit_id=visit_id, user_id=current_user.id, visit_update=visit_update)
    if not visit:
        raise HTTPException(status_code=404, detail="Visit not found")
    return visit

@app.delete("/visits/{visit_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_visit(
    visit_id: int,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Delete a visit"""
    success = crud.delete_visit(db, visit_id=visit_id, user_id=current_user.id)
    if not success:
        raise HTTPException(status_code=404, detail="Visit not found")
    return None

# ============= Recent Picks Endpoints =============

@app.get("/recent-picks", response_model=List[schemas.RecentPick])
def get_recent_picks(
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Get recent picks for current user"""
    return crud.get_recent_picks(db, user_id=current_user.id)

@app.post("/recent-picks", response_model=schemas.RecentPick, status_code=status.HTTP_201_CREATED)
def create_recent_pick(
    pick: schemas.RecentPickCreate,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Add a restaurant to recent picks"""
    return crud.create_recent_pick(db, user_id=current_user.id, restaurant_id=pick.restaurant_id)

@app.post("/recent-picks/sync", response_model=List[schemas.RecentPick])
def sync_recent_picks(
    picks: List[schemas.RecentPickCreate],
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Sync recent picks from client"""
    return crud.sync_recent_picks(db, user_id=current_user.id, picks=picks)

# ============= Statistics Endpoint =============

@app.get("/statistics", response_model=schemas.Statistics)
def get_statistics(
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Get dining statistics for current user"""
    return crud.get_statistics(db, user_id=current_user.id)

# ============= Run Server =============

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
