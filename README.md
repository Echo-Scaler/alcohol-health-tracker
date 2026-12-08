# alcohol-health-tracker

Production-quality Alcohol & Health Tracking monorepo for iOS and Android.

## Stack
- **Mobile App (`app/`)**: Flutter, Dart, Riverpod, GoRouter, Dio, SQLite (offline-first), `flutter_secure_storage`
- **REST API (`api/`)**: Laravel (PHP 8.3), Sanctum token auth, MySQL 8.0 (`InnoDB`, `utf8mb4`)
- **Docs (`docs/`)**: Burmese Markdown phase documentation

## Health Domain Rules
- Pure alcohol (g): `volume_ml * abv_percent / 100 * 0.789` (authoritatively recalculated on the server)
- WHO Standard Drink default constant: `10.0g` (configurable)
- Strictly objective tracking — no medical diagnoses or "safe/unsafe" verdicts

## Git & CI/CD Branching Policy
- All feature/fix work branches off `develop` (`feat/*`, `fix/*`, `chore/*`, etc.) and merges into `develop`.
- Promotion to `main` happens **only from `develop` after all GitHub Actions CI/CD checks pass** (`security-guard`, `api-ci`, `app-ci`).

## Local Development (Docker)
```powershell
cp .env.example .env
docker compose up -d mysql api
docker compose exec -T api php artisan migrate
docker compose exec -T api php artisan test

docker compose --profile tools run --rm flutter flutter analyze
docker compose --profile tools run --rm flutter flutter test
```
