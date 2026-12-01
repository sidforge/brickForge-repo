# context-brief.md: FinWell BaaS in one page

Always-loaded summary of `context.md`. If this brief and `context.md` ever differ, `context.md` wins. Section numbers below point into it. Read the full section before implementing business logic in that area.

## What we are
FinWell's BaaS platform opens escrow (deposit) accounts for debt-settlement clients and runs the double-entry ledger behind them (§1). We are one layer in a chain:

`DSC-CRM -> Payment Processor -> BaaS Layer (this system) -> Partner Bank` (§2)

We verify a client's external bank account and open the escrow account. Nothing more.

## Two layers, one repo (§3, §16a, resolved)
| Layer | Services | Owns |
|---|---|---|
| Payment Processor layer | `kyc-service`, `compliance-service` | Screening (CIP/OFAC), document custody, authorization |
| BaaS layer proper | `account`, `ledger`, `bank-adapter`, `security` | External account verification, escrow opening, ledger |
| Cross-cutting | `common-service` | Logging and audit ingestion |

Never put screening logic in a BaaS-layer service. Never put ledger or bank-connectivity logic in a Payment-Processor-layer service. Do not merge the two groups.

## What we do NOT do (§15)
No CIP/OFAC screening in `account` or `bank-adapter`. No signed-document custody. No authorization decisions: we act only after authorization has been granted. No direct contact with DSC-CRM. No RSN-* reason-code translation. If a task needs any of these, flag it. Do not build it.

## Principles to apply (§4)
- BP-02: nothing opens until the Payment Processor gate has passed; we are called after it.
- BP-03: we keep our own audit trail of what we did.
- BP-05: nothing happens twice. Every request carries or derives an idempotency key.
- BP-06: no money moves at account creation. Escrow opens at zero balance.
- BP-07: SSNs and account numbers are encrypted, tokenized where possible, masked in every log, response and error.

## Our external contract (§5)
| ID | Interaction | Owner |
|---|---|---|
| BaaS-01 | Instant account check | bank-adapter |
| BaaS-02 | Send micro-deposits | bank-adapter |
| BaaS-03 | Confirm micro-deposits | account |
| BaaS-04 | Send prenote, report result | bank-adapter |
| BaaS-05 | Open escrow account | account + bank-adapter |
| BaaS-06 | Report status (callback and on-request) | account |
| BaaS-07 | Close an unwanted account | account + bank-adapter |

## Rules that bite most often (§6, §10, §11, §13)
- Verify in order: instant check, then micro-deposits or prenote. A Failed instant check is never retried with another method.
- "Already exists" is success. Never blindly retry open-account: check status with the derived key first (UC-26).
- Support both callback and a pollable status endpoint. Never callback-only.
- Partner-bank decline at opening: report it, no automatic retry, do not forward the detailed reason upstream (UC-25).
- Expect retried calls after an outage. Silence is not a signal to change behavior (UC-27).
- Timers we respect (§9): TM-10 instant check 15 s x2; TM-11 micro-deposits 10 days, 3 attempts; TM-12 prenote 3 banking days; TM-16 open-account ack 30 s; TM-17 outcome 2 business days; TM-18 retries 1, 2, 4, 8, 16 min, up to 5.

## Current decisions (§12)
Bank path is Option II: BaaS adapter with Huntington Bank first. Keep one package per bank so adding banks later needs no restructuring.

## Open questions: do not assume answers (§16)
D-9 prenote-only "conditionally verified" state. D-11 insured-institution check. D-15 volumes and availability targets. D-16 whether `account` confirmation and `bank-adapter` verification should consolidate. Technology decisions still open are listed in `CLAUDE.md` under "Open decisions".

## Where to read more
Chain and non-goals: §2, §15, §16a. Verification: §6. Account opening: §7. Timers: §9. Idempotency and retries: §10. Status and callbacks: §11. Failure handling: §13. External references are pointers only; do not replicate their models (§14).
