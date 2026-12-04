# Check the First Clue

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Pattern Searching, File Copying |
| Lab page | [https://labex.io/labs/linux-check-the-first-clue-664831](https://labex.io/labs/linux-check-the-first-clue-664831) |

> Inspect the beginning of a prepared log and route it to the component queue named in its header.

## Steps

1. Introduction
2. Route the First Clue *(checked)*
3. Summary

---

## 1. Introduction

A small incident log arrived in the project intake folder. The first few lines identify which component produced the log, and the support team wants a copy placed in that component's queue.

Your task is to inspect the beginning of the log, identify the component from the visible header, and place the log in the matching queue. The goal is not to write down the component name; the useful result is that the log is routed where the next teammate will look for it.

## 2. Route the First Clue

You are handling a new incident log. The log itself names the component that produced it, but the useful handoff is a routed log file in the correct component queue.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The incoming log is `log-intake/first-clue.log`, and component queues are under `component-queues`.

### Scope

Only these paths are in scope:

- `log-intake/first-clue.log`
- `component-queues`

Do not move or delete the original log from `log-intake`.

### Your Goal

Route the intake log to the component queue named in the log header while preserving the original intake copy.

When you are finished, a copy of `log-intake/first-clue.log` must exist inside the matching component folder under `component-queues`.

The original intake log must remain in `log-intake`, and queues for other components should not receive this log.

### Acceptance Criteria

- The component queue named by the log header contains `first-clue.log`.
- The copied log has the same content as the original intake log.
- `log-intake/first-clue.log` still exists as a regular file.
- Other component queues do not contain `first-clue.log`.

### Hints

<details>
<summary>How do I inspect only the beginning of the log?</summary>

Look for the command that prints the first lines of a file. The component is named near the top of the log.

</details>

<details>
<summary>How do I choose the destination?</summary>

The folders under `component-queues` use the same component names as the log header.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected the first lines of an incident log, used the header to identify the producing component, and routed the log copy to the matching component queue.

