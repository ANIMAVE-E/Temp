# Claim Check Pattern

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/claim-check-pattern

A diagnostic centre chain in Solapur runs fourteen scan centres across Marathwada and north Karnataka. Every CT and MRI scan is sent to a team of radiologists who write reports from a central office. A CT study is about 300 MB and an MRI study can be 500 MB.

The engineering team first sent scans through Kafka like every other event. They raised the message size limit to 50 MB and split bigger studies into chunks. Within a week the brokers were in trouble. With seven days of retention the 3 TB of broker disk filled in just over three days. Replication fell behind and small events such as appointment bookings waited behind huge scan chunks. When a consumer restarted it read gigabytes again before it reached new work.

The fix was the **claim check** pattern. Scans now go straight to object storage. Kafka carries only a small message of about 2 KB with the storage key and a few useful fields such as patient priority and body part. The reporting service reads the message and downloads the scan only when a radiologist opens it. Broker disk use dropped to almost nothing and bookings flow freely again.

![The scan upload service stores the 300 MB scan in object storage then sends a small message with the scan key to the queue and the reporting service reads the message and fetches the scan by key from object storage](../images/claim-check-pattern/overview.png)

*Store the heavy data elsewhere and send only a reference*

This topic explains how a **claim check** works. You will learn why large messages hurt brokers and how a reference replaces the payload. You will also learn what to put in the message and where to store the data. Finally you will see how to clean up stored data and keep it secure and when other options are enough.

---

## 1. Why Large Messages Hurt

Message brokers are built for many small messages. Each one sets a size limit.

| Broker | Usual Size Limit |
|---|---|
| Apache Kafka | About 1 MB by default and can be raised |
| Amazon SQS | 1 MiB since 2025 and 256 KiB before that |
| Azure Service Bus Standard | 256 KB |
| Google Pub/Sub | 10 MB |

Raising the limit does not solve the deeper problems.

- **Memory:** brokers and clients buffer messages so big ones need big buffers.
- **Replication:** every byte is copied to two or three brokers.
- **Head of line blocking:** small urgent messages wait behind huge ones on the same partition.
- **Retention cost:** keeping seven days of large payloads fills disks fast.
- **Retries and dead letters:** every retry resends the whole payload and failed messages pile up in the dead letter queue.
- **Fan out:** five consumer groups means the payload is read five times through the broker.

> 💡 **Think of a Railway Cloak Room**
> 
> At a big railway station you can leave heavy luggage in the cloak room. The attendant keeps the bags and gives you a small token with a number on it.
> 
> You walk around the city with just the token in your pocket. When you need the bags you show the token and collect them. Your friend can even collect them if you hand over the token.
> 
> **The cloak room is object storage and the token is the claim check. The message carries only the token so it stays light.**

---

## 2. How the Claim Check Works

The pattern has five simple steps.

1. The producer stores the large payload in a data store such as S3.
2. The store returns a key or the producer chooses one such as scans/2026/10/study-88231.
3. The producer sends a small message containing the key and a few summary fields.
4. The consumer reads the message and decides whether it needs the payload.
5. If needed the consumer fetches the payload from the store using the key.

The broker now handles only small messages. The data store handles large objects which is exactly its purpose. Each system does the job it is good at.

---

## 3. What Goes in the Message

The message should carry enough to route and filter without downloading the payload.

| Field | Example | Why |
|---|---|---|
| Storage key | scans/2026/10/study-88231 | Where to find the payload |
| Store or bucket | scans-prod | Which store to read from |
| Size | 312 MB | Consumers can plan memory and time |
| Checksum | SHA-256 of the file | Detects corruption or tampering |
| Content type | DICOM study | How to read the payload |
| Summary fields | priority urgent and body part chest | Lets consumers filter without a download |
| Expiry | 30 days | When the payload may disappear |

Summary fields are often the biggest win. The reporting service sorts its work list by priority using only messages. Radiologists see urgent chest scans first and the heavy file is downloaded only when a report is started.

### 3.1 Partial Claim Check

You do not have to move everything out. Keep small and useful fields inline and move only the heavy part. An order event can carry the order id and total inline while a 2 MB invoice PDF goes to storage. This keeps most consumers fast because they never touch the store.

---

## 4. Where to Store the Payload

Choose a store that fits the size and lifetime of the data.

| Store | Good For | Watch Out |
|---|---|---|
| Object storage such as S3 or GCS or Azure Blob | Files from KB to many GB | Request cost for very many tiny objects |
| Database table | Payloads of a few hundred KB that need queries | Bloats the database if files are large |
| Distributed cache such as Redis | Short lived payloads read within minutes | Data loss on eviction or restart |
| Shared file system | Legacy systems inside one data centre | Harder to secure and scale |

Object storage is the default choice. It is cheap and durable and every language has a client for it. The **Object Storage** topic explains how such stores work.

---

## 5. Ordering and Cleanup

Two questions decide whether the pattern is reliable.

### 5.1 Upload First and Send Second

Always finish the upload before sending the message. If the message goes first a fast consumer may look for the key before the object exists. If the upload succeeds but the message fails then an orphan object is left behind. Orphans are harmless and a lifecycle rule removes them later.

If the message must be sent reliably together with a database change then combine the claim check with the **Transactional Outbox Pattern**. Upload the object first and then write the outbox row with the key in the same transaction as the business change.

### 5.2 Who Deletes the Payload

![The producer uploads an encrypted payload to a bucket with a 30 day lifecycle rule and sends the key plus checksum plus summary to the queue then the consumer reads the message and fetches the object with a short lived signed link and after 30 days the object is removed or moved to an archive](../images/claim-check-pattern/lifecycle.png)

*A lifecycle rule cleans up and signed links keep access narrow*

| Approach | How It Works | Trade Off |
|---|---|---|
| Lifecycle rule | The store deletes objects older than a fixed age | Simple but data must outlive every consumer and replay |
| Last consumer deletes | The final consumer removes the object | Hard when consumers are added later |
| Reference count | Track which consumers still need it | Complex and error prone |
| Keep forever | Payload is a permanent record | Right for medical or legal data with archive tiers |

Most teams use a lifecycle rule set longer than the message retention. If Kafka keeps messages for seven days then objects should live at least a little longer. Otherwise a replayed message points to a missing object. The **Message Retention** topic explains how long messages stay around.

---

## 6. Security

Moving data out of the broker changes who can see it.

- **Encrypt at rest:** use server side encryption with managed keys.
- **Least privilege:** only the producer can write and only named consumers can read.
- **Signed links with short expiry:** a link valid for 10 minutes is safer than a public URL.
- **Verify the checksum:** consumers compare it after download to detect changes.
- **Avoid secrets in keys:** object keys appear in logs so do not put patient names in them.

Health and finance data often has strict rules on where it may be stored. The **Data Masking and PII Protection** and **Encryption at Rest and in Transit** topics cover these controls.

---

## 7. Performance Trade-Offs

The claim check is not free.

| Effect | Detail |
|---|---|
| Extra round trip | Consumers make a second call to fetch the payload |
| Two systems must be up | A store outage blocks consumers that need the payload |
| Lower broker load | Throughput for small messages improves a lot |
| Lazy loading | Consumers that need only summaries skip the download |
| Parallel downloads | Large objects can be fetched in parts at full network speed |

For payloads smaller than roughly 100 KB the extra call usually costs more than it saves. Send those inline and compress them if needed. The **Data Compression** topic explains the options.

---

## 8. Choosing an Approach

Payload size and what consumers really need decide the right option.

![If the payload is under about 100 KB send it inline and if it is larger ask whether every consumer needs all of it and if not use a claim check with key and summary and if every consumer needs it but it is over the broker limit also use a claim check otherwise compress it inline and measure](../images/claim-check-pattern/decide.png)

*Size and consumer needs decide the approach*

| Option | When It Fits |
|---|---|
| Inline | Small payloads that every consumer reads |
| Compression | Medium text payloads such as JSON or logs |
| Chunking | Rarely because ordering and reassembly add risk |
| Raise the limit | Small increases only with careful testing |
| Claim check | Large files or payloads few consumers need |

---

## 9. Libraries That Help

Some tools apply the pattern for you.

- **Amazon SQS Extended Client Library:** stores large message bodies in S3 automatically and puts a pointer in the queue.
- **Amazon SNS Extended Client Library:** does the same for SNS topics.
- **Apache Camel:** has a claim check component that stores and restores message bodies.
- **Azure guidance:** recommends storing large Event Grid and Service Bus payloads in Blob Storage.

---

## 10. A Worked Example

Here is the Solapur diagnostic chain after the change.

> 💡 **Dry Run**
> 
> - **Volume:** about 1,200 scans a day across 14 centres.
> - **Average size:** about 250 MB per study so about 300 GB of scan data a day.
> - **Before:** scans went through Kafka in 50 MB chunks. With replication factor 3 that is about 900 GB of broker disk a day. The 3 TB cluster filled in just over three days.
> - **After:** each scan goes to object storage and a 2 KB message goes to Kafka.
> - **Broker traffic:** 1,200 messages times 2 KB is about 2.4 MB a day.
> - **Summary fields:** centre and modality and body part and priority and patient age group.
> - **Downloads:** only when a radiologist opens the study. About 15 percent of studies are opened by a second doctor and those reads come from the store too.
> - **Cleanup:** objects move to an archive tier after 30 days and are kept as long as medical record rules require.
> - **Result:** booking events no longer wait behind scans and urgent studies reach a radiologist about 40 percent sooner.

| Measure | Scans in Kafka | Claim Check |
|---|---|---|
| Broker disk per day | About 900 GB | About 7 MB with replication |
| Time to fill the cluster | Just over 3 days | Not a concern |
| Booking event delay at peak | Minutes | Milliseconds |
| Extra step for consumers | None | One download per opened study |

---

## 11. Real World Examples

The claim check appears wherever files meet messaging.

| Example | Use |
|---|---|
| Video platforms | Upload events carry a storage key and transcoders fetch the file |
| Document processing | OCR jobs receive a key to a scanned PDF |
| Data pipelines | Events point to Parquet files in a data lake |
| Email systems | Attachments are stored separately from the message queue |
| Healthcare imaging | Study notifications point to images in an archive system |

---

## 12. Common Mistakes

These mistakes cause missing data or leaks.

- **Sending the message before the upload finishes:** consumers find no object.
- **Lifecycle shorter than retention:** replays point to deleted objects.
- **No checksum:** corrupted or changed files go unnoticed.
- **Public buckets:** anyone with the key can read sensitive files.
- **No summary fields:** every consumer must download just to decide whether it cares.
- **Claim checks for tiny payloads:** extra calls with no benefit.
- **Personal data in object keys:** names and phone numbers leak into logs.

---

## 13. Questions Interviewers Ask

The claim check comes up whenever files or large payloads meet a queue.

- **What is a claim check?** Store a large payload elsewhere and send only a reference in the message.
- **Why not raise the broker limit?** Memory and replication and head of line blocking still hurt.
- **What goes in the message?** Key and size and checksum and summary fields.
- **Upload or send first?** Upload first so the object always exists when the message arrives.
- **Who deletes the payload?** Usually a lifecycle rule longer than message retention.
- **How do you secure it?** Encryption and least privilege and short lived signed links.
- **When is it not worth it?** Small payloads that every consumer needs anyway.
- **Which libraries help?** The SQS and SNS extended client libraries and Apache Camel.

> **Golden Rule**
> 
> Let the broker carry tokens and let object storage carry the luggage. Upload first and keep the object longer than any message that points to it.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | Payload in a store and reference in the message |
| Why | Brokers are built for small messages |
| Message fields | Key and size and checksum and summary |
| Partial check | Small fields inline and heavy part stored |
| Store | Object storage by default |
| Order | Upload first then send |
| Orphans | Cleaned by a lifecycle rule |
| Lifecycle | Longer than message retention |
| Security | Encrypt and limit access and sign links |
| Cost | One extra fetch per consumer that needs data |
| Skip it | Small payloads below 100 KB |
| Libraries | SQS and SNS extended clients and Camel |
