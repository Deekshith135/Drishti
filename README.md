# Vaayu Drishti Solutions - Flutter Frontend

An agri-tech Flutter mobile application designed to help farmers monitor crop health using AI and drone data.

## ⚠️ Important Note About API Keys

For security reasons, the API keys in this repository have been replaced with dummy values. Before running the app, you need to:

1. Replace the dummy Google API key in `android/app/google-services.json` with your actual API key
2. Configure Firebase with your own project credentials
3. Update other service keys as needed

Example of dummy key format used in this repo:

```json
"api_key": [
  {
    "current_key": "AIza000000000000000000000000000dummy"
  }
]
```

## Features

### 🌱 **Farmer Dashboard**

- Welcome screen with farmer name
- Summary cards showing total crops, healthy, at-risk, and diseased plants
- Quick action buttons for common tasks
- Floating action button for image analysis

### 🚜 **Farm Management**

- **Farm List Screen**: View all farms with crop sections
- **Interactive Map**: Mapbox integration for farm visualization
- **Crop Status Tracking**: Monitor individual crop health

### 🔬 **AI Analysis**

- **Image Analysis**: Upload leaf images for disease detection
- **Mock AI Results**: Simulated disease detection with confidence scores
- **Treatment Recommendations**: AI-powered treatment suggestions

### 📊 **Analytics & Reporting**

- **Health Distribution Charts**: Pie charts showing plant health status
- **Crop Type Analysis**: Bar charts for different crop types
- **Summary Statistics**: Key metrics and health indicators

### 🧪 **Disease Management**

- **Disease Information Library**: Comprehensive disease database
- **Treatment Information**: Symptoms, treatments, and prevention tips
- **Audio Support**: Kannada language audio for accessibility

### 🌾 **Fertilizer Management**

- **Required Fertilizers**: Recommended fertilizers based on analysis
- **Supplier Information**: Find local fertilizer suppliers
- **Order Management**: Place fertilizer orders

## Technical Features

### 🎨 **UI/UX**

- **Dark Theme**: Modern dark theme with green accents
- **Bilingual Support**: English and Kannada text
- **Responsive Design**: Optimized for mobile devices
- **Accessibility**: Audio support for Kannada content

### 📱 **Navigation**

- **Screen-to-Screen Navigation**: Seamless flow between features
- **Back Navigation**: Proper navigation stack management
- **Deep Linking**: Direct access to specific features

### 🔧 **Dependencies**

- `image_picker`: For camera and gallery access
- `fl_chart`: For analytics and chart visualization
- `flutter`: Core Flutter framework

## Project Structure

```
lib/
├── main.dart                 # App entry point with theme configuration
└── screens/
    ├── login_screen.dart     # Farmer login screen
    ├── dashboard_screen.dart # Main dashboard with summary cards
    ├── farm_list_screen.dart # Farm and crop management
    ├── farm_map_screen.dart  # Interactive map with Mapbox
    ├── analysis_screen.dart  # AI image analysis
    ├── analysis_detail_screen.dart # Disease detail information
    ├── fertilizer_screen.dart # Fertilizer recommendations
    ├── disease_info_screen.dart # Disease information library
    └── analytics_screen.dart # Charts and analytics
```

## Getting Started

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd try1
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Development

The app uses mock data for all functionality. To connect to a real backend:

1. Replace mock data with API calls
2. Implement authentication
3. Add real image analysis integration
4. Connect to Mapbox services
5. Implement audio playback for Kannada content

## Mock Data Features

- **User Authentication**: Simulated login with navigation
- **Crop Health Data**: Mock statistics for dashboard
- **Disease Detection**: Simulated AI analysis results
- **Fertilizer Recommendations**: Static fertilizer list
- **Analytics**: Mock chart data with realistic values

## Future Enhancements

- [ ] Real backend integration
- [ ] Live camera analysis
- [ ] Push notifications
- [ ] Offline support
- [ ] Multi-language support
- [ ] User profiles and settings
- [ ] Data export functionality
- [ ] Social sharing features

## Contributing

This is a frontend-only implementation using mock data. For production use:

1. Implement real backend APIs
2. Add proper error handling
3. Implement data persistence
4. Add comprehensive testing
5. Optimize for performance

## License

This project is for demonstration purposes. All rights reserved.
