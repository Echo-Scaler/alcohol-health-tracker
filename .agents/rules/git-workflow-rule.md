---
description: Industry-standard develop-first Git branching, atomic commits, and CI/CD gate rules before promoting to main.
---

# Industry-Standard Git & CI/CD Workflow Rule (`develop` -> CI/CD Pass -> `main`)

Apply this rule strictly on **every new feature, bug fix, refactor, documentation update, or CI/CD change**:

## 1. Branching Strategy (Mandatory — Work Only on `develop`)
- **`main` is Protected Production**: Never commit or push feature/fix work directly to `main`.
- **`develop` is the Only Integration Base**: All work MUST start by branching off an up-to-date `develop` branch and merge back into `develop`.
- **Promotion to `main` (CI/CD Gate Required)**:
  - Merge or push `develop` into `main` **ONLY after 100% of GitHub Actions CI/CD checks pass** (`security-guard`, `api-ci`, `app-ci`).
  - Standard lifecycle:
    `develop` -> `feat/<slug>` (or `fix/<slug>`, etc.) -> merge into `develop` (CI green) -> PR/merge `develop` into `main` (CI green).
- **Required Semantic Branch Names (branched from `develop`)**:
  - `feat/<concise-kebab-slug>` — New feature (e.g., `feat/drink-log-api`, `feat/home-dashboard-ui`)
  - `fix/<concise-kebab-slug>` — Bug or security fix (e.g., `fix/alcohol-rounding-edge-case`)
  - `hotfix/<concise-kebab-slug>` — Urgent production fix (synced back to both `main` and `develop`)
  - `refactor/<concise-kebab-slug>` — Code restructuring without behavior change
  - `docs/<concise-kebab-slug>` — Documentation updates (e.g., `docs/phase-02-auth-api`)
  - `ci/<concise-kebab-slug>` — GitHub Actions / CI/CD workflow changes
  - `chore/<concise-kebab-slug>` — Tooling, Docker, or project setup

## 2. Clean, Atomic, Real-World Commit History
- Keep every commit focused on **one logical unit of work** so `git log --oneline --graph` reads clearly like a production engineering repository.
- Always inspect `git status -sb` and `git diff` before staging.
- Stage explicit file paths (`git add <file1> <file2>`) — never blind `git add .` when untracked temp files or secrets could exist.
- Never commit `.env`, credentials, tokens, API keys, or local build artifacts.
- Follow Conventional Commit prefixes (`feat:`, `fix:`, `refactor:`, `docs:`, `ci:`, `chore:`, `test:`) with **Japanese commit messages**.

## 3. Verification, CI/CD Gate & Safe Push Policy
- Run all relevant local verification commands in order before committing:
  - Secret guard (no tracked `.env` or key files)
  - Laravel API: `composer validate --no-check-publish`, `composer audit --locked`, `php artisan test`
  - Flutter App: `flutter analyze`, `flutter test`
- Never bypass hooks or failing checks (`--no-verify`, `continue-on-error: true`).
- Never rewrite or force-push shared branches (`main`, `develop`).
- **Never run `git push` without explicit user approval.**
- Use the `git-pr-cicd-workflow` skill for all Git, Pull Request, and CI/CD operations.
