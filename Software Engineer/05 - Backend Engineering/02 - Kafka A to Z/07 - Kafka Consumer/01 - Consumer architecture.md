# Consumer architecture

*Kafka A to Z › Kafka Consumer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-7-kafka-consumer/kafka-a-to-z-consumer-architecture

A Kafka consumer is the piece of an application that reads records back out of a topic. What is a consumer in plain terms. It is a client that repeatedly asks the cluster for new records and hands them to the application to process.

Module 6 opened with Producer architecture as a survey of everything the producer side involves. This topic plays the exact same role for the consumer side. It opens Module 7 before later topics go deep on each individual piece.

Nothing here requires prior consumer experience. It only requires the same comfort with Kafka's basic ideas already built up across the earlier modules on topics and partitions.

---

## 1. The Poll Loop At The Center Of Everything

A consumer does not receive records pushed to it automatically. It actively asks for them over and over inside a loop the application itself runs.

![A consumer application thread calling poll() in a loop. Each call fetches records from assigned partitions which the application then processes before calling poll() again](../images/kafka-a-to-z-consumer-architecture/1789194776302-392195897.png)

*This loop is the single defining shape of every Kafka consumer application. Nearly everything else in this module exists to explain some detail of how this loop actually behaves.*

Each call to poll() returns whatever new records are currently available from the partitions this consumer is assigned to read. If nothing new has arrived yet poll() simply waits up to a configured timeout before returning an empty result.

The application processes whatever records came back and then calls poll() again. This repeats for as long as the application wants to keep consuming from the topic.

---

## 2. Consumer Groups Share The Work

A single consumer rarely reads an entire busy topic alone. Consumers are usually organized into a consumer group that splits the work of reading a topic's partitions among its members.

![A consumer group containing three consumers each assigned a different partition of the same topic. Partition 0 goes to Consumer 1 Partition 1 goes to Consumer 2 and Partition 2 goes to Consumer 3](../images/kafka-a-to-z-consumer-architecture/1789194776604-337471545.png)

*Every partition in a topic is read by exactly one consumer within a given group at any moment. No two members of the same group ever read the same partition at the same time.*

This split means a topic with many partitions can be consumed in parallel by several consumers at once. Each one handles only its own share of the total data rather than every consumer reading everything.

Adding more consumers to a group up to the partition count increases how much of the topic can be read in parallel. Adding consumers beyond the partition count leaves the extra ones idle since there are no more partitions left to assign them.

---

## 3. The Group Coordinator Assigns Partitions

Deciding which consumer in a group gets which partition is not left to the consumers themselves to negotiate directly. A broker called the group coordinator manages this assignment.

![A group coordinator broker assigning partitions to the members of a consumer group so each partition ends up owned by exactly one consumer in that group](../images/kafka-a-to-z-consumer-architecture/1789194776682-641452621.png)

*Every consumer group has exactly one coordinator broker responsible for tracking its membership and handing out partition assignments.*

When a consumer joins a group it contacts the coordinator. The coordinator figures out the full current membership and computes a partition assignment covering every member fairly.

This assignment is not permanent. A consumer joining or leaving the group triggers the coordinator to recompute assignments for everyone. This whole process is covered in far more depth later in this course.

---

## 4. The Fetcher Pulls Records From Partition Leaders

Once a consumer knows which partitions it owns it needs an actual mechanism to retrieve records from them. This is the fetcher's job inside the consumer client.

![A poll() call triggering the fetcher to send fetch requests to the leaders of assigned partitions. Each leader returns available records which get buffered locally before being handed to the application](../images/kafka-a-to-z-consumer-architecture/1789194776759-64486132.png)

*This mirrors the producer side closely. Just as a producer's Sender thread talks to partition leaders to write records a consumer's fetcher talks to the same leaders to read them back.*

The fetcher sends fetch requests directly to whichever broker currently leads each assigned partition. A consumer's requests never need to go through a follower replica for reading.

Records that arrive from a fetch request are buffered locally within the consumer client before poll() actually returns them to the application. This buffering lets a single poll() call efficiently return records gathered from several partitions at once.

---

## 5. One Thread Per Consumer Instance

A single KafkaConsumer instance is built around a specific threading assumption worth understanding early since it shapes how a real consumer application gets structured.

![One KafkaConsumer instance shown as not safe for concurrent use from multiple threads at once. One thread per consumer instance is shown as the standard model instead](../images/kafka-a-to-z-consumer-architecture/1789194776864-757573898.png)

*This single rule shapes the design of nearly every real consumer application built on top of this client.*

A KafkaConsumer instance is not safe to call from multiple threads concurrently. Calling poll() or any other method on the same instance from two threads at once leads to undefined and unreliable behavior.

The standard model instead runs one thread per consumer instance. That single thread owns the entire poll and process loop for that instance from start to finish.

> **Scaling consumption means running more instances not more threads on one instance**
> 
> An application wanting more parallel consuming power creates additional KafkaConsumer instances each with its own dedicated thread rather than trying to share a single instance across multiple threads. This ties directly back to how consumer groups split partitions across members.

---

## 6. Local Buffering And Prefetching

The fetcher does not wait for the application to call poll() before it starts working. It prefetches records into a local buffer ahead of time so a poll() call can often return immediately from already available data.

This prefetching happens on the consumer's own background activity tied to the fetcher rather than on a fully separate dedicated thread the way a producer's Sender thread runs independently.

A consumer application processing records slowly still benefits from this buffering since new records keep arriving into the buffer even while the current batch is being handled. They sit ready for the very next poll() call.

This buffering is bounded though. A consumer that falls far enough behind eventually stops benefiting from prefetching since the buffer itself has real size limits worth understanding as consumption volume grows.

These exact limits and how to tune them are covered directly in the Consumer configuration topic later in this module rather than here in this opening survey.

---

## 7. How This Compares To The Producer Side

Producer architecture already covered the two thread model behind a producer with its RecordAccumulator and Sender thread working together inside one instance. The consumer side looks structurally different.

A producer instance internally splits work across two threads to hide network latency from the calling application. A consumer instead keeps everything on the single thread that calls poll() aside from the fetcher's background prefetching covered later.

This difference exists because a producer needs to accept new records constantly while also sending in the background. A consumer's natural rhythm of poll and process fits a single thread far more directly instead.

---

## 8. What A Consumer Tracks About Its Own Progress

Reading records is only half the job. A consumer also needs to remember how far it has read on each partition so it does not reread the same records again on a future poll.

This tracked position is called an offset. The offset topic back in Module 5 already covered what an offset actually is at the storage level. Here it matters specifically as the number a consumer carries forward as it reads.

Auto commit and Manual commit later in this module cover the two different ways a consumer actually persists this progress back to Kafka for safekeeping.

Committing this position is what lets a consumer resume from roughly where it left off after a restart instead of starting over from the very beginning of a partition. This can happen automatically or manually depending on configuration.

> 💡 **Why track progress per partition rather than per topic**
> 
> Different partitions of the same topic can be read at very different speeds by different consumers in a group. Tracking one single progress number for the whole topic would not capture where each individual partition actually stands. A separate offset per partition is the only granularity that matches how consumption actually happens.

---

## 9. Rebalancing At A Glance

The group coordinator section already mentioned that membership changes trigger a recomputed assignment. This event has a name worth knowing early even though the full mechanics come later in this course.

This event is called a rebalance. During a rebalance partitions can move from one consumer to another within the same group and consumption briefly pauses while the new assignment takes effect.

A rebalance happens whenever a consumer joins a group whenever one leaves cleanly and whenever one is considered failed after missing too many expected check ins with the coordinator.

This brief pause during a rebalance is a real cost worth designing around for a consumer application handling latency sensitive work rather than something to ignore as a rare edge case.

A consumer application with graceful shutdown handling in place tends to trigger far smoother rebalances than one that simply gets killed abruptly during a deployment.

A team scaling a consumer group up or down deliberately should expect a short rebalance window every time and plan deployment timing around it rather than being surprised by a brief gap in processing.

Newer partition assignment strategies reduce how disruptive a rebalance actually is by keeping more of the existing assignment stable rather than reshuffling every partition from scratch each time.

Knowing that this improvement exists is enough for now. Choosing between assignment strategies is a decision worth making once the dedicated rebalancing topic covers the real tradeoffs in full.

> **Rebalancing mechanics get their own full topic later**
> 
> This section only introduces rebalancing at a high level so the group coordinator section above makes complete sense. The full mechanics including the different partition assignment strategies are covered in their own dedicated topic later in this course.

---

## 10. Common Consumer Architecture Misunderstandings

- Assuming records are pushed to a consumer automatically rather than actively pulled through repeated poll() calls
- Sharing one KafkaConsumer instance across multiple threads assuming it behaves safely like some other client libraries might
- Adding far more consumers to a group than the topic has partitions and being surprised some sit idle
- Assuming a consumer can read from a follower replica the same way it reads from a partition leader

Every one of these traces back to expecting the consumer side to work like a typical message queue client rather than understanding Kafka's own specific pull based model.

Getting comfortable with these five pieces sets up every later Module 7 topic to make sense quickly: the poll loop the consumer groups the coordinator the fetcher and the single thread model.

---

## 11. A Worked Example Reading The Same Order Stream

The order update events produced throughout Module 6 need a downstream service to actually read and act on them. This finally gives a concrete reason to build a consumer for the very first time.

The team creates a consumer group named for this downstream service and runs three consumer instances matching the order topic's three partitions so every partition gets an active reader.

Each instance runs on its own dedicated thread inside the service. It calls poll() in a loop and processes whatever order update events come back before looping again.

Watching the group coordinator's assignment confirms each of the three instances owns exactly one partition. This matches the even split the consumer group section described.

---

## 12. Quick Answers To The First Questions

#### 1. Can a consumer read from a topic without joining any consumer group

Yes. A consumer can operate outside any group and manually assign itself specific partitions using a mode covered later in this course. Most real applications still use consumer groups for the automatic assignment and rebalancing they provide.

#### 2. Does poll() block forever waiting for new records

No. poll() takes a timeout parameter and returns an empty result once that timeout elapses with no new records available. This lets the application loop continue rather than waiting indefinitely.

#### 3. Can two different consumer groups read the same topic independently

Yes. Consumer groups are completely independent of one another. Two separate groups can each read every record in a topic from the beginning without affecting each other's progress at all.

#### 4. Does the fetcher fetch from every partition with a separate request each time

Not necessarily. A single fetch request to one broker can retrieve records for several partitions the consumer owns on that broker at once. The Poll mechanism topic later in this module covers this in more depth.

#### 5. What happens if the group coordinator broker itself fails

Another broker takes over as the coordinator for that group. The mechanics of this handoff and how it affects an in progress consumer group are covered in more depth later in this course.

#### 6. Is a consumer instance allowed to belong to more than one consumer group at once

Yes. A single KafkaConsumer instance is configured with exactly one group.id at a time but nothing prevents an application from running separate instances each joined to a different group.

#### 7. Does the consumer side use compression the same way the producer side does

The consumer decompresses records automatically as part of reading them. This mirrors how compression stayed fully transparent to application code on the producer side too.

#### 8. Is a consumer instance expensive to create the same way KafkaProducer construction was

It carries similar real costs including a live network connection and internal state. The upcoming KafkaConsumer topic covers this directly using the same construction and lifecycle lens Module 6 already applied to KafkaProducer.

#### 9. Does every consumer group member need to run the exact same application code

In practice yes. Members of one group are expected to process records the same way since any of them might end up owning any partition after a rebalance. Running different logic per member usually signals the application should use separate groups instead.

#### 10. Can a consumer skip ahead or go back to an earlier position on demand

Yes. A consumer can seek to a specific offset rather than only reading forward from its last committed position. Message replay back in Module 5 already covered why a team might want to do exactly this.

---

**Key Takeaways**

- A consumer actively pulls records through a repeated poll() call rather than having records pushed to it.
- Consumer groups split a topic's partitions among their members so each partition is read by exactly one consumer in a given group at a time.
- A group coordinator broker manages membership and computes partition assignments for each consumer group.
- The fetcher retrieves records from partition leaders and buffers them locally before poll() returns them to the application.
- A single KafkaConsumer instance is not safe for concurrent use from multiple threads so the standard model runs one dedicated thread per instance.
- Scaling consumption means running more consumer instances rather than sharing one instance across threads.
- Two separate consumer groups can read the same topic completely independently without affecting each other.
- Later Module 7 topics each go deep on one piece introduced here the same way Module 6 topics expanded on Producer architecture.

