# Find the Listening Port

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Network Connection Inspection, File Copying |
| Lab page | [https://labex.io/labs/linux-find-the-listening-port-664856](https://labex.io/labs/linux-find-the-listening-port-664856) |

> Use ss to identify which candidate local port is currently listening and submit the matching port card.

## Steps

1. Introduction
2. Identify the Listening Candidate Port *(checked)*
3. Summary

---

## 1. Introduction

A local service has been started for validation, but the handoff only lists a few candidate ports. The next operator needs to know which candidate port is actually listening.

Your task is to leave the review folder with the card for the candidate port that is actually listening. Do not stop or restart the service.

## 2. Identify the Listening Candidate Port

You are checking a local service handoff. Several candidate port cards are prepared, but only one candidate port is currently listening.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

Candidate port cards are in `port-candidates`.

The review folder is `port-review/listening`.

### Scope

Only these items are in scope:

- `port-candidates`
- `port-review/listening`
- the local TCP listening port list

### Your Goal

The port review folder should contain exactly one card: the card for the candidate TCP port that is currently listening locally.

When you are finished, `port-review/listening` must contain only the matching candidate card, the original candidate cards must still exist, and the local service must remain listening.

### Acceptance Criteria

- The review folder contains the card for the listening candidate port.
- Non-listening candidate port cards are not copied.
- The original candidate cards remain available.
- The local service remains listening.

### Hints

<details>
<summary>How can I show listening TCP ports?</summary>

Use `ss -ltn` to show local TCP sockets in the listening state.

</details>

<details>
<summary>How do I match the result to a card?</summary>

Compare the port numbers from the candidate cards with the local addresses shown by `ss -ltn`.

</details>

*This step is checked by the lab.*

## 3. Summary

You used `ss` to identify the listening local TCP port and submitted the matching port card for review.

