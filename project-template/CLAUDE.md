# CLAUDE.md

Guidance for Claude Code (claude.ai/code) in this repository. This file gives rules and pointers. Status numbers live only in the dashboard, never here.

## Session start: load in tiers (also whenever /init runs)

Keep this section when regenerating this file; update it, never drop it. Load only what the task needs.

**Tier 0, always (small, fixed).** Imported so they load without relying on "please read":
@baas-platform/guardrails-core.md
@baas-platform/guardrails.md
@baas-platform/SKILL.md
@baas-platform/context-brief.md
Also always on: this file and `.claude/rules/token-optimizer.md`. Note section 3a of `SKILL.md` (async call and callback model).

**Tier 1, the brick in hand (load before editing):**
4. The brick file in `services/<name>/docs/bricks/` (cross-service E, P bricks in `baas-platform/docs/bricks/`), and the `SKILL.md` of the one service you will touch.
5. The brick's dashboard row only. Find it with a search on the brick id in `baas-platform/docs/bricks/BRICKS-OVERVIEW.md`; do not read the whole dashboard. Test-dashboard and pii-mock bricks have their own folders (`tools/test-dashboard/docs/bricks/`, `mocks/pii-mock/docs/bricks/`).

**Tier 2, on demand only:** the plan for the work in hand (`docs/*-plan.md`), decisions in `docs/decisions/`, the service how-to-test guide (`services/<name>/docs/how-to-test-*.md`), the relevant section of `context.md`, `tech-stack.md`, `tech-missing.md`, `pom-design.md`, `structure-create.md`, `PROJECT-STATUS.md`, `TEAM-ONBOARDING.md`. Search first, read the relevant lines.

Build one brick at a time, minimal tests, review after each, and update the brick file and the dashboard row together. Reply must state what was not run.

## Principles (full text: `SKILL.md` section 1)
1. Think before coding: state assumptions; name other readings; ask or pick the simplest and say so.
2. Simplicity first: minimum code for the stated problem; no speculative features.
3. Surgical changes: touch only what the task needs; match existing style; mention unrelated dead code, do not delete it.
4. Goal-driven: turn the task into a check that can pass or fail; loop until it passes.

## Rules to follow (read before any code change)
- `guardrails.md`: hard, non-negotiable rules. If a task would break one, stop and ask.
- `SKILL.md`: parent skill, including the testing policy (few tests, critical ones only).
- `services/<name>/SKILL.md`: per-service skill; inherits the parent skill and guardrails in full and adds local rules. Each service also has a `CLAUDE.md` pointing at all three.
- Open decisions below: never assume an answer.

## Project skills and hooks (`.claude/`)
`.claude/` is allowed for project skills, agents and hooks. It holds no secrets, hooks are reviewed like code, and skills or agents may not override `guardrails.md`. Humans edit rules, skills and hooks; Claude does not.
- Skills: `brick`, `brick-architecture` (use first for anything larger than one brick), `brickforge-build` (plain request to one brick at a time), `brick-spec-ingest` (written spec to milestone plan to bricks), `karpathy-principles`, `token-optimizer`, `code-documentation`, `code-review`, `security-review`, `brickforge-terse` (the caveman plugin supplies terse output; this sets where it must not apply).
- Agents (multi mode only): `code-reviewer`, `security-reviewer`.
- Brick mode: `single` (default) or `multi` for large or security-sensitive bricks. Set in the brick file.
- Humans approve: the breakdown, each brick plan (the `Approved:` line), and Done. Claude never writes those.

## State of the repo
Skeleton on disk in `baas-platform/`: parent `pom.xml` (Spring Boot 4.1.1), 2 platform libs, 7 service modules (poms, Dockerfiles, `application.yml`, package skeletons, one `*Application` class each), `docker-compose.yml`, `docker-compose.override.yml`, `.env`. Business code exists for the account-creation flow in account, kyc, compliance and ledger (DB-free, in memory); security, common and bank-adapter are still empty skeletons. Current brick status: the dashboard. Build: `mvn -q clean verify` from `baas-platform/` (`.mvn/jvm.config` makes Maven trust the Windows cert store; needed behind the proxy). Cache is Redis (`redis:7.2` in compose), not Valkey. Compose has never been run; Boot 4 compatibility of `resilience4j-spring-boot3` and the OTel starter is unverified at runtime. `structure-create.md` remains the layout spec.

## Commands
From `baas-platform/`:
- Full build: `mvn -q clean verify`.
- Single test: `mvn -q -pl services/account-service -am test -Dtest=CustomerControllerTest -Dsurefire.failIfNoSpecifiedTests=false`. `-am` is required: `-pl` alone fails because `baas-common` and `baas-cache` are not installed in `~/.m2`.
- Tests use `MockMvcBuilders.standaloneSetup(...)`, not `@WebMvcTest` or `@SpringBootTest`: a full context needs `baas-db`, Kafka and Redis, which only come up via compose.

## Account creation flow (background for work on it)
Plan: `docs/account-creation-flow-plan.md`. Roadmap, NFRs and next milestones: `docs/PROJECT-STATUS.md`. New joiners: `docs/TEAM-ONBOARDING.md`.

**Decision (2026-10-23): DB-free and Kafka-free for now.** No JPA, Flyway, Postgres or repositories; services prove the async hook flow over HTTP and keep state in memory. DB and Kafka come in later workshops (`docs/db-free-async-plan.md`). The OTel starter is removed from all service poms (it broke startup; versions to be checked later).

### The flow
Payment Processor (separate repo `D:\workspaces\finwell-payment-processor`, port 8080, Boot 3.3.5) `POST /customer/create-account` -> forwards to `account` (header `X-Callback-Url`) -> `compliance` -> `kyc` -> PII mock, callbacks at every hop. After SCREENED, `account` calls `ledger` (fire and forget) and the Huntington bank mock (8090) at the same time; the bank answers 202 and calls back after 5 s, setting ACTIVE or DECLINED. `account` calls the PP back on every status change. Temporary until the Kafka `PartyCreated` flow replaces it. Plans: `pp-baas-integration-plan.md`, `account-compliance-plan.md`, `compliance-kyc-integration-plan.md`.

`program_guid` (body, selects program config) and `request_key` (body, the idempotency key, replay safety; no `Idempotency-Key` header any more) are different things; never mix them. Screening is per-`program_guid` policy, default REQUIRED (A4).

### Switches
| Switch | Where | Default | Effect |
|---|---|---|---|
| `compliance.enabled` | account | true | false bypasses compliance (SCREENED with bypass detail, WARN logs); never outside an isolated local test |
| `compliance.callback-mode.enabled` | account + compliance (must match) | true | callback vs held HTTP answer, account-compliance hop |
| `kyc.callback-mode.enabled` | compliance + kyc (must match) | true | same, compliance-kyc hop |
| `ledger.enabled`, `bank.enabled` | account | true | turn the two fan-out calls off |
| `kyc.pp.enabled` | kyc | false | true: kyc takes its decision and `referenceId` from the Payment Processor, `kyc.pp.url` = `http://localhost:3000/baas/kyc` (env `KYC_PP_URL`; token from `PP_CLIENT_ID`/`PP_CLIENT_SECRET` via `kyc.pp.token-url`); false (default since 2026-11-04): kyc mock. Needs UUID `program_guid` and `client_id`, so the sample `CLIENT-001` gives 503 (see brick K9 for run status) |
| `baas.hook.enabled` | PP | true | PP stops forwarding to account |

Caller on and callee off breaks by timeout, not by an error. Details: `docs/callback-switches.md`.

### Contracts and conventions
- PP payload is unchanged. account validates at least as strictly as compliance and kyc; 400s name fields, never values (`docs/payload-contract-validation.md`).
- Timeouts must stay ordered: account `compliance.callback-timeout` (60 s) > compliance `kyc.callback-timeout` (30 s) > kyc `pii.callback-timeout` (10 s).
- Logging: SLF4J on Log4j2 in kyc, compliance, pii-mock; others still on Logback. Decision is Log4j2 overall, rollout parked; `tech-stack.md` still says Logback (`docs/decisions/logging-slf4j-log4j2.md`).
- One Swagger page for all seven systems: `http://localhost:8083/swagger-ui.html` (`docs/swagger-hub.md`).
- PII: option A, raw person details travel in requests; `partyRef` (= PP `client_reference_id`) is sent, so kyc calls the PII mock and waits for its callback on `POST /kyc/pii-callbacks`. Revisit option B when PII-at-rest is decided.
- Each service's how-to-test guide is in `services/<name>/docs/how-to-test-*.md`.

### Mocks and tools (outside the reactor, outside compose)
| Path | Port | Build and run |
|---|---|---|
| `mocks/pii-mock` | 8099 | `cd mocks/pii-mock && mvn -q clean verify`, then `java -jar target/*.jar` |
| `mocks/huntington-mock` | 8090 | same, from `mocks/huntington-mock` |
| `tools/test-dashboard` | - | skeleton only (empty `backend/` and `frontend/`, no pom yet) |

### Run everything locally (no docker)
From `baas-platform/`, with every jar built (platform, both mocks, and the PP repo): `powershell -ExecutionPolicy Bypass -File .\scripts\launch-services.ps1` (one Windows Terminal window, seven panes). Stop with `.\scripts\stop-all.ps1` (by port only). The seven-pane layout has not been verified end to end. See `docs/how-to-use-scripts.md`, `docs/how-to-test-pp-to-baas.md`.

## Docker compose (never run)
- `docker compose up --build` is the intended way to run all services + `baas-db`, `ledger-db`, `redis`, `kafka`; it is deferred (P1) until after the DB workshop. `docker compose config` and `build` passed once; `up` was never tried.
- `docker-compose.override.yml` exposes host ports for local debugging only; never used in deployed environments.
- Services reach each other by container name (`http://account-service:8083`), never `localhost`. Names must carry over unchanged to Kubernetes. (The local script path above uses localhost because it runs outside docker.)

## Architecture
Java / Spring Boot microservices for Banking-as-a-Service account creation and ledger posting. Maven multi-module: parent `pom.xml`, `platform-libs/` (non-deployable: `baas-common` for error types / correlation id / idempotency key type, `baas-cache` for Redis config and key conventions), `services/` (7 deployable apps, ports 8080-8086).

Services: `security` (8080), `kyc` (8081), `compliance` (8082), `account` (8083), `ledger` (8084), `bank-adapter` (8085), `common` (8086). Packages are `com.baas.<name>` (`com.baas.bankadapter` for bank-adapter). Each service has its own Dockerfile, `application.yml`, DB migrations, and the internal layout `api/ domain/ persistence/ cache/ event/ messaging/`.

**Two layers, one repo (`context-brief.md`; full rationale `context.md` section 16a):** `kyc-service`/`compliance-service` implement the Payment Processor's screening responsibilities. `account-service`/`ledger-service`/`bank-adapter-service`/`security-service` implement the BaaS Layer proper. `common-service` is cross-cutting. **Do not let screening logic (CIP/OFAC) leak into the BaaS-Layer-proper services, and do not let BaaS Layer concerns (ledger, bank connectivity) leak into the Payment-Processor-layer services.** The split mirrors a real business boundary.

Event flow (Kafka, target design):
- `compliance` --PartyCreated--> `account`
- `account` --AccountCreated--> `ledger`, `bank-adapter`
- `ledger` --LedgerEntryCreated, FundsPosted--> event bus
- `bank-adapter` --BankAccountProvisioned--> `account`, event bus

## Decisions that constrain changes
- **Ledger DB isolation:** `ledger-service` uses dedicated `ledger-db` (port 5433). Every other service shares `baas-db` (5432), one schema per service (`security`, `kyc`, `compliance`, `account`, `common`, `bank_adapter`). No cross-schema access.
- **No shared event-contract library:** each service keeps its own local copy of events it publishes or consumes. Do not add a `baas-events` module.
- **Idempotency is per-service**, in `account`, `ledger`, `bank-adapter` (`idempotency/` package: own table + interceptor). Not a shared or gateway concern.
- **No API gateway in repo:** auth, rate limiting, routing are external.
- **Bank integrations are plain packages** under `bank-adapter-service/adapter/` (`huntington/`, `bankplugb/`), not an SPI/plugin module.
- **No hexagonal ports/adapters, no ArchUnit:** flat package-per-concern layout. `.claude/` skills, agents and hooks are allowed (see "Project skills and hooks").
- **Do not cache ledger balance reads in Redis** until an explicit invalidation design exists. Stale balances are a correctness risk, not just perf.
- **Two-layer split is intentional.** Do not merge `kyc`/`compliance` with the BaaS-layer services.
- **Maven versioning:** single shared version (`1.0.0-SNAPSHOT`) across the parent and all 9 modules, inherited via `${project.parent.version}`. No module is versioned or released independently (`pom-design.md` section 5).
- Ledger-specific packages: `validation/` (double-entry validator), `balance/` (pending/available state machine). `kyc-service/provider/` holds vendor clients; `compliance-service/client/` is the REST client to `kyc`.

## Open decisions (don't assume an answer)
`common-service` ingestion (push vs pull), final `security-service` scope (token issuance vs policy/zero-trust), ledger balance cache invalidation, backup/DR split between `baas-db` and `ledger-db`, Kafka schema registry format (Avro vs Protobuf, see `tech-missing.md`), secrets management solution (`tech-missing.md`), API security library (`tech-missing.md`). Planned home: `docs/decisions/` ADRs.
