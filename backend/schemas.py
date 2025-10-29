from pydantic import BaseModel, EmailStr
from datetime import datetime
from typing import Optional, List


# User Schemas
class UserBase(BaseModel):
    email: Optional[EmailStr] = None
    phone_number: Optional[str] = None
    display_name: Optional[str] = None


class UserCreate(UserBase):
    firebase_uid: str


class UserUpdate(UserBase):
    pass


class User(UserBase):
    id: int
    firebase_uid: str
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# Farm Schemas
class FarmBase(BaseModel):
    name: str
    location: Optional[str] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    area: Optional[float] = None


class FarmCreate(FarmBase):
    pass


class FarmUpdate(BaseModel):
    name: Optional[str] = None
    location: Optional[str] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    area: Optional[float] = None


class Farm(FarmBase):
    id: int
    user_id: int
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# Crop Section Schemas
class CropSectionBase(BaseModel):
    crop_type: str
    area: Optional[float] = None
    planting_date: Optional[datetime] = None
    expected_harvest_date: Optional[datetime] = None
    health_status: Optional[str] = "unknown"
    notes: Optional[str] = None


class CropSectionCreate(CropSectionBase):
    farm_id: int


class CropSectionUpdate(BaseModel):
    crop_type: Optional[str] = None
    area: Optional[float] = None
    planting_date: Optional[datetime] = None
    expected_harvest_date: Optional[datetime] = None
    health_status: Optional[str] = None
    notes: Optional[str] = None


class CropSection(CropSectionBase):
    id: int
    farm_id: int
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# Analysis Schemas
class AnalysisBase(BaseModel):
    prediction: str
    confidence: Optional[float] = None
    disease_id: Optional[int] = None
    notes: Optional[str] = None


class AnalysisCreate(AnalysisBase):
    crop_section_id: Optional[int] = None
    image_path: str


class Analysis(AnalysisBase):
    id: int
    user_id: int
    crop_section_id: Optional[int]
    image_path: str
    created_at: datetime
    
    class Config:
        from_attributes = True


# Disease Schemas
class DiseaseBase(BaseModel):
    name: str
    name_kannada: Optional[str] = None
    crop_types: Optional[str] = None
    symptoms: Optional[str] = None
    symptoms_kannada: Optional[str] = None
    causes: Optional[str] = None
    treatment: Optional[str] = None
    treatment_kannada: Optional[str] = None
    prevention: Optional[str] = None
    prevention_kannada: Optional[str] = None
    severity: Optional[str] = None
    image_url: Optional[str] = None


class Disease(DiseaseBase):
    id: int
    created_at: datetime
    
    class Config:
        from_attributes = True


# Fertilizer Schemas
class FertilizerBase(BaseModel):
    name: str
    name_kannada: Optional[str] = None
    type: Optional[str] = None
    composition: Optional[str] = None
    application_method: Optional[str] = None
    dosage: Optional[str] = None
    price_per_unit: Optional[float] = None
    unit: Optional[str] = None
    manufacturer: Optional[str] = None


class Fertilizer(FertilizerBase):
    id: int
    created_at: datetime
    
    class Config:
        from_attributes = True


# Supplier Schemas
class SupplierBase(BaseModel):
    name: str
    contact_person: Optional[str] = None
    phone: Optional[str] = None
    email: Optional[EmailStr] = None
    address: Optional[str] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    rating: Optional[float] = None


class Supplier(SupplierBase):
    id: int
    created_at: datetime
    
    class Config:
        from_attributes = True


# Dashboard Stats
class DashboardStats(BaseModel):
    total_farms: int
    total_crops: int
    healthy_crops: int
    at_risk_crops: int
    diseased_crops: int
    recent_analyses: int
    
    class Config:
        from_attributes = True


# Analysis Response with Disease Info
class AnalysisResponse(BaseModel):
    analysis: Analysis
    disease: Optional[Disease] = None
    recommended_fertilizers: List[Fertilizer] = []
    
    class Config:
        from_attributes = True
