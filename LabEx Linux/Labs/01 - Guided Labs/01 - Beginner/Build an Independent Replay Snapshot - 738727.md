# Build an Independent Replay Snapshot

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 55 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Kafka Offsets and Replay, Kafka Consumer Groups, Kafka Consumers, Terminal File Editing, Kafka Delivery Semantics |
| Lab page | [https://labex.io/labs/bigdata-build-an-independent-replay-snapshot-738727](https://labex.io/labs/bigdata-build-an-independent-replay-snapshot-738727) |

> Build a bounded Kafka replay across empty partitions and nonconsecutive offsets, then rebuild independent vote snapshots safely.

## Steps

1. Introduction
2. Capture Every Partition's Boundary and Read to It *(checked)* *(locked)*
3. Rebuild from Scratch and Use a Different Batch *(checked)* *(locked)*
4. Refuse a Conflict While Keeping the Valid Snapshot *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

A studio has retained its voting history while its original display is paused. You need a new count without rewinding that display or changing the log. A poll can briefly return no message even though a new consumer has not yet received the frozen batch.

You will build the native replay loop, capture a separate end position for every partition, and publish only after the complete finite batch has been read. The logical-identity function from the preceding lab is already supplied in this independent VM. You need the Python and Kafka foundations used there. Use the **Terminal**. The author's 50–60 minute estimate includes reading and ordinary errors; it is not a timed beginner trial.

This is a frozen-batch reconstruction. There is no ongoing publication to these topics during the exercise, no transaction implementation to build, and no claim of reliable crash recovery or end-to-end exactly-once processing.

## 2. Capture Every Partition's Boundary and Read to It

*Locked on the site. Needs LabEx Pro.*

## 3. Rebuild from Scratch and Use a Different Batch

*Locked on the site. Needs LabEx Pro.*

## 4. Refuse a Conflict While Keeping the Valid Snapshot

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

