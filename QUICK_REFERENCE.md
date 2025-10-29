# Vaayu Drishti - Quick Reference

## 🚀 Getting Started

### Start Backend
```powershell
cd backend
.\start_backend.bat
```
**Access:** http://localhost:8090  
**API Docs:** http://localhost:8090/docs

### Run Flutter App
```powershell
flutter pub get
flutter run
```

---

## 📡 Key API Endpoints

### Health Check
```
GET /health
```

### Authentication
```
POST /auth/register     # Register user after Firebase auth
GET  /auth/me           # Get current user info
```

### Dashboard
```
GET /dashboard/stats    # Get user statistics
```

### Farms
```
GET    /farms           # List all farms
POST   /farms           # Create farm
GET    /farms/{id}      # Get farm details
PUT    /farms/{id}      # Update farm
DELETE /farms/{id}      # Delete farm
```

### Crops
```
GET    /farms/{id}/crops    # Get crops for farm
POST   /crops                # Create crop section
PUT    /crops/{id}           # Update crop
DELETE /crops/{id}           # Delete crop
```

### Analysis
```
POST /analyze               # Analyze image (multipart/form-data)
GET  /analyses              # Get analysis history
GET  /analyses/{id}         # Get analysis details
```

### Diseases & Fertilizers
```
GET /diseases               # List all diseases
GET /diseases/{id}          # Get disease details
GET /fertilizers            # List all fertilizers
GET /suppliers              # List suppliers
```

---

## 🗄️ Database

### View Database
```powershell
cd backend
sqlite3 vaayu_drishti.db
```

### Common SQL Commands
```sql
-- List all tables
.tables

-- View users
SELECT * FROM users;

-- View farms
SELECT * FROM farms;

-- View analyses
SELECT * FROM analyses ORDER BY created_at DESC LIMIT 10;

-- View diseases
SELECT name, severity FROM diseases;

-- Exit
.quit
```

### Reset Database
```powershell
cd backend
del vaayu_drishti.db
python seed_data.py
```

---

## 🔧 Common Tasks

### Update Backend Dependencies
```powershell
cd backend
venv\Scripts\activate
pip install -r requirements.txt --upgrade
```

### Add New Disease
```python
# Edit backend/seed_data.py, add to diseases list:
{
    "name": "New Disease",
    "name_kannada": "ಹೊಸ ರೋಗ",
    "crop_types": "Rice,Wheat",
    "symptoms": "Description of symptoms",
    "symptoms_kannada": "ರೋಗಲಕ್ಷಣಗಳ ವಿವರಣೆ",
    "treatment": "Treatment description",
    "treatment_kannada": "ಚಿಕಿತ್ಸಾ ವಿವರಣೆ",
    "severity": "Medium"
}
```
Then run: `python seed_data.py`

### Check Backend Logs
Backend logs appear in the terminal where you ran `server.py`

### Get Your IP Address
```powershell
ipconfig
```
Look for "IPv4 Address" under your active network adapter.

---

## 📱 Flutter Configuration

### Update Backend URL
Edit `lib/services/crop_analysis_service.dart`:
```dart
static const String baseUrl = 'http://YOUR_IP:8090';
```

### Clean Flutter Build
```powershell
flutter clean
flutter pub get
flutter run
```

---

## 🐛 Troubleshooting

### Backend Issues

**Port already in use:**
```powershell
# Find process using port 8090
netstat -ano | findstr :8090
# Kill process (replace PID with actual process ID)
taskkill /PID <PID> /F
```

**Module not found:**
```powershell
cd backend
venv\Scripts\activate
pip install -r requirements.txt --force-reinstall
```

### Flutter Issues

**Can't reach backend:**
1. Verify backend is running: Open http://localhost:8090/docs
2. Use your computer's IP address, not `localhost`
3. Check Windows Firewall settings
4. Ensure phone/emulator is on same WiFi network

**Build errors:**
```powershell
flutter clean
flutter pub get
rm pubspec.lock  # (if needed)
flutter pub get
flutter run
```

---

## 📊 Sample Data

### Diseases (5)
- Late Blight
- Powdery Mildew
- Bacterial Leaf Spot
- Root Rot
- Aphid Infestation

### Fertilizers (6)
- NPK 10-26-26 (₹850/kg)
- Urea (₹280/kg)
- DAP (₹1350/kg)
- Vermicompost (₹8/kg)
- Neem Cake (₹35/kg)
- Potash MOP (₹480/kg)

### Suppliers (3)
- Krishimitra Agro Center (Bangalore)
- Green Valley Fertilizers (Bangalore)
- Farmers Pride (Bangalore)

---

## 🔐 Environment Variables

### Backend (.env)
```
DATABASE_URL=sqlite:///./vaayu_drishti.db
SECRET_KEY=your-secret-key
HOST=0.0.0.0
PORT=8090
UPLOAD_DIR=uploads
```

### Flutter (.env)
```
FIREBASE_API_KEY=your_api_key
FIREBASE_APP_ID=your_app_id
FIREBASE_PROJECT_ID=your_project_id
BACKEND_URL=http://192.168.1.100:8090
```

---

## 📦 Project Structure

```
try1/
├── backend/
│   ├── config.py           # Configuration
│   ├── models.py           # Database models
│   ├── schemas.py          # API schemas
│   ├── database.py         # DB connection
│   ├── auth.py             # Authentication
│   ├── server.py           # Main API
│   ├── seed_data.py        # Data seeding
│   └── image_classifier/
│       └── predict.py      # AI model
├── lib/
│   ├── main.dart
│   ├── screens/            # UI screens
│   └── services/           # API services
├── SETUP.md                # Full setup guide
├── IMPLEMENTATION_SUMMARY.md  # What we built
└── QUICK_REFERENCE.md      # This file
```

---

## 💡 Quick Tips

1. **Always activate venv** before running Python commands
2. **Use your IP address** in Flutter, not `localhost`
3. **Check API docs** at /docs for request/response formats
4. **Tail backend logs** to debug API issues
5. **Use Flutter DevTools** for Flutter debugging
6. **Test APIs with Postman** or curl before Flutter integration

---

## 📞 Need Help?

1. **API not responding?** → Check backend terminal for errors
2. **Flutter build fails?** → Run `flutter doctor`
3. **Database issues?** → Reset with `seed_data.py`
4. **Authentication errors?** → Check Firebase console

---

**Last Updated:** 2025-10-28  
**Version:** 1.0.0
