# Vaayu Drishti - Complete Setup Guide

This guide will help you set up and run the complete Vaayu Drishti application with real data.

## Prerequisites

### Backend Requirements
- Python 3.9 or higher
- pip (Python package manager)
- (Optional) PostgreSQL for production, SQLite works for development

### Frontend Requirements
- Flutter SDK 3.9.2 or higher
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- Firebase project (already configured)

## Backend Setup

### Step 1: Create Virtual Environment

```bash
cd backend
python -m venv venv

# On Windows
venv\Scripts\activate

# On Mac/Linux
source venv/bin/activate
```

### Step 2: Install Dependencies

```bash
pip install -r requirements.txt
```

### Step 3: Configure Environment

1. Copy the example environment file:
```bash
copy .env.example .env
```

2. Edit `.env` and update the values (optional for development):
```
DATABASE_URL=sqlite:///./vaayu_drishti.db
SECRET_KEY=your-secret-key-here
HOST=0.0.0.0
PORT=8090
UPLOAD_DIR=uploads
```

### Step 4: Initialize Database

```bash
# Seed the database with sample diseases, fertilizers, and suppliers
python seed_data.py
```

You should see output like:
```
🌱 Starting database seeding...
✅ Database tables created successfully!
✅ Diseases seeded
✅ Fertilizers seeded
✅ Suppliers seeded
✅ Disease-Fertilizer relationships created
✅ Fertilizer-Supplier relationships created

✅ Database seeded successfully!
   - 5 diseases
   - 6 fertilizers
   - 3 suppliers
```

### Step 5: Start the Backend Server

```bash
python server.py
```

The server will start on `http://localhost:8090`. You should see:
```
🚀 Server started successfully!
INFO:     Uvicorn running on http://0.0.0.0:8090
```

### Step 6: Verify Backend is Running

Open your browser or use curl:
```bash
curl http://localhost:8090/health
```

Should return:
```json
{"status": "healthy", "service": "Vaayu Drishti API"}
```

## Flutter App Setup

### Step 1: Get Dependencies

```bash
# From project root
flutter pub get
```

### Step 2: Configure Backend URL

1. Find your local IP address:
   - Windows: `ipconfig` (look for IPv4 Address)
   - Mac/Linux: `ifconfig` or `ip addr`

2. Update `lib/services/crop_analysis_service.dart`:
```dart
static const String baseUrl = 'http://YOUR_IP_ADDRESS:8090';
```

For example: `http://192.168.1.100:8090`

**Note:** Use `localhost` only if running on emulator/simulator on the same machine.

### Step 3: Secure Firebase Configuration (Important!)

Create `.env` file in project root:
```bash
copy .env.example .env
```

Update `.env` with your actual Firebase credentials (already in main.dart, but should be moved).

### Step 4: Run the App

```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d <device_id>

# Or just run on default device
flutter run
```

## Testing the Complete Flow

### 1. User Registration
- Open the app
- Sign in with Google or Phone OTP
- User is automatically registered in backend database

### 2. Create a Farm
- From dashboard, tap to create a new farm
- Add farm details (name, location, GPS coordinates)
- Farm is saved to database

### 3: Add Crop Sections
- Open a farm
- Add crop sections with type, planting date, etc.
- Data is persisted in backend

### 4. Analyze Crop Image
- Upload or capture leaf image
- AI model analyzes the image
- Result is saved to analysis history
- Crop health status is automatically updated

### 5. View Dashboard Statistics
- Dashboard shows real-time stats from database:
  - Total farms and crops
  - Healthy/At-risk/Diseased counts
  - Recent analyses

### 6. View Disease Information
- Browse disease library
- View symptoms, treatments, prevention (English + Kannada)

### 7. Get Fertilizer Recommendations
- View recommended fertilizers for diseases
- See nearby suppliers with contact information

## API Documentation

Once the server is running, visit:
```
http://localhost:8090/docs
```

This opens the automatic Swagger UI documentation with all available endpoints.

## Available API Endpoints

### Authentication
- `POST /auth/register` - Register/update user
- `GET /auth/me` - Get current user info

### Dashboard
- `GET /dashboard/stats` - Get user statistics

### Farms
- `GET /farms` - List all farms
- `POST /farms` - Create farm
- `GET /farms/{id}` - Get specific farm
- `PUT /farms/{id}` - Update farm
- `DELETE /farms/{id}` - Delete farm

### Crop Sections
- `GET /farms/{id}/crops` - Get crops for a farm
- `POST /crops` - Create crop section
- `PUT /crops/{id}` - Update crop
- `DELETE /crops/{id}` - Delete crop

### Analysis
- `POST /analyze` - Analyze image (with file upload)
- `GET /analyses` - Get analysis history
- `GET /analyses/{id}` - Get specific analysis with recommendations

### Diseases & Fertilizers
- `GET /diseases` - List all diseases
- `GET /diseases/{id}` - Get disease details
- `GET /fertilizers` - List all fertilizers
- `GET /suppliers` - List fertilizer suppliers

## Database Schema

The application uses the following main tables:

1. **users** - User accounts (Firebase UID, email, phone)
2. **farms** - Farm information with GPS coordinates
3. **crop_sections** - Individual crop sections within farms
4. **analyses** - AI analysis results with images
5. **diseases** - Disease information (bilingual)
6. **fertilizers** - Fertilizer details and pricing
7. **suppliers** - Supplier contact and location
8. **disease_fertilizers** - Recommended fertilizers per disease
9. **fertilizer_suppliers** - Stock and pricing per supplier

## Troubleshooting

### Backend Issues

**Issue:** Module not found errors
```bash
pip install -r requirements.txt --force-reinstall
```

**Issue:** Database locked (SQLite)
```bash
# Delete the database and recreate
rm vaayu_drishti.db
python seed_data.py
```

**Issue:** Port 8090 already in use
- Change the port in `backend/.env`
- Update Flutter app's baseUrl accordingly

### Flutter Issues

**Issue:** Can't connect to backend
- Verify backend is running: `curl http://localhost:8090/health`
- Check IP address in `crop_analysis_service.dart`
- Ensure phone/emulator is on same network
- Try disabling firewall temporarily

**Issue:** Firebase authentication errors
- Verify Firebase project configuration in `main.dart`
- Check Firebase console for proper app registration
- Ensure SHA-1 certificate is added (Android)

**Issue:** Build errors
```bash
flutter clean
flutter pub get
flutter run
```

## Next Steps

### Enhancements to Implement

1. **State Management** - Add Provider/Riverpod
2. **Local Caching** - Implement SQLite cache for offline support
3. **Mapbox Integration** - Add interactive farm maps
4. **Push Notifications** - Alert users about crop health changes
5. **Multi-language** - Extend Kannada support throughout app
6. **Testing** - Add unit and integration tests
7. **Image Enhancement** - Train model on more disease types
8. **Real-time Updates** - Add WebSocket support for live updates

### Production Deployment

1. **Backend:**
   - Deploy to cloud (AWS, Google Cloud, Azure)
   - Use PostgreSQL instead of SQLite
   - Add proper authentication (Firebase Admin SDK)
   - Set up HTTPS with SSL certificates
   - Configure CORS for specific origins only

2. **Mobile App:**
   - Build release APK/IPA
   - Move Firebase config to environment variables
   - Enable ProGuard/R8 for Android
   - Submit to Play Store/App Store

3. **Security:**
   - Never commit `.env` files
   - Use secrets management (AWS Secrets Manager, etc.)
   - Implement rate limiting
   - Add request validation and sanitization
   - Enable HTTPS only

## Support

For issues or questions:
1. Check API documentation at `/docs`
2. Review error logs in backend terminal
3. Check Flutter debug console for frontend errors

## License

This project is for demonstration purposes. All rights reserved.
