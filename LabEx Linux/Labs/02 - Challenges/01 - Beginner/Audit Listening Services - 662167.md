# Audit Listening Services

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Security for DevSecOps |
| Skills | Directory Navigation, Network Connection Inspection, Text Pattern Searching, Terminal File Editing, Attack Surface, Security Reporting |
| Lab page | [https://labex.io/labs/linux-audit-listening-services-662167](https://labex.io/labs/linux-audit-listening-services-662167) |

> Audit a running Linux host during an operations handoff and record the real listener exposure state from live socket bindings.

## Steps

1. Introduction
2. Classify the Listening Services *(checked)*
3. Summary

---

## 1. Introduction

You are taking over a Linux host during an operations handoff after a small release rehearsal. Two temporary task listeners were started for the exercise, but the previous operator did not leave a trustworthy exposure note. Before the host can be handed back to the team, you need a clean baseline that shows what is actually reachable.

In this challenge, you will perform the kind of quick runtime audit that often happens during real support, platform, or security work. Instead of reading implementation details, you will inspect the live listening state, separate the task listeners from background host noise, and record the real exposure boundary for each one.

The goal is a trustworthy operational baseline: which listener is public, which listener is local-only, and what evidence proves that classification.

## 2. Classify the Listening Services

You are joining an operations handoff near the end of a release rehearsal. The previous operator left a short note saying two temporary task listeners were started for validation, but the note does not say which listener is reachable beyond the host and which one is intended for local use only.

Before the host is handed back, the team needs a small exposure baseline that can be trusted more than the handoff note. Your job is to inspect the running system, separate the rehearsal listeners from normal platform noise, and record the actual bind addresses as evidence.

Focus on what the socket table says now. Service names and implementation files are less important than the concrete bind addresses that determine exposure.

### Current Situation

You are working on the current LabEx Linux host. The host may also have normal platform services running in the background, so the full listener list can include entries that are unrelated to this audit.

A baseline file is already prepared at `/home/labex/project/service-classification.txt`. It contains placeholders for the public and local-only listener bindings.

### Scope

Only TCP ports `18080` and `18081` are in scope. Treat every other listener on the host as platform noise.

Do not use hidden implementation files to decide the answer. Classify the listeners from the active bind addresses you observe on the running system.

### Your Goal

- Move to `/home/labex/project`.
- Inspect the live TCP listening state for the two in-scope ports.
- Decide which binding is public and which binding is local-only.
- Replace the placeholders in `service-classification.txt` with the observed binding values.

### Acceptance Criteria

- The baseline file keeps exactly this two-line format:
  `Public: <address>:<port>`
  `Local-only: <address>:<port>`
- The `Public:` line contains the in-scope listener that is bound to all host interfaces.
- The `Local-only:` line contains the in-scope listener that is bound only to localhost.
- No angle-bracket placeholders remain.

### Hints

<details>
<summary>How do I read the bindings for the task ports?</summary>

Run `ss -lntp` from the project directory and, if needed, narrow output with `grep -E '18080|18081'`. Use the local address values from those rows. `0.0.0.0:<port>` means listening on all interfaces; `127.0.0.1:<port>` means localhost-only. Classify from that runtime data only.

</details>

<details>
<summary>How should `service-classification.txt` look when it is done?</summary>

Two lines only, in the order shown in the acceptance criteria: `Public:` then `Local-only:`, each followed by the `<address>:<port>` you observed (no leftover `<...>` placeholders).

</details>

*This step is checked by the lab.*

## 3. Summary

In this challenge, you handled a small but realistic handoff audit on a running Linux host. You confirmed the real exposure state of the task listeners from live socket bindings, filtered out unrelated host noise, and produced a minimal baseline that another operator could trust during follow-up hardening or incident review.

The durable skill is to classify exposure from runtime evidence, not from assumptions about service names or stale notes.

