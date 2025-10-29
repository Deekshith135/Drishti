from fastapi import FastAPI, File, UploadFile, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import List
from contextlib import asynccontextmanager
import uvicorn
import os
import shutil
from datetime import datetime, timedelta

from database import get_db, init_db
from config import get_settings
import models
import schemas
from auth import get_current_user, create_or_get_user
from image_classifier.predict import predict_image

settings = get_settings()

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Initialize database on startup"""
    init_db()
    print("🚀 Server started successfully!")
    yield

app = FastAPI(title="Vaayu Drishti API", version="1.0.0", lifespan=lifespan)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, replace with specific origins
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Create uploads directory
os.makedirs(settings.upload_dir, exist_ok=True)


# ============================================
# Authentication Endpoints
# ============================================

@app.post("/auth/register", response_model=schemas.User)
def register_user(user: schemas.UserCreate, db: Session = Depends(get_db)):
    """Register or update user after Firebase authentication"""
    return create_or_get_user(db, user)


@app.get("/auth/me", response_model=schemas.User)
def get_me(current_user: models.User = Depends(get_current_user)):
    """Get current user info"""
    return current_user


# ============================================
# Dashboard Endpoints
# ============================================

@app.get("/dashboard/stats", response_model=schemas.DashboardStats)
def get_dashboard_stats(
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get dashboard statistics for the current user"""
    total_farms = db.query(models.Farm).filter(
        models.Farm.user_id == current_user.id
    ).count()
    
    total_crops = db.query(models.CropSection).join(models.Farm).filter(
        models.Farm.user_id == current_user.id
    ).count()
    
    healthy_crops = db.query(models.CropSection).join(models.Farm).filter(
        models.Farm.user_id == current_user.id,
        models.CropSection.health_status == models.HealthStatus.HEALTHY
    ).count()
    
    at_risk_crops = db.query(models.CropSection).join(models.Farm).filter(
        models.Farm.user_id == current_user.id,
        models.CropSection.health_status == models.HealthStatus.AT_RISK
    ).count()
    
    diseased_crops = db.query(models.CropSection).join(models.Farm).filter(
        models.Farm.user_id == current_user.id,
        models.CropSection.health_status == models.HealthStatus.DISEASED
    ).count()
    
    # Recent analyses in last 7 days
    week_ago = datetime.utcnow() - timedelta(days=7)
    recent_analyses = db.query(models.Analysis).filter(
        models.Analysis.user_id == current_user.id,
        models.Analysis.created_at >= week_ago
    ).count()
    
    return schemas.DashboardStats(
        total_farms=total_farms,
        total_crops=total_crops,
        healthy_crops=healthy_crops,
        at_risk_crops=at_risk_crops,
        diseased_crops=diseased_crops,
        recent_analyses=recent_analyses
    )


# ============================================
# Farm Endpoints
# ============================================

@app.get("/farms", response_model=List[schemas.Farm])
def get_farms(
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all farms for the current user"""
    return db.query(models.Farm).filter(
        models.Farm.user_id == current_user.id
    ).all()


@app.post("/farms", response_model=schemas.Farm, status_code=status.HTTP_201_CREATED)
def create_farm(
    farm: schemas.FarmCreate,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Create a new farm"""
    db_farm = models.Farm(**farm.model_dump(), user_id=current_user.id)
    db.add(db_farm)
    db.commit()
    db.refresh(db_farm)
    return db_farm


@app.get("/farms/{farm_id}", response_model=schemas.Farm)
def get_farm(
    farm_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get a specific farm"""
    farm = db.query(models.Farm).filter(
        models.Farm.id == farm_id,
        models.Farm.user_id == current_user.id
    ).first()
    
    if not farm:
        raise HTTPException(status_code=404, detail="Farm not found")
    
    return farm


@app.put("/farms/{farm_id}", response_model=schemas.Farm)
def update_farm(
    farm_id: int,
    farm_update: schemas.FarmUpdate,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Update a farm"""
    farm = db.query(models.Farm).filter(
        models.Farm.id == farm_id,
        models.Farm.user_id == current_user.id
    ).first()
    
    if not farm:
        raise HTTPException(status_code=404, detail="Farm not found")
    
    for key, value in farm_update.model_dump(exclude_unset=True).items():
        setattr(farm, key, value)
    
    db.commit()
    db.refresh(farm)
    return farm


@app.delete("/farms/{farm_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_farm(
    farm_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Delete a farm"""
    farm = db.query(models.Farm).filter(
        models.Farm.id == farm_id,
        models.Farm.user_id == current_user.id
    ).first()
    
    if not farm:
        raise HTTPException(status_code=404, detail="Farm not found")
    
    db.delete(farm)
    db.commit()
    return None


# ============================================
# Crop Section Endpoints
# ============================================

@app.get("/farms/{farm_id}/crops", response_model=List[schemas.CropSection])
def get_crop_sections(
    farm_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all crop sections for a farm"""
    # Verify farm belongs to user
    farm = db.query(models.Farm).filter(
        models.Farm.id == farm_id,
        models.Farm.user_id == current_user.id
    ).first()
    
    if not farm:
        raise HTTPException(status_code=404, detail="Farm not found")
    
    return db.query(models.CropSection).filter(
        models.CropSection.farm_id == farm_id
    ).all()


@app.post("/crops", response_model=schemas.CropSection, status_code=status.HTTP_201_CREATED)
def create_crop_section(
    crop: schemas.CropSectionCreate,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Create a new crop section"""
    # Verify farm belongs to user
    farm = db.query(models.Farm).filter(
        models.Farm.id == crop.farm_id,
        models.Farm.user_id == current_user.id
    ).first()
    
    if not farm:
        raise HTTPException(status_code=404, detail="Farm not found")
    
    # Convert payload to SQLAlchemy-friendly dict
    data = crop.model_dump(exclude_none=True)
    # Ensure health_status is an enum if provided (avoid passing raw string)
    hs = data.get("health_status")
    if isinstance(hs, str):
        try:
            data["health_status"] = models.HealthStatus(hs)
        except Exception:
            data.pop("health_status", None)
    
    db_crop = models.CropSection(**data)
    db.add(db_crop)
    db.commit()
    db.refresh(db_crop)
    return db_crop


@app.put("/crops/{crop_id}", response_model=schemas.CropSection)
def update_crop_section(
    crop_id: int,
    crop_update: schemas.CropSectionUpdate,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Update a crop section"""
    crop = db.query(models.CropSection).join(models.Farm).filter(
        models.CropSection.id == crop_id,
        models.Farm.user_id == current_user.id
    ).first()
    
    if not crop:
        raise HTTPException(status_code=404, detail="Crop section not found")
    
    updates = crop_update.model_dump(exclude_unset=True)
    if "health_status" in updates and isinstance(updates["health_status"], str):
        try:
            updates["health_status"] = models.HealthStatus(updates["health_status"])
        except Exception:
            updates.pop("health_status", None)
    
    for key, value in updates.items():
        setattr(crop, key, value)
    
    db.commit()
    db.refresh(crop)
    return crop


@app.delete("/crops/{crop_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_crop_section(
    crop_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Delete a crop section"""
    crop = db.query(models.CropSection).join(models.Farm).filter(
        models.CropSection.id == crop_id,
        models.Farm.user_id == current_user.id
    ).first()
    
    if not crop:
        raise HTTPException(status_code=404, detail="Crop section not found")
    
    db.delete(crop)
    db.commit()
    return None


# ============================================
# Analysis Endpoints
# ============================================

@app.post("/analyze", response_model=schemas.AnalysisResponse)
async def analyze_image(
    file: UploadFile = File(...),
    crop_section_id: int = None,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Analyze crop image using AI model"""
    # Save uploaded file
    file_path = os.path.join(settings.upload_dir, f"{current_user.id}_{datetime.now().timestamp()}_{file.filename}")
    
    try:
        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)
        
        # Get AI prediction
        prediction = predict_image(file_path)
        
        # For now, we'll use simple mapping
        # In production, enhance model to predict specific diseases
        disease = None
        confidence = 0.85  # Mock confidence
        
        # Create analysis record
        analysis = models.Analysis(
            user_id=current_user.id,
            crop_section_id=crop_section_id,
            image_path=file_path,
            prediction=prediction,
            confidence=confidence
        )
        db.add(analysis)
        
        # Update crop section health status if provided
        if crop_section_id:
            crop = db.query(models.CropSection).filter(
                models.CropSection.id == crop_section_id
            ).first()
            if crop:
                if prediction == "Healthy":
                    crop.health_status = models.HealthStatus.HEALTHY
                else:
                    crop.health_status = models.HealthStatus.DISEASED
        
        db.commit()
        db.refresh(analysis)
        
        return schemas.AnalysisResponse(
            analysis=analysis,
            disease=disease,
            recommended_fertilizers=[]
        )
        
    except Exception as e:
        if os.path.exists(file_path):
            os.unlink(file_path)
        raise HTTPException(status_code=500, detail=f"Analysis failed: {str(e)}")


@app.get("/analyses", response_model=List[schemas.Analysis])
def get_analyses(
    limit: int = 50,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get analysis history for the current user"""
    return db.query(models.Analysis).filter(
        models.Analysis.user_id == current_user.id
    ).order_by(models.Analysis.created_at.desc()).limit(limit).all()


@app.get("/analyses/{analysis_id}", response_model=schemas.AnalysisResponse)
def get_analysis(
    analysis_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get a specific analysis with recommendations"""
    analysis = db.query(models.Analysis).filter(
        models.Analysis.id == analysis_id,
        models.Analysis.user_id == current_user.id
    ).first()
    
    if not analysis:
        raise HTTPException(status_code=404, detail="Analysis not found")
    
    disease = None
    fertilizers = []
    
    if analysis.disease_id:
        disease = db.query(models.Disease).filter(
            models.Disease.id == analysis.disease_id
        ).first()
        
        if disease:
            # Get recommended fertilizers
            fertilizers = db.query(models.Fertilizer).join(
                models.DiseaseFertilizer
            ).filter(
                models.DiseaseFertilizer.disease_id == disease.id
            ).order_by(models.DiseaseFertilizer.priority).all()
    
    return schemas.AnalysisResponse(
        analysis=analysis,
        disease=disease,
        recommended_fertilizers=fertilizers
    )


# ============================================
# Disease Endpoints
# ============================================

@app.get("/diseases", response_model=List[schemas.Disease])
def get_diseases(db: Session = Depends(get_db)):
    """Get all diseases"""
    return db.query(models.Disease).all()


@app.get("/diseases/{disease_id}", response_model=schemas.Disease)
def get_disease(disease_id: int, db: Session = Depends(get_db)):
    """Get a specific disease"""
    disease = db.query(models.Disease).filter(models.Disease.id == disease_id).first()
    if not disease:
        raise HTTPException(status_code=404, detail="Disease not found")
    return disease


# ============================================
# Fertilizer Endpoints
# ============================================

@app.get("/fertilizers", response_model=List[schemas.Fertilizer])
def get_fertilizers(db: Session = Depends(get_db)):
    """Get all fertilizers"""
    return db.query(models.Fertilizer).all()


@app.get("/suppliers", response_model=List[schemas.Supplier])
def get_suppliers(
    latitude: float = None,
    longitude: float = None,
    db: Session = Depends(get_db)
):
    """Get fertilizer suppliers"""
    # TODO: Add distance-based filtering using lat/long
    return db.query(models.Supplier).all()


# ============================================
# Health Check
# ============================================

@app.get("/health")
def health_check():
    """Health check endpoint"""
    return {"status": "healthy", "service": "Vaayu Drishti API"}


if __name__ == "__main__":
    uvicorn.run(
        "server:app",
        host=settings.host,
        port=settings.port,
        reload=True
    )
