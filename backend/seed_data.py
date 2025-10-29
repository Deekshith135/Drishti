"""
Seed script to populate database with initial data for diseases, fertilizers, and suppliers.
"""
from sqlalchemy.orm import Session
from database import SessionLocal, init_db
import models


def seed_diseases(db: Session):
    """Add common crop diseases"""
    diseases = [
        {
            "name": "Late Blight",
            "name_kannada": "ತಡವಾದ ಕ್ಷಯ",
            "crop_types": "Tomato,Potato",
            "symptoms": "Dark brown to black lesions on leaves and stems, white fuzzy growth on leaf undersides",
            "symptoms_kannada": "ಎಲೆಗಳು ಮತ್ತು ಕಾಂಡಗಳ ಮೇಲೆ ಗಾಢ ಕಂದು ಬಣ್ಣದ ಕಲೆಗಳು",
            "causes": "Fungal pathogen Phytophthora infestans, favored by cool, moist conditions",
            "treatment": "Apply copper-based fungicides, remove infected plants, improve air circulation",
            "treatment_kannada": "ತಾಮ್ರ ಆಧಾರಿತ ಶಿಲೀಂಧ್ರನಾಶಕಗಳನ್ನು ಅನ್ವಯಿಸಿ",
            "prevention": "Use resistant varieties, practice crop rotation, avoid overhead irrigation",
            "prevention_kannada": "ಪ್ರತಿರೋಧಕ ಪ್ರಭೇದಗಳನ್ನು ಬಳಸಿ",
            "severity": "High"
        },
        {
            "name": "Powdery Mildew",
            "name_kannada": "ಪುಡಿ ಶಿಲೀಂಧ್ರ",
            "crop_types": "Wheat,Grapes,Peas,Cucumber",
            "symptoms": "White powdery spots on leaves, stems, and fruits",
            "symptoms_kannada": "ಎಲೆಗಳ ಮೇಲೆ ಬಿಳಿ ಪುಡಿಯಂತಹ ಕಲೆಗಳು",
            "causes": "Various fungal species, thrives in warm, dry conditions with high humidity",
            "treatment": "Apply sulfur-based fungicides, remove affected leaves",
            "treatment_kannada": "ಗಂಧಕ ಆಧಾರಿತ ಶಿಲೀಂಧ್ರನಾಶಕಗಳನ್ನು ಬಳಸಿ",
            "prevention": "Ensure good air circulation, avoid over-fertilizing with nitrogen",
            "prevention_kannada": "ಉತ್ತಮ ಗಾಳಿ ಪರಿಚಲನೆಯನ್ನು ಖಚಿತಪಡಿಸಿಕೊಳ್ಳಿ",
            "severity": "Medium"
        },
        {
            "name": "Bacterial Leaf Spot",
            "name_kannada": "ಬ್ಯಾಕ್ಟೀರಿಯಾದ ಎಲೆ ಕಲೆ",
            "crop_types": "Tomato,Pepper,Lettuce",
            "symptoms": "Small water-soaked spots that turn brown with yellow halos",
            "symptoms_kannada": "ಸಣ್ಣ ನೀರು ತುಂಬಿದ ಕಲೆಗಳು ಹಳದಿ ವಲಯಗಳೊಂದಿಗೆ ಕಂದು ಬಣ್ಣಕ್ಕೆ ತಿರುಗುತ್ತವೆ",
            "causes": "Bacterial pathogens, spread by water splash and contaminated tools",
            "treatment": "Use copper-based bactericides, remove infected plants",
            "treatment_kannada": "ತಾಮ್ರ ಆಧಾರಿತ ಜೀವಾಣುನಾಶಕಗಳನ್ನು ಬಳಸಿ",
            "prevention": "Use disease-free seeds, practice crop rotation, avoid overhead watering",
            "prevention_kannada": "ರೋಗ ಮುಕ್ತ ಬೀಜಗಳನ್ನು ಬಳಸಿ",
            "severity": "Medium"
        },
        {
            "name": "Root Rot",
            "name_kannada": "ಬೇರು ಕೊಳೆತ",
            "crop_types": "All crops",
            "symptoms": "Wilting, yellowing leaves, stunted growth, black or brown roots",
            "symptoms_kannada": "ಬಾಡುವಿಕೆ, ಹಳದಿಯಾಗುವ ಎಲೆಗಳು, ಕಪ್ಪು ಅಥವಾ ಕಂದು ಬೇರುಗಳು",
            "causes": "Various fungi and water molds, favored by poor drainage and overwatering",
            "treatment": "Improve drainage, apply fungicides, remove severely affected plants",
            "treatment_kannada": "ಒಳಚರಂಡಿ ಸುಧಾರಿಸಿ, ಶಿಲೀಂಧ್ರನಾಶಕಗಳನ್ನು ಅನ್ವಯಿಸಿ",
            "prevention": "Ensure proper drainage, avoid overwatering, use resistant varieties",
            "prevention_kannada": "ಸರಿಯಾದ ಒಳಚರಂಡಿಯನ್ನು ಖಚಿತಪಡಿಸಿಕೊಳ್ಳಿ",
            "severity": "High"
        },
        {
            "name": "Aphid Infestation",
            "name_kannada": "ಗಿಡಹೇನು ಆಕ್ರಮಣ",
            "crop_types": "All crops",
            "symptoms": "Curled or distorted leaves, sticky honeydew, stunted growth",
            "symptoms_kannada": "ಸುರುಳಿಯಾದ ಎಲೆಗಳು, ಜಿಗುಟಾದ ಜೇನುತುಪ್ಪ",
            "causes": "Aphid insects feeding on plant sap",
            "treatment": "Use insecticidal soap, neem oil, or introduce natural predators",
            "treatment_kannada": "ಕೀಟನಾಶಕ ಸಾಬೂನು, ಬೇವಿನ ಎಣ್ಣೆ ಬಳಸಿ",
            "prevention": "Encourage beneficial insects, use reflective mulches, regular monitoring",
            "prevention_kannada": "ಪ್ರಯೋಜನಕಾರಿ ಕೀಟಗಳನ್ನು ಪ್ರೋತ್ಸಾಹಿಸಿ",
            "severity": "Low"
        }
    ]
    
    for disease_data in diseases:
        existing = db.query(models.Disease).filter(
            models.Disease.name == disease_data["name"]
        ).first()
        if not existing:
            disease = models.Disease(**disease_data)
            db.add(disease)
    
    db.commit()
    print("✅ Diseases seeded")


def seed_fertilizers(db: Session):
    """Add common fertilizers"""
    fertilizers = [
        {
            "name": "NPK 10-26-26",
            "name_kannada": "NPK 10-26-26",
            "type": "Chemical",
            "composition": "10% Nitrogen, 26% Phosphorus, 26% Potassium",
            "application_method": "Apply to soil and mix well before planting or as top dressing",
            "dosage": "200-250 kg per acre",
            "price_per_unit": 850.0,
            "unit": "kg",
            "manufacturer": "IFFCO"
        },
        {
            "name": "Urea",
            "name_kannada": "ಯೂರಿಯಾ",
            "type": "Chemical",
            "composition": "46% Nitrogen",
            "application_method": "Apply as top dressing, split application recommended",
            "dosage": "100-150 kg per acre",
            "price_per_unit": 280.0,
            "unit": "kg",
            "manufacturer": "IFFCO"
        },
        {
            "name": "DAP (Di-Ammonium Phosphate)",
            "name_kannada": "DAP",
            "type": "Chemical",
            "composition": "18% Nitrogen, 46% Phosphorus",
            "application_method": "Apply at sowing time, mix with soil",
            "dosage": "100-125 kg per acre",
            "price_per_unit": 1350.0,
            "unit": "kg",
            "manufacturer": "Coromandel"
        },
        {
            "name": "Vermicompost",
            "name_kannada": "ವರ್ಮಿಕಂಪೋಸ್ಟ್",
            "type": "Organic",
            "composition": "Organic matter with NPK and micronutrients",
            "application_method": "Mix with soil before planting, can be used as mulch",
            "dosage": "2-3 tons per acre",
            "price_per_unit": 8.0,
            "unit": "kg",
            "manufacturer": "Local producers"
        },
        {
            "name": "Neem Cake",
            "name_kannada": "ಬೇವಿನ ಪಿಂಡಿ",
            "type": "Organic",
            "composition": "Nitrogen 2.5-5%, Natural pest repellent",
            "application_method": "Mix with soil, acts as fertilizer and pest control",
            "dosage": "200-250 kg per acre",
            "price_per_unit": 35.0,
            "unit": "kg",
            "manufacturer": "Various"
        },
        {
            "name": "Potash (MOP)",
            "name_kannada": "ಪೊಟಾಶ್",
            "type": "Chemical",
            "composition": "60% Potassium",
            "application_method": "Apply during soil preparation or as top dressing",
            "dosage": "50-75 kg per acre",
            "price_per_unit": 480.0,
            "unit": "kg",
            "manufacturer": "IFFCO"
        }
    ]
    
    for fert_data in fertilizers:
        existing = db.query(models.Fertilizer).filter(
            models.Fertilizer.name == fert_data["name"]
        ).first()
        if not existing:
            fertilizer = models.Fertilizer(**fert_data)
            db.add(fertilizer)
    
    db.commit()
    print("✅ Fertilizers seeded")


def seed_suppliers(db: Session):
    """Add sample fertilizer suppliers"""
    suppliers = [
        {
            "name": "Krishimitra Agro Center",
            "contact_person": "Ramesh Kumar",
            "phone": "+91 9876543210",
            "email": "krishimitra@example.com",
            "address": "MG Road, Bangalore - 560001",
            "latitude": 12.9716,
            "longitude": 77.5946,
            "rating": 4.5
        },
        {
            "name": "Green Valley Fertilizers",
            "contact_person": "Lakshmi Devi",
            "phone": "+91 9123456789",
            "email": "greenvalley@example.com",
            "address": "Jayanagar, Bangalore - 560011",
            "latitude": 12.9250,
            "longitude": 77.5838,
            "rating": 4.2
        },
        {
            "name": "Farmers Pride",
            "contact_person": "Suresh Reddy",
            "phone": "+91 9988776655",
            "email": "farmerspride@example.com",
            "address": "Whitefield, Bangalore - 560066",
            "latitude": 12.9698,
            "longitude": 77.7500,
            "rating": 4.7
        }
    ]
    
    for supplier_data in suppliers:
        existing = db.query(models.Supplier).filter(
            models.Supplier.name == supplier_data["name"]
        ).first()
        if not existing:
            supplier = models.Supplier(**supplier_data)
            db.add(supplier)
    
    db.commit()
    print("✅ Suppliers seeded")


def link_diseases_and_fertilizers(db: Session):
    """Create relationships between diseases and recommended fertilizers"""
    # Late Blight -> Copper-based (we'll use NPK and Neem as examples)
    late_blight = db.query(models.Disease).filter(models.Disease.name == "Late Blight").first()
    npk = db.query(models.Fertilizer).filter(models.Fertilizer.name == "NPK 10-26-26").first()
    neem = db.query(models.Fertilizer).filter(models.Fertilizer.name == "Neem Cake").first()
    
    if late_blight and npk:
        link = db.query(models.DiseaseFertilizer).filter(
            models.DiseaseFertilizer.disease_id == late_blight.id,
            models.DiseaseFertilizer.fertilizer_id == npk.id
        ).first()
        if not link:
            db.add(models.DiseaseFertilizer(disease_id=late_blight.id, fertilizer_id=npk.id, priority=1))
    
    if late_blight and neem:
        link = db.query(models.DiseaseFertilizer).filter(
            models.DiseaseFertilizer.disease_id == late_blight.id,
            models.DiseaseFertilizer.fertilizer_id == neem.id
        ).first()
        if not link:
            db.add(models.DiseaseFertilizer(disease_id=late_blight.id, fertilizer_id=neem.id, priority=2))
    
    # Add more disease-fertilizer links as needed
    db.commit()
    print("✅ Disease-Fertilizer relationships created")


def link_fertilizers_and_suppliers(db: Session):
    """Create relationships between fertilizers and suppliers"""
    fertilizers = db.query(models.Fertilizer).all()
    suppliers = db.query(models.Supplier).all()
    
    for fertilizer in fertilizers:
        for supplier in suppliers:
            existing = db.query(models.FertilizerSupplier).filter(
                models.FertilizerSupplier.fertilizer_id == fertilizer.id,
                models.FertilizerSupplier.supplier_id == supplier.id
            ).first()
            
            if not existing:
                # Add slight price variation per supplier
                import random
                price_variation = random.uniform(0.95, 1.05)
                db.add(models.FertilizerSupplier(
                    fertilizer_id=fertilizer.id,
                    supplier_id=supplier.id,
                    price=fertilizer.price_per_unit * price_variation,
                    in_stock=True
                ))
    
    db.commit()
    print("✅ Fertilizer-Supplier relationships created")


def main():
    """Run all seed functions"""
    print("🌱 Starting database seeding...")
    
    # Initialize database
    init_db()
    
    # Create session
    db = SessionLocal()
    
    try:
        seed_diseases(db)
        seed_fertilizers(db)
        seed_suppliers(db)
        link_diseases_and_fertilizers(db)
        link_fertilizers_and_suppliers(db)
        
        print("\n✅ Database seeded successfully!")
        print(f"   - {db.query(models.Disease).count()} diseases")
        print(f"   - {db.query(models.Fertilizer).count()} fertilizers")
        print(f"   - {db.query(models.Supplier).count()} suppliers")
        
    except Exception as e:
        print(f"\n❌ Error seeding database: {e}")
        db.rollback()
    finally:
        db.close()


if __name__ == "__main__":
    main()
