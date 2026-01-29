from sqlalchemy.orm import Session
from typing import List, Optional
import models
import schemas
from datetime import datetime

# ============= User CRUD =============

def get_user(db: Session, user_id: int) -> Optional[models.User]:
    return db.query(models.User).filter(models.User.id == user_id).first()

def get_users(db: Session, skip: int = 0, limit: int = 100) -> List[models.User]:
    return db.query(models.User).offset(skip).limit(limit).all()

# ============= Favorite CRUD =============

def get_favorites(db: Session, user_id: int) -> List[models.Favorite]:
    return db.query(models.Favorite).filter(models.Favorite.user_id == user_id).all()

def create_favorite(db: Session, user_id: int, restaurant_id: str) -> models.Favorite:
    db_favorite = models.Favorite(user_id=user_id, restaurant_id=restaurant_id)
    db.add(db_favorite)
    db.commit()
    db.refresh(db_favorite)
    return db_favorite

def delete_favorite(db: Session, user_id: int, restaurant_id: str) -> bool:
    favorite = db.query(models.Favorite).filter(
        models.Favorite.user_id == user_id,
        models.Favorite.restaurant_id == restaurant_id
    ).first()
    if favorite:
        db.delete(favorite)
        db.commit()
        return True
    return False

def is_favorite(db: Session, user_id: int, restaurant_id: str) -> bool:
    favorite = db.query(models.Favorite).filter(
        models.Favorite.user_id == user_id,
        models.Favorite.restaurant_id == restaurant_id
    ).first()
    return favorite is not None

# ============= Collection CRUD =============

def get_collections(db: Session, user_id: int) -> List[models.Collection]:
    collections = db.query(models.Collection).filter(models.Collection.user_id == user_id).all()
    # Add restaurant count to each collection
    for collection in collections:
        collection.restaurant_count = len(collection.items)
    return collections

def get_collection(db: Session, collection_id: int, user_id: int) -> Optional[models.Collection]:
    collection = db.query(models.Collection).filter(
        models.Collection.id == collection_id,
        models.Collection.user_id == user_id
    ).first()
    if collection:
        collection.restaurant_count = len(collection.items)
    return collection

def create_collection(db: Session, collection: schemas.CollectionCreate, user_id: int) -> models.Collection:
    db_collection = models.Collection(
        user_id=user_id,
        name=collection.name,
        description=collection.description,
        icon=collection.icon,
        color=collection.color
    )
    db.add(db_collection)
    db.commit()
    db.refresh(db_collection)
    db_collection.restaurant_count = 0
    return db_collection

def update_collection(
    db: Session,
    collection_id: int,
    user_id: int,
    collection_update: schemas.CollectionUpdate
) -> Optional[models.Collection]:
    db_collection = get_collection(db, collection_id, user_id)
    if not db_collection:
        return None
    
    update_data = collection_update.dict(exclude_unset=True)
    for field, value in update_data.items():
        setattr(db_collection, field, value)
    
    db_collection.updated_at = datetime.utcnow()
    db.commit()
    db.refresh(db_collection)
    db_collection.restaurant_count = len(db_collection.items)
    return db_collection

def delete_collection(db: Session, collection_id: int, user_id: int) -> bool:
    db_collection = get_collection(db, collection_id, user_id)
    if not db_collection:
        return False
    
    db.delete(db_collection)
    db.commit()
    return True

# ============= Collection Item CRUD =============

def add_to_collection(db: Session, collection_id: int, user_id: int, restaurant_id: str) -> Optional[models.CollectionItem]:
    # Verify collection belongs to user
    collection = get_collection(db, collection_id, user_id)
    if not collection:
        return None
    
    # Check if already in collection
    existing = db.query(models.CollectionItem).filter(
        models.CollectionItem.collection_id == collection_id,
        models.CollectionItem.restaurant_id == restaurant_id
    ).first()
    if existing:
        return existing
    
    db_item = models.CollectionItem(
        collection_id=collection_id,
        restaurant_id=restaurant_id
    )
    db.add(db_item)
    db.commit()
    db.refresh(db_item)
    return db_item

def remove_from_collection(db: Session, collection_id: int, user_id: int, restaurant_id: str) -> bool:
    # Verify collection belongs to user
    collection = get_collection(db, collection_id, user_id)
    if not collection:
        return False
    
    item = db.query(models.CollectionItem).filter(
        models.CollectionItem.collection_id == collection_id,
        models.CollectionItem.restaurant_id == restaurant_id
    ).first()
    
    if not item:
        return False
    
    db.delete(item)
    db.commit()
    return True

def get_collection_restaurants(db: Session, collection_id: int, user_id: int) -> List[str]:
    collection = get_collection(db, collection_id, user_id)
    if not collection:
        return []
    
    return [item.restaurant_id for item in collection.items]

# ============= Visit History CRUD =============

def get_visit_history(db: Session, user_id: int) -> List[models.VisitHistory]:
    return db.query(models.VisitHistory).filter(
        models.VisitHistory.user_id == user_id
    ).order_by(models.VisitHistory.visit_date.desc()).all()

def get_restaurant_visits(db: Session, user_id: int, restaurant_id: str) -> List[models.VisitHistory]:
    return db.query(models.VisitHistory).filter(
        models.VisitHistory.user_id == user_id,
        models.VisitHistory.restaurant_id == restaurant_id
    ).order_by(models.VisitHistory.visit_date.desc()).all()

def create_visit(db: Session, visit: schemas.VisitHistoryCreate, user_id: int) -> models.VisitHistory:
    db_visit = models.VisitHistory(
        user_id=user_id,
        restaurant_id=visit.restaurant_id,
        visit_date=visit.visit_date,
        personal_rating=visit.personal_rating,
        notes=visit.notes,
        photos=visit.photos
    )
    db.add(db_visit)
    db.commit()
    db.refresh(db_visit)
    return db_visit

def update_visit(
    db: Session,
    visit_id: int,
    user_id: int,
    visit_update: schemas.VisitHistoryUpdate
) -> Optional[models.VisitHistory]:
    db_visit = db.query(models.VisitHistory).filter(
        models.VisitHistory.id == visit_id,
        models.VisitHistory.user_id == user_id
    ).first()
    
    if not db_visit:
        return None
    
    update_data = visit_update.dict(exclude_unset=True)
    for field, value in update_data.items():
        setattr(db_visit, field, value)
    
    db_visit.updated_at = datetime.utcnow()
    db.commit()
    db.refresh(db_visit)
    return db_visit

def delete_visit(db: Session, visit_id: int, user_id: int) -> bool:
    db_visit = db.query(models.VisitHistory).filter(
        models.VisitHistory.id == visit_id,
        models.VisitHistory.user_id == user_id
    ).first()
    
    if not db_visit:
        return False
    
    db.delete(db_visit)
    db.commit()
    return True

# ============= Recent Pick CRUD =============

def get_recent_picks(db: Session, user_id: int, limit: int = 10) -> List[models.RecentPick]:
    return db.query(models.RecentPick).filter(
        models.RecentPick.user_id == user_id
    ).order_by(models.RecentPick.picked_at.desc()).limit(limit).all()

def create_recent_pick(db: Session, user_id: int, restaurant_id: str) -> models.RecentPick:
    # First, delete old entries to keep only last 10
    existing_picks = db.query(models.RecentPick).filter(
        models.RecentPick.user_id == user_id
    ).order_by(models.RecentPick.picked_at.desc()).all()
    
    if len(existing_picks) >= 10:
        # Delete oldest entries
        picks_to_delete = existing_picks[9:]
        for pick in picks_to_delete:
            db.delete(pick)
    
    # Create new pick
    db_pick = models.RecentPick(user_id=user_id, restaurant_id=restaurant_id)
    db.add(db_pick)
    db.commit()
    db.refresh(db_pick)
    return db_pick

def sync_recent_picks(db: Session, user_id: int, picks: List[schemas.RecentPickCreate]) -> List[models.RecentPick]:
    # Delete all existing picks for user
    db.query(models.RecentPick).filter(models.RecentPick.user_id == user_id).delete()
    
    # Add new picks (limit to 10)
    result = []
    for pick in picks[:10]:
        db_pick = models.RecentPick(user_id=user_id, restaurant_id=pick.restaurant_id)
        db.add(db_pick)
        result.append(db_pick)
    
    db.commit()
    for pick in result:
        db.refresh(pick)
    return result

# ============= Statistics =============

def get_statistics(db: Session, user_id: int) -> dict:
    visits = get_visit_history(db, user_id)
    
    if not visits:
        return {
            "total_visits": 0,
            "unique_restaurants": 0,
            "favorite_cuisines": [],
            "favorite_districts": [],
            "price_range_distribution": []
        }
    
    # Calculate statistics
    total_visits = len(visits)
    unique_restaurants = len(set(v.restaurant_id for v in visits))
    
    # Note: You'll need to fetch restaurant data to get cuisine/district/price
    # This is a placeholder structure
    return {
        "total_visits": total_visits,
        "unique_restaurants": unique_restaurants,
        "favorite_cuisines": [],  # Implement based on restaurant data
        "favorite_districts": [],  # Implement based on restaurant data
        "price_range_distribution": []  # Implement based on restaurant data
    }
