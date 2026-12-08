# Project Rules — Alcohol & Health Tracking App

## Git & CI/CD Workflow (Mandatory — `develop` -> CI/CD Pass -> `main` + Full History Preservation)
- **Two Long-Lived Branches**:
  - `main`: Production-ready branch ONLY. Direct commits or direct pushes to `main` are **strictly prohibited**. Code enters `main` **ONLY from `develop`** via `--no-ff` merge **after 100% of GitHub Actions CI/CD pipeline checks pass**.
  - `develop`: Active integration branch. All day-to-day feature, fix, refactor, docs, CI, and chore work branches off `develop` and merges back into `develop` via `--no-ff`.
- **Dedicated Branch Per Task (From `develop`)**:
  - Every task MUST be developed on its own suitably named branch created from up-to-date `develop`:
    `feat/<slug>`, `fix/<slug>`, `hotfix/<slug>`, `refactor/<slug>`, `docs/<slug>`, `ci/<slug>`, `chore/<slug>`.
  - Never commit directly to `main` or `develop`.
- **Full Audit-Trail History Preservation (Mandatory)**:
  - **NEVER delete merged branches**: Keep ALL feature/fix/docs/ci/chore branches preserved in **both local Git and GitHub (`origin`)** so the full branch audit trail remains visible forever (`git branch -d` / `--delete-branch` is prohibited).
  - **Always use `--no-ff` merge**: Use `--no-ff` for BOTH `feature -> develop` and `develop -> main` so every merge boundary is permanently visible in `git log --graph`.
  - **Never rewrite history**: Never run destructive `rebase`, `reset --hard`, or `force-push` on shared or preserved branches.
  - **Annotated Release Tags on `main`**: Every Phase promotion to `main` receives an annotated Git tag (e.g., `v0.1.0-phase-01`, `v0.4.0-phase-04`) pushed to `origin`.
- **CI/CD Gate Before `main` Promotion**:
  - Every PR/merge into `develop` and `main` MUST pass all GitHub Actions jobs (`security-guard`, `api-ci`, `app-ci`).
  - Never bypass failing checks (`--no-verify`, `continue-on-error: true`, or skipping tests).
  - Promotion flow: `feat/<slug>` -> `--no-ff` merge to `develop` (push both branches, CI green) -> `--no-ff` merge `develop` to `main` + annotated tag (push `main` & tags, CI green).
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
