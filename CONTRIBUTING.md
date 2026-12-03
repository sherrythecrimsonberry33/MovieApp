# Contributing to AcmePlex

Thank you for your interest in improving AcmePlex. This guide explains how to set up a development environment and how to propose changes.

## Development setup

1. Fork the repository and clone your fork (on Windows, use `git clone -c core.longpaths=true ...`).
2. Install JDK 17 and MySQL 8, then create the database with `sql-setup.sql`.
3. Build and run the tests from the repository root:
   - Windows: `powershell -ExecutionPolicy Bypass -File scripts/build.ps1`
   - macOS and Linux: `JAVAFX_LIB=<javafx-sdk>/lib ./scripts/build.sh`

See the [README](README.md#getting-started) for full setup instructions.

## Workflow

1. Create a branch from `main` with a descriptive name, for example `feature/seat-hold-timer` or `fix/refund-rounding`.
2. Keep each pull request focused on one change.
3. Write commit messages in the imperative mood, for example `Add evening surcharge to admin scheduling`.
4. Open a pull request against `main` and describe what changed and how you tested it.

## Coding conventions

- Follow the existing package layout: views in `frontend`, domain classes in `backend.Entity` and `backend.actors`, database access in `backend.database`.
- Keep SQL inside DAO classes and always use `PreparedStatement` parameters.
- Save source files as UTF-8.
- Use four spaces for indentation.
- Never commit real database passwords, SMTP credentials or card numbers.

## Tests

- Add or update JUnit tests in `MovieReservationApp/tests` for any change to domain logic.
- Tests must not depend on a running database or an SMTP server.

## Pull request checklist

- [ ] The project compiles with `scripts/build.ps1` or `scripts/build.sh`.
- [ ] New or changed behaviour is covered by tests.
- [ ] The README and `docs/DESIGN.md` are updated if behaviour or setup changed.
- [ ] No credentials or personal data are included.

## Reporting issues

Open a GitHub issue with:

- Steps to reproduce
- Expected and actual behaviour
- Operating system, JDK version and JavaFX SDK version
- Relevant console output or screenshots
