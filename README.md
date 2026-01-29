# What Should I Eat? 🍽️

A full-stack Flutter mobile application that helps users discover restaurants in Hong Kong through intelligent random selection. Features advanced filtering, cloud synchronization, and personalized dining history tracking across 12,495+ licensed restaurants.

[![Flutter](https://img.shields.io/badge/Flutter-3.24.5-blue.svg)](https://flutter.dev/)
[![FastAPI](https://img.shields.io/badge/FastAPI-Latest-green.svg)](https://fastapi.tiangolo.com/)
[![Python](https://img.shields.io/badge/Python-3.8+-yellow.svg)](https://www.python.org/)

---

## 📋 Table of Contents

- [Quick Start](#-quick-start)
  - [Backend Setup](#1-backend-setup)
  - [Frontend Setup](#2-frontend-setup)
- [Features](#-features)
- [Architecture](#-architecture)
- [Project Structure](#-project-structure)
- [Detailed Documentation](#-detailed-documentation)
- [Platform-Specific Setup](#-platform-specific-setup)
- [API Reference](#-api-reference)
- [Database Schema](#-database-schema)
- [Development Guide](#-development-guide)
- [Troubleshooting](#-troubleshooting)

---

## 🚀 Quick Start

### Prerequisites
- **Flutter SDK**: 3.24.5 or higher
- **Dart SDK**: 3.5.4 or higher
- **Python**: 3.8 or higher
- **IDE**: Android Studio, VS Code, or Xcode
- **Emulator/Simulator**: Android Emulator, iOS Simulator, or Physical Device

### 1. Backend Setup

```powershell
# Navigate to backend directory
cd backend

# Create and activate virtual environment (first time only)
python -m venv .venv
.\.venv\Scripts\Activate.ps1

# Install dependencies (first time only)
pip install -r requirements.txt

# Start the backend server
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

**Backend will be running at:** `http://localhost:8000`
- **API Documentation:** http://localhost:8000/docs
- **Alternative Docs:** http://localhost:8000/redoc

### 2. Frontend Setup

```powershell
# Navigate to frontend directory
cd frontend/random_restaurant_picker

# Install Flutter dependencies (first time only)
flutter pub get

# Check available devices
flutter devices

# Run the app
flutter run
```

**That's it!** The app should now be running on your device/emulator.

---

## 📱 Features

### Core Functionality
- ✅ **Random Restaurant Picker** - Smart random selection from 12,495+ Hong Kong restaurants
- ✅ **Advanced Filtering** - Filter by cuisine, district, price range, rating, and visit status
- ✅ **Smart Search** - Real-time search across restaurant names, cuisines, and districts
- ✅ **Filtered Random Pick** - Random selection respects active filters

### User Management
- ✅ **Authentication System** - JWT-based login/registration with FastAPI backend
- ✅ **Profile Management** - Edit profile, change password, view statistics
- ✅ **Multi-language Support** - English and Traditional Chinese (唔知食乜好?)
- ✅ **Theme Customization** - Dark mode and multiple color themes

### Data Management
- ✅ **Favorites** - Save and manage favorite restaurants
- ✅ **Collections** - Create custom restaurant collections (e.g., "Date Night", "Quick Lunch")
- ✅ **Visit History** - Track restaurant visits with ratings, notes, and photos
- ✅ **Recent Picks** - Auto-saved history of last 10 random picks
- ✅ **Cloud Sync** - Sync favorites, collections, and visits across devices

### Map & Navigation
- ✅ **Interactive Map** - OpenStreetMap integration showing all 12,495 restaurants
- ✅ **Restaurant Markers** - Tap markers to view restaurant details
- ✅ **Get Directions** - One-tap navigation via Google Maps/Apple Maps
- ✅ **Pre-geocoded Data** - All restaurants have GPS coordinates

### Analytics
- ✅ **Dining Statistics** - View visit frequency, favorite cuisines, spending patterns
- ✅ **District Analysis** - Track most visited districts
- ✅ **Rating Trends** - Analyze your rating history

---

## 🏗️ Architecture

### System Overview

```mermaid
%%{init: {'theme':'base', 'themeVariables': { 'fontSize':'14px'}}}%%
graph LR
    subgraph Client["<b>Client Layer</b>"]
        UI["<b>Flutter UI</b><br/>17 Screens"]
        Provider["<b>State Management</b><br/>Filter & Theme"]
    end
    
    subgraph Service["<b>Service Layer</b>"]
        Auth["<b>Auth Service</b>"]
        DataSync["<b>Data Sync</b>"]
        API["<b>API Clients</b>"]
    end
    
    subgraph Data["<b>Data Layer</b>"]
        SQLite[("<b>SQLite DB</b><br/>Local Storage")]
        CSV["<b>Restaurant CSV</b><br/>12,495 Records"]
    end
    
    subgraph Backend["<b>Backend</b>"]
        FastAPI["<b>FastAPI Server</b><br/>JWT Auth"]
        BackendDB[("<b>SQLite DB</b><br/>Cloud Storage")]
    end
    
    subgraph External["<b>External</b>"]
        Maps["<b>Maps</b><br/>OSM/Google/Apple"]
    end
    
    UI --> Auth
    UI --> DataSync
    UI --> API
    Auth --> SQLite
    DataSync --> SQLite
    API --> FastAPI
    SQLite -.-> CSV
    FastAPI --> BackendDB
    UI -.-> Maps
    
    style UI fill:#b3d9ff,stroke:#003d66,stroke-width:2px,color:#000
    style Provider fill:#d4b3ff,stroke:#4d0099,stroke-width:2px,color:#000
    style Auth fill:#ffd699,stroke:#995c00,stroke-width:2px,color:#000
    style DataSync fill:#ffd699,stroke:#995c00,stroke-width:2px,color:#000
    style API fill:#ffd699,stroke:#995c00,stroke-width:2px,color:#000
    style SQLite fill:#b3ffb3,stroke:#006600,stroke-width:2px,color:#000
    style CSV fill:#b3ffb3,stroke:#006600,stroke-width:2px,color:#000
    style FastAPI fill:#ffb3d9,stroke:#990033,stroke-width:2px,color:#000
    style BackendDB fill:#ffb3d9,stroke:#990033,stroke-width:2px,color:#000
    style Maps fill:#d9ffb3,stroke:#4d6600,stroke-width:2px,color:#000
```

### Technology Stack

**Frontend (Flutter)**
- Framework: Flutter 3.24.5 / Dart 3.5.4
- State Management: Provider pattern
- Local Database: SQLite (sqflite)
- Maps: flutter_map + OpenStreetMap
- Localization: flutter_localizations (EN, ZH)
- HTTP Client: http package

**Backend (Python)**
- Framework: FastAPI
- Database: SQLite + SQLAlchemy ORM
- Authentication: JWT (python-jose)
- Password Hashing: passlib with bcrypt
- Server: Uvicorn (ASGI)

**External Services**
- Maps: OpenStreetMap (free, no API key)
- Navigation: Google Maps / Apple Maps
- Geocoding: Nominatim (OpenStreetMap)

---

## 📂 Project Structure

```
project/
├── frontend/
│   └── random_restaurant_picker/          # Flutter Mobile App
│       ├── lib/
│       │   ├── screens/                   # 17 UI Screens
│       │   ├── services/                  # 12 Business Logic Services
│       │   ├── providers/                 # State Management (Filter, Theme)
│       │   ├── models/                    # Data Models
│       │   ├── l10n/                      # Localization (EN, ZH)
│       │   └── main.dart                  # App Entry Point
│       ├── assets/
│       │   └── data/
│       │       └── filtered_restaurants_final.csv  # 12,495 Restaurants
│       └── pubspec.yaml
│
├── backend/                               # FastAPI Backend Server
│   ├── main.py                           # FastAPI Application
│   ├── models.py                         # SQLAlchemy Database Models
│   ├── schemas.py                        # Pydantic Request/Response Schemas
│   ├── crud.py                           # Database CRUD Operations
│   ├── auth.py                           # JWT Authentication Logic
│   ├── database.py                       # SQLite Configuration
│   ├── requirements.txt                  # Python Dependencies
│   └── restaurant_app.db                 # SQLite Database (auto-created)
│
├── data/                                  # Data Processing Scripts
│   ├── fehd_general_restaurants.csv       # Raw FEHD Data
│   ├── geocode_restaurants.py             # Geocoding Script
│   └── fix_missing_coordinates.py         # Data Cleaning
│
└── README.md                              # This File
```

---

## 📚 Detailed Documentation

### Frontend Documentation
- **Main README**: [`frontend/random_restaurant_picker/README.md`](frontend/random_restaurant_picker/README.md)
  - Complete Flutter app documentation
  - Feature explanations
  - Database schema (frontend)
  - Development guide
  - Troubleshooting

### Backend Documentation
- **API Documentation**: [`backend/API_README.md`](backend/API_README.md)
  - Complete API reference
  - All endpoint details
  - Authentication flow
  - Testing examples
  
- **Quick Start Guide**: [`backend/QUICK_START.md`](backend/QUICK_START.md)
  - Step-by-step setup
  - Quick testing guide
  - Common issues & solutions

- **Backend README**: [`backend/README.md`](backend/README.md)
  - Backend overview
  - Installation instructions
  - Security considerations

---

## 🖥️ Platform-Specific Setup

### Android Emulator

```powershell
# Backend must use 10.0.2.2 for emulator to access localhost
# Update lib/services/api_client.dart:
# baseUrl = 'http://10.0.2.2:8000'

flutter run -d <android-emulator-id>
```

### Physical Device (Android/iOS)

```powershell
# Find your computer's IP address
ipconfig  # Windows
ifconfig  # Mac/Linux

# Update lib/services/api_client.dart:
# baseUrl = 'http://<YOUR_IP>:8000'
# Example: 'http://192.168.1.100:8000'

# Make sure phone and computer are on same WiFi network
flutter run -d <device-id>
```

---

## 🔌 API Reference

### Base URLs
 
- **API Docs**: `http://localhost:8000/docs`

### Authentication Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/auth/signup` | Register new user |
| POST | `/auth/login` | Login and get JWT token |
| GET | `/users/me` | Get current user info |
| PUT | `/users/me` | Update user profile |
| POST | `/users/me/change-password` | Change password |

### Favorites Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/favorites` | Get all favorites |
| POST | `/favorites/{restaurant_id}` | Add to favorites |
| DELETE | `/favorites/{restaurant_id}` | Remove from favorites |
| GET | `/favorites/{restaurant_id}/check` | Check if favorited |

### Collections Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/collections` | Get all collections |
| POST | `/collections` | Create collection |
| GET | `/collections/{id}` | Get collection details |
| PUT | `/collections/{id}` | Update collection |
| DELETE | `/collections/{id}` | Delete collection |
| POST | `/collections/{id}/items/{restaurant_id}` | Add to collection |
| DELETE | `/collections/{id}/items/{restaurant_id}` | Remove from collection |

### Visit History Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/visits` | Get all visits |
| GET | `/visits/restaurant/{restaurant_id}` | Get visits for restaurant |
| POST | `/visits` | Log new visit |
| PUT | `/visits/{id}` | Update visit |
| DELETE | `/visits/{id}` | Delete visit |

### Statistics Endpoint

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/statistics` | Get dining statistics |

**Full API Documentation**: Visit http://localhost:8000/docs after starting backend

---

## 🗄️ Database Schema

### Frontend Database (SQLite - Local)

**Tables:**
1. **restaurants** (12,495 records)
   - Restaurant data with GPS coordinates
   - Fields: id, name, cuisine, district, address, price, rating, latitude, longitude

2. **recent_picks**
   - Last 10 random picks with timestamps

3. **collections**
   - User-created collections with name, icon, color

4. **collection_items**
   - Many-to-many relationship between collections and restaurants

5. **visit_history**
   - Visit records with rating, notes, photos, spending

### Backend Database (SQLite - Cloud)

**Tables:**
1. **users**
   - User accounts with hashed passwords

2. **favorites**
   - User favorites (synced from devices)

3. **collections**
   - User collections (synced from devices)

4. **collection_items**
   - Collection items (synced from devices)

5. **visit_history**
   - Visit history (synced from devices)

6. **recent_picks**
   - Recent picks (synced from devices)

**Detailed Schema**: See [Frontend README - Database Schema](frontend/random_restaurant_picker/README.md#database-schema)

---

## 🛠️ Development Guide

### Adding New Features

1. **Create Model** (if needed)
   ```dart
   // lib/models/your_model.dart
   class YourModel {
     final int id;
     final String name;
     // ...
   }
   ```

2. **Update Database**
   ```dart
   // lib/services/database_helper.dart
   // Add new table in _createDB method
   ```

3. **Add API Endpoint**
   ```python
   # backend/main.py
   @app.get("/your-endpoint")
   def your_function():
       # ...
   ```

4. **Create Screen**
   ```dart
   // lib/screens/your_screen.dart
   class YourScreen extends StatelessWidget {
     // ...
   }
   ```

5. **Add Route**
   ```dart
   // lib/main.dart
   '/your-route': (context) => YourScreen(),
   ```

### Localization

Add translations to both language files:

```json
// lib/l10n/app_en.arb
{
  "your_key": "Your English Text"
}

// lib/l10n/app_zh.arb
{
  "your_key": "你的中文文本"
}
```

Use in code:
```dart
Text(context.t('your_key'))
```

### Testing

**Flutter Tests:**
```powershell
cd frontend/random_restaurant_picker
flutter test
```

**Backend Tests:**
```powershell
cd backend
python test_api.py
```

### Building for Release

**Android APK:**
```powershell
cd frontend/random_restaurant_picker
flutter build apk --release
```

**iOS:**
```powershell
flutter build ios --release
```

**Windows:**
```powershell
flutter build windows --release
```

---

## 🐛 Troubleshooting

### Common Issues

#### Backend Connection Failed

**Problem:** App shows "Connection failed" or "Network error"

**Solutions:**
1. Check backend is running: Visit http://localhost:8000
2. Verify API base URL in `lib/services/api_client.dart`:
   - Android Emulator: `http://10.0.2.2:8000`
   - iOS Simulator: `http://localhost:8000`
   - Physical Device: `http://<YOUR_IP>:8000`
3. Check firewall settings
4. Ensure phone and computer on same WiFi

#### Database Not Loading

**Problem:** App shows no restaurants or empty lists

**Solutions:**
1. Clear app data: Settings → Apps → What Should I Eat → Clear Data
2. Reinstall the app
3. Check CSV file exists in `assets/data/filtered_restaurants_final.csv`
4. Run `flutter clean` and `flutter pub get`

#### Map Not Showing

**Problem:** Map screen is blank or not loading

**Solutions:**
1. Check internet connection (required for map tiles)
2. Ensure GPS coordinates exist in database
3. Grant location permissions if prompted
4. Try clearing app cache

#### Authentication Errors

**Problem:** Login/signup fails or token expires

**Solutions:**
1. Check backend is running
2. Verify credentials are correct
3. Token expires after 60 minutes - re-login
4. Check backend logs for detailed errors

#### Flutter Dependencies Error

**Problem:** `flutter pub get` fails or packages not found

**Solutions:**
```powershell
flutter clean
flutter pub cache repair
flutter pub get
```

#### Backend Module Not Found

**Problem:** `ModuleNotFoundError` when running backend

**Solutions:**
```powershell
cd backend
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

#### Port Already in Use

**Problem:** `Address already in use` when starting backend

**Solutions:**
```powershell
# Kill process on port 8000
netstat -ano | findstr :8000
taskkill /PID <process-id> /F

# Or use different port
uvicorn main:app --reload --host 0.0.0.0 --port 8001
```

---

## 📊 Data Information

### Restaurant Dataset
- **Source**: Hong Kong FEHD (Food and Environmental Hygiene Department)
- **Total Records**: 12,495 licensed restaurants
- **Coverage**: All 18 districts of Hong Kong
- **Geocoding**: 100% success rate with lat/long coordinates
- **Data Fields**:
  - License Number (unique ID)
  - Restaurant Name (English & Chinese)
  - District (18 HK districts)
  - Full Address
  - Cuisine Type (20+ categories)
  - Price Range ($ to $$$$)
  - Rating (0-5 stars)
  - GPS Coordinates (latitude, longitude)
  - Phone Number
  - Opening Hours

### Data Processing Pipeline

1. **Raw Data Import**
   - Source: `fehd_general_restaurants.csv`
   - 12,495 licensed restaurants from FEHD

2. **Geocoding** (`geocode_restaurants.py`)
   - Service: Nominatim (OpenStreetMap)
   - Strategy: District-based with address fallback
   - Rate Limit: 1 request/second
   - Processing Time: ~3.5 hours
   - Success Rate: 100%

3. **Data Validation** (`fix_missing_coordinates.py`)
   - Verify coordinates within HK bounds
   - Fill missing data with nearest neighbor
   - Remove duplicates

4. **Final Output**
   - File: `filtered_restaurants_final.csv`
   - Ready for app import
   - Loaded into SQLite on first app launch

---

## 🎯 Usage Examples

### Example 1: Random Pick with Filters

1. Open app → Home screen
2. Tap filter icon (top right)
3. Select:
   - Cuisine: Japanese
   - District: Central
   - Price: $$
   - Rating: 4+ stars
4. Tap "Random Pick"
5. Get a random Japanese restaurant in Central with $$ price and 4+ rating

### Example 2: Create a Collection

1. Go to Favorites tab
2. Tap "+" button
3. Create "Date Night Restaurants"
4. Add restaurants by tapping heart icon → "Add to Collection"
5. Pick random from collection: "Date Night" → Random Pick

### Example 3: Track Visit History

1. After dining, open restaurant detail
2. Tap "Log Visit"
3. Add:
   - Visit date
   - Your rating (1-5 stars)
   - Notes ("Great sushi, try the salmon")
   - Photos (food pictures)
   - Spending amount ($250)
4. View statistics in Profile → Statistics

### Example 4: Cloud Sync Across Devices

1. Device A: Login → Add 10 favorites
2. Device B: Login with same account
3. Pull-to-refresh on Favorites screen
4. All favorites from Device A appear on Device B

---

## 🔐 Security & Privacy

### Authentication
- **JWT Tokens**: 60-minute expiration
- **Password Hashing**: Bcrypt with salt
- **Secure Storage**: iOS Keychain, Android Keystore
- **HTTPS**: Recommended for production

### Data Privacy
- User data isolated by user ID
- No cross-user data access
- Local-first: Works offline
- Optional cloud sync

### Production Considerations
1. Change `SECRET_KEY` in `backend/auth.py`
2. Update CORS origins in `backend/main.py`
3. Use PostgreSQL instead of SQLite
4. Enable HTTPS with SSL certificates
5. Use environment variables for secrets
6. Implement rate limiting
7. Add logging and monitoring
---

## 🙏 Acknowledgments

- **HKUST COMP4521** - Course framework and guidance
- **FEHD** - Restaurant license data
- **OpenStreetMap** - Free geocoding and map tiles
- **Flutter Community** - Excellent packages and documentation
- **FastAPI** - Modern Python web framework
- **Nominatim** - Geocoding service
---

## 📝 Version History

- **v1.0.0** (2025-11) - Initial release
  - 12,495 restaurants with full geocoding
  - JWT authentication
  - Offline-first with cloud sync
  - Multi-language support (EN, ZH)
  - Collections and visit history
  - Statistics and analytics

---

## 🔮 Future Enhancements

- [ ] Social features (share restaurants, follow friends)
- [ ] AI recommendations based on preferences
- [ ] Group recommendations (find restaurants everyone likes)
- [ ] Real-time table availability
- [ ] Restaurant partnerships & booking integration
- [ ] Gamification (badges, challenges, leaderboards)
- [ ] More cuisines and dietary filters
- [ ] User-submitted restaurants
- [ ] Push notifications for special offers

---

**Made with ❤️ for food lovers in Hong Kong** 🇭🇰

*Happy Dining! 唔知食乜好?*
