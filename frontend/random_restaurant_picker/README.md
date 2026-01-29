# What Should I Eat? 🍽️

A Flutter mobile application that helps users discover restaurants in Hong Kong through random selection. Features include advanced filtering, favorites management, visit history tracking, and integrated map navigation.

## 📱 Features

### Core Functionality
- **Random Restaurant Picker**: Smart random selection from 12,495+ Hong Kong restaurants
- **Advanced Filtering**: Filter by cuisine, district, price range, rating, and visit status
- **Smart Search**: Real-time search across restaurant names, cuisines, and districts
- **Filtered Random Pick**: Random selection respects active filters

### User Management
- **Authentication System**: JWT-based login/registration with FastAPI backend
- **Profile Management**: Edit profile, change password, view statistics
- **Multi-language Support**: English and Traditional Chinese
- **Theme Customization**: Dark mode and multiple color themes

### Data Management
- **Favorites**: Save and manage favorite restaurants
- **Collections**: Create custom restaurant collections (e.g., "Date Night", "Quick Lunch")
- **Visit History**: Track restaurant visits with ratings, notes, and photos
- **Recent Picks**: Auto-saved history of last 10 random picks
- **Cloud Sync**: Sync favorites, collections, and visits across devices

### Map & Navigation
- **Interactive Map**: OpenStreetMap integration showing all restaurants
- **Restaurant Markers**: Tap markers to view restaurant details
- **Get Directions**: One-tap navigation via Google Maps/Apple Maps
- **Pre-geocoded Data**: All 12,495 restaurants have GPS coordinates

### Analytics
- **Dining Statistics**: View visit frequency, favorite cuisines, spending patterns
- **District Analysis**: Track most visited districts
- **Rating Trends**: Analyze your rating history

## 🏗️ Architecture

### System Architecture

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

### Key User Flows

```mermaid
%%{init: {'theme':'base', 'themeVariables': { 'fontSize':'13px'}}}%%
graph TB
    Start(["<b>User Opens App</b>"]) --> CheckAuth{"<b>Authenticated?</b>"}
    
    CheckAuth -->|No| Login["<b>Login/Register</b>"]
    Login --> GetToken["<b>Get JWT Token</b>"]
    GetToken --> Home["<b>Home Screen</b>"]
    
    CheckAuth -->|Yes| Home
    
    Home --> Action{"<b>User Action</b>"}
    
    Action -->|Random Pick| Filter["<b>Apply Filters</b>"]
    Filter --> Query["<b>Query Local DB</b>"]
    Query --> Pick["<b>Random Result</b>"]
    
    Action -->|Add Favorite| LocalSave["<b>Save Local</b>"]
    LocalSave --> CloudSync["<b>Sync Cloud</b>"]
    
    Action -->|View Map| LoadMap["<b>Load Markers</b>"]
    
    Action -->|Track Visit| RecordVisit["<b>Record Visit</b>"]
    
    Action -->|Refresh| SyncData["<b>Fetch Backend</b>"]
    SyncData --> UpdateLocal["<b>Update Local</b>"]
    
    style Start fill:#b3ffb3,stroke:#006600,stroke-width:2px,color:#000
    style Home fill:#b3d9ff,stroke:#003d66,stroke-width:2px,color:#000
    style Login fill:#ffd699,stroke:#995c00,stroke-width:2px,color:#000
    style Filter fill:#d4b3ff,stroke:#4d0099,stroke-width:2px,color:#000
    style LocalSave fill:#b3ffb3,stroke:#006600,stroke-width:2px,color:#000
    style CloudSync fill:#ffb3d9,stroke:#990033,stroke-width:2px,color:#000
    style LoadMap fill:#d9ffb3,stroke:#4d6600,stroke-width:2px,color:#000
```

### Database Schema

```mermaid
erDiagram
    RESTAURANTS {
        integer id PK
        text license_no
        text name
        text district
        text address
        text cuisine
        integer price_range
        real rating
        real latitude
        real longitude
        text opening_hours
        text phone
    }
    
    RECENT_PICKS {
        integer id PK
        integer restaurant_id FK
        text picked_at
    }
    
    COLLECTIONS {
        integer id PK
        text name
        text description
        text created_at
    }
    
    COLLECTION_ITEMS {
        integer id PK
        integer collection_id FK
        integer restaurant_id FK
        text added_at
    }
    
    VISIT_HISTORY {
        integer id PK
        integer restaurant_id FK
        text visit_date
        integer rating
        text notes
        text photo_path
        real spending_amount
    }
    
    USERS {
        integer id PK
        text username UK
        text email UK
        text hashed_password
        text full_name
        text created_at
    }
    
    FAVORITES {
        integer id PK
        integer user_id FK
        integer restaurant_id
        text created_at
    }
    
    USER_COLLECTIONS {
        integer id PK
        integer user_id FK
        text name
        text description
        text created_at
    }
    
    USER_COLLECTION_ITEMS {
        integer id PK
        integer collection_id FK
        integer restaurant_id
        text added_at
    }
    
    USER_VISIT_HISTORY {
        integer id PK
        integer user_id FK
        integer restaurant_id
        text visit_date
        integer rating
        text notes
        text photo_path
        real spending_amount
    }
    
    USER_RECENT_PICKS {
        integer id PK
        integer user_id FK
        integer restaurant_id
        text picked_at
    }
    
    RESTAURANTS ||--o{ RECENT_PICKS : "picked"
    RESTAURANTS ||--o{ COLLECTION_ITEMS : "in"
    RESTAURANTS ||--o{ VISIT_HISTORY : "visited"
    COLLECTIONS ||--o{ COLLECTION_ITEMS : "contains"
    
    USERS ||--o{ FAVORITES : "has"
    USERS ||--o{ USER_COLLECTIONS : "owns"
    USERS ||--o{ USER_VISIT_HISTORY : "records"
    USERS ||--o{ USER_RECENT_PICKS : "picks"
    USER_COLLECTIONS ||--o{ USER_COLLECTION_ITEMS : "contains"
```

### Frontend (Flutter)
- **Framework**: Flutter 3.24.5 / Dart 3.5.4
- **State Management**: Provider pattern
- **Local Database**: SQLite (sqflite)
- **Maps**: flutter_map + latlong2 (OpenStreetMap)
- **Internationalization**: flutter_localizations
- **HTTP Client**: http package for API calls

### Backend (FastAPI)
- **Framework**: FastAPI (Python)
- **Database**: SQLite with SQLAlchemy ORM
- **Authentication**: JWT tokens (python-jose)
- **Password Hashing**: passlib with bcrypt
- **API Endpoints**: RESTful API for user data sync

### Data Pipeline
- **Source**: FEHD (Food and Environmental Hygiene Department) licensed restaurants
- **Processing**: Python scripts for data cleaning and geocoding
- **Geocoding**: geopy + Nominatim (OpenStreetMap) - 100% coverage
- **Storage**: CSV → SQLite database

## 📂 Project Structure

```
project/
├── frontend/random_restaurant_picker/
│   ├── lib/
│   │   ├── screens/           # UI screens
│   │   ├── services/          # Business logic & API
│   │   ├── providers/         # State management
│   │   ├── data/              # Models & sample data
│   │   └── l10n/              # Localization files
│   └── assets/                # CSV data & images
├── backend/
│   ├── main_new.py            # FastAPI application
│   ├── models.py              # SQLAlchemy models
│   ├── schemas.py             # Pydantic schemas
│   ├── crud.py                # Database operations
│   ├── auth.py                # JWT authentication
│   └── database.py            # Database configuration
└── data/
    ├── filtered_restaurants_final.csv      # Geocoded restaurant data
    ├── geocode_restaurants.py              # Geocoding script
    └── fix_missing_coordinates.py          # Data cleaning script
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.24.5 or higher
- Dart SDK 3.5.4 or higher
- Python 3.8+ (for backend)
- Android Studio / VS Code
- Android Emulator or iOS Simulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd project
   ```

2. **Install Flutter dependencies**
   ```bash
   cd frontend/random_restaurant_picker
   flutter pub get
   ```

3. **Install Python dependencies (Backend)**
   ```bash
   cd backend
   pip install fastapi uvicorn sqlalchemy python-jose passlib bcrypt python-multipart
   ```

4. **Run the backend server**
   ```bash
   cd backend
   uvicorn main_new:app --reload --host 0.0.0.0 --port 8000
   ```

5. **Update API endpoint** (if needed)
   - Edit `lib/services/api_client.dart`
   - Change `baseUrl` to your backend URL (default: `http://10.0.2.2:8000`)

6. **Run the Flutter app**
   ```bash
   cd frontend/random_restaurant_picker
   flutter run
   ```

## 📊 Data

### Restaurant Dataset
- **Total Restaurants**: 12,495
- **Source**: Hong Kong FEHD General Restaurant Licenses
- **Coverage**: All 18 districts of Hong Kong
- **Geocoding**: 100% coverage with latitude/longitude coordinates
- **Fields**: License number, name, district, address, cuisine, price range, rating, coordinates

### Geocoding Process
1. **Initial Import**: Restaurants imported from FEHD CSV data
2. **Geocoding**: Python script using Nominatim (OpenStreetMap)
   - Strategy: District-based geocoding for reliability
   - Rate limit: 1 request/second
   - Processing time: ~3.5 hours for full dataset
3. **Data Validation**: Missing coordinates filled with nearest neighbor
4. **Final Output**: `filtered_restaurants_final.csv` with complete coordinates

## 🔑 Key Features Explained

### Random Pick with Filters
When filters are applied (cuisine, district, price, etc.), the random picker **only selects from the filtered results**. This ensures every random pick respects your preferences.

### Cloud Sync
- **Automatic**: Syncs on login and after major actions
- **Manual**: Pull-to-refresh on relevant screens
- **Synced Data**: Favorites, collections, visit history, recent picks
- **Conflict Resolution**: Backend data takes precedence

### Map Integration
- **Technology**: OpenStreetMap (free, no API keys required)
- **Pre-loaded Coordinates**: All restaurants geocoded during data preparation
- **Navigation**: Opens Google Maps/Apple Maps with destination coordinates
- **No Setup Required**: Works immediately after app install

### Visit History
- **Auto-tracking**: Optional automatic visit recording
- **Manual Entry**: Add visits with custom dates
- **Rich Data**: Rating, notes, photos, spending amount
- **Statistics**: Aggregate analytics from visit data

## 🛠️ Development

### Adding New Features
1. **Models**: Add to `lib/data/sample_restaurants.dart`
2. **Database**: Update `lib/services/database_helper.dart`
3. **API**: Add endpoints in `backend/main_new.py` and CRUD operations in `backend/crud.py`
4. **Screens**: Create new screen files in `lib/screens/`
5. **State**: Add providers in `lib/providers/` if needed

### Localization
- Add translations to `lib/l10n/app_en.arb` and `app_zh.arb`
- Use `context.t('key')` for translated strings
- Rebuild after adding translations: `flutter pub get`

### Database Migrations
To reset the database (e.g., after updating restaurant data):
1. Uninstall the app, or
2. Use "Clear Data" in app settings, or
3. Delete the SQLite file manually

## 📝 API Endpoints (Backend)

### Authentication
- `POST /register` - Create new user account
- `POST /token` - Login and get JWT token
- `GET /users/me` - Get current user profile

### Favorites
- `GET /favorites` - Get user's favorite restaurants
- `POST /favorites/{restaurant_id}` - Add/remove favorite
- `POST /favorites/sync` - Sync favorites from client

### Collections
- `GET /collections` - Get all collections
- `POST /collections` - Create new collection
- `PUT /collections/{id}` - Update collection
- `DELETE /collections/{id}` - Delete collection

### Visit History
- `GET /visits` - Get all visits
- `POST /visits` - Create visit record
- `PUT /visits/{id}` - Update visit
- `DELETE /visits/{id}` - Delete visit
- `POST /visits/sync` - Sync visits from client

### Recent Picks
- `GET /recent-picks` - Get recent picks
- `POST /recent-picks` - Add recent pick
- `POST /recent-picks/sync` - Sync recent picks

### Statistics
- `GET /statistics` - Get user dining statistics

## 🧪 Testing

Run Flutter tests:
```bash
flutter test
```

Test backend API:
```bash
cd backend
python test_api.py
```

## 📦 Build

### Android APK
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## 🐛 Known Issues & Solutions

### Issue: "Get Directions" not working
**Solution**: Delete and reinstall the app to reload geocoded data, or clear app data.

### Issue: Backend connection failed
**Solution**: Check `lib/services/api_client.dart` baseUrl. For Android emulator use `10.0.2.2:8000`, for physical device use your computer's IP address.

### Issue: Database not updating after CSV change
**Solution**: Clear app data or reinstall to force database reload.

## 🤝 Contributing

Contributions are welcome! Please follow these steps:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## 📄 License

This project is for educational purposes (HKUST COMP4521).

## 🙏 Acknowledgments

- **FEHD**: Restaurant license data
- **OpenStreetMap**: Free geocoding and map tiles
- **Flutter Community**: Excellent packages and documentation
- **FastAPI**: Modern Python web framework
