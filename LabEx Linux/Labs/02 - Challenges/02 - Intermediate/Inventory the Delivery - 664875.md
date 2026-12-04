# Inventory the Delivery

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Copying, Directory Listing |
| Lab page | [https://labex.io/labs/linux-inventory-the-delivery-664875](https://labex.io/labs/linux-inventory-the-delivery-664875) |

> Inspect a delivered file bundle and copy the first-read file into the review queue without changing the original delivery.

## Steps

1. Introduction
2. Queue the First-Read File *(checked)*
3. Summary

---

## 1. Introduction

A small delivery bundle has arrived in the project workspace. Before anyone reviews the full bundle, the first-read file needs to be placed into the review queue.

Your task is to inspect the delivery folder, identify the file that should be read first, and copy it into the queue. The original delivery must stay intact so another process can still compare it later.

## 2. Queue the First-Read File

You are preparing a delivery for review. The folder already contains several files, and the naming convention tells the reviewer which file should be opened first.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The delivery files are in `delivery`, and the queue directory is `review-queue`.

### Scope

Only these paths are in scope:

- `delivery`
- `review-queue`

Do not rename or remove files from the delivery folder.

### Your Goal

Prepare the first-read delivery file for review without damaging the original delivery.

When you are finished, the first-read file from `delivery` must also exist in the review queue at this exact path:

```text
/home/labex/project/review-queue/00-start-here.txt
```

The original delivery file must remain at `delivery/00-start-here.txt`, and the queued copy must keep the same content.

### Acceptance Criteria

- `review-queue/00-start-here.txt` exists as a regular file.
- `delivery/00-start-here.txt` still exists as a regular file.
- The queued file has the same content as the original delivery file.

### Hints

<details>
<summary>How can I identify the first-read file?</summary>

List the delivery folder. The file names are designed so the first-read file sorts first.

</details>

<details>
<summary>Should the file be moved or copied?</summary>

The original delivery needs to remain available. Use an operation that leaves the source file in place.

</details>

*This step is checked by the lab.*

## 3. Summary

You inspected a small delivery folder, identified the first-read file from its name, and copied it into the review queue while preserving the original delivery.

