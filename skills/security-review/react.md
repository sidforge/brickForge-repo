# React starter checklist (DRAFT). Expand when a React app exists (for example tools/test-dashboard).
1. No `dangerouslySetInnerHTML` with untrusted data.
2. No tokens or personal data in `localStorage`, URLs, logs, or error text.
3. Redirects and links built from input are validated.
4. API errors do not render raw server messages or values.
5. No secrets in the bundle or `.env` files that ship.
6. Dependencies pinned and checked.
