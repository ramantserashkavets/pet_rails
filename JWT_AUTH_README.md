# JWT Authentication Server

This Rails server is configured as an authentication server with JWT tokens.

## Localization

The server supports English (`en`) and Russian (`ru`) languages. The language is determined by the `Accept-Language` header:

```bash
# English
curl -H "Accept-Language: en" ...

# Russian
curl -H "Accept-Language: ru" ...
```

English is used by default.

## API Endpoints

### 1. User Registration
```bash
POST /auth/register
Content-Type: application/json

{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "password_confirmation": "password123",
  "age": 30
}
```

**Response:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "age": 30,
    "active": true
  }
}
```

### 2. Login
```bash
POST /auth/login
Content-Type: application/json

{
  "email": "john@example.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "age": 30,
    "active": true
  }
}
```

### 3. Token Verification
```bash
POST /auth/verify
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...
```

**Response:**
```json
{
  "valid": true,
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "age": 30,
    "active": true
  }
}
```

## Protected Endpoints

To access protected endpoints, you need to pass the token in the header:

```bash
GET /users/index
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...
```

## Usage in Other Controllers

To protect a controller, add the `Authorizable` concern:

```ruby
class YourController < ApplicationController
  include Authorizable  # Requires JWT token for all actions
  
  # Or skip for specific actions:
  skip_before_action :authorize_request, only: [:index]
  
  def some_action
    # Access current user via current_user
    current_user.email
  end
end
```

## JWT Parameters

- **Token expiration:** 24 hours (configurable in `JsonWebToken.encode`)
- **Secret key:** Uses `Rails.application.credentials.secret_key_base`

## Testing with curl

```bash
# Registration
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{"name":"Test User","email":"test@test.com","password":"password123","password_confirmation":"password123"}'

# Login
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"password123"}'

# Token verification
curl -X POST http://localhost:3000/auth/verify \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"

# Protected endpoint
curl http://localhost:3000/users/index \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

## Project Structure

- `app/services/json_web_token.rb` - JWT service
- `app/controllers/authentication_controller.rb` - Authentication controller
- `app/controllers/concerns/authorizable.rb` - Concern for protecting controllers
- `app/models/user.rb` - User model with `has_secure_password`
