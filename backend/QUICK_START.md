# Quick Start Guide - FastAPI Backend

## ✅ What's Been Created

### Backend Files:
1. **database.py** - SQLite database setup
2. **models.py** - Database models (User, Favorite, Collection, Visit History)
3. **schemas.py** - Pydantic schemas for validation
4. **auth.py** - JWT authentication logic
5. **crud.py** - Database operations
6. **main_new.py** - FastAPI application with all endpoints
7. **requirements.txt** - Python dependencies

## 🚀 Installation Steps

### Step 1: Install Dependencies

```powershell
cd C:\HKUST\Year4 Fall\COMP4521\project\backend
pip install -r requirements.txt
```

### Step 2: Run the Backend

```powershell
python main_new.py
```

The server will start at: **http://localhost:8000**

### Step 3: Test the API

Open your browser to: **http://localhost:8000/docs**

You'll see the Swagger UI with all API endpoints!

## 📋 Quick Test

### 1. Create a User (Signup)

Go to: http://localhost:8000/docs

Click on **POST /auth/signup** → **Try it out**

Use this JSON:
```json
{
  "email": "test@example.com",
  "username": "testuser",
  "password": "password123",
  "full_name": "Test User"
}
```

Click **Execute**. You'll get back an access token!

### 2. Login

Click on **POST /auth/login** → **Try it out**

Enter:
- **username**: testuser
- **password**: password123

Click **Execute**. Copy the `access_token` from the response.

### 3. Authorize All Requests

Click the **Authorize** button (🔒 icon at top right)

Enter: `Bearer YOUR_TOKEN_HERE`

Now you can test all protected endpoints!

## 🗄️ Database

The database file `restaurant_app.db` will be created automatically when you run the server.

You can view it with:
- DB Browser for SQLite
- SQLite Viewer VS Code extension

## 📱 Connect Flutter App

In your Flutter app, use these endpoints:

**Base URL**: `http://10.0.2.2:8000` (Android Emulator)  
**Base URL**: `http://localhost:8000` (iOS Simulator)

## 🔑 API Authentication Flow

1. **Signup**: `POST /auth/signup` → Get token
2. **Login**: `POST /auth/login` → Get token
3. **Use Token**: Add header: `Authorization: Bearer TOKEN`
4. **Access Protected Routes**: All other endpoints

## 📊 Available Endpoints

### Authentication
- ✅ Signup
- ✅ Login
- ✅ Get current user

### Favorites
- ✅ Get all favorites
- ✅ Add favorite
- ✅ Remove favorite
- ✅ Check if favorite

### Collections
- ✅ CRUD operations
- ✅ Add/remove restaurants
- ✅ Get collection restaurants

### Visit History
- ✅ CRUD operations
- ✅ Get all visits
- ✅ Get visits by restaurant

### Statistics
- ✅ Get dining statistics

## ⚠️ Important Notes

1. **Secret Key**: Change `SECRET_KEY` in `auth.py` before production!
2. **CORS**: Currently allows all origins (`*`) - restrict in production
3. **Database**: SQLite is for development - use PostgreSQL for production
4. **Tokens**: Expire after 30 minutes

## 🐛 Troubleshooting

### "Module not found" error
```powershell
pip install -r requirements.txt
```

### "Address already in use" error
Kill the process using port 8000 or use a different port:
```powershell
python -c "import uvicorn; uvicorn.run('main_new:app', host='0.0.0.0', port=8001)"
```

### Database locked
Close any DB browser applications.

## 📚 Next Steps

1. Test all endpoints in Swagger UI
2. Integrate with Flutter app
3. Sync local data to backend
4. Add data migration scripts

## 🎉 Success!

Your backend is ready! The database has:
- ✅ User authentication
- ✅ Favorites syncing
- ✅ Collections management  
- ✅ Visit history tracking
- ✅ Statistics calculation

All with JWT security and SQLite storage! 🚀
