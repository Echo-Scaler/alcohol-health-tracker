---
description: Industry-standard develop-first Git branching, full branch/commit history preservation, --no-ff merges, annotated tags, and CI/CD gate rules before promoting to main.
---

# Industry-Standard Git & CI/CD Workflow Rule (`develop` -> CI/CD Pass -> `main`)

Apply this rule strictly on **every new feature, bug fix, refactor, documentation update, or CI/CD change**:

## 1. Branching Strategy (Mandatory — Work Only on `develop`)
- **`main` is Protected Production**: Never commit or push feature/fix work directly to `main`.
- **`develop` is the Only Integration Base**: All work MUST start by branching off an up-to-date `develop` branch and merge back into `develop`.
- **Promotion to `main` (CI/CD Gate Required)**:
  - Merge `develop` into `main` using **`--no-ff`** **ONLY after 100% of GitHub Actions CI/CD checks pass** (`security-guard`, `api-ci`, `app-ci`).
  - Tag every `main` phase promotion with an annotated Git tag (e.g., `v0.4.0-phase-04`) and push tags to `origin`.
  - Standard lifecycle:
    `develop` -> `feat/<slug>` -> `--no-ff` merge into `develop` (keep branch, push both, CI green) -> `--no-ff` merge `develop` into `main` + annotated tag (push `main` & tags, CI green).
- **Required Semantic Branch Names (branched from `develop`)**:
  - `feat/<concise-kebab-slug>` — New feature (e.g., `feat/phase-05-drink-log-api`)
  - `fix/<concise-kebab-slug>` — Bug or security fix
  - `hotfix/<concise-kebab-slug>` — Urgent production fix (synced back to both `main` and `develop`)
  - `refactor/<concise-kebab-slug>` — Code restructuring without behavior change
  - `docs/<concise-kebab-slug>` — Documentation & rule updates
  - `ci/<concise-kebab-slug>` — GitHub Actions / CI/CD workflow changes
  - `chore/<concise-kebab-slug>` — Tooling, Docker, or project setup

## 2. Full Audit-Trail History Preservation (Mandatory)
- **Never delete merged branches**: Do NOT run `git branch -d`, `git branch -D`, or `--delete-branch` after merging. Push every feature/fix/docs/ci/chore branch to `origin` so both local Git and GitHub preserve the complete branch graph forever.
- **Always use `--no-ff` merge**: Preserve branch topology in `git log --oneline --graph` for both `feature -> develop` and `develop -> main`.
- **Never rewrite history**: Never run `rebase`, `force-push`, or history-rewriting commands on preserved or shared branches.
- **Annotated Release Tags**: Create annotated tags (`git tag -a v0.X.0-phase-XX -m "..."`) on `main` for every completed phase.

## 3. Clean, Atomic, Real-World Commit History
- Keep every commit focused on **one logical unit of work**.
- Always inspect `git status -sb` and `git diff` before staging.
- Stage explicit file paths (`git add <file1> <file2>`) — never blind `git add .` when untracked temp files or secrets could exist.
- Never commit `.env`, credentials, tokens, API keys, or local build artifacts.
- Follow Conventional Commit prefixes (`feat:`, `fix:`, `refactor:`, `docs:`, `ci:`, `chore:`, `test:`) with **Japanese commit messages**.

## 4. Verification, CI/CD Gate & Safe Push Policy
- Run all relevant local verification commands in order before committing:
  - Secret guard (no tracked `.env` or key files)
  - Laravel API: `composer validate --no-check-publish`, `composer audit --locked`, `php artisan test`
  - Flutter App: `flutter analyze --fatal-infos`, `flutter test`
- Never bypass hooks or failing checks (`--no-verify`, `continue-on-error: true`).
- **Never run `git push` without explicit user approval.**
- Use the `git-pr-cicd-workflow` skill for all Git, Pull Request, and CI/CD operations.
