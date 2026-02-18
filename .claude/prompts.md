# Custom Prompts for VoiceJob Development

## Feature Implementation

### /feature - Add new feature
```
Implement the following feature for VoiceJob:
{description}

Requirements:
1. Follow Rails 8.1 conventions
2. Use service objects for business logic
3. Use Hotwire (Turbo + Stimulus) for UI
4. Add appropriate tests
5. Follow the patterns in CLAUDE.md
```

### /voice-service - Create voice processing service
```
Create a service object for voice processing that:
1. Accepts audio file and user
2. Uploads to storage (Active Storage)
3. Transcribes via Whisper API
4. Extracts structured data via GPT-4o-mini
5. Creates draft invoice/quote
6. Handles errors gracefully
7. Logs usage for billing

Follow the VoiceProcessor pattern in CLAUDE.md.
```

## Code Review

### /review - Review code for VoiceJob standards
```
Review this code against VoiceJob standards:
- Rails 8.1 conventions
- Service object pattern for business logic
- Thin models and controllers
- Proper error handling
- Security (scoped queries, input validation)
- Performance (background jobs, caching)
- Testing coverage
```

## Database

### /migration - Create migration
```
Create a migration for:
{description}

Requirements:
- Add appropriate indexes
- Use correct column types (decimal for money, jsonb for flexible data)
- Add foreign key constraints
- Include rollback safety
```

### /model - Create model
```
Create a model for:
{description}

Include:
- Validations
- Associations
- Scopes
- Enum definitions (if applicable)
- No business logic (use service objects)
```

## Testing

### /test-service - Write service tests
```
Write tests for the service:
{service_name}

Include:
- Happy path tests
- Error cases
- Edge cases
- Mocked external APIs (OpenAI, Twilio, Stripe)
```

## Debugging

### /debug - Debug issue
```
Debug this issue in VoiceJob:
{description}

Steps:
1. Identify the root cause
2. Check logs and stack traces
3. Propose fix following project patterns
4. Consider edge cases
```

## UK-Specific

### /uk-format - Apply UK formatting
```
Ensure this code follows UK conventions:
- Currency: GBP (£), no $ signs
- Date format: DD/MM/YYYY or "5 Feb 2024"
- Phone format: UK mobile/landline
- Address format: UK postcode (e.g., B1 1AA)
- VAT: 20% standard rate
```
