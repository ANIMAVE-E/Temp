# Data Retention and Lifecycle Policies

*Master High Level Design › Storage Systems*

Source: https://algorithmxlr8.io/hld/data-retention-and-lifecycle

An online coaching platform in Kota has collected student data since 2018. It holds names and phone numbers and marks and fee receipts and scanned identity documents for verification. Nobody ever deleted anything. Data from students who finished their exams five years ago still sat next to data from students enrolled today.

Then a misconfigured storage bucket exposed the scanned documents. The leak affected 400,000 students and most of them had left the platform years earlier. The company had no reason to still hold their documents. Each of those files was pure risk with no business value.

Keeping data forever had felt safe. It turned out to be the most dangerous choice of all.

![Data is created and used actively then kept in cheaper storage until retention is over and no legal hold applies at which point it is deleted everywhere](../images/data-retention-and-lifecycle/overview.png)

*Every piece of data should have a planned end*

This topic explains **data retention** and **lifecycle policies**. You will learn how to decide how long to keep different kinds of data and how storage rules and database TTLs enforce it. You will also learn why deletion is hard in real systems and how backups and legal holds and crypto shredding fit in.

---

## 1. What Is Data Retention?

A **retention policy** says how long each kind of data must be kept and what happens when that time ends. A **lifecycle policy** is the automation that carries it out. It moves data to cheaper storage as it ages and deletes it when its retention ends.

Retention has two edges. Some data must be kept for a minimum time because a law or contract says so. Most data should be deleted once it is no longer needed for the purpose behind its collection. A good policy respects both.

> 💡 **Think of a Doctor's Clinic**
> 
> A clinic keeps patient prescriptions for the years the medical council requires. It keeps appointment reminders only until the visit is over. It shreds the photocopy of an ID card as soon as the patient is registered.
> 
> Keeping every slip forever would fill the clinic with paper and turn any break in into a disaster. Shredding prescriptions too early would break the rules.
> 
> **A retention policy is that clinic's rulebook. Every document has a reason to exist and a date to leave.**

---

## 2. Why Retention Matters

Retention affects legal risk and cost and security at the same time.

- **Legal minimums:** tax and company laws require some records to be kept for years.
- **Privacy limits:** privacy laws expect personal data to be deleted once its purpose is served.
- **Breach impact:** data you no longer hold cannot leak. Old data often makes up most of a breach.
- **Cost:** storage and backups and indexes all grow with data that nobody uses.
- **Legal discovery:** in a dispute everything you hold may have to be searched and produced.

---

## 3. Building a Retention Policy

A retention policy starts with an inventory. For every category of data answer a few questions.

1. What data is it and where does it live?
2. Why was it collected and what is it used for?
3. Is there a law or contract that sets a minimum period?
4. When does it stop being useful for its purpose?
5. How will it be deleted or anonymised when the time comes?
6. Who owns this decision?

The answers become a retention schedule. Here is the one the Kota platform wrote after the breach.

| Data | Retention | Reason | Action at the End |
|---|---|---|---|
| Identity document scans | 30 days after verification | Needed only to verify identity | Delete the files and keep a verified flag |
| Fee invoices | 8 years | Company and tax record rules | Delete |
| Marks and test history | While the account is active plus 2 years | Students ask for old results | Delete or anonymise for statistics |
| Inactive accounts | 3 years after last login | No ongoing purpose | Warn by email then delete |
| Application logs | 180 days | Security and incident response | Delete |
| Marketing consent records | As long as messages are sent plus proof period | Prove consent was given | Delete |

Laws differ by country and change over time. In India the Companies Act requires books of account to be kept for eight years and GST rules require tax records for about six years. CERT-In directions from 2022 require many organisations to keep system logs for 180 days. The Digital Personal Data Protection Act of 2023 expects personal data to be erased once its purpose is served or consent is withdrawn unless a law requires keeping it. Always confirm current rules with legal advisers.

---

## 4. Lifecycle Rules in Object Storage

Object stores can enforce retention without any code. A lifecycle rule matches objects by prefix or tag and applies actions as they age.

| Action | What It Does | Example |
|---|---|---|
| Transition | Move objects to a cheaper storage class after some days | Invoices move to an archive class after 1 year |
| Expiration | Delete objects after some days | Identity scans deleted 30 days after upload |
| Noncurrent version expiration | Delete old versions in versioned buckets | Old versions removed after 30 days |
| Abort incomplete uploads | Clean up multipart uploads that never finished | Abort after 7 days |

Two details catch teams out. In a versioned bucket an expiration only adds a delete marker and the old version stays until a noncurrent version rule removes it. Incomplete multipart uploads are invisible in normal listings yet are billed until aborted. The **Storage Tiering** topic covers the transition side in depth.

---

## 5. TTLs in Databases

Many databases can expire rows or keys automatically with a time to live.

| Database | How TTL Works | Detail to Know |
|---|---|---|
| Redis | EXPIRE sets a lifetime on a key | Keys vanish at expiry and memory is freed |
| DynamoDB | A timestamp attribute marks when an item may be deleted | Deletion happens in the background usually within a few days so queries should filter expired items |
| MongoDB | A TTL index on a date field | A background task removes expired documents about once a minute |
| Cassandra | A TTL on each write | Expired data becomes tombstones that are removed after a grace period of 10 days by default |
| PostgreSQL and MySQL | No built in TTL | A scheduled job deletes old rows in batches or drops old partitions |

TTL deletion is not instant in most systems. If expired data must never be shown add a filter on the expiry time in queries. For relational databases partitioning by time and dropping whole partitions is far cheaper than deleting millions of rows as the **Data Archiving** topic explains.

---

## 6. Deletion Is Hard

Deleting a row from the main database is the easy part. Real systems copy data into many places.

![A request to delete student 4512 goes to a deletion service that removes data from the main database and search index and caches and analytics warehouse and uploaded files and SMS and email vendors](../images/data-retention-and-lifecycle/fan-out.png)

*A deletion must reach every copy of the data*

- **Replicas** follow the primary so they are usually handled automatically.
- **Search indexes and caches** hold copies that must be removed or expired.
- **Analytics warehouses and data lakes** often hold raw copies that nobody remembers.
- **Logs** may contain personal details inside request bodies.
- **Object storage** holds uploaded files linked from database rows.
- **Third parties** such as SMS and email and payment vendors hold their own copies.
- **Backups** cannot be edited at all. Section 7 covers them.

A reliable approach is a deletion service. Each system that stores personal data registers a handler. A deletion request creates a job that calls every handler and records the result. Failed steps are retried and the job is marked complete only when every handler confirms. The record itself keeps only an ID and a timestamp as proof that deletion happened.

---

## 7. Backups and Crypto Shredding

Backups are designed to be unchangeable. That makes them excellent for recovery and awkward for deletion.

![Backups holding student data cannot be edited so data lingers until they expire while encrypting each student's data with its own key lets the key be deleted so every copy in every backup becomes unreadable](../images/data-retention-and-lifecycle/shred.png)

*Crypto shredding deletes data by destroying its key*

### 7.1 Short Backup Retention

The simplest approach is to keep backups only as long as needed for recovery such as 35 days. Deleted data then disappears from backups within that window. Many regulators accept this if the policy is documented and restored backups have deletions reapplied before use.

### 7.2 Crypto Shredding

A stronger approach encrypts each person's sensitive data with a key unique to that person. The keys live in a separate key management service. To delete a person the system destroys their key. Every copy of their encrypted data in databases and backups and logs becomes unreadable at once. The bytes still exist but nobody can ever decrypt them.

Crypto shredding needs planning from the start. Every write of sensitive fields must use the per person key and the key service itself must be backed up carefully without keeping deleted keys.

---

## 8. Designing for Deletion From Day One

Deletion is far easier when the system is built for it.

- **Tag everything with an owner:** every row and file and event should carry the user ID it belongs to so a deletion job can find it.
- **Tag the category:** a label such as identity document or invoice lets lifecycle rules apply the right retention.
- **Reference instead of copying:** store a user ID in other tables rather than copying the name and phone number.
- **Keep personal data in few places:** fewer stores mean fewer deletion handlers and fewer places to leak.
- **Redact at the door:** strip phone numbers and tokens from logs when they are written rather than cleaning them later.

Analytics deserves special care. Event pipelines often copy raw records into a warehouse for years. Replace direct identifiers with a pseudonymous ID at ingestion and keep the mapping in one protected table. Deleting a user then means deleting one mapping row and their raw events.

---

## 9. Legal Holds

Sometimes deletion must stop. A lawsuit or a tax inquiry or a regulator's investigation can require keeping data that would normally be deleted.

- **A legal hold overrides retention:** data under hold must not be deleted even if its period has ended.
- **Holds must reach automation:** lifecycle rules and TTLs and deletion jobs must skip held data.
- **Storage support:** S3 Object Lock has a legal hold flag that blocks deletion of an object until it is removed.
- **Release properly:** when the matter ends the hold is lifted and normal retention resumes.

The **Immutable Storage** topic covers Object Lock and write once storage in more detail.

---

## 10. Anonymise Instead of Delete

Sometimes the business needs statistics after personal data must go. Anonymisation keeps the useful numbers without the person.

- **Aggregate:** keep counts such as 1,240 students cleared the exam in 2021 and drop the individual rows.
- **Remove identifiers:** drop names and phone numbers and exact birth dates and replace precise locations with a city.
- **Beware pseudonymisation:** replacing a name with an ID is not anonymisation if the ID can be linked back.
- **Watch small groups:** a table showing the only student from a small town can still identify that person.

---

## 11. Auditing Retention

A policy is only real if someone checks that systems follow it.

- **Oldest object reports:** list the oldest item in every bucket and table and compare it with the policy.
- **Alerts on violations:** raise an alert when identity scans older than 30 days are found.
- **Deletion proofs:** sample completed deletion jobs and search every store for the user ID.
- **Data map reviews:** new features often add new stores. Review the inventory every quarter.

---

## 12. A Worked Example

The Kota platform has 2.5 million student accounts. Of these 1.8 million have not logged in for more than three years. Each account has on average 2 MB of uploaded documents and photos.

> 💡 **Dry Run**
> 
> - **Identity scans:** 2.5 million scans of about 1 MB each. A lifecycle rule now deletes each scan 30 days after verification. About 2.5 TB of the most sensitive files disappear.
> - **Inactive accounts:** 1.8 million accounts get a warning email. Those who do not log in within 30 days are deleted through the deletion service.
> - **Uploaded files:** 1.8 million × 2 MB is about 3.6 TB removed from object storage.
> - **Invoices:** kept for 8 years as the law requires but moved to an archive class after one year.
> - **Logs:** a 180 day expiration rule replaces logs that were kept forever.
> - **Backups:** backup retention is set to 35 days so deleted accounts leave backups within five weeks.
> - **Breach exposure:** a repeat of the original leak would now expose only scans from the last 30 days instead of five years.

| Measure | Before the Policy | After the Policy |
|---|---|---|
| Identity scans held | About 2.5 million | Only the last 30 days |
| Accounts with personal data | 2.5 million | About 0.7 million active |
| Log retention | Forever | 180 days |
| Time for a deletion to leave backups | Never | 35 days |

---

## 13. Common Mistakes

Retention failures are usually silent until an audit or a breach.

- **Keeping everything forever:** every old record adds breach risk and cost.
- **Deleting only from the main database:** copies remain in search and analytics and logs and vendors.
- **Forgetting versioned buckets:** expired objects keep old versions forever.
- **Trusting TTLs to be instant:** expired items can appear in queries for hours or days.
- **Backups kept for years without a plan:** deleted data lives on in every old backup.
- **Ignoring legal holds in automation:** data needed for a case gets deleted by a lifecycle rule.
- **Policies only on paper:** a schedule that no system enforces is not a policy.

---

## 14. Questions Interviewers Ask

Retention questions come up in designs that store personal data such as social apps and fintech and health. These answers cover the usual follow ups.

- **How do you decide how long to keep data?** Combine legal minimums with the purpose the data serves and delete once both allow it.
- **How do you enforce retention in storage?** Lifecycle rules for objects and TTLs or partition drops for databases.
- **How do you delete a user completely?** A deletion service that reaches every store and vendor and records proof.
- **What about backups?** Keep backup retention short or use crypto shredding with a key per user.
- **What is a legal hold?** A flag that stops deletion of data needed for a legal matter until it is released.
- **Can you keep statistics after deletion?** Yes if they are truly anonymised and cannot identify anyone.

> **Golden Rule**
> 
> Give every kind of data a reason to exist and a date to leave. Enforce both with automation that reaches every copy including backups and vendors.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Retention policy | How long every data category is kept |
| Lifecycle policy | Automation that moves and deletes data |
| Two edges | Legal minimums and privacy maximums |
| Inventory | What and where and why and how long and who owns it |
| Object rules | Transition and expiration and old versions and incomplete uploads |
| Database TTL | Redis and DynamoDB and MongoDB and Cassandra with delays |
| Deletion | A service that reaches every copy |
| Backups | Short retention or crypto shredding |
| Legal hold | Overrides deletion until released |
| Anonymise | Keep aggregates and drop identifiers |
