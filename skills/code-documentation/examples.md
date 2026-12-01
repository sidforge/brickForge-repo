# code-documentation examples (v2, read only when unsure of the style)

All names are illustrative. Detail is wanted: describe behavior, failure and async effects, not only intent.

## 1. Package (`package-info.java`)
```java
/**
 * Screening client layer of compliance-service: REST calls to kyc and the callback receiver.
 * Belongs to the Payment-Processor layer. No ledger or bank-connectivity code may live here.
 */
```

## 2. Class with an extension point
```java
/**
 * Maps a version-1 account payload to the internal AccountCommand.
 * Called by PayloadRouter, which picks the mapper from the payload's "version" field.
 * Holds no state, so it is thread-safe. Extension point: support a new version by adding one
 * PayloadMapper bean; no existing mapper changes. See PayloadRouterTest.
 */
```

## 3. Enum (one line per constant)
```java
enum AccountStatus {
    /** Request stored; compliance not yet called. Leaves on startScreening. */
    RECEIVED,
    /** Compliance accepted the call (202); waiting for its callback. Leaves on callback or timeout. */
    SCREENING,
    /** Screening passed (or bypassed when compliance.enabled=false); ledger and bank calls fire next. */
    SCREENED,
    /** Bank callback accepted the account. Terminal. */
    ACTIVE,
    /** Bank callback or screening rejected it. Terminal; a new request_key is needed to retry. */
    DECLINED
}
```

## 4. Public method with side effects, private method and field
```java
/**
 * Starts screening and returns at once with SCREENING.
 * Calls compliance with X-Callback-Url set; compliance answers 202 and later posts the result to
 * /accounts/{id}/screening-callback. Same request_key returns the stored account and makes no call.
 *
 * @param req validated request; request_key is the idempotency key, program_guid selects config
 * @return the account in status SCREENING, never null
 * @throws ComplianceUnavailableException compliance refused the call; mapped to 503, account stays
 *         RECEIVED so the caller can retry with the same request_key
 */
Account startScreening(AccountRequest req) { ... }

/** Maps compliance's reject reasons to a DECLINED detail text; never copies personal data. */
private String declineDetail(ScreeningResult r) { ... }

/** Seconds to wait for the compliance callback; must stay larger than compliance's own kyc wait. */
private final Duration callbackTimeout;
```

## 5. Endpoint
```java
/**
 * Accepts an account payload and answers 202 once it is validated and queued.
 * 202 accepted; 400 an invalid field (names fields, never values);
 * 409 the same request_key arrived with a different body.
 * Safe to retry: the same request_key and body returns the first result, never a second account.
 */
```

## 6. Conditions and catch blocks
```java
// Same key, different body is a client error, not a replay: refuse it so two accounts cannot share a key.
if (!stored.bodyHash().equals(incomingHash)) { ... }

// compliance.enabled=false (default true): skip screening, mark SCREENED with a bypass detail, log WARN.
// Isolated local tests only.
if (!properties.isEnabled()) { ... }

try { ledgerClient.post(entry); }
catch (RestClientException e) {
    // Fire and forget: a ledger failure must not fail account creation. Logged at WARN without the
    // payload; the account stays SCREENED and the ledger entry is lost until the retry flow exists.
    log.warn("ledger call failed for account {}", accountId);
}
```

## 7. Async hop (level 6)
```java
// Bank answers 202 and calls back on POST /accounts/{id}/bank-callback after about 5 s.
// ACTIVE on approve, DECLINED on reject. No callback within bank.callback-timeout leaves the account
// SCREENED (no automatic retry yet); a later brick adds the timeout sweep.
```

## 8. Config
```yaml
payload:
  max-versions: 5            # how many payload versions the router keeps; default 5
callback:
  timeout: 10s               # wait for the downstream callback; must stay smaller than the caller's wait
```

## 9. Test
```java
// Rule: idempotency. The same request twice creates one account and calls compliance once.
// Expected: second call returns the first account; compliance mock saw exactly one request.
@Test void sameKeyTwiceCreatesOneAccount() { ... }
```

## 10. docs/extending.md (only when the brick adds an extension point)
```
# Adding a payload version
1. Add a PayloadMapper bean for the new version in mapping/.
2. Register its version string in config (payload.versions).
3. Add one test that maps a sample payload; no existing mapper or test changes.
```

## What not to write
```java
// increments the counter       <- repeats the code
counter++;

/** Gets the id. */            <- repeats the name; say nothing or add a constraint
String getId() { ... }
```
