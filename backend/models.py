from sqlalchemy import Column, Integer, String, Float, DateTime, ForeignKey, Text, Boolean, Enum
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import relationship
from datetime import datetime
import enum

Base = declarative_base()


class HealthStatus(enum.Enum):
    HEALTHY = "healthy"
    AT_RISK = "at_risk"
    DISEASED = "diseased"
    UNKNOWN = "unknown"


class User(Base):
    __tablename__ = "users"
    
    id = Column(Integer, primary_key=True, index=True)
    firebase_uid = Column(String, unique=True, index=True, nullable=False)
    email = Column(String, unique=True, index=True)
    phone_number = Column(String, unique=True, index=True)
    display_name = Column(String)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    farms = relationship("Farm", back_populates="owner", cascade="all, delete-orphan")
    analyses = relationship("Analysis", back_populates="user", cascade="all, delete-orphan")


class Farm(Base):
    __tablename__ = "farms"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    name = Column(String, nullable=False)
    location = Column(String)  # Address
    latitude = Column(Float)
    longitude = Column(Float)
    area = Column(Float)  # In acres
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    owner = relationship("User", back_populates="farms")
    crop_sections = relationship("CropSection", back_populates="farm", cascade="all, delete-orphan")


class CropSection(Base):
    __tablename__ = "crop_sections"
    
    id = Column(Integer, primary_key=True, index=True)
    farm_id = Column(Integer, ForeignKey("farms.id"), nullable=False)
    crop_type = Column(String, nullable=False)  # Rice, Wheat, Cotton, etc.
    area = Column(Float)  # In acres
    planting_date = Column(DateTime)
    expected_harvest_date = Column(DateTime)
    health_status = Column(Enum(HealthStatus), default=HealthStatus.UNKNOWN)
    notes = Column(Text)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    farm = relationship("Farm", back_populates="crop_sections")
    analyses = relationship("Analysis", back_populates="crop_section", cascade="all, delete-orphan")


class Analysis(Base):
    __tablename__ = "analyses"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    crop_section_id = Column(Integer, ForeignKey("crop_sections.id"))
    image_path = Column(String, nullable=False)
    prediction = Column(String, nullable=False)  # Healthy, Unhealthy, Disease name
    confidence = Column(Float)
    disease_id = Column(Integer, ForeignKey("diseases.id"))
    notes = Column(Text)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    user = relationship("User", back_populates="analyses")
    crop_section = relationship("CropSection", back_populates="analyses")
    disease = relationship("Disease")


class Disease(Base):
    __tablename__ = "diseases"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, nullable=False, unique=True)
    name_kannada = Column(String)
    crop_types = Column(String)  # Comma-separated list
    symptoms = Column(Text)
    symptoms_kannada = Column(Text)
    causes = Column(Text)
    treatment = Column(Text)
    treatment_kannada = Column(Text)
    prevention = Column(Text)
    prevention_kannada = Column(Text)
    severity = Column(String)  # Low, Medium, High
    image_url = Column(String)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    fertilizer_recommendations = relationship("DiseaseFertilizer", back_populates="disease")


class Fertilizer(Base):
    __tablename__ = "fertilizers"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, nullable=False)
    name_kannada = Column(String)
    type = Column(String)  # Organic, Chemical, Bio-fertilizer
    composition = Column(String)  # NPK ratio, etc.
    application_method = Column(Text)
    dosage = Column(String)
    price_per_unit = Column(Float)
    unit = Column(String)  # kg, liter, etc.
    manufacturer = Column(String)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    disease_recommendations = relationship("DiseaseFertilizer", back_populates="fertilizer")
    suppliers = relationship("FertilizerSupplier", back_populates="fertilizer")


class DiseaseFertilizer(Base):
    __tablename__ = "disease_fertilizers"
    
    id = Column(Integer, primary_key=True, index=True)
    disease_id = Column(Integer, ForeignKey("diseases.id"), nullable=False)
    fertilizer_id = Column(Integer, ForeignKey("fertilizers.id"), nullable=False)
    priority = Column(Integer, default=1)  # 1=primary, 2=secondary, etc.
    
    # Relationships
    disease = relationship("Disease", back_populates="fertilizer_recommendations")
    fertilizer = relationship("Fertilizer", back_populates="disease_recommendations")


class Supplier(Base):
    __tablename__ = "suppliers"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, nullable=False)
    contact_person = Column(String)
    phone = Column(String)
    email = Column(String)
    address = Column(Text)
    latitude = Column(Float)
    longitude = Column(Float)
    rating = Column(Float)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    fertilizer_stock = relationship("FertilizerSupplier", back_populates="supplier")


class FertilizerSupplier(Base):
    __tablename__ = "fertilizer_suppliers"
    
    id = Column(Integer, primary_key=True, index=True)
    fertilizer_id = Column(Integer, ForeignKey("fertilizers.id"), nullable=False)
    supplier_id = Column(Integer, ForeignKey("suppliers.id"), nullable=False)
    price = Column(Float)
    in_stock = Column(Boolean, default=True)
    
    # Relationships
    fertilizer = relationship("Fertilizer", back_populates="suppliers")
    supplier = relationship("Supplier", back_populates="fertilizer_stock")
