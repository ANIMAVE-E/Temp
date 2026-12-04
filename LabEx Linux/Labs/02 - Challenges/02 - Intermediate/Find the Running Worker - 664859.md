# Find the Running Worker

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Process Inspection, Text Pattern Searching, File Copying |
| Lab page | [https://labex.io/labs/linux-find-the-running-worker-664859](https://labex.io/labs/linux-find-the-running-worker-664859) |

> Inspect the process list, identify the active prepared worker, and submit the matching worker card.

## Steps

1. Introduction
2. Identify the Active Worker *(checked)*
3. Summary

---

## 1. Introduction

A small operations handoff includes three possible background workers, but only one of them is actually running right now. Before anyone can continue the handoff, the active worker needs to be identified from the process list.

Your task is to leave the review intake with the card for the worker that is actually running. Do not stop, restart, or edit any worker process.

## 2. Identify the Active Worker

You are helping with a worker handoff. Three worker cards are prepared, but the handoff needs the card for the worker that is currently running.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The worker cards are in `worker-cards`.

The review intake is `worker-review/active`.

### Scope

Only these items are in scope:

- `worker-cards`
- `worker-review/active`
- the current process list

### Your Goal

The review intake should contain exactly one worker card: the card whose `worker` name matches a currently running process.

When you are finished, `worker-review/active` must contain only that matching card, the original cards must still exist in `worker-cards`, and the running worker process must still be active.

### Acceptance Criteria

- The review intake contains the card for the running worker.
- Cards for workers that are not running are not copied into the review intake.
- The original worker cards remain available.
- The running worker process remains active.

### Hints

<details>
<summary>How can I see running processes?</summary>

Use `ps` to print a process list. A wide process listing such as `ps -ef` shows command names and arguments.

</details>

<details>
<summary>How do I match a process to a card?</summary>

Look for one of the worker names from the cards in the process list, then copy the card with the same worker name.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected the process list, identified the active prepared worker, and submitted the matching worker card without stopping or changing the running process.

