# Daily Life OS

![CI](https://github.com/maheshmudem/Daily_life_OS/actions/workflows/ci.yml/badge.svg)
![Release](https://github.com/maheshmudem/Daily_life_OS/actions/workflows/release.yml/badge.svg)

An offline-first personal operating system unifying daily habits, planner reminders, focus sprints, safe-spend budgeting, notes, and encrypted vault storage — powered by **Dual SQLite** (on-device Drift SQLite + optional local Node.js 24 SQLite WAL sync server). Zero PostgreSQL. Zero external cloud databases.

## Core Modules

- **Today Hub** — Life Pulse cockpit, guided Routine Stack Player, streak shields, Context Mode bundles, audio briefing, and Safe-to-Spend card
- **Planner & Focus** — Reminders, recurring schedules, Agenda/Timeline/Matrix views, Pomodoro sprints, countdowns, actionable notifications, and `.ics` export
- **Money Manager** — Expenses/income linked to account balances (automatic ledger sync), category budgets, subscriptions, IOUs, analytics, and CSV/summary statement export
- **Notes** — Pinned color notes, checklists, tags, quick capture intent parsing, and cross-module links
- **Encrypted Vault** — AES-256-GCM encrypted Drift storage (`schemaVersion: 5`), PIN/pattern/biometrics/decoy lock, `FLAG_SECURE`/privacy blur, password generator, and RFC 6238 TOTP helper
- **Onboarding & Adaptive UI** — 4-step first-run setup (Start clean vs. sample tour), Light/Dark themes, adaptive tablet/desktop `NavigationRail` (`>= 840px`), and `Ctrl+K` / `⌘K` Omnibar

## Getting Started

### Flutter App (`3.44.6+` / Dart `3.12.2+`)

```bash
flutter pub get
dart run build_runner build
flutter run
```

Pass an optional backend URL without bundling `.env` into app assets:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/v1
```

### Local Node.js 24 + SQLite WAL Sync Backend (`/backend`)

See [backend/README.md](backend/README.md) for endpoints, pairing info, and measured local benchmarks.

```powershell
cd backend
npm.cmd install
npm.cmd run build
npm.cmd test
npm.cmd start
```

## Verification Commands

```bash
# Flutter
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test --reporter=compact

# Backend
cd backend && npm.cmd run typecheck && npm.cmd test
```

## CI/CD & Compliance

| Workflow / Doc | Purpose |
| --- | --- |
| `.github/workflows/ci.yml` | Runs Flutter Quality Gate + Node 24 SQLite WAL Backend CI on `main`, `dev`, `V_*`, `release/*` |
| `.github/workflows/release.yml` | Builds APK/AAB and GitHub Release on `v*` tags |
| `docs/PRIVACY_POLICY.md` | Draft privacy policy for store review |
| `docs/TERMS_OF_USE.md` | Draft terms of use for store review |

## Architecture

- **State Management**: `flutter_bloc` + `WorkspaceSyncBus` cross-module invalidation
- **DI & Routing**: `get_it` + `go_router` (`/today`, `/planner`, `/money`, `/notes`, `/vault`, `/onboarding`)
- **On-device Storage**: Drift SQLite (`schemaVersion: 5`) + `cryptography` (AES-256-GCM / PBKDF2-HMAC-SHA256)
- **Local Sync Server**: Node.js 24 + Fastify + TypeScript + `node:sqlite` (`WAL`)
- **Observability**: `AppMonitor` with secret redaction and jargon-free user-facing error translation
