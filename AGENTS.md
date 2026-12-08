# Project Rules — Alcohol & Health Tracking App

## Git & CI/CD Workflow (Mandatory — `develop` -> CI/CD Pass -> `main`)
- **Two Long-Lived Branches**:
  - `main`: Production-ready branch ONLY. Direct commits or direct pushes to `main` are **strictly prohibited**. Code enters `main` **ONLY from `develop`** after **100% of GitHub Actions CI/CD pipeline checks pass**.
  - `develop`: Active integration branch. All day-to-day feature, fix, refactor, docs, CI, and chore work branches off `develop` and merges back into `develop`.
- **Dedicated Branch Per Task (From `develop`)**:
  - Every task MUST be developed on its own suitably named branch created from up-to-date `develop`:
    `feat/<slug>`, `fix/<slug>`, `hotfix/<slug>`, `refactor/<slug>`, `docs/<slug>`, `ci/<slug>`, `chore/<slug>`.
  - Never commit directly to `main` or `develop`.
- **CI/CD Gate Before `main` Promotion**:
  - Every PR into `develop` and `main` MUST pass all GitHub Actions jobs (`security-guard`, `api-ci`, `app-ci`).
  - Never bypass failing checks (`--no-verify`, `continue-on-error: true`, or skipping tests).
  - Promotion flow: `feat/<slug>` -> PR/merge to `develop` (CI green) -> PR/merge `develop` to `main` (CI green).
- **Clean Git History**: Make atomic, logical commits after reviewing `git status` and `git diff`. Never stage secrets or `.env` files.
- **Commit Message Language**: Japanese with Conventional Commit prefix (e.g., `feat(api): 飲酒ログAPIとサーバー側純アルコール計算を実装`).
- **Push Policy**: NEVER push to remote (`origin`) without explicit user approval.
- **CI/CD Skill**: Use `git-pr-cicd-workflow` as the single CI/CD and Git workflow skill.

## Engineering & Health Rules
- **Monorepo**: `app/` (Flutter), `api/` (Laravel), `docs/` (Burmese Markdown docs).
- **API Boundary**: Flutter MUST NEVER connect directly to MySQL. All server data flows through the Laravel REST API.
- **Health Formula**: `pure_alcohol_g = volume_ml * abv_percent / 100 * 0.789` (recalculated on the server; never trust client values).
- **WHO Standard Drink Constant**: `10.0g` pure alcohol (configurable constant).
- **No Medical Verdicts**: Never invent medical scores, diagnoses, or "safe/unsafe" verdicts.
- **Language**: Chat explanations & `docs/*.md` in Burmese; code & identifiers in English; commit messages in Japanese.
