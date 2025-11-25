/**
 * Verify a single email address using the OrbiSearch API.
 */

const API_KEY = "your_api_key_here";
const BASE_URL = "https://api.orbisearch.com";

/**
 * Verify a single email address.
 * @param {string} email - Email address to verify
 * @param {number} timeout - Timeout in seconds (3-90, default 70)
 * @returns {Promise<object>} Verification result
 */
async function verifyEmail(email, timeout = 70) {
  const params = new URLSearchParams({ email, timeout });

  const response = await fetch(`${BASE_URL}/v1/verify?${params}`, {
    method: "GET",
    headers: {
      "X-API-Key": API_KEY,
    },
  });

  if (!response.ok) {
    throw new Error(`HTTP ${response.status}: ${response.statusText}`);
  }

  return response.json();
}

// Example usage
async function main() {
  try {
    const result = await verifyEmail("test@example.com");

    console.log(`Email: ${result.email}`);
    console.log(`Status: ${result.status}`);
    console.log(`Substatus: ${result.substatus}`);
    console.log(`Explanation: ${result.explanation}`);
    console.log(`Provider: ${result.email_provider}`);
    console.log(`Is Disposable: ${result.is_disposable}`);
    console.log(`Is Role Account: ${result.is_role_account}`);
    console.log(`Is Free: ${result.is_free}`);
  } catch (error) {
    console.error("Error:", error.message);
  }
}

main();
