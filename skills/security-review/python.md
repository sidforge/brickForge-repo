# Python starter checklist (DRAFT). Expand when Python exists in this repo.
1. No `eval`/`exec` on input; no `pickle` or `yaml.load` on untrusted data (use safe loaders).
2. `subprocess` without `shell=True`; no input in command strings.
3. SQL by parameters, not string formatting.
4. No secrets or personal data in logs, errors, or fixtures.
5. Outbound requests have timeouts; TLS verification on.
6. `secrets` module for tokens. Dependencies pinned.
