# Spec 0001: Sliding Token-Bucket Limiter

> Keep in English and concise (`<= 120` lines). Resolve all open clarifications before changing Status to `Approved`.

- **Status:** Approved
- **Parent Spec:** [SPEC.md](../docs/SPEC.md)
- **Related ADR:** None

## 1. Goal & Non-Goals
- **Goal:** Provide a pure, deterministic token-bucket decision engine (`consumeToken`) supporting configurable capacity and refill rate per second.
- **Non-Goals:**
  - Distributed Redis/network storage (single-process in-memory state only in v1)
  - Wall-clock `Date.now()` calls inside domain logic (caller injects monotonic `nowMs`)

## 2. Open Clarifications
- None

## 3. Domain Contracts & Edge Cases
- **Types / Interfaces:**
  - `BucketConfig`: `{ readonly capacity: PositiveInt; readonly refillPerSec: PositiveInt }`
  - `ConsumeDecision`: `{ readonly allowed: true; readonly remaining: number } | { readonly allowed: false; readonly retryAfterMs: number }`
- **Failure Modes & Edge Cases:**
  - Non-positive `capacity` or `refillPerSec` -> `parseBucketConfig` throws `InvalidConfigError` with field name.
  - Clock regression (`nowMs < bucket.lastRefillMs`) -> fail explicitly with `ClockRegressionError` (never silently reset).

## 4. Acceptance Criteria
- [ ] **AC-1:** Given a fresh bucket with `capacity=2` at `nowMs=0`, when `consumeToken` is called twice, then both return `{ allowed: true }` with `remaining=1` then `0`. *(Test: `tests/bucket.test.ts`)*
- [ ] **AC-2:** Given an empty bucket at `nowMs=0` (`refillPerSec=1`), when `consumeToken` is called at `nowMs=250`, then it returns `{ allowed: false, retryAfterMs: 750 }`. *(Test: `tests/bucket.test.ts`)*
- [ ] **AC-3:** Given `capacity=0` or `nowMs < lastRefillMs`, when parsing or consuming, then an explicit typed domain error is thrown. *(Test: `tests/bucket.test.ts`)*

## 5. Implementation Slices
1. **Slice 1 (`AC-3`):** `src/domain/types.ts` — branded types, `parseBucketConfig`, typed domain errors.
2. **Slice 2 (`AC-1`, `AC-2`):** `src/domain/bucket.ts` — pure `consumeToken` state transition + `tests/bucket.test.ts`.

## 6. Reconciliation Checklist
- [ ] Every `AC-*` has passing happy-path and failure/boundary tests
- [ ] `git diff` contains zero unspec'd behavior changes
- [ ] Status set to `Implemented` and durable contracts synced to `docs/SPEC.md`
