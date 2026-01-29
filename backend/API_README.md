# Restaurant Picker Backend API

FastAPI backend with SQLite database and JWT authentication.

## Features

- ✅ JWT Authentication (Login/Signup)
- ✅ User Management
- ✅ Favorites System
- ✅ Collections Management
- ✅ Visit History Tracking
- ✅ Statistics API
- ✅ SQLite Database (no server needed)

## Installation

### 1. Install Dependencies

```bash
cd backend
pip install -r requirements.txt
```

### 2. Run the Server

```bash
python main_new.py
```

Or use uvicorn directly:

```bash
uvicorn main_new:app --reload --host 0.0.0.0 --port 8000
```

The API will be available at: `http://localhost:8000`

### 3. View API Documentation

- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`

## API Endpoints

### Authentication

- `POST /auth/signup` - Register new user
- `POST /auth/login` - Login and get JWT token
- `GET /users/me` - Get current user info

### Favorites

- `GET /favorites` - Get all favorites
- `POST /favorites/{restaurant_id}` - Add to favorites
- `DELETE /favorites/{restaurant_id}` - Remove from favorites
- `GET /favorites/{restaurant_id}/check` - Check if favorited

### Collections

- `GET /collections` - Get all collections
- `POST /collections` - Create collection
- `GET /collections/{id}` - Get collection details
- `PUT /collections/{id}` - Update collection
- `DELETE /collections/{id}` - Delete collection
- `POST /collections/{id}/items/{restaurant_id}` - Add restaurant to collection
- `DELETE /collections/{id}/items/{restaurant_id}` - Remove from collection

### Visit History

- `GET /visits` - Get all visits
- `GET /visits/restaurant/{restaurant_id}` - Get visits for restaurant
- `POST /visits` - Log new visit
- `PUT /visits/{id}` - Update visit
- `DELETE /visits/{id}` - Delete visit

### Statistics

- `GET /statistics` - Get dining statistics

## Database

SQLite database file: `restaurant_app.db`

Tables:
- `users` - User accounts
- `favorites` - User favorites
- `collections` - Custom collections
- `collection_items` - Restaurants in collections
- `visit_history` - Visit logs with ratings and notes

## Security

- Passwords are hashed using bcrypt
- JWT tokens expire after 30 minutes
- All endpoints (except auth) require authentication

## Testing with cURL

### Signup
```bash
curl -X POST "http://localhost:8000/auth/signup" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "username": "testuser",
    "password": "password123",
    "full_name": "Test User"
  }'
```

### Login
```bash
curl -X POST "http://localhost:8000/auth/login" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=testuser&password=password123"
```

### Get User Info (with token)
```bash
curl -X GET "http://localhost:8000/users/me" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

## Environment Variables

You can customize these in `auth.py`:

- `SECRET_KEY` - JWT secret key (change in production!)
- `ALGORITHM` - JWT algorithm (HS256)
- `ACCESS_TOKEN_EXPIRE_MINUTES` - Token expiration time (30)

## Production Deployment

1. Change `SECRET_KEY` in `auth.py`
2. Update CORS origins in `main_new.py`
3. Use PostgreSQL instead of SQLite
4. Set up HTTPS
5. Use environment variables for secrets

## Troubleshooting

### Database Locked Error
If you get "database is locked", close any DB browser tools.

### Import Errors
Make sure all dependencies are installed:
```bash
pip install -r requirements.txt
```

### CORS Errors
Update `allow_origins` in `main_new.py` to include your Flutter app's URL.
