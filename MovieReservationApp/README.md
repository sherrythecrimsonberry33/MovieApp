# MovieReservationApp

This folder contains the source code, libraries and assets of the AcmePlex Movie Theatre Ticket Reservation System. Setup, build and deployment instructions are in the [root README](../README.md).

| Folder | Contents |
|---|---|
| `src/frontend` | JavaFX customer views and the Swing admin panel |
| `src/backend/Entity` | Domain entities, payment validation, member login |
| `src/backend/Entity/receipt` | Receipt generation and email delivery |
| `src/backend/actors` | `User` hierarchy, `AdminStaff`, simulated `Bank` |
| `src/backend/database` | `DatabaseConnection` and DAO classes |
| `tests` | JUnit tests |
| `lib` | Third-party JARs and the Windows JavaFX SDK 13 |
| `assets` | Logos, placeholder poster and screenshots |
| `bin` | Compiled classes produced by VS Code |

Entry points:

- `frontend.MainEntryView`: customer client
- `frontend.AdminView`: administration panel
