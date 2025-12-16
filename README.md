# Rails JWT Authentication Server

A robust Rails 7.2 authentication server implementing JWT (JSON Web Token) authentication with cookie support, domain-driven architecture, and comprehensive test coverage.

## Features

- **JWT Authentication** - Secure token-based authentication with 24-hour expiration
- **Dual Authentication** - Support for both Authorization header and signed httponly cookies
- **Domain-Driven Design** - Clean separation of concerns with domain layer
- **Input Validation** - Dry-validation for robust parameter validation
- **Internationalization** - English and Russian localization support
- **Security** - Bcrypt password hashing, CSRF protection, SQL injection prevention
- **Full Test Coverage** - 67 RSpec tests covering all authentication flows

## Tech Stack

- **Ruby** 3.3.10
- **Rails** 7.2.3
- **Database** PostgreSQL
- **Authentication** JWT + Bcrypt
- **Validation** Dry-validation 1.10.0
- **Testing** RSpec 3.13
- **Security Scanning** Brakeman
- **Code Quality** Rubocop

## Prerequisites

- Ruby 3.3.10
- PostgreSQL 16+
- Bundler 2.6.9

## Installation

1. Clone the repository:
```bash
git clone https://github.com/ramantserashkavets/pet_rails.git
cd pet_rails
```

2. Install dependencies:
```bash
bundle install
```

3. Setup database:
```bash
rails db:create
rails db:migrate
```

4. (Optional) Seed database:
```bash
rails db:seed
```

## Configuration

### Environment Variables

For production/CI environments, set:
```bash
SECRET_KEY_BASE=your_secret_key_base
DATABASE_URL=postgres://user:password@localhost:5432/dbname
```

Generate a new secret key:
```bash
rails secret
```

### Master Key

For development/production, ensure `config/master.key` exists (not committed to Git).

## API Endpoints

### Authentication

#### Register
```http
POST /auth/register
Content-Type: application/json

{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "password_confirmation": "password123",
  "age": 25,
  "active": true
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
    "age": 25,
    "active": true
  }
}
```

#### Login
```http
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
    "age": 25,
    "active": true
  }
}
```

#### Verify Token
```http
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
    "age": 25,
    "active": true
  }
}
```

#### Logout
```http
POST /auth/logout
```

**Response:**
```json
{
  "message": "Successfully logged out"
}
```

### Protected Routes

All routes under `/users/*` require authentication via:
- **Authorization Header:** `Authorization: Bearer <token>`
- **Cookie:** Automatically set after login/register

Example:
```http
GET /users/index
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...
```

## Internationalization

Set `Accept-Language` header:
- `en` - English (default)
- `ru` - Russian

```http
POST /auth/login
Accept-Language: ru
```

## Running Tests

Run the full test suite:
```bash
bundle exec rspec
```

Run with documentation format:
```bash
bundle exec rspec --format documentation
```

Run specific test file:
```bash
bundle exec rspec spec/controllers/authentication_controller_spec.rb
```

## Code Quality

### Security Scan
```bash
bin/brakeman --no-pager
```

### Linting
```bash
bin/rubocop
```

Auto-fix:
```bash
bin/rubocop -a
```

## Development

Start the Rails server:
```bash
rails server
```

Access at: http://localhost:3000

Open Rails console:
```bash
rails console
```

## Project Structure

```
app/
├── controllers/
│   ├── authentication_controller.rb    # Auth endpoints
│   ├── users_controller.rb             # Protected user routes
│   └── concerns/
│       └── authorizable.rb              # JWT authorization middleware
├── models/
│   └── user.rb                          # User model with validations
└── services/
    └── json_web_token.rb                # JWT encode/decode service

lib/domains/user/
├── base.rb                              # User CRUD operations
├── authenticate.rb                      # Authentication logic
└── validator.rb                         # Dry-validation contract

spec/
├── controllers/                         # Controller tests
├── domains/                             # Domain layer tests
├── models/                              # Model tests
├── services/                            # Service tests
└── requests/                            # Integration tests
```

## CI/CD

GitHub Actions workflow runs on every push/PR:
- Brakeman security scan
- Rubocop linting
- RSpec test suite with PostgreSQL

See `.github/workflows/ci.yml` for details.

## Docker Support

Build image:
```bash
docker build -t mytestapp .
```

Run container:
```bash
docker run -p 3000:3000 -e DATABASE_URL=postgres://... mytestapp
```

## Security Considerations

✅ **Safe to commit:**
- `config/credentials.yml.enc` (encrypted)
- `config/credentials/production.yml.enc` (encrypted)

❌ **Never commit:**
- `config/master.key`
- `config/credentials/production.key`
- `.env` files with secrets

## License

This project is available for educational and portfolio purposes.

## Author

Roman
- GitHub: [@ramantserashkavets](https://github.com/ramantserashkavets)
