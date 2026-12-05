# Send and Read Your First Kafka Event

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Kafka Consumers, Kafka Topics, Kafka Producers, Terminal Sessions, Kafka Offsets and Replay |
| Lab page | [https://labex.io/labs/shell-send-and-read-your-first-kafka-event-729406](https://labex.io/labs/shell-send-and-read-your-first-kafka-event-729406) |

> Understand Kafka's event-delivery role, create a one-partition topic, observe separate producer and consumer terminals, and replay retained order events.

## Steps

1. Introduction
2. Create a Place for the Order Events *(checked)* *(locked)*
3. Watch One Client Receive What Another Sends *(checked)* *(locked)*
4. Read the Retained Events with a New Consumer *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

An order is created, another order is created, and then the first order is paid. A table of current status might show only the latest state of each order. An **event** describes something that happened, so all three facts can remain useful as a history. Systems that react to new orders need a way to pass those facts between applications.

**Apache Kafka** stores and delivers event records. A **producer** sends records, a **broker** is the server that receives and stores them, a **topic** names a stream of records, and a **consumer** reads them. Kafka can connect applications that operate at different times or speeds. Other processing tools can calculate reports from those events; this course first focuses on reliable delivery and reading progress.

You will create a topic, observe a producer and consumer in separate terminals, and read the same events again after the first consumer exits. The prepared single-broker environment uses one replica; cluster deployment is a separate topic. The first six activities require basic terminal use only. The later Python-client activities require functions, loops, dictionaries, JSON, and running scripts; the [Python path](https://labex.io/learn/python) can prepare you for those. Java, Hadoop, Hive, Spark, and external accounts are not prerequisites. Use the Terminal service.

## 2. Create a Place for the Order Events

*Locked on the site. Needs LabEx Pro.*

## 3. Watch One Client Receive What Another Sends

*Locked on the site. Needs LabEx Pro.*

## 4. Read the Retained Events with a New Consumer

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

