# Clay Integration

Use OrbiSearch to verify emails directly in Clay using the HTTP API integration.

## Setup

### 1. Get Your API Key

1. Sign up at [orbisearch.com](https://orbisearch.com)
2. Go to Dashboard → API Keys
3. Create a new API key

### 2. Add HTTP API Action in Clay

1. In your Clay table, add a new column
2. Select "HTTP API" as the enrichment type
3. Configure as follows:

**Request Configuration:**

| Field | Value |
|-------|-------|
| Method | `GET` |
| URL | `https://api.orbisearch.com/v1/verify` |

**Query Parameters:**

| Parameter | Value |
|-----------|-------|
| `email` | `{{email_column}}` |

**Headers:**

| Header | Value |
|--------|-------|
| `X-API-Key` | `your_api_key_here` |

### 3. Map Response Fields

After running the enrichment, map the response fields to your Clay columns:

| Response Field | Description | Suggested Column Name |
|----------------|-------------|----------------------|
| `status` | Verification result | Email Status |
| `substatus` | Additional context | Status Detail |
| `explanation` | Human-readable explanation | Verification Notes |
| `email_provider` | Detected provider | Email Provider |
| `is_disposable` | Temporary email flag | Is Disposable |
| `is_role_account` | Role account flag | Is Role Account |
| `is_free` | Free provider flag | Is Free Email |

## Rate Recommendations

For optimal performance in Clay:

- **Recommended rate:** 15-17 requests per second
- **Throughput:** ~900-1000 verifications per minute
- **Timeout:** Default 70 seconds (adjustable via `timeout` parameter)

## Filtering Results

After verification, filter your Clay table:

**For clean B2B outreach:**
```
status = "safe"
is_free = false
is_role_account = false
is_disposable = false
```

**Include risky catch-alls (monitor bounce rate):**
```
status IN ("safe", "risky")
```

## Example Response

```json
{
  "email": "john@company.com",
  "status": "safe",
  "substatus": "deliverable",
  "explanation": "Safe to email. The mailbox exists and is deliverable.",
  "email_provider": "Google Workspace",
  "is_disposable": false,
  "is_role_account": false,
  "is_free": false
}
```

## Cost

- 0.2 credits per verification
- Results cached for 24 hours (re-verifying same email is free)

## Troubleshooting

**401 Error:** Invalid API key. Check your key in the dashboard.

**403 Error:** Insufficient credits. Purchase more at [orbisearch.com/pricing](https://orbisearch.com/pricing).

**429 Error:** Rate limit exceeded. Reduce request rate.

**Timeout:** Some emails take longer to verify. Increase the `timeout` parameter (max 90 seconds).
