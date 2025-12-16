# GitHub Secrets Setup

## Adding SECRET_KEY_BASE to GitHub

1. Generate a secret key (already prepared):
   ```
   4bb529c2903380f173b1e5ba88d87c1ca245aca4448b5f634ceee644d248c6578c08f4eb0a1f9bf077fc7aa4cbdc5e97ff801e58a49c40af98c9a7936f30fdf5
   ```

2. Navigate to repository settings on GitHub:
   - Open https://github.com/ramantserashkavets/pet_rails
   - Settings → Secrets and variables → Actions
   - Click "New repository secret"

3. Add the secret:
   - Name: `SECRET_KEY_BASE`
   - Secret: paste the key above
   - Click "Add secret"

## Credentials Security

✅ **Safe to commit:**
- `config/credentials.yml.enc` - encrypted file
- `config/credentials/production.yml.enc` - encrypted production credentials

❌ **DO NOT commit:**
- `config/master.key` - must be in .gitignore
- `config/credentials/production.key` - must be in .gitignore

## How it works in different environments

### Development/Production
```ruby
SECRET_KEY = Rails.application.secret_key_base
```
Retrieved from `config/master.key` + `credentials.yml.enc`

### Test/CI (without master.key)
```ruby
SECRET_KEY = ENV.fetch("SECRET_KEY_BASE", "fallback_key")
```
Retrieved from environment variable or fallback for local tests

## Verification

Locally (should work without SECRET_KEY_BASE):
```bash
bundle exec rspec
```

In CI (after adding secret to GitHub):
```bash
# Will automatically use SECRET_KEY_BASE from secrets
```
