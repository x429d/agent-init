# Spec 0001: Sliding Token-Bucket Limiter

> Keep in English and concise (`<= 120` lines). Resolve all open clarifications and run `analyze` before changing Status to `Approved`.

- **Status:** Approved
- **Parent Spec:** [SPEC.md](../docs/SPEC.md)
- **Related ADR:** None

## 1. Goal & Non-Goals
- **Goal:** Provide a pure, deterministic token-bucket decision engine (`consumeToken`) supporting configurable capacity and refill rate per second.
- **Non-Goals:**
  - Distributed Redis/network storage (single-process in-memory state only in v1)
  - Wall-clock `Date.now()` calls inside domain logic (caller injects monotonic `nowMs`)

## 2. Spec Delta (vs docs/SPEC.md)
- **ADDED:** `parseBucketConfig`, `consumeToken`, `InvalidConfigError`, `ClockRegressionError` (`REQ-02`).
- **MODIFIED:** None
- **REMOVED:** None

## 3. Assumptions & Blockers
- **Assumptions:** `retryAfterMs` rounds up to integer milliseconds (`Math.ceil`).
- **Open Blockers:** None

## 4. Domain Contracts & Edge Cases
- **Types / Interfaces:**
  - `BucketConfig`: `{ readonly capacity: PositiveInt; readonly refillPerSec: PositiveInt }`
  - `ConsumeDecision`: `{ readonly allowed: true; readonly remaining: number } | { readonly allowed: false; readonly retryAfterMs: number }`
- **Failure Modes & Edge Cases:**
  - Non-positive `capacity` or `refillPerSec` -> `parseBucketConfig` throws `InvalidConfigError` with field name.
  - Clock regression (`nowMs < bucket.lastRefillMs`) -> fail explicitly with `ClockRegressionError` (never silently reset).

## 5. Acceptance Criteria
- [ ] **AC-1:** Given a fresh bucket with `capacity=2` at `nowMs=0`, when `consumeToken` is called twice, then both return `{ allowed: true }` with `remaining=1` then `0`. *(Test: `tests/bucket.test.ts`)*
- [ ] **AC-2:** Given an empty bucket at `nowMs=0` (`refillPerSec=1`), when `consumeToken` is called at `nowMs=250`, then it returns `{ allowed: false, retryAfterMs: 750 }`. *(Test: `tests/bucket.test.ts`)*
- [ ] **AC-3:** Given `capacity=0` or `nowMs < lastRefillMs`, when parsing or consuming, then an explicit typed domain error is thrown. *(Test: `tests/bucket.test.ts`)*

## 6. Implementation Slices
1. **Slice 1 (`AC-3`):** `src/domain/types.ts` — branded types, `parseBucketConfig`, typed domain errors.
2. **Slice 2 (`AC-1`, `AC-2`):** `src/domain/bucket.ts` — pure `consumeToken` state transition + `tests/bucket.test.ts`.

## 7. Reconciliation Checklist
- [ ] Cross-checked against `docs/SPEC.md` & `docs/ARCHITECTURE.md` (`analyze` pass clean)
- [ ] Every `AC-*` passed Red->Green TDD and is referenced in tests
- [ ] Two-stage review clean; durable delta synced to `docs/SPEC.md` and spec archived to `docs/specs/archive/`
