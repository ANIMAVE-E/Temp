# Apache Kafka

*skill roadmap* · about 40 hours · Databases, DevOps

> Event streaming with Kafka from partitions and consumer groups to Spring Boot

Source: https://roadmap.algorithmxlr8.io/kafka

Apache Kafka is a distributed event streaming platform used to move data between services in real time. It sits at the heart of event driven architectures, log pipelines and stream processing.
This roadmap follows the AlgorithmXlr8 Kafka course from architecture and partitions to producers, consumers, Spring Boot integration, error handling and delivery guarantees. Every topic opens its lesson.

## 1. Kafka Introduction

### Overview *(rec)*

What Kafka is and why event streaming matters.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-what-is-apache-kafka

- *article*: [Apache Kafka](https://kafka.apache.org/documentation/)

### Why Kafka?

The last topic showed you what Kafka is built out of.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-why-kafka

### Kafka use cases

The last topic covered why teams reach for Kafka in the first place.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafka-use-cases

### Kafka vs RabbitMQ

RabbitMQ is the name that comes up most often when someone asks how Kafka is different from a regular message queue.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafka-vs-rabbitmq

### Kafka vs traditional messaging

The last topic compared Kafka against one specific tool.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafka-vs-traditional-messaging

### Event-driven architecture

Every topic so far has looked at Kafka itself.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-event-driven-architecture

### Kafka ecosystem

This is the last topic in Module 1 and it closes the loop on something you may have already started wondering about.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafka-ecosystem

## 2. Kafka Architecture

### Overview *(rec)*

Brokers, topics, partitions and how they fit together.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafka-cluster

- *article*: [Apache Kafka](https://en.wikipedia.org/wiki/Apache_Kafka)

### Broker

The last topic looked at a cluster from the outside.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-broker

### Topic

Every topic so far in this series has been treated as a simple named shelf.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-topic

### Partition

The topic before this one kept calling a partition a slice of a topic without ever opening one up to look inside.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-partition

### Offset

The very first topic in this series introduced an offset as a simple position number and left it there.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-offset

### Producer

A producer has been mentioned in every single topic so far as the thing that writes messages into Kafka.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-producer

### Consumer

A consumer has been described so far as simply the thing that reads messages.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer

### Consumer Group

Every earlier topic mentioned a consumer group in passing as the thing that lets several consumers split up a topic's partitions.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-group

### Leader & Follower

Leader and follower have shown up in nearly every topic so far as a quick footnote to explain how a partition survives a crash.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-leader-follower

### ISR

ISR has been sitting quietly behind almost every guarantee this series has made so far.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-isr

### Kafka Controller

This closes out the module the same way it opened, with the controller.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafka-controller

## 3. Installation and Setup

### Overview *(rec)*

Run Kafka locally and in clusters.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafka-installation

### Local setup

A single broker running on your machine, exactly what the previous topic ended with, is enough to learn the basics of producing and.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-local-setup

### Kafka CLI

The last two topics already used a couple of these scripts without slowing down to explain them properly.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafka-cli

### Start/stop Kafka

Starting a broker has already come up twice in this module, once as a first experiment and once repeated three times for a local cluster.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-startstop-kafka

### Create topic

The topic module spent an entire lesson on partitions replication factor and cleanup policy as abstract decisions.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-create-topic

### List topics

This is the simplest command in the entire toolbox, and simple is exactly why it deserves proper attention.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-list-topics

### Describe topic

List answers what exists.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-describe-topic

### Delete topic

Every command covered so far in this module either adds something or simply looks at something that already exists.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-delete-topic

### Produce messages using CLI

Every topic in this module so far has managed a topic's structure without ever putting a single real message inside one.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-produce-messages-using-cli

### Consume messages using CLI

The previous topic put messages into a topic from a terminal.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consume-messages-using-cli

## 4. Kafka Topics

### Overview *(rec)*

Create and manage topics and their settings.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-topic-concept

### Topic naming

The previous topic settled what a topic should represent.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-topic-naming

### Topic creation

Module 3 taught you to type kafka-topics.sh --create and watch a topic appear.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-topic-creation

### Topic configuration

Topic configuration is the set of settings that live directly on a specific topic rather than on a broker or a client.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-topic-configuration

### Topic partitions

Module 2's partition topic explained what a partition is and how to pick a starting count.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-topic-partitions

### Topic retention

Module 2 introduced retention.ms and retention.bytes as the two settings deciding how long data survives.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-topic-retention

### Topic deletion

Module 3 already walked through the delete topic command itself: what the CLI does what delete.topic.enable controls and how to confirm a.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-topic-deletion

### Topic compaction

The topic topic in Module 2 introduced compact as one of two cleanup policies a topic can use: the one that keeps only the latest value per.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-topic-compaction

## 5. Partitions and Offsets

### Overview *(rec)*

How data is split, ordered and tracked.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-partition-concept

### Partition key

Partition concept left off with a single question.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-partition-key

### Partitioning strategy

Partition key covered how to choose one good key well.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-partitioning-strategy

### Default partitioner

Partition key explained that a key deterministically hashes to a partition.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-default-partitioner

### Custom partitioner

Default partitioner explained the built in algorithm in detail.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-custom-partitioner

### Message ordering

Partition concept already stated the headline rule.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-message-ordering

### Offset

Module 2 already explained committing an offset.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-offset-m5

### Offset management

Module 2 already explained what committing an offset means and the basic choice between letting Kafka auto commit and calling commit.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-offset-management

### Offset reset

Offset already explained what an offset structurally is.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-offset-reset

### Message replay

Offset reset covered the CLI tool for manually moving a consumer group's committed position and the real consequences of getting that wrong.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-message-replay

## 6. Kafka Producer

### Overview *(rec)*

Send records reliably and fast.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-producer-architecture

- *article*: [Kafka producer configs](https://kafka.apache.org/documentation/#producerconfigs)

### Producer API

Producer architecture opened up what happens inside a producer once you call send.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-producer-api

### ProducerRecord

Producer API already touched headers a timestamp and an explicit partition override briefly while covering the wider send call contract.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-producerrecord

### KafkaProducer

Producer API covered the abstract contract every producer implementation must satisfy.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafkaproducer

### Sending messages

Every topic in this module so far has looked at one piece of the puzzle in isolation.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-sending-messages

### Synchronous send

Sending messages traced the five step journey a record takes on its way out of a producer.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-synchronous-send

### Asynchronous send

Synchronous send covered standing at the counter and waiting.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-asynchronous-send

### Callback

Asynchronous send already told you a callback is the recommended way to learn about an eventual outcome without blocking your own thread.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-callback

### Producer batching

Producer architecture already introduced the accumulator holding a queue of batches per partition.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-producer-batching

### Compression

Compression is the producer feature that shrinks a batch of records before it ever leaves the machine.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-compression

### Producer retries

A producer retry is the client automatically trying to send a failed record again without any application code asking it to.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-producer-retries

### Idempotent producer

An idempotent producer is a producer that can safely resend the same batch without ever causing a duplicate on the broker.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-idempotent-producer

## 7. Kafka Consumer

### Overview *(rec)*

Read records and track progress.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-architecture

- *article*: [Kafka consumer configs](https://kafka.apache.org/documentation/#consumerconfigs)

### Consumer API

The Consumer API is the abstract contract every Kafka consumer client follows regardless of which concrete class actually implements it.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-api

### KafkaConsumer

KafkaConsumer is the concrete class that actually implements the Consumer interface in a real running application.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafkaconsumer

### Poll mechanism

The poll mechanism is everything that actually happens inside a single call to poll().

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-poll-mechanism

### Deserialization

Deserialization is the step that turns raw bytes from a Kafka record back into a real usable object inside a consumer application.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-deserialization

### Auto commit

Auto commit is the mode where a consumer saves its reading position back to Kafka on its own without the application ever calling a commit.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-auto-commit

### Manual commit

Manual commit is the mode where an application explicitly tells Kafka when to save its reading progress rather than leaving that decision.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-manual-commit

### Consumer configuration

Consumer configuration is the set of settings a Kafka client controls when it creates a consumer to read records back out.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-configuration

### Consumer timeout

Consumer timeout in this topic refers specifically to session.timeout.ms.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-timeout

### Consumer shutdown

Consumer shutdown is the deliberate sequence an application runs to stop consuming cleanly rather than simply killing the process outright.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-shutdown

## 8. Consumer Groups

### Overview *(rec)*

Scale consumers and rebalance work.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-group-concept

### Group ID

The group ID is the single string that defines everything about which consumer group a consumer instance actually belongs to.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-group-id

### Partition assignment

Partition assignment is the actual computation that decides which specific partition goes to which specific consumer inside a group.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-partition-assignment

### One consumer vs multiple consumers

One consumer versus multiple consumers is the actual design decision a team faces once a consumer group exists at all.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-one-consumer-vs-multiple-consumers

### Consumer scaling

Consumer scaling means adding or removing consumer instances so a group's read speed actually matches real demand.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-scaling

### Rebalancing

A rebalance is the event where a consumer group stops and recomputes who owns which partition.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-rebalancing

### Cooperative rebalancing

Cooperative rebalancing is a newer protocol that avoids making every consumer stop at once.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-cooperative-rebalancing

### Static membership

Static membership is a way for a consumer to keep the same identity across a restart instead of looking brand new every time.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-static-membership

### Consumer group management

Consumer group management is the set of operations an operator actually runs against a live group rather than anything an application calls.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-group-management

## 9. Replication and Fault Tolerance

### Overview *(rec)*

Keep data safe when brokers fail.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-replication-factor

### Leader replica

A leader replica is the one specific copy of a partition that actually handles reads and writes.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-leader-replica

### Follower replica

A follower replica is a copy of a partition sitting on a different broker than the leader.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-follower-replica

### ISR

ISR stands for in-sync replicas.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-isr-m9

### Leader election

Leader election is the process Kafka runs to pick a new leader for a partition the moment its old leader stops working.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-leader-election

### Broker failure

Broker failure is what happens across an entire Kafka cluster the moment one machine holding a broker process stops working.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-broker-failure

### Partition failure

Partition failure is a single partition's replica breaking on a broker that is otherwise completely healthy.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-partition-failure

### Data durability

Data durability is the actual promise Kafka can make about a record surviving failures once it has been written.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-data-durability

### acks

acks is the producer setting that decides how many replicas must confirm a write before the producer considers it done.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-acks

### min.insync.replicas

min.insync.replicas is the minimum number of replicas that must be in the ISR before Kafka accepts a write under acks=all.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-mininsyncreplicas

## 10. Kafka Configuration

### Overview *(rec)*

The settings that matter most.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-broker-configuration

### Producer configuration

Producer configuration is the set of settings a Kafka client controls when it creates a producer to send records.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-producer-configuration

### acks

acks as a configuration setting is what this topic actually digs into.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-acks-m10

### retries

retries is the producer setting that controls how many times a failed send gets attempted again before the producer finally gives up.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-retries

### linger.ms

linger.ms is the producer setting that controls how long a batch waits before being sent even if it is not full yet.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-lingerms

### batch.size

batch.size is the producer setting that caps how many bytes a single batch can hold before it counts as full.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-batchsize

### buffer.memory

buffer.memory is the producer setting that caps total memory across every partition buffer combined and not just one.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-buffermemory

### max.poll.records

max.poll.records is the consumer setting that caps how many records a single poll call can return at once.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-maxpollrecords

### enable.auto.commit

enable.auto.commit is the consumer setting that decides whether Kafka tracks offset progress on its own or waits for the application to say.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-enableautocommit

### auto.offset.reset

auto.offset.reset is the consumer setting that decides where reading starts when there is no valid committed offset to fall back on.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-autooffsetreset

## 11. Serialization

### Overview *(rec)*

Turn objects into bytes and back.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-serializer

### Deserializer

A deserializer is the piece of code that turns raw bytes back into a usable object once a consumer receives a record.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-deserializer

### String serialization

String serialization is the simplest case of turning application data into bytes.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-string-serialization

### JSON serialization

JSON serialization is the process of converting a structured object into a JSON formatted string before turning that string into bytes.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-json-serialization

### JSON deserialization

JSON deserialization is the process of turning bytes back into a JSON formatted string and then parsing that string into a usable object.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-json-deserialization

### Custom serializer

A custom serializer is a class an application writes itself to control exactly how one of its objects turns into bytes.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-custom-serializer

### Custom deserializer

A custom deserializer is a class an application writes itself to control exactly how bytes turn back into one of its objects.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-custom-deserializer

### Generic records

A generic record is a way to represent Avro data without ever writing a fixed Java class for it.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-generic-records

### Type-safe messages

A type safe message is a record backed by a fixed class whose fields the compiler checks before any code ever runs.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-type-safe-messages

## 12. Spring Boot and Kafka

### Overview *(rec)*

Use Kafka from Spring Boot apps.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-spring-kafka-introduction

- *article*: [Spring for Apache Kafka](https://spring.io/projects/spring-kafka)

### Kafka dependency

The Kafka dependency is the single library a Spring Boot project adds to gain access to KafkaTemplate and @KafkaListener and every other.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafka-dependency

### Kafka configuration

Kafka configuration in Spring Kafka is the set of application.properties or application.yml entries a Spring Boot project sets to control.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafka-configuration

### Producer configuration

Producer configuration in Spring Kafka is the full set of spring.kafka.producer properties an application sets to control exactly how its.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-producer-configuration-m12

### Consumer configuration

Consumer configuration in Spring Kafka is the full set of spring.kafka.consumer properties an application sets to control exactly how its.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-configuration-m12

### KafkaTemplate

KafkaTemplate is the object Spring Kafka gives application code for actually sending a record.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafkatemplate

### @KafkaListener

@KafkaListener is the annotation Spring Kafka gives application code for actually receiving a record.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafkalistener

### ConsumerFactory

ConsumerFactory is the interface Spring Kafka uses to actually create a raw Kafka consumer instance.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumerfactory

### ProducerFactory

ProducerFactory is the interface Spring Kafka uses to actually create a producer instance.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-producerfactory

## 13. Spring Kafka Producer

### Overview *(rec)*

Produce records with KafkaTemplate.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-sending-messages-m13

### Sending JSON

Sending JSON is the act of handing KafkaTemplate a plain Java object and letting it turn that object into JSON bytes automatically before.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-sending-json

### Sending with key

Sending with key means passing a record key into send so Kafka can decide which partition that record actually belongs on.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-sending-with-key

### Sending to specific partition

Sending to specific partition means naming an exact partition number by hand rather than letting a key based hash decide where a record.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-sending-to-specific-partition

### Async callbacks

Async callbacks are the functions attached to the CompletableFuture a send call returns and let application code react once the broker.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-async-callbacks

### Headers

Headers are small name value pairs a record can carry alongside its key and value.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-headers

### Custom message objects

Custom message objects are the plain Java classes a team designs to represent a record's value shaped deliberately rather than reused.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-custom-message-objects

### Producer configuration

Producer configuration closes Module 13 by connecting every spring.kafka.producer property back to the concrete sending behavior this.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-producer-configuration-m13

## 14. Spring Kafka Consumer

### Overview *(rec)*

Consume records with listeners.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-kafkalistener-m14

### Consumer groups

Consumer groups in Spring Kafka are the application code side of the exact same group membership concept Module 8 already explained at the.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-groups

### Multiple listeners

Multiple listeners covers how a real application ends up with more than one @KafkaListener method and how to organize them sensibly.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-multiple-listeners

### Listener container

Listener container is the actual object running the background poll loop that every @KafkaListener method depends on.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-listener-container

### Manual acknowledgement

Manual acknowledgement lets a listener method decide exactly when to commit an offset rather than trusting the container's own timer.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-manual-acknowledgement

### Batch consumption

Batch consumption switches a listener method from receiving one record at a time to receiving an entire poll batch in one call.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-batch-consumption

### Record consumption

Record consumption returns to the everyday single record case and covers exactly what a ConsumerRecord actually exposes to a listener.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-record-consumption

### Consumer configuration

Consumer configuration closes Module 14 by connecting every spring.kafka.consumer property back to the concrete listening behavior this.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-configuration-m14

### Listener concurrency

Listener concurrency controls how many threads run underneath one @KafkaListener method inside a single application instance.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-listener-concurrency

## 15. Error Handling

### Overview *(rec)*

Handle failures in producers and consumers.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-consumer-errors

### Producer errors

Producer errors are everything that can actually go wrong while a producer sends a record.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-producer-errors

### Exception handling

Exception handling is the general decision every Kafka application faces repeatedly since it always comes down to catching a failure right.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-exception-handling

### ErrorHandler

ErrorHandler is the original Spring Kafka interface built for exactly the container level handling Exception handling already described.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-errorhandler

### CommonErrorHandler

CommonErrorHandler is the modern Spring Kafka interface a team should actually reach for today and replaces the deprecated ErrorHandler.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-commonerrorhandler

### Retry handling

Retry handling is the actual mechanism sitting inside DefaultErrorHandler that CommonErrorHandler's topic already previewed and this topic.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-retry-handling

### Backoff

Backoff is the actual delay strategy Retry handling only sketched at a high level and this topic goes deep into exactly how that wait.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-backoff

### Recovery

Recovery is what actually happens once Retry handling and Backoff have both run their course and a record still has not succeeded.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-recovery

### Record-level error handling

Record-level error handling closes Module 15 by narrowing recovery down from the whole batch to just the single record that actually failed.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-record-level-error-handling

## 16. Retry and Dead Letter Topics

### Overview *(rec)*

Retry failed records and park poison messages.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-retry-concept

### Fixed backoff

Fixed backoff applies a constant wait to every stage in the retry topic chain Retry concept just introduced.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-fixed-backoff

### Exponential backoff

Exponential backoff grows the wait between each stage in the retry topic chain instead of keeping it constant the way Fixed backoff did.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-exponential-backoff

### Retry topics

Retry topics ties together everything Retry concept and Fixed backoff and Exponential backoff have each introduced into one complete.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-retry-topics

### Dead Letter Topic

Dead Letter Topic is the final destination every retry topic chain this Module has been building eventually reaches once every attempt.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-dead-letter-topic

### DLT consumer

DLT consumer covers how a team actually reads and acts on whatever lands on the dead letter topic Dead Letter Topic just described.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-dlt-consumer

### Recovery strategies

Recovery strategies steps back from the specific mechanics DLT consumer just covered to ask a wider question.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-recovery-strategies

### Failed message handling

Failed message handling closes Module 16 by tying Retry concept through Recovery strategies into one practical process a team can actually.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-failed-message-handling

## 17. Delivery Semantics

### Overview *(rec)*

At most once, at least once and exactly once.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-at-most-once

### At-most-once

What is at-most-once delivery.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-at-most-once

### At-least-once

What is at-least-once delivery in Kafka.

Lesson: https://algorithmxlr8.io/software-engineer/kafka/topic/kafka-a-to-z-at-least-once

## FAQ

**When should I use Kafka instead of a queue?**

Use Kafka when many consumers need the same stream, when you need replay, or when throughput is very high. A simple work queue may be enough otherwise.

**Do I need Java to use Kafka?**

No. Kafka has clients for most languages, but the Spring Boot sections use Java because it is the most common pairing.

**What is the hardest part of Kafka?**

Partitioning, consumer groups and delivery guarantees. Get these right and the rest follows.

**What should I learn next?**

System Design for event driven architecture and the Spring Boot roadmap for building services around Kafka.

## Related roadmaps

- [spring-boot](spring-boot.md)
- [system-design](system-design.md)
- [backend](backend.md)

**isNew:** true

