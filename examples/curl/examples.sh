#!/bin/bash
# OrbiSearch API - cURL Examples

API_KEY="your_api_key_here"
BASE_URL="https://api.orbisearch.com"

# =============================================================================
# Verify Single Email
# =============================================================================

echo "=== Verify Single Email ==="
curl -s "${BASE_URL}/v1/verify?email=test@example.com" \
  -H "X-API-Key: ${API_KEY}" | jq .

# With custom timeout (max 90 seconds)
# curl -s "${BASE_URL}/v1/verify?email=test@example.com&timeout=90" \
#   -H "X-API-Key: ${API_KEY}" | jq .

# =============================================================================
# Check Credit Balance
# =============================================================================

echo ""
echo "=== Check Credit Balance ==="
curl -s "${BASE_URL}/v1/credits" \
  -H "X-API-Key: ${API_KEY}" | jq .

# =============================================================================
# Bulk Verification
# =============================================================================

echo ""
echo "=== Submit Bulk Job ==="
JOB_RESPONSE=$(curl -s -X POST "${BASE_URL}/v1/bulk" \
  -H "X-API-Key: ${API_KEY}" \
  -H "Content-Type: application/json" \
  -d '["john@company.com", "jane@company.com", "info@company.com"]')

echo "$JOB_RESPONSE" | jq .

JOB_ID=$(echo "$JOB_RESPONSE" | jq -r '.job_id')

echo ""
echo "=== Check Job Status ==="
curl -s "${BASE_URL}/v1/bulk/${JOB_ID}" \
  -H "X-API-Key: ${API_KEY}" | jq .

# Poll until complete (simplified - check status field in production)
echo ""
echo "=== Get Job Results (when complete) ==="
curl -s "${BASE_URL}/v1/bulk/${JOB_ID}/results" \
  -H "X-API-Key: ${API_KEY}" | jq .
