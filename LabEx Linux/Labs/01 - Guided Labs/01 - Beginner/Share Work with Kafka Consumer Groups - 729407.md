# Share Work with Kafka Consumer Groups

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Kafka Consumer Groups, Kafka Offsets and Replay, Process Signals, Background Jobs, Process Waiting |
| Lab page | [https://labex.io/labs/shell-share-work-with-kafka-consumer-groups-729407](https://labex.io/labs/shell-share-work-with-kafka-consumer-groups-729407) |

> Observe two live consumers sharing partitions, an independent group reading the same events, and assignment recovery after one member leaves.

## Steps

1. Introduction
2. Start Two Members and Wait for Stable Ownership *(checked)* *(locked)*
3. Publish Work and Compare an Independent Group *(checked)* *(locked)*
4. Stop One Member and Observe the Remaining Assignment *(checked)* *(locked)*
5. Close the Remaining Client and Retain the Evidence *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

A group can divide a topic's partitions among several consumers. Each partition has one active owner within a stable group, while another group can independently read the same retained records. This enables shared work without making every application compete for a single global reading position.

You will start two long-running console clients in one group, inspect their actual assignments before publishing, and compare a separate group's observations. After one member leaves, you will wait for the remaining member to own both partitions before sending another small batch. The prepared publisher explicitly targets both partitions so each has work during the experiment; its actual broker delivery is checked.

This independent lab supplies a two-partition topic, public event fixtures, and bounded read-only waiting tools. Basic terminal use is enough; the fixture tools require no Python editing. The console clients run in the background until you stop them in the final steps. Keep the same Terminal shell so their process variables remain available.

## 2. Start Two Members and Wait for Stable Ownership

*Locked on the site. Needs LabEx Pro.*

## 3. Publish Work and Compare an Independent Group

*Locked on the site. Needs LabEx Pro.*

## 4. Stop One Member and Observe the Remaining Assignment

*Locked on the site. Needs LabEx Pro.*

## 5. Close the Remaining Client and Retain the Evidence

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

