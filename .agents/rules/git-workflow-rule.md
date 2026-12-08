---
description: Industry-standard Git branching, atomic commits, and clean history rules for every feature or fix.
---

# Industry-Standard Git Workflow & Clean History Rule

Apply this rule strictly on **every new feature, bug fix, refactor, documentation update, or CI/CD change**:

## 1. Dedicated Branch Per Feature or Fix (Mandatory)
- **Never commit directly to `main`, `master`, or `production`.**
- Before making any code or documentation changes, create or switch to a suitably named branch from an up-to-date base branch:
  - `feat/<concise-kebab-slug>` — New feature (e.g., `feat/drink-log-api`, `feat/home-dashboard-ui`)
  - `fix/<concise-kebab-slug>` — Bug or security fix (e.g., `fix/alcohol-rounding-edge-case`)
  - `hotfix/<concise-kebab-slug>` — Urgent production fix
  - `refactor/<concise-kebab-slug>` — Code restructuring without behavior change
  - `docs/<concise-kebab-slug>` — Documentation updates (e.g., `docs/project-structure`)
  - `ci/<concise-kebab-slug>` — CI/CD workflow changes
  - `chore/<concise-kebab-slug>` — Tooling, Docker, or initial setup (e.g., `chore/phase-01-project-setup`)

## 2. Clean, Atomic, Real-World Commit History
- Keep every commit focused on **one logical unit of work** so `git log --oneline --graph` reads clearly like a production engineering repository.
- Always inspect `git status -sb` and `git diff` before staging.
- Stage explicit file paths (`git add <file1> <file2>`) — never blind `git add .` when untracked temp files or secrets could exist.
- Never commit `.env`, credentials, tokens, API keys, or local build artifacts.
- Follow Conventional Commit prefixes (`feat:`, `fix:`, `refactor:`, `docs:`, `ci:`, `chore:`, `test:`) — using the project's configured commit language (e.g., Japanese commit messages for this repository).

## 3. Verification & Safe Push Policy
- Run all relevant lint, static analysis, and automated tests before committing (`flutter analyze`, `flutter test`, `php artisan test`).
- Never bypass hooks or failing checks (`--no-verify`).
- **Never run `git push` without explicit user approval.**
- Use the `git-pr-cicd-workflow` skill for all Git, Pull Request, and CI/CD operations.
