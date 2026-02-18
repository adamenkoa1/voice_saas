# FixFlow - Claude Code Guidelines

## Project Overview

FixFlow is a SaaS application for UK tradesmen (electricians, plumbers, builders) that uses AI voice processing to create invoices and quotes. The killer feature is voice-to-invoice: speak client details and work done, AI processes it into a professional invoice.

**Target Market:** Solo tradesmen + small crews (3-5 people) in the United Kingdom
**Tech Stack:** Rails 8.1, PostgreSQL, Hotwire (Turbo + Stimulus), TailwindCSS
**Timeline:** 6-8 weeks to MVP launch

## Core Features (MVP)

1. **Voice-to-Invoice** - Record voice, AI extracts structured invoice data (Whisper + GPT-4o-mini)
2. **Voice-to-Quote** - Same flow for quotes with validity period
3. **Client Management** - Auto-create clients from voice, fuzzy matching for duplicates
4. **PDF Generation** - Branded invoices/quotes with Prawn
5. **Stripe Payments** - Payment links via Stripe Connect
6. **Payment Chasing** - Automated SMS reminders via Twilio

## Architecture Principles

### Rails Conventions
- Follow Rails 8.1 conventions strictly
- Use Solid Queue for background jobs (no Sidekiq/Redis for jobs)
- Use Solid Cache for caching
- Use Solid Cable for Action Cable
- Hotwire for reactive UI (Turbo Frames, Turbo Streams, Stimulus)
- No heavy JavaScript frameworks - vanilla JS + Stimulus only

### Service Objects Pattern
Place business logic in service objects under `app/services/`:

```ruby
# Good: Service object for complex operations
class VoiceProcessor
  def initialize(audio_file, user)
    @audio_file = audio_file
    @user = user
  end

  def call
    # 1. Transcribe with Whisper
    # 2. Extract data with GPT-4o-mini
    # 3. Create draft invoice
  end
end

# Usage
VoiceProcessor.new(audio, current_user).call
```

### Models Should Be Thin
- Models: validations, associations, scopes, simple callbacks
- No business logic in models
- Use concerns for shared behavior (`app/models/concerns/`)

### Controllers Should Be Thin
- Controllers: auth, params, respond
- Delegate to service objects for complex operations
- Use `before_action` for common setup

## Code Style

### Ruby Style
- Follow RuboCop Rails Omakase (already configured)
- Use frozen_string_literal pragma
- Prefer `&.` (safe navigation) over `try`
- Use keyword arguments for methods with 3+ params

### Naming Conventions
```ruby
# Services: verb + noun
VoiceProcessor, InvoiceCreator, PaymentChaser, PdfGenerator

# Jobs: noun + verb + Job
InvoiceDeliveryJob, PaymentReminderJob, CreditResetJob

# Mailers: noun + Mailer
InvoiceMailer, QuoteMailer, UserMailer
```

### Database
- Always add indexes for foreign keys and commonly queried columns
- Use JSONB for flexible data (line_items, settings, metadata)
- Use decimal for money (precision: 10, scale: 2)
- Use enums via Rails enum (stored as integers)

```ruby
# Good: Enum usage
class Invoice < ApplicationRecord
  enum :status, { draft: 0, sent: 1, viewed: 2, paid: 3, overdue: 4 }
end
```

## Key Domain Concepts

### Credit System
Users have credits for voice features:
- `voice_invoice_credits` - for voice-to-invoice
- `voice_quote_credits` - for voice-to-quote
- Credits reset monthly based on subscription tier
- Pro/Team tiers have unlimited credits

### Subscription Tiers
- **Free:** 3 one-time credits, manual invoices only
- **Starter (£39/mo):** 30 invoice + 10 quote credits, WhatsApp
- **Pro (£69/mo):** 60 invoice + 20 quote credits, 3 team members (unlimited)
- **Team (£149/mo):** 150 invoice + 50 quote credits, 5 team members (unlimited)

### Invoice/Quote Numbering
- Invoices: `INV-YYYY-NNN` (e.g., INV-2026-001)
- Quotes: `Q-YYYY-NNN` (e.g., Q-2026-001)
- Sequential per user, reset yearly

### Currency
- All amounts in GBP (£)
- Store as decimal, display with £ symbol
- VAT handling: 20% standard rate

## External Services Integration

### OpenAI (Whisper + GPT-4o-mini)
```ruby
# Transcription
client = OpenAI::Client.new
client.audio.transcribe(
  parameters: { file: audio, model: "whisper-1", language: "en" }
)

# Extraction
client.chat(
  parameters: { model: "gpt-4o-mini", messages: [...] }
)
```
- Max audio: 2 minutes (invoice), 5 minutes (quote)
- Always handle API errors gracefully
- Log usage for cost tracking

### Twilio (SMS + WhatsApp)
- SMS for payment chasing (unlimited in paid plans)
- WhatsApp for invoice/quote delivery
- Store message SIDs for tracking

### Stripe Connect
- Users connect their own Stripe accounts
- We facilitate payments, users own the money
- Store `stripe_account_id` on users

### Resend (Email)
- Transactional emails for invoice/quote delivery
- Reminder emails for payment chasing

## Testing Guidelines

### What to Test (Minitest)
- Service objects: unit tests with mocked external APIs
- Models: validations, scopes, associations
- System tests: critical user flows (voice recording, invoice creation)
- Integration tests: controller actions

### Test Structure
```ruby
# test/services/voice_processor_test.rb
class VoiceProcessorTest < ActiveSupport::TestCase
  test "creates draft invoice from valid audio" do
    # ...
  end

  test "returns error with unintelligible audio" do
    # ...
  end
end
```

## Security Considerations

- Never log sensitive data (API keys, passwords, full card numbers)
- Sanitize all user input before AI processing
- Rate limit voice processing (10/hour per user)
- Validate file types and sizes for uploads
- Use Strong Parameters everywhere
- Scope all queries to current_user (multi-tenant)
- Use Pundit for authorization

## Performance Guidelines

- Voice processing target: <10 seconds
- Use background jobs for: PDF generation, email delivery, SMS sending
- Cache expensive queries (client lists, invoice stats)
- Use Turbo Frames for partial page updates
- Lazy load images and PDFs

## File Structure

```
app/
├── controllers/
│   ├── application_controller.rb
│   ├── dashboard_controller.rb
│   ├── clients_controller.rb
│   ├── invoices_controller.rb
│   ├── quotes_controller.rb
│   ├── voice_controller.rb
│   ├── settings_controller.rb
│   ├── public/
│   │   ├── invoices_controller.rb
│   │   └── quotes_controller.rb
│   └── webhooks/
│       └── stripe_controller.rb
├── models/
│   ├── user.rb
│   ├── client.rb
│   ├── invoice.rb
│   ├── quote.rb
│   ├── usage_record.rb
│   ├── team_member.rb
│   ├── payment.rb
│   └── concerns/
│       ├── creditable.rb
│       ├── numberable.rb
│       ├── line_item_calculable.rb
│       └── fuzzy_matchable.rb
├── services/
│   ├── voice_processor.rb
│   ├── pdf_generator.rb
│   ├── client_matcher.rb
│   ├── payment_chaser.rb
│   └── stripe_service.rb
├── jobs/
│   ├── invoice_delivery_job.rb
│   ├── payment_reminder_job.rb
│   ├── overdue_invoice_check_job.rb
│   ├── expired_quote_check_job.rb
│   └── credit_reset_job.rb
├── mailers/
│   ├── invoice_mailer.rb
│   ├── quote_mailer.rb
│   └── reminder_mailer.rb
└── views/
    ├── layouts/
    ├── dashboard/
    ├── clients/
    ├── invoices/
    ├── quotes/
    └── shared/
```

## Common Commands

```bash
# Development
bin/dev                    # Start Rails + Tailwind
bin/rails db:migrate       # Run migrations
bin/rails console          # Rails console

# Testing
bin/rails test             # Run all tests
bin/rails test:system      # System tests only

# Quality
bin/rubocop                # Lint code
bin/brakeman               # Security scan

# Deployment
kamal deploy               # Deploy to production
kamal logs                 # View production logs
```

## Frontend Design Guidelines

**See `/frontend-design.md` for detailed UI/UX guidelines.**

Key principles for FixFlow:
- **Aesthetic**: Professional, clean, trustworthy - tradesmen need to look professional to their clients
- **Tone**: Modern but not flashy - this is a business tool, not a toy
- **Typography**: Distinctive fonts, avoid generic Inter/Roboto
- **Colors**: Bold accent colors, cohesive palette with CSS variables
- **Motion**: CSS-only animations (no JS libraries), subtle micro-interactions
- **Layouts**: Clean grids, purposeful whitespace, mobile-first

**Remember**: Avoid generic "AI slop" - no purple gradients, no cookie-cutter Bootstrap look.

## JavaScript Policy (STRICT)

**RULE: Minimize JavaScript. Always prefer server-side solutions.**

### Allowed JavaScript:
- Stimulus controllers for simple DOM interactions (show/hide, toggle)
- Turbo Frames and Turbo Streams (this is Hotwire, not custom JS)
- Audio recording for voice feature (MediaRecorder API - unavoidable)

### Forbidden without asking user first:
- Custom JavaScript files beyond Stimulus controllers
- npm packages or node_modules
- Any JS that could be done with Turbo instead
- Client-side form validation (use Rails validations + Turbo)
- Client-side calculations (do on server, update via Turbo Stream)
- Animations (use CSS transitions/animations instead)
- Modal dialogs (use Turbo Frames with `data-turbo-frame="_top"`)

### Before writing ANY JavaScript:
1. Ask yourself: "Can this be done with Turbo Frames/Streams?"
2. Ask yourself: "Can this be a simple CSS solution?"
3. If still need JS → **ASK THE USER FIRST**

### Examples:
```ruby
# BAD: Client-side total calculation
# JavaScript that sums line items

# GOOD: Server-side calculation with Turbo
# Controller calculates, returns Turbo Stream to update total
```

```erb
<!-- BAD: JS modal -->
<div onclick="showModal()">

<!-- GOOD: Turbo Frame modal -->
<%= link_to "Edit", edit_invoice_path(@invoice), data: { turbo_frame: "modal" } %>
```

## What NOT to Do

- Don't add features not in MVP spec (no Xero, no mobile app, no recurring invoices yet)
- Don't use Redis for jobs (use Solid Queue)
- Don't create custom JavaScript frameworks (use Stimulus)
- Don't write custom JavaScript without asking user first
- Don't over-engineer - simple solutions first
- Don't add excessive error handling for impossible scenarios
- Don't create abstractions for one-time operations

## AI Prompts Context

When working with AI extraction, use these system prompts:

### Invoice Extraction Prompt
```
You are an invoice data extractor for UK tradesmen. Extract:
- client_name (required)
- client_address (if mentioned)
- client_phone (if mentioned)
- line_items: array of {description, quantity, unit_price}
- notes (any additional info)

Respond in JSON format. Use GBP currency. If unclear, mark as "???".
```

### Quote Extraction Prompt
```
You are a quote data extractor for UK tradesmen. Extract:
- client_name (required)
- client_address (required for quotes)
- work_description (detailed)
- line_items: array of {description, quantity, unit_price}
- validity_days (default: 30)
- notes

Respond in JSON format. Use GBP currency.
```
