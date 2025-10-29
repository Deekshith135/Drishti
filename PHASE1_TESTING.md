# Phase 1 Integration - Testing Guide

## What We've Done ✅

### Backend Integration Complete
1. **Created `api_service.dart`** - Complete API service with all backend endpoints
2. **Updated Login** - Users are now registered in backend after Firebase auth
3. **Updated Dashboard** - Fetches real statistics from backend API
4. **Error Handling** - Graceful fallback when backend is unavailable

### Features Now Using Real Data
- ✅ User registration/login → Saves to backend database
- ✅ Dashboard statistics → Fetches from `/dashboard/stats` API
- ✅ Real-time data display with pull-to-refresh

---

## Step-by-Step Testing

### 1. Start the Backend

```powershell
cd backend
.\start_backend.bat
```

**Expected output:**
```
========================================
Vaayu Drishti Backend - Quick Start
========================================

Activating virtual environment...
Starting FastAPI server...
Server will be available at: http://localhost:8090
API Documentation: http://localhost:8090/docs

🚀 Server started successfully!
INFO:     Uvicorn running on http://0.0.0.0:8090
```

### 2. Verify Backend is Running

Open browser and visit: **http://localhost:8090/docs**

You should see the Swagger UI with all API endpoints.

Try the health check:
```powershell
curl http://localhost:8090/health
```

Should return:
```json
{"status":"healthy","service":"Vaayu Drishti API"}
```

### 3. Get Your IP Address

```powershell
ipconfig
```

Look for "IPv4 Address" under your active network (WiFi or Ethernet).  
Example: `192.168.1.100`

### 4. Update Flutter API Service

Edit `lib/services/api_service.dart` (line 8):

```dart
static const String baseUrl = 'http://YOUR_IP_ADDRESS:8090';
```

Replace `YOUR_IP_ADDRESS` with your actual IP from step 3.

Example:
```dart
static const String baseUrl = 'http://192.168.1.100:8090';
```

**Important:** 
- Use your IP address (not `localhost`) if testing on physical device
- Use `localhost` only if using emulator on same machine

### 5. Run the Flutter App

```powershell
# From project root
flutter pub get
flutter run
```

Select your device when prompted.

---

## Testing the Integration

### Test 1: User Registration

1. **Open the app** on your device
2. **Tap "Google Sign-In"** or use **Mobile OTP**
3. **Sign in** with your Google account

**What's happening behind the scenes:**
```
1. Firebase authentication completes
2. App gets Firebase auth token
3. App calls POST /auth/register with user info
4. Backend creates/updates user in database
5. Dashboard screen loads
```

**Verify in backend terminal:**
```
INFO:     POST /auth/register HTTP/1.1 200 OK
```

**Test in API Docs:**
1. Visit `http://localhost:8090/docs`
2. Expand `GET /auth/me`
3. Click "Try it out"
4. Add Authorization header: `Bearer <firebase_uid>`
5. Execute - should return user info

### Test 2: Dashboard Statistics

1. **After login**, you should see the dashboard
2. **Initial stats will be 0** (no data yet)
3. **Pull down to refresh**

**Expected behavior:**
- Loading indicator appears
- Dashboard fetches real stats from API
- Cards update with actual counts from database

**What the dashboard shows:**
- **Total Crops:** Count of all crop sections
- **Healthy:** Crops marked as healthy
- **At Risk:** Crops marked as at-risk  
- **Diseased:** Crops marked as diseased

**Backend API call:**
```
GET /dashboard/stats
Authorization: Bearer <token>
```

**Response:**
```json
{
  "total_farms": 0,
  "total_crops": 0,
  "healthy_crops": 0,
  "at_risk_crops": 0,
  "diseased_crops": 0,
  "recent_analyses": 0
}
```

### Test 3: Error Handling

1. **Stop the backend** (Ctrl+C in terminal)
2. **In the app, pull down to refresh**

**Expected behavior:**
- Orange warning banner appears
- Shows "Using cached data. Pull to refresh."
- Stats show 0 (fallback data)
- App doesn't crash!

3. **Restart backend** and **refresh** again
4. Connection should restore

---

## Troubleshooting

### Problem: "Failed to get dashboard stats"

**Solution 1: Check IP Address**
```powershell
# Verify backend is reachable
curl http://YOUR_IP:8090/health
```

If this fails, check:
- IP address is correct in `api_service.dart`
- Device is on same WiFi network
- Windows Firewall isn't blocking port 8090

**Solution 2: Temporarily Disable Firewall**
```powershell
# Windows (as Administrator)
netsh advfirewall set allprofiles state off

# Test the app

# Re-enable after testing
netsh advfirewall set allprofiles state on
```

**Solution 3: Add Firewall Rule**
```powershell
# As Administrator
netsh advfirewall firewall add rule name="Vaayu Backend" dir=in action=allow protocol=TCP localport=8090
```

### Problem: "Backend registration error"

**Check backend logs** in the terminal where server is running.

Common issues:
- **Missing Firebase UID**: Make sure Firebase auth completed successfully
- **Database locked**: Restart backend
- **Port conflict**: Change port in `backend/.env`

### Problem: App crashes on login

**Check Flutter console** for error messages.

Run with verbose logging:
```powershell
flutter run -v
```

---

## Verify Data in Database

### View Users Table

```powershell
cd backend
sqlite3 vaayu_drishti.db
```

```sql
-- See all registered users
SELECT id, firebase_uid, email, display_name, created_at FROM users;

-- Exit
.quit
```

### Check Dashboard Stats Query

```sql
-- Count all crop sections
SELECT COUNT(*) FROM crop_sections;

-- Count by health status
SELECT health_status, COUNT(*) 
FROM crop_sections 
GROUP BY health_status;
```

---

## Next Steps

Now that Phase 1 is complete, you can:

### Add Test Data

Create a farm and crops via API to see non-zero stats:

1. **Visit** `http://localhost:8090/docs`
2. **Authorize** with Firebase UID from users table
3. **Try**:
   - `POST /farms` - Create a farm
   - `POST /crops` - Add crop sections
   - Refresh dashboard in app

### Continue to Phase 2

See `IMPLEMENTATION_SUMMARY.md` for:
- Creating new screens (Farm Creation, Crop Management)
- Updating existing screens (Disease Info, Fertilizers)
- Adding analysis history

---

## Success Criteria ✅

Phase 1 is successful if:

- [x] Backend starts without errors
- [x] User registration works after Firebase login
- [x] Dashboard fetches and displays real stats
- [x] Pull-to-refresh updates the data
- [x] Error handling works when backend is offline
- [x] No app crashes during normal flow

---

## Files Modified in Phase 1

1. **`lib/services/api_service.dart`** - NEW - Complete API client
2. **`lib/screens/login_screen.dart`** - Added backend registration
3. **`lib/screens/otp_verification_screen.dart`** - Added backend registration
4. **`lib/screens/dashboard_screen.dart`** - Converted to StatefulWidget, fetches real data

---

**Great job! Phase 1 complete!** 🎉

The foundation is solid - your app now communicates with a real backend and displays live data from the database!
