# Hope Foundation

A Rails 8 donation platform built for a **single nonprofit**. Publish fundraising campaigns, accept one-time and monthly gifts through Stripe Checkout, email tax-deductible receipts, and manage everything from an admin dashboard.

---

## Table of contents

- [Features](#features)
- [Prerequisites](#prerequisites)
- [Getting started](#getting-started)
- [Environment variables](#environment-variables)
- [How donations work](#how-donations-work)
- [Stripe setup](#stripe-setup)
- [Using the app](#using-the-app)
- [Testing](#testing)
- [Linting](#linting)
- [Project structure](#project-structure)
- [Tech stack](#tech-stack)
- [Deployment](#deployment)
- [Before accepting real donations](#before-accepting-real-donations)

---

## Features

### Public site

- Home page with total raised, donor count, and featured campaigns
- Campaign list and detail pages with progress bars
- Donation form with preset amounts, one-time / monthly toggle, guest checkout, and optional anonymous giving
- Static About and Privacy pages

### Donor accounts

- Sign up / sign in (Devise) with styled auth pages
- Donation history at `/my_donations`
- Active monthly subscriptions with **Manage billing** (Stripe Customer Portal)

### Payments & receipts

- **One-time gifts** via Stripe Checkout (`payment` mode)
- **Monthly recurring gifts** via Stripe Billing (`subscription` mode)
- Webhook-driven payment confirmation (never trust the return URL alone)
- Sequential receipt numbers (e.g. `2026-00001`) emailed after successful payment
- Renewal payments create new donation records and receipts automatically

### Admin dashboard (`/admin`)

- Overview stats: total raised, donation count, active campaigns
- Campaign CRUD (draft → active → completed → archived) with image uploads
- Donations list with donor, campaign, amount, status, and receipt number

---

## Prerequisites

- **Ruby** 3.4+ (see `.ruby-version`)
- **PostgreSQL** 14+
- **Node not required** — uses importmap + Tailwind CSS via `tailwindcss-rails`

Optional for real payment testing:

- [Stripe](https://stripe.com) test account
- [Stripe CLI](https://stripe.com/docs/stripe-cli) for local webhook forwarding

---

## Getting started

```bash
git clone <your-repo-url>
cd hope_foundation
bundle install
bin/rails db:setup
bin/rails db:seed
bin/dev
```

Open **http://localhost:3000**

`bin/dev` starts the Rails server and Tailwind CSS watcher via Foreman.

### Seed data

| Role  | Email                      | Password      |
|-------|----------------------------|---------------|
| Admin | `admin@hopefoundation.org` | `password123` |

Seeds also create three active sample campaigns (clean water, winter shelter, scholarships).

### Useful commands

```bash
bin/rails console          # Rails console
bin/rails db:reset         # Drop, recreate, migrate, and seed
bin/rails tailwindcss:build  # One-off CSS build
bin/rubocop                # Lint (see Linting section)
bin/rubocop -A             # Auto-correct safe offenses
bin/ci                     # Full local CI pipeline (lint, security, tests)
bin/brakeman               # Security scan
```

---

## Environment variables

Copy the example file and fill in your values:

```bash
cp .env.example .env
```

| Variable | Required | Description |
|----------|----------|-------------|
| `STRIPE_SECRET_KEY` | For real payments | Stripe secret key (`sk_test_...` or `sk_live_...`) |
| `STRIPE_PUBLISHABLE_KEY` | For real payments | Stripe publishable key |
| `STRIPE_WEBHOOK_SECRET` | For real payments | Webhook signing secret from Stripe CLI or Dashboard |
| `APP_HOST` | Recommended | Host used in Stripe redirect URLs (default: `localhost:3000`) |
| `APP_PROTOCOL` | Recommended | `http` or `https` (default: `http`) |
| `ORG_LEGAL_NAME` | Recommended | Legal name on receipts (default: `Hope Foundation`) |
| `ORG_EIN` | Recommended | Tax ID shown on receipts |
| `ORG_ADDRESS` | Optional | Organization address for receipts |

Variables are loaded via `dotenv-rails` in development and test.

---

## How donations work

```
Donor fills form → Pending Donation created → Redirect to Stripe Checkout
                                                      ↓
                              Stripe webhook → Donation marked succeeded
                                                      ↓
                              Receipt issued → Email sent to donor
```

**One-time:** Checkout `payment` mode. `checkout.session.completed` webhook marks the donation succeeded and issues a receipt.

**Monthly:** Checkout `subscription` mode. The first payment is confirmed via webhook; a `Subscription` record is created. Each renewal triggers `invoice.paid`, which creates a new donation and receipt.

**Mock mode:** When `STRIPE_SECRET_KEY` is blank in development or test, donations complete instantly without Stripe — useful for local demos and the test suite.

Key services:

| Service | Purpose |
|---------|---------|
| `Donations::CreateCheckoutSession` | Creates Stripe Checkout session (or mock completion) |
| `StripeEvents::Process` | Handles webhook events idempotently |
| `Receipts::Issue` | Assigns receipt number and enqueues email |
| `Subscriptions::CreatePortalSession` | Opens Stripe billing portal for recurring donors |

---

## Stripe setup

### Local development without Stripe

No configuration needed. Donations succeed immediately in mock mode.

### Local development with Stripe test mode

1. Add test keys to `.env` (from [Stripe Dashboard → API keys](https://dashboard.stripe.com/test/apikeys))
2. Install and log in to the Stripe CLI
3. Forward webhooks to your app:

```bash
stripe listen --forward-to localhost:3000/webhooks/stripe
```

4. Copy the webhook signing secret (`whsec_...`) into `.env` as `STRIPE_WEBHOOK_SECRET`
5. Restart the Rails server

Test card: `4242 4242 4242 4242` — any future expiry, any CVC.

### Webhook events handled

- `checkout.session.completed`
- `checkout.session.expired`
- `invoice.paid`
- `invoice.payment_failed`
- `customer.subscription.updated`
- `customer.subscription.deleted`

---

## Using the app

### As a donor (guest)

1. Browse **Campaigns** and open a campaign
2. Choose **One-time** or **Monthly**, enter amount and contact details
3. Complete checkout (or mock flow without Stripe keys)
4. View the thank-you page; receipt is emailed when payment is confirmed

### As a registered donor

1. **Sign up** to create an account
2. Donations made while signed in appear under **My Donations**
3. For monthly gifts, use **Manage billing** to update card or cancel via Stripe

### As an admin

1. Sign in with the seed admin account
2. Go to **Admin** in the navigation
3. Create campaigns (set status to **active** to publish)
4. Monitor donations on the dashboard and donations list

---

## Testing

```bash
bin/rails test          # Service/unit tests (Stripe webhook processing)
bin/rails test:system   # System tests (donations, campaigns, admin)
```

**System test coverage:**

- Guest one-time and monthly donations
- Signed-in donor subscription history
- Form validation errors
- Public campaign browsing
- Admin dashboard access and campaign creation
- Authorization (donors cannot access admin)

Tests use Stripe mock mode (no API keys required). CI runs both suites against PostgreSQL.

---

## Linting

The project uses [RuboCop](https://docs.rubocop.org/) with the [Rails Omakase](https://github.com/rails/rubocop-rails-omakase) style guide — the same defaults shipped with Rails 8.

### Commands

```bash
bin/rubocop              # Check all files
bin/rubocop -A             # Auto-correct safe offenses
bin/rubocop app/models     # Lint a specific path
bin/rubocop -f github      # GitHub Actions annotation format (used in CI)
```

### Configuration

| File | Purpose |
|------|---------|
| `.rubocop.yml` | Main config — inherits Omakase rules, targets Ruby 3.4 |
| `bin/rubocop` | Binstub with explicit config path |
| `.ruby-version` | Ruby version (must match `TargetRubyVersion`) |

Generated files (`db/schema.rb`, `bin/*`) and the Devise initializer are excluded from certain cops to avoid fighting framework generators.

### CI

The **lint** job in `.github/workflows/ci.yml` runs `bin/rubocop -f github` on every push and pull request. The full local pipeline (`bin/ci`) also runs RuboCop before security scans and tests.

---

## Project structure

```
app/
├── controllers/
│   ├── admin/           # Campaign & donation management
│   ├── webhooks/        # Stripe webhook endpoint
│   ├── campaigns_controller.rb
│   ├── donations_controller.rb
│   └── ...
├── models/
│   ├── campaign.rb
│   ├── donation.rb
│   ├── subscription.rb  # Monthly recurring gifts
│   ├── receipt.rb
│   └── user.rb          # Roles: donor, admin
├── services/            # Checkout, webhooks, receipts, billing portal
├── policies/            # Pundit authorization
└── views/
    ├── devise/          # Styled auth pages
    └── ...
```

### Main routes

| Path | Description |
|------|-------------|
| `/` | Home |
| `/campaigns` | Campaign list |
| `/campaigns/:slug` | Campaign detail + donate form |
| `/my_donations` | Donor history (auth required) |
| `/admin` | Admin dashboard (admin only) |
| `/webhooks/stripe` | Stripe webhook endpoint |

### Background jobs

| Environment | Adapter | Notes |
|-------------|---------|-------|
| Development | `async` | Jobs run in-process |
| Test | `test` | Jobs enqueued; use `perform_enqueued_jobs` in tests |
| Production | `solid_queue` | Run `bin/jobs` or enable the Puma plugin |

Production uses Solid Queue with a dedicated queue database (see `config/queue.yml`).

---

## Tech stack

| Layer | Technology |
|-------|------------|
| Framework | Rails 8.1, Ruby 3.4 |
| Database | PostgreSQL |
| Frontend | Hotwire (Turbo + Stimulus), Tailwind CSS 4 |
| Auth | Devise |
| Authorization | Pundit |
| Payments | Stripe Checkout + Billing |
| File uploads | Active Storage |
| Jobs | Solid Queue (production), async (development) |
| Linting | RuboCop + rubocop-rails-omakase |
| Deployment | Kamal + Docker (included) |

---

## Deployment

The app ships with Kamal configuration in `config/deploy.yml` and a `Dockerfile`.

Before deploying:

1. Set production secrets (`RAILS_MASTER_KEY`, `STRIPE_*`, `HOPE_FOUNDATION_DATABASE_PASSWORD`)
2. Configure your domain in `config/deploy.yml`
3. Set `APP_HOST` and `APP_PROTOCOL=https` for Stripe redirects
4. Register the production webhook URL in Stripe Dashboard: `https://yourdomain.com/webhooks/stripe`
5. Run Solid Queue workers in production (`bin/jobs`)

```bash
kamal setup    # First deploy
kamal deploy   # Subsequent deploys
```

---

## Before accepting real donations

- Confirm your nonprofit status and EIN with your accountant
- Verify your Stripe account for live payments
- Set `ORG_LEGAL_NAME`, `ORG_EIN`, and receipt wording for your jurisdiction
- Publish a Privacy Policy and refund policy
- Switch from Stripe test keys to live keys only when ready

---

## License

Private / all rights reserved — update this section if you open-source the project.
