# FastAPI Mobile App Backend

A simple backend server built with FastAPI for testing basic mobile app functionality including user registration, login, and profile management.

## Features

- **User Registration**: Register new users with email, username, and password
- **User Login**: Authenticate users and receive JWT access tokens
- **Get User Info**: Retrieve current user's profile information
- **Update Profile**: Edit personal data (username, email, full name)
- **Delete Account**: Remove user account
- **JWT Authentication**: Secure endpoints with bearer token authentication

## Setup

1. Install dependencies:
```bash
pip install -r requirements.txt
```

2. Run the server:
```bash
python main.py
```

The server will start at `http://localhost:8000`

## API Documentation

Once the server is running, you can access:
- **Interactive API docs (Swagger UI)**: http://localhost:8000/docs
- **Alternative API docs (ReDoc)**: http://localhost:8000/redoc

## API Endpoints

### Public Endpoints

#### GET `/`
Root endpoint - returns welcome message

#### POST `/register`
Register a new user

**Request Body:**
```json
{
  "email": "user@example.com",
  "username": "username",
  "password": "password123",
  "full_name": "John Doe" // optional
}
```

**Response (201):**
```json
{
  "email": "user@example.com",
  "username": "username",
  "full_name": "John Doe"
}
```

#### POST `/login`
Login and receive access token

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

**Response (200):**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "bearer"
}
```

### Protected Endpoints (Require Authentication)

Include the token in the Authorization header:
```
Authorization: Bearer <your_access_token>
```

#### GET `/me`
Get current user's information

**Response (200):**
```json
{
  "email": "user@example.com",
  "username": "username",
  "full_name": "John Doe"
}
```

#### PUT `/me`
Update current user's information

**Request Body (all fields optional):**
```json
{
  "username": "newusername",
  "email": "newemail@example.com",
  "full_name": "Jane Doe"
}
```

**Response (200):**
```json
{
  "email": "newemail@example.com",
  "username": "newusername",
  "full_name": "Jane Doe"
}
```

#### DELETE `/me`
Delete current user's account

**Response (204):** No content

## Testing

Run the test script to test all endpoints:
```bash
python test_api.py
```

Make sure the server is running before running the tests.

## Notes

- This implementation uses an in-memory database (dictionary). In production, replace this with a real database (PostgreSQL, MongoDB, etc.)
- Change the `SECRET_KEY` in `main.py` to a secure random string in production
- Tokens expire after 30 minutes by default
- Passwords are hashed using bcrypt before storage

## Security Considerations for Production

1. Use environment variables for sensitive data (SECRET_KEY, database credentials)
2. Implement rate limiting to prevent brute force attacks
3. Add CORS middleware if frontend is on different domain
4. Use HTTPS in production
5. Implement proper database with connection pooling
6. Add input validation and sanitization
7. Implement refresh tokens for better security
8. Add email verification for registration
9. Implement password reset functionality
