# Message Retention

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/message-retention

A city bus tracking service in Hubballi gets a GPS ping from each of 700 buses every 5 seconds. The pings go into a Kafka topic. Several services read them including the live map and the arrival predictions and a monthly route report.

The team kept the default retention of 7 days. One Monday the analytics team found a bug in its route report. The fix needed the last 30 days of pings to recompute. Only 7 days were still in Kafka. Weeks of data were gone and the monthly report for the transport department was wrong. A few weeks later the opposite happened. Someone set retention to forever on a test topic and copied it to production. The brokers ran out of disk on a Sunday and the live map stopped.

The team sat down and decided how long each kind of data really needed to live. Raw pings stay 7 days on broker disks and 90 days in cheaper object storage through tiered storage. A compacted topic keeps only the latest position of each bus forever. Raw data also flows into the data lake for long term analysis. Disk use is now predictable and replays of up to 90 days are possible.

![Messages stay hot on broker disks from day 0 to 7 then move to object storage through tiered storage from day 8 to 90 and after 90 days they are deleted or archived](../images/message-retention/overview.png)

*Retention moves data through tiers before it is removed*

This topic explains **message retention**. You will learn how long brokers keep messages and why the right choice matters. You will also learn time and size based retention and log compaction and tiered storage. Finally you will see how to size disks and how retention links to replay and compliance.

---

## 1. What Is Message Retention?

Message retention is the policy that decides how long a broker keeps messages before deleting them. Different brokers think about it very differently.

| Broker Type | When Messages Are Removed | Example |
|---|---|---|
| Queue | After a consumer acknowledges them or a maximum age passes | SQS keeps unread messages up to 14 days |
| Log | After a time or size limit whether read or not | Kafka keeps 7 days by default |
| Push service | Almost immediately after delivery attempts end | SNS keeps no history |

In a queue retention is a safety net for messages nobody processed. In a log retention is a design choice. It decides how far back any consumer can replay and how much disk the cluster needs.

> 💡 **Think of CCTV Recordings**
> 
> A shop keeps CCTV footage on a recorder. The recorder holds 30 days and then overwrites the oldest footage. If a theft is reported after 40 days the footage is gone.
> 
> A bank branch keeps footage for a year and copies important clips to a separate archive. The shop and the bank chose different retention because their needs differ.
> 
> **Message retention is the same decision for your event streams. Keep enough to replay what you may need and not so much that storage runs out.**

---

## 2. Why Retention Matters

Retention affects far more than disk space.

| Need | Why Longer Retention Helps |
|---|---|
| Replay after a bug | Reprocess past events with fixed code |
| New consumers | A new service can build its state from history |
| Consumer outages | A consumer that was down for days can catch up |
| Audits and debugging | See exactly what happened at a past moment |
| Backfilling analytics | Recompute reports and models |

| Cost | Why Shorter Retention Helps |
|---|---|
| Disk use | Less storage on expensive broker disks |
| Recovery time | Fewer segments to load after a broker restart |
| Privacy laws | Personal data must not be kept longer than needed |
| Cost | Storage multiplied by replication adds up quickly |

---

## 3. Time and Size Retention

Log brokers usually delete by time or by size or both.

| Setting in Kafka | Meaning | Default |
|---|---|---|
| retention.ms | Delete data older than this | 7 days |
| retention.bytes | Delete oldest data when a partition passes this size | No limit |
| segment.ms and segment.bytes | When to start a new segment file | 7 days or 1 GB |

### 3.1 Segments

A partition is stored as a series of **segment** files. New writes go to the active segment. When it reaches its size or age limit it is closed and a new one starts. Retention deletes whole closed segments and never single messages.

![Segment 1 covering days 1 to 2 is deleted while segments 2 and 3 covering days 3 to 6 remain and the active segment for day 7 receives new writes](../images/message-retention/segments.png)

*Retention removes whole old segments*

This explains a common surprise. Data may live a little longer than the retention setting because a segment is deleted only when its newest message is older than the limit. A segment that rolls over every 7 days might hold data for nearly 14 days.

---

## 4. Log Compaction

Some topics represent current state such as the latest location of each bus or the latest price of each product. Old values are no longer useful once a newer one exists. **Log compaction** keeps only the most recent record for each key.

![Before compaction the log has bus 12 at stops 4 and 5 and 6 and bus 7 at stop 2 and compaction keeps the latest per key so after compaction only bus 7 at stop 2 and bus 12 at stop 6 remain](../images/message-retention/compaction.png)

*Compaction keeps the latest value for each key*

### 4.1 How It Behaves

- **Latest per key survives:** older records with the same key are removed in the background.
- **Order stays:** the remaining records keep their original offsets.
- **Tombstones delete keys:** a record with a key and an empty value marks the key for removal.
- **The head is not compacted:** recent records stay until the cleaner reaches them.

### 4.2 When to Use It

| Topic | Policy |
|---|---|
| GPS pings for history | Delete by time |
| Latest bus position | Compact |
| Product catalogue changes | Compact |
| Payment events | Delete by time and archive |
| Kafka consumer offsets | Compact |

Kafka itself stores consumer group offsets in a compacted topic. A new service can read a compacted topic from the start to build a complete picture of current state. This is a common way to share reference data. The **Change Data Capture** topic shows how database tables become compacted topics.

---

## 5. Tiered Storage

Broker disks are fast and expensive. Most old data is rarely read. **Tiered storage** keeps recent segments on local disks and moves older segments to object storage such as S3.

- Consumers read old data from object storage transparently.
- Brokers need much smaller disks.
- Adding or replacing a broker moves far less data.
- Retention of months or years becomes affordable.

Kafka added tiered storage through KIP-405 and it became production ready in version 3.9. Pulsar has had tiered storage for years. Confluent Cloud and Redpanda offer it as standard. Reads from the remote tier are slower so it suits replays and backfills and not hot real time reads.

### 5.1 Reading Old Data

A consumer that asks for an offset in the remote tier gets the segment fetched from object storage. The first read is slower because the segment must be downloaded. Brokers cache recently fetched segments on local disk so a full replay soon runs at a steady pace. Plan replays outside peak hours so they do not compete with live traffic for network and disk.

---

## 6. Retention in Queues

Queues treat retention as an upper limit on how long an unprocessed message may wait.

| Queue | Retention |
|---|---|
| Amazon SQS | 1 minute to 14 days with a default of 4 days |
| RabbitMQ | Until consumed unless a TTL or queue length limit is set |
| Google Pub/Sub | Up to 7 days for unacked messages and up to 31 days with retain acked |
| Azure Service Bus | Time to live per message up to the namespace limit |

Messages that reach their limit in SQS are silently deleted. Watch the age of the oldest message so that a stuck consumer is noticed long before data starts to vanish. RabbitMQ can dead letter expired messages so they are not lost. The **Dead Letter Queues** topic explains how.

---

## 7. Sizing Storage

Retention turns directly into disk.

Disk needed equals messages per second times average message size times retention in seconds times the replication factor. Add about 30 percent headroom for growth and uneven partitions.

| Input | Hubballi Example |
|---|---|
| Message rate | 700 buses at 1 ping per 5 seconds is 140 per second |
| Message size | About 300 bytes |
| Per day | 140 times 300 times 86,400 is about 3.6 GB |
| 7 days with 3 replicas | About 76 GB |
| With 30 percent headroom | About 100 GB |

Compression changes this a lot. GPS pings compress well with zstd and may shrink to a quarter of their size. Measure the real compressed size before buying disks.

### 7.1 Watching Retention in Production

- **Disk use per broker:** alert at about 70 percent.
- **Size per partition:** a sudden jump means a producer is misbehaving.
- **Consumer lag versus retention:** if a group lags by more than the retention window it will lose data it has not read.
- **Oldest message age in queues:** alert well before the maximum age.

The third point is easy to miss. A consumer that is down for 8 days on a topic with 7 days retention silently skips a day of events when it restarts. Alert when lag in time approaches half the retention window.

---

## 8. Retention and Privacy

Long retention clashes with privacy rules. Laws such as India's DPDP Act require that personal data is kept only as long as needed.

- **Keep personal data out of long lived topics:** send ids rather than names and phone numbers.
- **Use shorter retention for sensitive topics:** days rather than months.
- **Use tombstones in compacted topics:** delete a user's key when they leave.
- **Use crypto shredding:** encrypt each user's data with a key and destroy the key to erase it. The **Tenant Configuration and Encryption** topic explains the method.
- **Write down the policy:** each topic should have an owner and a retention reason.

Deleting one person's record from a time based log is hard because segments are immutable. Plan for this before personal data enters a stream. The **Data Masking and PII Protection** topic covers ways to avoid storing it at all.

---

## 9. Choosing a Policy

Ask these questions for each topic.

1. How far back might any consumer need to replay?
2. How long might the slowest consumer be down?
3. Is the topic history or current state?
4. Does it contain personal or regulated data?
5. Is a data lake already keeping a long term copy?

| Kind of Data | Typical Policy |
|---|---|
| High volume telemetry | 3 to 7 days hot and archive to a data lake |
| Business events such as orders | 7 to 30 days hot and tiered for longer |
| Current state tables | Compacted with no time limit |
| Work queues | Hours to a few days |
| Audit events | Short in the broker and years in locked storage |

Brokers are not long term archives. For years of history send data to a data lake or warehouse. The **Data Lakes** and **Audit Logging** topics explain long term storage.

---

## 10. A Worked Example

Here is the Hubballi system after the change.

> 💡 **Dry Run**
> 
> - **Raw pings:** about 3.6 GB a day before compression and about 1 GB after zstd.
> - **Hot tier:** 7 days times 1 GB times 3 replicas is about 21 GB on broker disks.
> - **Remote tier:** 83 more days in S3 is about 83 GB stored once because S3 handles durability.
> - **S3 cost:** about ₹2 per GB per month so about ₹170 a month.
> - **Latest positions:** a compacted topic with 700 keys stays under 1 MB.
> - **Replay:** the route report reprocessed 30 days in about 40 minutes from the remote tier.
> - **Safety:** a size limit of 50 GB per partition stops a runaway topic from filling disks.
> - **Alert:** disk use above 70 percent pages the on call engineer.
> - **Data lake:** hourly Parquet files keep 3 years of pings for planning.

| Measure | Before | After |
|---|---|---|
| Replay window | 7 days | 90 days |
| Broker disk risk | Unbounded on one topic | Size limits and alerts |
| Latest bus positions | Scan recent pings | Compacted topic |
| Long term history | None | 3 years in the data lake |

---

## 11. Real World Examples

Many large systems tune retention carefully.

| System | Practice |
|---|---|
| LinkedIn | Uses compacted topics for state and time retention for activity |
| Uber | Built tiered storage approaches for long Kafka retention |
| Kafka itself | Stores consumer offsets in a compacted topic |
| Amazon Kinesis | Default 24 hours retention with extension up to 365 days |
| Confluent Cloud | Infinite retention through tiered storage |

---

## 12. Common Mistakes

These mistakes lose data or fill disks.

- **Keeping the default without thought:** replays fail when needed.
- **Infinite retention on high volume topics:** disks fill up.
- **Ignoring replication in sizing:** real disk use is three times higher.
- **Compacting history topics:** past events disappear.
- **Personal data in long lived topics:** privacy duties become hard to meet.
- **No alert on oldest message age in queues:** messages silently expire.
- **Treating the broker as an archive:** use a data lake for years of data.

---

## 13. Questions Interviewers Ask

Retention questions show whether you have run streaming systems.

- **What is message retention?** How long a broker keeps messages before deleting them.
- **How does retention differ in queues and logs?** Queues delete after ack while logs delete by time or size.
- **What is log compaction?** Keeping only the latest record for each key.
- **When would you compact a topic?** When it represents current state rather than history.
- **What is tiered storage?** Moving old segments to object storage to keep long history cheaply.
- **How do you size broker disks?** Rate times size times retention times replication plus headroom.
- **Why can data live longer than retention?** Retention deletes whole segments.
- **How does retention affect privacy?** Long retention of personal data can break data protection rules.

> **Golden Rule**
> 
> Decide retention per topic from how far back you may need to replay. Use compaction for state and tiered storage for long history and keep the broker from becoming your archive.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Retention | How long messages stay |
| Queues | Delete after ack or max age |
| Logs | Delete by time or size |
| Kafka default | 7 days |
| Segments | Deleted whole |
| Compaction | Latest per key |
| Tombstone | Empty value deletes a key |
| Tiered storage | Old segments in object storage |
| Sizing | Rate times size times days times replicas |
| SQS max | 14 days |
| Privacy | Short retention for personal data |
| Archive | Use a data lake for years |
