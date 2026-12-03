<div align="center">

<img src="MovieReservationApp/assets/AcmePlex.png" alt="AcmePlex logo" width="420">

# AcmePlex Movie Theatre Ticket Reservation System

A desktop ticket reservation system for a multi-auditorium cinema, written in Java with a JavaFX customer client, a Swing administration panel and a MySQL database.

[![Build](https://github.com/sherrythecrimsonberry33/MovieApp/actions/workflows/build.yml/badge.svg)](https://github.com/sherrythecrimsonberry33/MovieApp/actions/workflows/build.yml)
![Java](https://img.shields.io/badge/Java-17-ED8B00?logo=openjdk&logoColor=white)
![JavaFX](https://img.shields.io/badge/JavaFX-13%20%7C%2022-1E88E5)
![MySQL](https://img.shields.io/badge/MySQL-8.x-4479A1?logo=mysql&logoColor=white)
![JUnit](https://img.shields.io/badge/tests-JUnit%205-25A162?logo=junit5&logoColor=white)
[![License: GPL v2](https://img.shields.io/badge/License-GPL%20v2-blue.svg)](LICENSE)

[Overview](#overview) ·
[Screenshots](#screenshots) ·
[Architecture](#architecture) ·
[Getting Started](#getting-started) ·
[Deployment](#deployment) ·
[Testing](#testing)

</div>

---

## Table of Contents

1. [Overview](#overview)
2. [Screenshots](#screenshots)
3. [Features](#features)
4. [Business Rules](#business-rules)
5. [Architecture](#architecture)
   - [Layered Architecture](#layered-architecture)
   - [Domain Model](#domain-model)
   - [Database Schema](#database-schema)
   - [Booking Sequence](#booking-sequence)
   - [State Diagrams](#state-diagrams)
6. [Technology Stack](#technology-stack)
7. [Project Structure](#project-structure)
8. [Getting Started](#getting-started)
9. [Deployment](#deployment)
10. [Testing](#testing)
11. [Troubleshooting](#troubleshooting)
12. [Design Documentation](#design-documentation)
13. [Contributing](#contributing)
14. [Authors](#authors)
15. [License](#license)

---

## Overview

AcmePlex models the complete ticketing workflow of a cinema: browsing the current programme, choosing a showtime, selecting seats on an interactive seat map, paying through a simulated bank gateway, receiving an emailed ticket and receipt, and cancelling for a refund.

The system serves three kinds of user:

| Actor | Description |
|---|---|
| **Guest user** | Books and cancels tickets without an account. Cancellations carry a 15% fee. |
| **Registered user** | Pays an annual membership fee in exchange for fee-free cancellations, early access to new showtimes and movie announcements by email. |
| **Administrator** | Manages the movie catalogue through a separate admin panel. New movies are scheduled automatically and announced to all members. |

The code follows a layered design: JavaFX and Swing views in the presentation layer, entities and actors in the domain layer, and DAO classes that wrap JDBC access to MySQL in the data access layer.

---

## Screenshots

<p align="center">
  <img src="MovieReservationApp/assets/ac1.png" alt="Now Showing screen with movie posters, search bar and rating filter" width="100%">
  <br>
  <em>Figure 1. Now Showing: the movie catalogue with search and rating filter</em>
</p>

<table>
  <tr>
    <td width="50%" align="center">
      <img src="MovieReservationApp/assets/ac2.png" alt="Showtime selection for a chosen date" width="100%"><br>
      <em>Figure 2. Showtime selection by date and auditorium</em>
    </td>
    <td width="50%" align="center">
      <img src="MovieReservationApp/assets/ac3.png" alt="Interactive seat map showing available, selected and booked seats" width="100%"><br>
      <em>Figure 3. Interactive seat map (available, selected, booked)</em>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="MovieReservationApp/assets/ac4.png" alt="Payment dialog with card details and order total" width="100%"><br>
      <em>Figure 4. Payment through the simulated bank gateway</em>
    </td>
    <td width="50%" align="center">
      <img src="MovieReservationApp/assets/ac5.png" alt="Ticket cancellation dialog for a guest user" width="100%"><br>
      <em>Figure 5. Ticket cancellation with refund calculation</em>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="MovieReservationApp/assets/ac6.png" alt="Membership sign-up form with annual fee notice" width="100%"><br>
      <em>Figure 6. Membership sign-up and annual fee</em>
    </td>
    <td width="50%" align="center">
      <img src="MovieReservationApp/assets/ac7.png" alt="PDF invoice for the annual membership fee" width="100%"><br>
      <em>Figure 7. PDF invoice sent by email</em>
    </td>
  </tr>
  <tr>
    <td colspan="2" align="center">
      <img src="MovieReservationApp/assets/ac8.png" alt="Admin panel listing movies with add, edit and delete buttons" width="60%"><br>
      <em>Figure 8. Administration panel for catalogue management</em>
    </td>
  </tr>
</table>

---

## Features

### Customer client (JavaFX)

- Movie catalogue with posters, genre, rating, runtime and age rating
- Free-text search and minimum-rating filter
- Movie detail page with synopsis
- Showtime selection by date, with auditorium and price per show
- Interactive seat map for a 10 × 12 auditorium with live booked-seat status
- Card payment with client-side validation (card number, expiry, CVV, cardholder name)
- Ticket and receipt delivered by HTML email; the annual-fee invoice is attached as a PDF
- Self-service cancellation by ticket ID, with the refund calculated from the customer's membership status
- Member sign-up and login with SHA-256 password hashing

### Administration panel (Swing)

- List, add, edit and delete movies
- Automatic scheduling of five daily showtimes for 14 days when a movie is added
- Automatic email announcement of new movies to all registered users

---

## Business Rules

The rules below are enforced in the domain and data access layers.

| Area | Rule |
|---|---|
| Auditoriums | Ten named auditoriums (IMAX Supreme, Dolby Atmos, Platinum, Gold Class and others), each with 10 rows (A–J) of 12 seats. |
| Seat selection | Up to 7 seats per booking, in the same row and contiguous. A seat can be booked only once per showtime (unique constraint). |
| Scheduling | Adding a movie creates showtimes at 10:00, 13:00, 16:00, 19:00 and 22:00 for the next 14 days. |
| Pricing | Base price $15.00 (Platinum) or $12.00 (Gold Class); evening shows (19:00, 22:00) carry a $3.00 surcharge. |
| Reservation hold | An in-progress reservation expires after 10 minutes. |
| Payment | Amounts must be between $0.01 and $10,000. Visa, Mastercard and American Express prefixes are accepted. The simulated bank approves about 80% of valid requests and returns a decline reason otherwise. |
| Cancellation window | Tickets can be cancelled up to 72 hours before the showtime. |
| Refunds | Registered users receive a full refund; guest users receive 85% (15% cancellation fee). |
| Membership | $20.00 annual fee, invoiced by email on sign-up. Membership lapses one year after the last payment. |
| Early access | Members can book before public release; early-access bookings are capped at 10% of an auditorium's seats. |

---

## Architecture

### Layered Architecture

```mermaid
flowchart TB
    subgraph Presentation["Presentation layer (frontend)"]
        direction LR
        FX["JavaFX customer client<br/>MainEntryView, MovieListingView,<br/>MovieDetailView, MovieTimingSelectionView,<br/>SeatSelectionView, PaymentView,<br/>LoginView, TicketCancellationView"]
        SW["Swing admin panel<br/>AdminView"]
    end

    subgraph Domain["Domain layer (backend.Entity, backend.actors)"]
        direction LR
        ENT["Entities<br/>Movie, MovieTimings, MovieHall, Seat,<br/>BookingReservation, ReservationBin,<br/>TicketInfo, Transaction, PaymentDetails"]
        ACT["Actors<br/>User, GuestUser, RegisteredUser,<br/>AdminStaff, Bank"]
        SVC["Services<br/>PaymentValidation, RegUserLogin,<br/>GenerateReceipt, SendEmail"]
    end

    subgraph Data["Data access layer (backend.database)"]
        direction LR
        DAO["MovieDAO, MovieTimingsDAO,<br/>SeatBookingDAO, AdminDAO"]
        CONN["DatabaseConnection<br/>(singleton)"]
    end

    DB[("MySQL<br/>MovieTheater")]
    SMTP[["SMTP server"]]

    FX --> ENT
    FX --> ACT
    FX --> SVC
    FX --> DAO
    SW --> DAO
    ACT --> ENT
    SVC --> ENT
    DAO --> CONN
    SVC --> CONN
    CONN --> DB
    SVC --> SMTP
```

**Design patterns**

| Pattern | Where |
|---|---|
| Singleton | `DatabaseConnection`, `TheatreInfo` |
| Data Access Object | `MovieDAO`, `MovieTimingsDAO`, `SeatBookingDAO`, `AdminDAO` |
| Polymorphism (abstract base class) | `User` declares `cancelTicket` and `calculateTicketPrice`; `GuestUser` and `RegisteredUser` implement their own refund and pricing policy |
| Value object | `PaymentDetails`, `Transaction` |

### Domain Model

The domain model is shown in two parts: the theatre and booking side, and the user and payment side. `TicketInfo` and `ReservationBin` appear in both.

**Theatre, showtimes and bookings**

```mermaid
classDiagram
    direction TB

    class TheatreInfo {
        <<singleton>>
        -String name
        -String address
        +getInstance()$ TheatreInfo
        +getMovieHall(MovieHallName) MovieHall
    }
    class MovieHall {
        -int rows = 10
        -int columns = 12
        +validateSeatSelection(List~Seat~) boolean
        +getSeat(int, int) Seat
    }
    class MovieHallName {
        <<enumeration>>
        IMAX_SUPREME
        DOLBY_ATMOS
        PLATINUM
        GOLD_CLASS
        ...
    }
    class Seat {
        -int row
        -int column
        -boolean isBooked
        +book() boolean
        +cancelBooking()
        +getSeatLabel() String
    }
    class Movie {
        -Integer id
        -String title
        -String genre
        -double rating
        -String ageRating
        -Integer duration
    }
    class MovieTimings {
        -Integer id
        -LocalDate showDate
        -LocalTime showTime
        -double price
        +isEarlyAccessPeriod() boolean
        +isCancellationAllowed() boolean
    }
    class ReservationBin {
        -String binId
        -double totalAmount
        +addReservation(BookingReservation) boolean
        +isExpired() boolean
    }
    class BookingReservation {
        -String bookingId
        -BookingStatus status
        +validateSeatSelection() boolean
    }
    class TicketInfo {
        -String ticketId
        -double totalPrice
        -String userEmail
    }

    TheatreInfo "1" *-- "10" MovieHall
    MovieHall --> MovieHallName
    MovieHall "1" *-- "120" Seat
    MovieTimings "*" --> "1" Movie
    MovieTimings "*" --> "1" MovieHall
    ReservationBin "1" o-- "*" BookingReservation
    BookingReservation "*" --> "1" MovieTimings
    BookingReservation "1" --> "1..7" Seat
    TicketInfo "*" --> "1" MovieTimings
    TicketInfo "1" --> "1..7" Seat
```

**Users and payments**

```mermaid
classDiagram
    direction TB

    class User {
        <<abstract>>
        #UUID userId
        #String email
        +startNewReservation()
        +createBooking(MovieTimings, List~Seat~) BookingReservation
        +cancelTicket(TicketInfo)* boolean
        +calculateTicketPrice(double)* double
    }
    class GuestUser {
        +CANCELLATION_FEE_PERCENTAGE = 0.15
    }
    class RegisteredUser {
        -String firstName
        -String lastName
        -String password
        -String address
        -LocalDateTime lastAnnualFeePayment
        +payAnnualFee(PaymentDetails) boolean
        +isAnnualFeePaid() boolean
        +verifyPassword(String) boolean
    }
    class AdminStaff {
        -String username
        +authenticate(String, String) boolean
    }
    class ReservationBin
    class TicketInfo
    class BookingReservation
    class Transaction {
        -String transactionId
        -String status
        -double amount
        +processPayment(PaymentDetails, double)$ Transaction
        +processRefund(String, double)$ Transaction
    }
    class PaymentDetails {
        -String cardNumber
        -int expiryMonth
        -int expiryYear
        -String cvv
        -String cardHolderName
    }
    class Bank {
        -Map~String, Transaction~ transactionLog
        +processPayment(PaymentDetails, double) Transaction
        +processRefund(String, double) Transaction
    }

    User <|-- GuestUser
    User <|-- RegisteredUser
    User "1" o-- "0..1" ReservationBin
    User "1" o-- "*" TicketInfo : history
    RegisteredUser "1" o-- "0..1" PaymentDetails : saved card
    BookingReservation --> "0..1" Transaction
    TicketInfo --> "1" Transaction
    Transaction --> "0..1" PaymentDetails
    Transaction ..> Bank : processed by
```

### Database Schema

The schema is created by [`sql-setup.sql`](sql-setup.sql).

```mermaid
erDiagram
    movies ||--o{ movie_timings : "is screened at"
    movie_timings ||--o{ seat_bookings : "has"

    movies {
        int id PK
        varchar title
        varchar poster_url
        varchar genre
        text synopsis
        decimal rating
        varchar age_rating
        int duration "minutes"
    }
    movie_timings {
        int id PK
        int movie_id FK
        varchar hall_name "MovieHallName value"
        date show_date
        time show_time
        double price
    }
    seat_bookings {
        int id PK
        int movie_timing_id FK
        int seat_row "unique with timing and column"
        int seat_column
        datetime booking_time
        varchar ticket_id "groups the seats of one ticket"
        enum status "active or cancelled"
        decimal price
    }
    registered_users {
        varchar email PK
        varchar first_name
        varchar last_name
        varchar password "SHA-256, Base64"
        text address
        timestamp membership_start_date
        timestamp last_annual_fee_payment
        varchar card_number
        int card_expiry_month
        int card_expiry_year
        varchar card_cvv
        varchar card_holder_name
    }
```

`registered_users` has no foreign key to the booking tables. When a ticket is cancelled, the email address the customer enters is looked up in `registered_users` to decide between a full and a partial refund.

### Booking Sequence

```mermaid
sequenceDiagram
    autonumber
    actor C as Customer
    participant UI as JavaFX views
    participant DAO as DAO layer
    participant DB as MySQL
    participant B as Bank (simulated)
    participant M as SendEmail / SMTP

    C->>UI: Open Now Showing
    UI->>DAO: MovieDAO.getAllMovies()
    DAO->>DB: SELECT * FROM movies
    DB-->>UI: movies
    C->>UI: Choose movie, date and showtime
    UI->>DAO: MovieTimingsDAO (showtimes for date)
    DAO->>DB: SELECT ... FROM movie_timings
    C->>UI: Choose seats on seat map
    UI->>DAO: SeatBookingDAO.getBookedSeatsForTiming()
    DAO->>DB: SELECT active seat_bookings
    C->>UI: Enter card details and email
    UI->>UI: PaymentValidation (format checks)
    UI->>B: Transaction.processPayment(card, total)
    alt Approved
        B-->>UI: APPROVED
        UI->>DAO: SeatBookingDAO.bookSeats(timing, seats, ticketId)
        DAO->>DB: INSERT seat_bookings (one transaction)
        UI->>M: sendTicketAndReceipt(email, ticket, receipt)
        M-->>C: Ticket and receipt email
        UI-->>C: Booking confirmation with ticket ID
    else Declined or invalid
        B-->>UI: Decline reason
        UI-->>C: Error message, seats stay available
    end
```

### State Diagrams

**Booking reservation lifecycle** (`BookingReservation.BookingStatus`)

```mermaid
stateDiagram-v2
    [*] --> PENDING : seats selected
    PENDING --> CONFIRMED : payment approved
    PENDING --> FAILED : payment declined
    PENDING --> [*] : reservation hold expires (10 min)
    CONFIRMED --> CANCELLED : cancelled at least 72 h before showtime
    FAILED --> [*]
    CANCELLED --> [*]
```

**Seat booking record** (`seat_bookings.status`)

```mermaid
stateDiagram-v2
    [*] --> Available
    Available --> Active : INSERT on successful payment
    Active --> Cancelled : cancellation accepted
    Cancelled --> [*]
    note right of Active
        Unique key (movie_timing_id, seat_row, seat_column)
        prevents double booking
    end note
```

**Ticket cancellation outcome** (`CancellationResult`)

```mermaid
stateDiagram-v2
    [*] --> Lookup : ticket ID and email submitted
    Lookup --> NO_BOOKING_FOUND : no active seats for ticket
    Lookup --> ERROR : database error
    Lookup --> WindowCheck : booking found
    WindowCheck --> CANCELLATION_NOT_ALLOWED : less than 72 h to showtime
    WindowCheck --> Refund : 72 h or more to showtime
    Refund --> SUCCESS : seats cancelled, email sent
    Refund --> SUCCESS_EMAIL_FAILED : seats cancelled, email failed
    NO_BOOKING_FOUND --> [*]
    ERROR --> [*]
    CANCELLATION_NOT_ALLOWED --> [*]
    SUCCESS --> [*]
    SUCCESS_EMAIL_FAILED --> [*]
```

More diagrams (use cases, screen navigation, the cancellation activity flow and the membership lifecycle) are in [`docs/DESIGN.md`](docs/DESIGN.md).

---

## Technology Stack

| Concern | Technology |
|---|---|
| Language | Java 17 (JDK 11 or later is required by JavaFX 13) |
| Customer UI | JavaFX 13 (Windows SDK bundled); JavaFX 22 on macOS / Apple Silicon |
| Admin UI | Java Swing |
| Database | MySQL 8.x over JDBC (`mysql-connector-j` 9.1.0) |
| Email | JavaMail (`javax.mail`) over SMTP with STARTTLS |
| PDF | iText 5.5.13 |
| Testing | JUnit 5 (Jupiter) and JUnit 4 (Vintage), run by the JUnit Platform Console Launcher 1.11.3 |
| Build | Plain `javac` and `jar`, wrapped by the scripts in [`scripts/`](scripts). No Maven or Gradle needed. |
| CI | GitHub Actions ([`build.yml`](.github/workflows/build.yml)) |
| IDE | Visual Studio Code with the Extension Pack for Java (launch configurations included) |

---

## Project Structure

```text
MovieApp/
├── .github/workflows/build.yml     # CI: compile and package on every push and pull request
├── .vscode/                        # Launch configurations (MainEntryView, AdminView)
├── docs/
│   └── DESIGN.md                   # Extended design documentation and diagrams
├── scripts/
│   ├── build.ps1 / build.sh        # Compile, test and package dist/acmeplex.jar
│   └── run.ps1   / run.sh          # Launch the customer client or the admin panel
├── sql-setup.sql                   # Database, user, schema and sample data
├── CONTRIBUTING.md
├── LICENSE                         # GNU GPL v2
└── MovieReservationApp/
    ├── assets/                     # Logos, placeholder poster, README screenshots
    ├── lib/                        # Third-party JARs and the Windows JavaFX SDK 13
    ├── src/
    │   ├── frontend/               # JavaFX views and the Swing AdminView
    │   └── backend/
    │       ├── Entity/             # Domain entities, validation, login
    │       │   └── receipt/        # Receipt generation and email delivery
    │       ├── actors/             # User hierarchy, AdminStaff, simulated Bank
    │       └── database/           # DatabaseConnection and DAO classes
    └── tests/                      # JUnit test classes
```

---

## Getting Started

### Prerequisites

| Requirement | Version | Notes |
|---|---|---|
| JDK | 17 LTS recommended | `java -version` and `javac -version` must both work |
| MySQL Server | 8.x | Running locally on port 3306 |
| JavaFX SDK | 13 (Windows), 22 or later (macOS, Linux) | The Windows SDK is bundled in `MovieReservationApp/lib/javafx-sdk-13`. On other platforms, download the SDK from [Gluon](https://gluonhq.com/products/javafx/). |
| Git | any recent version | |
| VS Code (optional) | latest | With the Extension Pack for Java |
| SMTP account (optional) | n/a | Needed only for email delivery. Gmail requires an [app password](https://support.google.com/accounts/answer/185833). |

### 1. Clone the repository

The bundled JavaFX SDK contains long file paths. On Windows, enable long paths when you clone:

```powershell
git clone -c core.longpaths=true https://github.com/sherrythecrimsonberry33/MovieApp.git
```

On macOS and Linux a plain `git clone` is enough.

### 2. Create the database

Run the setup script as a MySQL administrator. It creates the `MovieTheater` database, the `movieadmin` application user, all tables, and a few sample movies and showtimes.

```bash
mysql -u root -p < sql-setup.sql
```

In PowerShell, which does not support `<` redirection, use `Get-Content sql-setup.sql | mysql -u root -p` instead.

> [!NOTE]
> The sample poster URLs in `sql-setup.sql` are placeholders, so the client shows `assets/no-poster.png` for them. Add movies with real poster URLs through the admin panel. The sample script creates showtimes for the first movie on the current date only; movies added through the admin panel get 14 days of showtimes automatically.

### 3. Configure the application

Connection settings are constants in the source code.

**Database:** `MovieReservationApp/src/backend/database/DatabaseConnection.java`

```java
private static final String DB_URL      = "jdbc:mysql://localhost:3306/MovieTheater";
private static final String DB_USER     = "movieadmin";
private static final String DB_PASSWORD = "password";
```

These defaults match `sql-setup.sql`. If you change the password in one file, change it in the other.

**Email (optional):** `MovieReservationApp/src/backend/Entity/receipt/SendEmail.java`

```java
private static final String SMTP_HOST       = "smtp.gmail.com";
private static final String SMTP_PORT       = "587";
private static final String SENDER_EMAIL    = "<your-sender-address>";
private static final String SENDER_PASSWORD = "<your-app-password>";
```

Without valid SMTP credentials, bookings and cancellations still complete; only the email step fails, and cancellations report `SUCCESS_EMAIL_FAILED`.

> [!WARNING]
> Never commit real credentials to the repository.

### 4. Run the application

Run everything from the repository root. The application loads images from `MovieReservationApp/assets` with paths relative to the root.

#### Option A: Visual Studio Code

1. Open the repository root folder in VS Code.
2. Open **Run and Debug** (`Ctrl+Shift+D`).
3. Select a launch configuration and press `F5`:
   - **MainEntryView**: customer client (guest or member login)
   - **AdminView**: administration panel

On macOS, download JavaFX SDK 22, extract it to `MovieReservationApp/lib/javafx-sdk-22`, and change `vmArgs` in `.vscode/launch.json`:

```json
"vmArgs": "--module-path MovieReservationApp/lib/javafx-sdk-22/lib --add-modules javafx.controls,javafx.fxml,javafx.graphics"
```

#### Option B: Command line

Windows (PowerShell): build, then start the customer client or the admin panel.

```powershell
powershell -ExecutionPolicy Bypass -File scripts/build.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run.ps1 -Admin
```

macOS and Linux:

```bash
export JAVAFX_LIB="$PWD/MovieReservationApp/lib/javafx-sdk-22/lib"   # your JavaFX SDK lib folder
./scripts/build.sh
./scripts/run.sh            # customer client
./scripts/run.sh --admin    # admin panel
```

---

## Deployment

AcmePlex is a desktop application backed by a MySQL server. A deployment has one database host and one or more client workstations.

```mermaid
flowchart LR
    subgraph WS["Client workstation(s)"]
        JRE["JDK 17"]
        FXSDK["JavaFX SDK"]
        APP["dist/acmeplex.jar<br/>MovieReservationApp/lib/*.jar<br/>MovieReservationApp/assets/"]
    end
    subgraph DBH["Database host"]
        MYSQL[("MySQL 8<br/>MovieTheater")]
    end
    SMTP[["SMTP relay<br/>port 587"]]

    APP -- "JDBC :3306" --> MYSQL
    APP -- "SMTP + STARTTLS" --> SMTP
```

### Building a release

1. Set production values for `DB_URL`, `DB_USER`, `DB_PASSWORD` and the SMTP constants (see [Configure the application](#3-configure-the-application)).
2. Build the release JAR:

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/build.ps1 -SkipTests
   ```

   This produces `dist/acmeplex.jar` with `frontend.MainEntryView` as its entry point. The GitHub Actions workflow builds the same JAR on every push to `main` and keeps it as the `acmeplex-jar` workflow artifact.
3. Copy these files to each workstation, keeping the folder layout:

   ```text
   acmeplex/
   ├── dist/acmeplex.jar
   ├── scripts/run.ps1, run.sh
   └── MovieReservationApp/
       ├── assets/
       └── lib/              # third-party JARs and the JavaFX SDK for the target OS
   ```

4. Start the client with `scripts/run.ps1` (Windows) or `scripts/run.sh` (macOS and Linux), or directly:

   ```powershell
   java --module-path MovieReservationApp/lib/javafx-sdk-13/lib --add-modules javafx.controls,javafx.fxml,javafx.graphics -cp "dist/acmeplex.jar;MovieReservationApp/lib/*" frontend.MainEntryView
   ```

   On macOS and Linux, use `:` instead of `;` as the class-path separator.

### Database host

1. Install MySQL 8 and run `sql-setup.sql`.
2. If clients connect over the network, create the application user for the client hosts instead of `'movieadmin'@'localhost'`, open port 3306 only to those hosts, and set a strong password.
3. Back up the schema regularly, for example with `mysqldump MovieTheater > backup.sql`.

### Security considerations

This project was built for teaching purposes. Before it handles real customers:

- Payments are **simulated** by the `Bank` class. Use a PCI-DSS compliant payment provider instead of storing card numbers and CVVs in `registered_users`.
- Move database and SMTP credentials out of the source code into environment variables or an external configuration file.
- Replace unsalted SHA-256 password hashing with an adaptive algorithm such as bcrypt or Argon2.
- Add authentication to the admin panel. An `AdminStaff` entity exists but the UI does not use it yet.

---

## Testing

The JUnit suite in `MovieReservationApp/tests` covers the domain layer and does not need a database.

| Test class | Scope |
|---|---|
| `MovieTest` | Movie creation, title and rating validation, duration formatting, equality |
| `MovieTimingsTest` | Registered-user seat reservation on a showtime |
| `TheaterTests` | Theatre singleton, auditoriums, seat booking and cancellation, seat-selection rules |
| `BankPaymentTest` | Simulated payments, declines, refunds and transaction logging |

The build script compiles and runs the suite:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/build.ps1
```

On macOS and Linux, run `./scripts/build.sh`. You can also run the tests from the **Testing** view in VS Code.

### Test card numbers

The bank is simulated, so no money is charged. Card numbers are checked only for length (13 to 19 digits) and issuer prefix.

| Card | Number | Expected result |
|---|---|---|
| Visa | `4242424242424242` | Accepted (the bank approves about 80% of requests) |
| Mastercard | `5212345678901234` | Accepted |
| American Express | `378282246310005` | Accepted (4-digit CVV allowed) |
| Blocked test card | `4111111111111111` | Rejected as invalid |

Use any future expiry date, any 3-digit CVV (4 digits for American Express) and a cardholder name made of letters and spaces.

---

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `Error: JavaFX runtime components are missing` | The JavaFX module path is not set. Use the launch configurations or scripts, or add `--module-path <javafx-sdk>/lib --add-modules javafx.controls,javafx.fxml,javafx.graphics`. |
| `Filename too long` while cloning on Windows | Clone with `git clone -c core.longpaths=true ...`. |
| `Failed to connect to database` | Check that MySQL is running on `localhost:3306`, that `sql-setup.sql` has run, and that the credentials in `DatabaseConnection.java` match. |
| Logo or posters missing | The working directory must be the repository root. |
| `unmappable character for encoding` when compiling | Pass `-encoding UTF-8` to `javac`. The build scripts already do this. |
| Email not received | Check the SMTP constants in `SendEmail.java`. Gmail requires an app password when two-factor authentication is on. |
| JavaFX crashes on Apple Silicon | Use JavaFX SDK 22 or later for `aarch64`. |
| No showtimes for a movie | The sample script seeds only today's showtimes for the first movie. Add a movie through the admin panel to generate 14 days of showtimes. |

---

## Design Documentation

[`docs/DESIGN.md`](docs/DESIGN.md) contains the extended design material:

- Use case diagram
- Screen navigation map
- Cancellation and refund activity diagram
- Membership lifecycle state diagram
- Payment transaction states

---

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for the development workflow, coding conventions and pull request checklist.

---

## Authors

- **Sheharyar** ([@sherrythecrimsonberry33](https://github.com/sherrythecrimsonberry33))
- **Aryan Mogera** ([@AryanMogera](https://github.com/AryanMogera))

---

## License

This project is licensed under the **GNU General Public License v2.0**. See [LICENSE](LICENSE) for the full text.

The third-party libraries in `MovieReservationApp/lib` (OpenJFX, MySQL Connector/J, JavaMail, iText, JUnit) are distributed under their own licenses.
