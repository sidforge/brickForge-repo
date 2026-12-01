# Node starter checklist (DRAFT). Expand when Node code is in scope (the Payment Processor may be Node; confirm).
1. No `eval`, `new Function`, or `child_process` with input; use argument arrays.
2. Guard against prototype pollution when merging objects from input.
3. Validate input at every route; do not echo values in errors.
4. No secrets or personal data in logs.
5. Outbound calls have timeouts; TLS verification on.
6. Dependencies pinned; lockfile committed; checked if a checker is configured.
