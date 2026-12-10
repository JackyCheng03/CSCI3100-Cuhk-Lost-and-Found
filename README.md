# CUHK Lost & Found Registry

> **Course Demonstration Disclaimer:** This application is a **course demonstration project** developed for **CSCI 3100 (Fall 2026)** at The Chinese University of Hong Kong (CUHK). It is not an official CUHK service and uses synthetic demo data only.

A centralized web application for The Chinese University of Hong Kong (CUHK) community to report, search, claim, and track lost and found items across campus facilities.

---

## Team Members & Topic
* **Topic:** Option B — Lost and Found for CUHK Facilities
* **Team Members:**
  * Cheng Sui Leung (`JackyCheng03`)
  * Lam Tsz Chun Chris (`LamTszChunChris`)

---

## Live Deployment & Demo Accounts
* **Deployed Application URL:** `https://csci3100-cuhk-lost-and-found.onrender.com`

Running `db:seed` creates **three CUHK facilities** (`University Library`, `University Sports Centre`, `Lee Woo Sing College`), sample items across item statuses, and demo accounts for both roles:

| Role | Name | Email | Password | Assigned Facility |
| :--- | :--- | :--- | :--- | :--- |
| Student | Austin Wong | `austin@link.cuhk.edu.hk` | `Password123!` | — |
| Student | Alex Leung | `alex@link.cuhk.edu.hk` | `Password123!` | — |
| Staff | Library Staff | `lib_staff@link.cuhk.edu.hk` | `SPassword123!` | University Library |
| Staff | Sports Centre Staff | `sports_staff@link.cuhk.edu.hk` | `SPassword123!` | University Sports Centre |
| Staff | Lee Woo Sing College Staff | `lws_staff@link.cuhk.edu.hk` | `SPassword123!` | Lee Woo Sing College |

---

## Core Features
* **Centralized Item Registry & Filtering:** Browse reported campus items and filter by keyword, facility (`University Library`, `University Sports Centre`, `Lee Woo Sing College`), category (`Electronics`, `Clothing`, `Stationery`, `Other`), and lifecycle status (`Available`, `Claim Pending`, `Collected`).
* **Role-Based Access Control (Server-Enforced):**
  * **Students:** Submit ownership claims with proof descriptions and contact details, and track claim review statuses (`Under Review`, `Approved`, `Rejected`) under **My Claims**.
  * **Facility Staff:** Log newly found items assigned to their facility via **Report Found Item**, review pending claims for their facility's items, approve or reject ownership claims, and mark approved items as **Collected**.
* **Automated Item & Claim Lifecycle:** Prevents duplicate claims on pending/collected items, enforces facility-level staff authorization so staff only manage their own facility's records, and transitions item statuses across `available` → `claim_pending` → `collected`.

### Known Limitations
* Item listings rely on text descriptions rather than cloud-hosted image uploads.
* Claim status updates and notifications are simulated within the application interface rather than sent via external email or SMS services.

---

## Tech Stack & Runtime Versions
* **Ruby:** `3.3.14`
* **Framework:** Ruby on Rails (`8.1.4.1`)
* **Database:** SQLite3
* **Testing, Coverage & Linting:** RSpec (models, requests, routing), Cucumber / Capybara (acceptance tests), SimpleCov, RuboCop
* **CI/CD:** GitHub Actions

---

## Local Setup & Installation

1. **Clone the repository and install dependencies:**
   ```bash
   git clone https://github.com/JackyCheng03/CSCI3100-Cuhk-Lost-and-Found.git
   cd CSCI3100-Cuhk-Lost-and-Found
   bundle install
   ```

2. **Prepare and seed the database:**
   ```bash
   bundle exec ruby bin/rails db:migrate db:seed
   ```
   *(To reset the database back to a clean demo state at any time, run `bundle exec ruby bin/rails db:migrate:reset db:seed`.)*

3. **Start the local development server:**
   ```bash
   bundle exec ruby bin/rails server
   ```
   Open `http://localhost:3000` in your browser.

---

## Testing, Coverage & CI

* **GitHub Actions CI Run:** [Latest Code Run #29](https://github.com/JackyCheng03/CSCI3100-Cuhk-Lost-and-Found/commit/cce7f44fa15f37b55043a75c0277610832dfedb4) | [All Workflow Runs](https://github.com/JackyCheng03/CSCI3100-Cuhk-Lost-and-Found/actions)
* **Reported Code Coverage:** `88.77%` (`166 / 187` lines, measured via **SimpleCov**)

### Running Tests, Coverage & Linter Locally
```bash
# RSpec unit, model, and request specs
bundle exec rspec

# Cucumber end-to-end feature scenarios
bundle exec cucumber

# RuboCop style and lint checks
bundle exec rubocop
```
Open `coverage/index.html` after running the test suite to view the detailed SimpleCov coverage report.

---

## TDD / BDD Development Iteration Example

**User Story:** As a facility staff member, I want to review and approve valid ownership claims and mark items as collected so that only one claim succeeds and private ownership details remain protected.

1. **BDD & TDD Tests:** Added Cucumber acceptance scenarios (such as submitting a claim to **My Claims**, approving a pending claim and marking an item **Collected**, logging a new found item, and searching/filtering items) alongside RSpec model and request specs covering claim rules, state transitions, and facility permissions.
2. **Implementation:** Implemented server-side role and facility checks, claim status transitions, and item state updates (`available` → `claim_pending` → `collected`), verifying all RSpec examples, Cucumber scenarios, and GitHub Actions CI pass.

---

## Suggested Demo Walkthrough
1. **Public Browsing & Filtering:** Visit the app without signing in to search by keyword (e.g., `"Calculator"` or `"Access+"`) and filter by facility, category, or status.
2. **Student Claim Submission:** Sign in as **Alex Leung** (`alex@link.cuhk.edu.hk` / `Password123!`), open **CUHK WS Access+ Card** under **Lee Woo Sing College**, submit a claim with ownership proof, and check **My Claims** (`UNDER REVIEW`).
3. **Staff Claim Approval & Collection:** Sign out and sign in as **Lee Woo Sing College Staff** (`lws_staff@link.cuhk.edu.hk` / `SPassword123!`), open **CUHK WS Access+ Card**, approve the claim, and mark the item as **Collected** (`COLLECTED`).
4. **Logging a New Found Item & Access Check:** While signed in as staff, use **Report Found Item** to add a new `AVAILABLE` item, and demonstrate an unauthorized action (e.g., a student trying to access staff actions or staff from another facility trying to manage a different facility's item).

---

## Reused Code & AI Assistance Disclosure
* **Libraries & Tools:** Built with Ruby on Rails, SQLite3, RSpec, Cucumber, Capybara, SimpleCov, and RuboCop.
* **AI Assistance:** AI coding and documentation assistants were used during development to help draft code, tests, and documentation; all changes were reviewed and tested by the team.
