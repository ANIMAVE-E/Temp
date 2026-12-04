# Spot the Missing Host

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Comparison, Text Pattern Searching, File Copying |
| Lab page | [https://labex.io/labs/linux-spot-the-missing-host-664907](https://labex.io/labs/linux-spot-the-missing-host-664907) |

> Compare two inventory snapshots and route the missing host card for investigation.

## Steps

1. Introduction
2. Spot the Missing Inventory Host *(checked)*
3. Summary

---

## 1. Introduction

An overnight inventory check found that today's host list is shorter than yesterday's list. The operations team needs the missing host card routed into the investigation folder before the next handoff.

Your task is to compare the two inventory snapshots, identify which host disappeared, and copy the matching host card into the missing-host investigation folder. Keep both inventory snapshots intact because they are the audit evidence.

## 2. Spot the Missing Inventory Host

You are handling a small inventory handoff. Yesterday's inventory and today's inventory should mostly match, but one host is missing today and needs an investigation card routed to the missing-host folder.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The inventory snapshots are in `inventory-check`, and host cards are in `inventory-check/host-cards`.

### Scope

Only these paths are in scope:

- `inventory-check/yesterday.txt`
- `inventory-check/today.txt`
- `inventory-check/host-cards`
- `inventory-check/missing-host`

Do not move, rename, or edit the inventory snapshot files.

### Your Goal

Route the card for the host that appears in yesterday's inventory but not in today's inventory.

When you are finished, the missing-host investigation folder must contain the matching host card:

```text
/home/labex/project/inventory-check/missing-host/worker-09.txt
```

Cards for hosts still present today must not be copied into `missing-host`, and both inventory snapshot files must remain unchanged.

### Acceptance Criteria

- `inventory-check/missing-host/worker-09.txt` exists as a regular file.
- `inventory-check/missing-host/api-01.txt` does not exist.
- `inventory-check/missing-host/api-02.txt` does not exist.
- `inventory-check/missing-host/db-01.txt` does not exist.
- `inventory-check/missing-host/worker-03.txt` does not exist.
- `inventory-check/yesterday.txt` and `inventory-check/today.txt` remain unchanged.

### Hints

<details>
<summary>How do I compare the two inventory files?</summary>

Look for the command that compares two text files and prints the lines that differ. The handoff cares about a line that exists in yesterday's file but not today's file.

</details>

<details>
<summary>How do I complete the handoff?</summary>

After you identify the missing host name, find the matching card in `inventory-check/host-cards` and copy it into `inventory-check/missing-host`.

</details>

*This step is checked by the lab.*

## 3. Summary

You compared two inventory snapshots with `diff`, identified the host that disappeared from today's list, and routed the matching host card into the investigation folder.

