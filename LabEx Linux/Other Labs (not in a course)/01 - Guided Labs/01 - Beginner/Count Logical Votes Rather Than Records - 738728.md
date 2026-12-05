# Count Logical Votes Rather Than Records

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Kafka Delivery Semantics, Dictionaries, Exceptions, Terminal File Editing |
| Lab page | [https://labex.io/labs/bigdata-count-logical-votes-rather-than-records-738728](https://labex.io/labs/bigdata-count-logical-votes-rather-than-records-738728) |

> Count Kafka vote identities, reject conflicting retries, and publish a real booth snapshot without changing the source.

## Steps

1. Introduction
2. Observe One Retry at Another Stored Position *(checked)* *(locked)*
3. Keep Logical Identities and Refuse Conflicting Content *(checked)* *(locked)*
4. Publish and Read a Snapshot from the Real Gallery Log *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

A small gallery lets visitors vote for a favourite booth. A sender can retry one event, so a new Kafka record does not always mean another vote. You will first observe a normal two-vote sample, then a genuine retry at another stored position, and finally rebuild the gallery's vote counts.

You should already know terminal paths, Python functions/loops/dictionaries, JSON, and the Kafka key, partition, offset, consumer-group and Python-client basics from Apache Kafka for Beginners. This lab adds **business event identity**. A complete native reader is prepared so you can focus on the counting rule; the next guided lab builds that reader. Use the **Terminal** and the installed `bigdata-python` environment. The author's 40–50 minute estimate includes reading and ordinary mistakes, not a measured beginner trial.

Only a finite, already delivered batch is involved. There is no voter-eligibility system, continuous stream, crash-recovery guarantee or end-to-end exactly-once claim. Each lab starts independently.

## 2. Observe One Retry at Another Stored Position

*Locked on the site. Needs LabEx Pro.*

## 3. Keep Logical Identities and Refuse Conflicting Content

*Locked on the site. Needs LabEx Pro.*

## 4. Publish and Read a Snapshot from the Real Gallery Log

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

