# AcmePlex Design Documentation

This document extends the architecture section of the [README](../README.md). It describes the system from the point of view of its users, the screens they move through, and the lifecycles of the main domain objects.

## Contents

1. [Use Case Model](#1-use-case-model)
2. [Screen Navigation](#2-screen-navigation)
3. [Cancellation and Refund Activity](#3-cancellation-and-refund-activity)
4. [Membership Lifecycle](#4-membership-lifecycle)
5. [Payment Transaction States](#5-payment-transaction-states)
6. [Packages](#6-packages)
7. [Design Decisions](#7-design-decisions)

---

## 1. Use Case Model

```mermaid
flowchart LR
    Guest(["Guest user"])
    Member(["Registered user"])
    Admin(["Administrator"])
    Bank(["Bank (simulated)"])
    Mail(["Email service"])

    subgraph System["AcmePlex Reservation System"]
        UC1(("Browse and search movies"))
        UC2(("View showtimes"))
        UC3(("Select seats"))
        UC4(("Pay for tickets"))
        UC5(("Cancel ticket"))
        UC6(("Sign up for membership"))
        UC7(("Log in"))
        UC8(("Book with early access"))
        UC9(("Manage movie catalogue"))
        UC10(("Announce new movie"))
    end

    Guest --- UC1
    Guest --- UC2
    Guest --- UC3
    Guest --- UC4
    Guest --- UC5
    Guest --- UC6

    Member --- UC1
    Member --- UC2
    Member --- UC3
    Member --- UC4
    Member --- UC5
    Member --- UC7
    Member --- UC8

    Admin --- UC9
    UC9 -. includes .-> UC10

    UC4 --- Bank
    UC5 --- Bank
    UC6 --- Bank
    UC4 --- Mail
    UC5 --- Mail
    UC6 --- Mail
    UC10 --- Mail
```

| Use case | Primary actor | Summary |
|---|---|---|
| Browse and search movies | Guest, member | List all movies, filter by title and minimum rating. |
| View showtimes | Guest, member | Pick a date and see showtimes with auditorium and price. |
| Select seats | Guest, member | Choose up to 7 contiguous seats in one row on the seat map. |
| Pay for tickets | Guest, member | Validate card details, authorise payment, store seats, email ticket and receipt. |
| Cancel ticket | Guest, member | Cancel by ticket ID up to 72 hours before the show; refund 85% (guest) or 100% (member). |
| Sign up for membership | Guest | Create an account, pay the $20 annual fee, receive a PDF invoice. |
| Log in | Member | Authenticate with email and password. |
| Book with early access | Member | Book before public release, up to 10% of an auditorium's seats. |
| Manage movie catalogue | Administrator | Add, edit and delete movies. |
| Announce new movie | System | Email every registered user when a movie is added. |

---

## 2. Screen Navigation

```mermaid
flowchart TD
    Entry["MainEntryView<br/>Welcome to AcmePlex"]
    Login["LoginView<br/>Login and Sign Up tabs"]
    Listing["MovieListingView<br/>Now Showing"]
    Detail["MovieDetailView<br/>Synopsis and details"]
    Timing["MovieTimingSelectionView<br/>Date, showtime, seat count"]
    Seats["SeatSelectionView<br/>Seat map"]
    Pay["PaymentView<br/>Card details"]
    Cancel["TicketCancellationView<br/>Ticket ID and email"]
    Done(["Confirmation and email"])

    AdminEntry["AdminView (Swing)<br/>separate entry point"]
    AdminEdit["Add / edit movie dialog"]

    Entry -- "Proceed as Guest" --> Listing
    Entry -- "Registered User Login" --> Login
    Login -- "login or sign-up succeeds" --> Listing
    Listing -- "Book Tickets" --> Detail
    Detail -- "Complete Booking" --> Timing
    Timing -- "Proceed to Seat Selection" --> Seats
    Seats -- "Proceed to Payment" --> Pay
    Pay -- "payment approved" --> Done
    Listing -- "Cancel Ticket" --> Cancel
    Listing -- "Logout (members)" --> Entry

    AdminEntry --> AdminEdit
```

The customer client starts at `frontend.MainEntryView`. The administration panel is a separate program started from `frontend.AdminView`.

---

## 3. Cancellation and Refund Activity

```mermaid
flowchart TD
    A([Customer opens Ticket Cancellation]) --> B[/Enter ticket ID and email/]
    B --> C{Active seats found<br/>for ticket ID?}
    C -- No --> X1([NO_BOOKING_FOUND])
    C -- Yes --> D{Showtime at least<br/>72 hours away?}
    D -- No --> X2([CANCELLATION_NOT_ALLOWED])
    D -- Yes --> E{Email belongs to a<br/>registered user?}
    E -- Yes --> F[Refund = 100% of ticket total]
    E -- No --> G[Refund = 85% of ticket total<br/>15% cancellation fee]
    F --> H[Set seat_bookings.status = 'cancelled']
    G --> H
    H --> I{Refund email sent?}
    I -- Yes --> X3([SUCCESS])
    I -- No --> X4([SUCCESS_EMAIL_FAILED])
```

A database error at any step returns `ERROR`.

---

## 4. Membership Lifecycle

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Guest
    Guest --> PendingSignup : submits sign-up form
    PendingSignup --> Guest : validation fails
    PendingSignup --> Active : account stored, fee invoiced
    Active --> Lapsed : 1 year after last fee payment
    Lapsed --> Active : annual fee paid
```

| Rule | Value |
|---|---|
| Annual fee | $20.00 |
| Membership validity | 1 year from `last_annual_fee_payment` |
| Password policy at sign-up | At least 8 characters |
| Password storage | SHA-256 hash, Base64-encoded |
| Active member | Books with early access and cancels without a fee |
| Lapsed member | Cannot create bookings until the fee is paid |

---

## 5. Payment Transaction States

The simulated `Bank` returns one of the statuses below. Only `APPROVED` confirms a booking.

```mermaid
stateDiagram-v2
    [*] --> Requested
    Requested --> DECLINED_INVALID_AMOUNT : amount outside limits
    Requested --> DECLINED_INVALID_DETAILS : card details invalid
    Requested --> Authorising : details valid
    Authorising --> APPROVED : about 80%
    Authorising --> Declined : about 20%
    APPROVED --> RefundRequested : ticket cancelled
    RefundRequested --> RefundApproved : bank approves
    RefundRequested --> REFUND_DECLINED : refund rejected
    DECLINED_INVALID_AMOUNT --> [*]
    DECLINED_INVALID_DETAILS --> [*]
    Declined --> [*]
    RefundApproved --> [*]
    REFUND_DECLINED --> [*]
```

| State | Meaning |
|---|---|
| `DECLINED_INVALID_AMOUNT` | Amount is not between $0.01 and $10,000 |
| `DECLINED_INVALID_DETAILS` | Card number, expiry date or CVV failed validation |
| `APPROVED` | Payment authorised; the booking is confirmed |
| Declined | One of the simulated reasons: `BANK SERVER_ERROR`, `PAYMENT_GATEWAY_ERROR`, `CARD HAS BEEN DECLINED`, `DECLINED_SECURITY_CODE` |
| `REFUND_DECLINED` | Original transaction unknown or not approved, or refund larger than the original amount |

---

## 6. Packages

| Package | Responsibility |
|---|---|
| `frontend` | JavaFX views for customers and the Swing `AdminView` |
| `backend.Entity` | Domain entities, value objects, payment validation and member login |
| `backend.Entity.receipt` | Receipt text generation, HTML email and PDF invoice delivery |
| `backend.actors` | `User` hierarchy, `AdminStaff` and the simulated `Bank` |
| `backend.database` | `DatabaseConnection` singleton, DAO classes and `CancellationResult` |

---

## 7. Design Decisions

| Decision | Rationale |
|---|---|
| Plain `javac` build with JARs in `lib/` | Keeps the project runnable from VS Code without installing Maven or Gradle. The scripts in `scripts/` give a repeatable command-line build. |
| Single shared JDBC connection (`DatabaseConnection` singleton) | A desktop client has one user at a time, so one connection is enough and avoids repeated connection set-up. |
| Seat uniqueness enforced by the database | The unique key on `(movie_timing_id, seat_row, seat_column)` prevents double booking even if two clients book the same seat at the same moment. |
| Seats inserted in one JDBC transaction | All seats on a ticket are stored together or not at all. |
| Cancellation marks rows as `cancelled` instead of deleting them | Keeps a complete booking history for auditing and refunds. |
| Refund policy in the `User` subclasses | Guest and member refund rules sit next to the actor they apply to, and `SeatBookingDAO` applies the same percentage when cancelling by ticket ID. |
| Simulated bank with a fixed approval rate | Exercises both the success and the failure paths of the payment flow without a real payment provider. |
