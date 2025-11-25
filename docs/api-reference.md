# API Reference

Base URL: `https://api.orbisearch.com`

## Authentication

All API requests require an API key passed in the `X-API-Key` header:

```bash
curl "https://api.orbisearch.com/v1/verify?email=test@example.com" \
  -H "X-API-Key: your_api_key"
```

Get your API key from the [OrbiSearch dashboard](https://orbisearch.com/dashboard/api-keys).

---

## Endpoints

### Verify Single Email

Verify a single email address in real-time.

```
GET /v1/verify
```

#### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `email` | string | Yes | Email address to verify |
| `timeout` | integer | No | Timeout in seconds (3-90, default: 70) |

#### Example Request

```bash
curl "https://api.orbisearch.com/v1/verify?email=john@company.com" \
  -H "X-API-Key: your_api_key"
```

#### Example Response

```json
{
  "email": "john@company.com",
  "status": "safe",
  "substatus": null,
  "explanation": "Safe to email. The mailbox exists and can receive mail.",
  "email_provider": "Google Workspace",
  "is_disposable": false,
  "is_role_account": false,
  "is_free": false
}
```

#### Response Fields

| Field | Type | Description |
|-------|------|-------------|
| `email` | string | The email address that was verified |
| `status` | string | Overall status: `safe`, `risky`, `invalid`, `unknown` |
| `substatus` | string\|null | Specific reason (e.g., `catch_all`, `disposable`) |
| `explanation` | string | Human-readable explanation of the result |
| `email_provider` | string | Detected email provider (Google Workspace, Gmail, etc.) |
| `is_disposable` | boolean\|null | True if temporary/disposable email |
| `is_role_account` | boolean\|null | True if role-based (info@, support@, etc.) |
| `is_free` | boolean\|null | True if free email provider (gmail.com, etc.) |

#### Cost

0.2 credits per verification. Results are cached for 24 hours—subsequent requests for the same email are free.

---

### Submit Bulk Verification

Submit a list of emails for bulk verification.

```
POST /v1/bulk
```

#### Request Body

JSON array of email addresses:

```json
[
  "email1@example.com",
  "email2@example.com",
  "email3@example.com"
]
```

#### Example Request

```bash
curl -X POST "https://api.orbisearch.com/v1/bulk" \
  -H "X-API-Key: your_api_key" \
  -H "Content-Type: application/json" \
  -d '["john@company.com", "jane@company.com", "info@company.com"]'
```

#### Example Response

```json
{
  "job_id": "123e4567-e89b-12d3-a456-426614174000",
  "status": "submitted",
  "total_emails": 3,
  "estimated_cost": 0.6
}
```

#### Response Fields

| Field | Type | Description |
|-------|------|-------------|
| `job_id` | string | Unique job identifier (UUID) |
| `status` | string | Job status: `submitted` |
| `total_emails` | integer | Number of unique emails to verify |
| `estimated_cost` | number | Estimated credit cost |

#### Cost

0.2 credits per unique email (duplicates are removed automatically).

---

### Get Bulk Job Status

Check the progress of a bulk verification job.

```
GET /v1/bulk/{job_id}
```

#### Example Request

```bash
curl "https://api.orbisearch.com/v1/bulk/123e4567-e89b-12d3-a456-426614174000" \
  -H "X-API-Key: your_api_key"
```

#### Example Response

```json
{
  "job_id": "123e4567-e89b-12d3-a456-426614174000",
  "status": "in_progress",
  "total_emails": 100,
  "emails_processed": 45,
  "emails_retrying": 5,
  "retry_status": "pending",
  "submitted_at": "2024-01-15T10:30:00+00:00",
  "completed_at": null
}
```

#### Response Fields

| Field | Type | Description |
|-------|------|-------------|
| `job_id` | string | Unique job identifier |
| `status` | string | `pending`, `in_progress`, `partial_complete_retrying`, `complete`, `failed` |
| `total_emails` | integer | Total emails in job |
| `emails_processed` | integer | Emails processed so far |
| `emails_retrying` | integer | Emails being retried (greylisting) |
| `retry_status` | string | `none`, `pending`, `partial`, `complete` |
| `submitted_at` | string | ISO 8601 timestamp |
| `completed_at` | string\|null | ISO 8601 timestamp when completed |

---

### Get Bulk Job Results

Retrieve results of a completed bulk verification job.

```
GET /v1/bulk/{job_id}/results
```

#### Example Request

```bash
curl "https://api.orbisearch.com/v1/bulk/123e4567-e89b-12d3-a456-426614174000/results" \
  -H "X-API-Key: your_api_key"
```

#### Example Response

```json
{
  "job_id": "123e4567-e89b-12d3-a456-426614174000",
  "status": "complete",
  "total_results": 3,
  "results": [
    {
      "email": "john@company.com",
      "status": "safe",
      "substatus": null,
      "explanation": "Safe to email. The mailbox exists and can receive mail.",
      "email_provider": "Google Workspace",
      "is_disposable": false,
      "is_role_account": false,
      "is_free": false
    },
    {
      "email": "jane@company.com",
      "status": "safe",
      "substatus": null,
      "explanation": "Safe to email. The mailbox exists and can receive mail.",
      "email_provider": "Google Workspace",
      "is_disposable": false,
      "is_role_account": false,
      "is_free": false
    },
    {
      "email": "info@company.com",
      "status": "safe",
      "substatus": "role_account",
      "explanation": "Safe to email, but this is a role-based address (info@, support@, etc.).",
      "email_provider": "Google Workspace",
      "is_disposable": false,
      "is_role_account": true,
      "is_free": false
    }
  ],
  "pending_retries": [],
  "retry_count": 0
}
```

---

### Check Credit Balance

Get your current credit balance.

```
GET /v1/credits
```

#### Example Request

```bash
curl "https://api.orbisearch.com/v1/credits" \
  -H "X-API-Key: your_api_key"
```

#### Example Response

```json
{
  "credits": 1250.5,
  "user_id": "123e4567-e89b-12d3-a456-426614174000"
}
```

---

## Error Responses

| Status Code | Description |
|-------------|-------------|
| `401` | Invalid or missing API key |
| `403` | Insufficient credits |
| `422` | Validation error (invalid email format, etc.) |
| `429` | Rate limit exceeded |

#### Example Error Response

```json
{
  "detail": "Invalid API key"
}
```

---

## Best Practices

1. **Use bulk endpoint for large lists** - More efficient than individual requests
2. **Poll job status** - Check every 5-10 seconds until `status` is `complete`
3. **Handle retries** - Some emails may be retried due to greylisting; wait for `retry_status: complete`
4. **Cache results** - Results are cached for 24 hours on our side; consider caching on yours too
