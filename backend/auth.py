from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from database import get_db
import models
import schemas

security = HTTPBearer()


async def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db)
) -> models.User:
    """
    Get current user from Firebase token.
    For now, we'll use a simple token-based approach.
    In production, verify Firebase token using firebase-admin SDK.
    """
    token = credentials.credentials
    
    # TODO: Verify Firebase token
    # For development, extract firebase_uid from token (simplified)
    # In production, use: firebase_admin.auth.verify_id_token(token)
    
    # Simplified for development - assume token is firebase_uid
    user = db.query(models.User).filter(models.User.firebase_uid == token).first()
    
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid authentication credentials",
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    return user


def create_or_get_user(db: Session, user_data: schemas.UserCreate) -> models.User:
    """Create new user or return existing user"""
    user = db.query(models.User).filter(
        models.User.firebase_uid == user_data.firebase_uid
    ).first()
    
    if user:
        # Update user info if provided
        if user_data.email:
            user.email = user_data.email
        if user_data.phone_number:
            user.phone_number = user_data.phone_number
        if user_data.display_name:
            user.display_name = user_data.display_name
        db.commit()
        db.refresh(user)
        return user
    
    # Create new user
    user = models.User(**user_data.model_dump())
    db.add(user)
    db.commit()
    db.refresh(user)
    return user
