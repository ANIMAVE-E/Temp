# Immutable Storage

*Master High Level Design › Storage Systems*

Source: https://algorithmxlr8.io/hld/immutable-storage

A cooperative bank in Thrissur runs its core banking system in its own data centre. It backs up every night to a storage server and copies the backups to a cloud bucket. The IT team feels safe because there are always several copies.

One Sunday night ransomware spreads through the network. The attackers had been inside for three weeks and had stolen an administrator password. Before encrypting the servers they logged into the backup server and the cloud console and deleted every backup they could find. On Monday morning the bank has encrypted servers and no clean copy to restore from.

The backups were many. They were also deletable by anyone with the right password and the attackers had that password.

![An attacker with a stolen admin key tries to delete last night's backup and shorten its lock and overwrite it but the bucket with Object Lock denies each attempt so every locked backup survives](../images/immutable-storage/overview.png)

*Immutable storage refuses deletes even from administrators*

This topic explains **immutable storage**. You will learn write once storage and how S3 Object Lock and similar features work and how hash chains make tampering visible. You will also learn how immutability protects backups from ransomware and where it conflicts with deletion rules.

---

## 1. What Is Immutable Storage?

Immutable storage keeps data in a state where it cannot be changed or deleted for a set period. The usual term is **WORM** which stands for write once read many. You can write a record and read it as often as you like but nobody can alter or remove it until its retention time ends.

The important part is who enforces it. Application rules can be bypassed by anyone with database access. True immutable storage is enforced by the storage system itself so even an administrator with full rights cannot delete locked data early.

> 💡 **Think of a Registered Sale Deed**
> 
> When a property is sold the sale deed is registered at the sub registrar's office. A copy is stamped and filed in the government's records.
> 
> The buyer and seller keep their own copies but those can be lost or altered. The registered copy cannot be quietly changed by either party. If someone later claims different terms the registered record settles it.
> 
> **Immutable storage is that registry. Once written the record stays exactly as it was no matter who wants it changed.**

---

## 2. Why It Matters

Immutability protects against threats that ordinary copies cannot.

- **Ransomware:** attackers now delete or encrypt backups before demanding payment. Locked backups survive.
- **Insider threats:** a rogue employee cannot erase evidence of fraud.
- **Mistakes:** a script with a wrong path cannot wipe years of records.
- **Regulation:** financial and healthcare rules often require records that cannot be altered. In the United States broker dealers must keep certain records in a non rewriteable form under SEC rule 17a-4.
- **Audit trust:** logs that cannot be edited can be relied on during an investigation.

---

## 3. Forms of Immutability

Immutability comes in a few different shapes.

| Form | How It Works | Example |
|---|---|---|
| Storage enforced WORM | The storage service refuses deletes and overwrites until a retention date | S3 Object Lock and Azure immutable blobs and Google Cloud bucket lock |
| Append only systems | New data is only ever added at the end | Kafka topics and event stores and accounting ledgers |
| Tamper evident chains | Each record includes a hash of the previous one so edits are detectable | Audit logs and certificate transparency logs and blockchains |
| Offline copies | Media physically disconnected from any network | Tapes in a vault and disks in a safe |

These are complementary. Append only systems prevent changes by design. Hash chains prove whether changes happened. Storage enforced WORM and offline copies stop deletion even by someone with full access.

---

## 4. S3 Object Lock in Depth

Amazon S3 Object Lock is a widely used example of storage enforced WORM. Azure and Google Cloud offer similar features.

1. Object Lock requires versioning on the bucket. Overwrites create new versions and locked versions stay.
2. Each object version can carry a retain until date. Before that date the version cannot be deleted or overwritten.
3. A bucket can have a default retention so every new object is locked automatically for a set number of days.
4. A legal hold can be placed on any version. It has no end date and blocks deletion until someone removes it.

### 4.1 Governance and Compliance Modes

| Mode | Who Can Delete Early | Use For |
|---|---|---|
| Governance | Users with a special bypass permission | Testing and internal protection where admins may need an escape |
| Compliance | Nobody including the root account | Regulated records and ransomware proof backups |
| Legal hold | Anyone allowed to remove the hold | Data needed for a legal matter with no fixed end date |

In compliance mode the retain until date can be extended but never shortened. That is exactly what makes it safe against stolen credentials. It also means a mistake is permanent until the date passes. Teams usually try settings in governance mode before switching to compliance mode.

A few more details matter in practice. Object Lock can now be turned on for existing buckets as well as new ones. A delete request on a locked object only adds a delete marker and the locked version stays readable. Lifecycle rules cannot remove a locked version before its date. Locks apply per version so each nightly backup can carry its own retain until date.

### 4.2 Other Clouds

Azure Blob Storage supports time based retention policies and legal holds and a policy can be locked so it cannot be removed. Google Cloud Storage supports retention policies on buckets and Bucket Lock makes the policy permanent so it cannot be reduced or removed.

---

## 5. Immutable Backups Against Ransomware

Backups are the last line of defence against ransomware. Attackers know this and go after them first.

![The extended backup rule means 3 copies of the data on 2 kinds of media with 1 copy in another location and 1 more copy that is immutable or offline and 0 errors when restores are tested](../images/immutable-storage/rule.png)

*The extended backup rule*

- **Lock backups for longer than attackers wait:** attackers often stay hidden for weeks. A 7 day lock is not enough if they spent 21 days preparing.
- **Separate credentials:** keep the backup account in a different cloud account with its own admins and multi factor authentication.
- **Limit delete permissions:** the backup job needs to write and nobody needs routine delete access.
- **Test restores:** an immutable backup that cannot be restored is useless. Run restore drills regularly.
- **Keep one copy offline:** tape or a disconnected copy protects even against cloud account compromise.

### 5.1 Recovering After an Attack

Locked backups make recovery possible. A clear plan makes it fast.

1. Isolate infected systems so the attacker cannot reach the restore environment.
2. Work out when the attacker first got in and pick a backup taken before that moment.
3. Restore into a clean environment built from scratch rather than onto infected servers.
4. Rotate every password and key the attacker may have seen before reconnecting anything.
5. Replay transaction logs from the clean backup point where they are trustworthy.

This is why lock periods must comfortably exceed the time attackers stay hidden. The clean restore point is often weeks old.

---

## 6. Tamper Evident Logs

Sometimes data must stay readable and writable by the system while any change to history must be detectable. Hash chains provide exactly that.

![Four ledger entries each store the hash of the previous entry and when someone edits entry 2 its hash changes so entry 3's previous hash no longer matches and tampering is detected](../images/immutable-storage/hash-chain.png)

*A hash chain makes edits to history visible*

1. Each new record stores the hash of the previous record along with its own data.
2. The record's own hash covers its data and that previous hash.
3. Changing any old record changes its hash. The next record's stored previous hash no longer matches.
4. To hide the edit an attacker would need to rewrite every later record and every copy of the latest hash held elsewhere.

Publishing the latest hash somewhere independent makes the chain much stronger. A bank can write the day's final hash to a separate WORM bucket or send it to an auditor. Certificate transparency logs use Merkle trees in the same spirit so anyone can check that a certificate log was never rewritten. The **Content Addressable Storage** topic explains Merkle trees.

---

## 7. Append Only Logs and Ledger Databases

Several systems are immutable by design even without storage locks.

| System | How It Stays Immutable | Limit |
|---|---|---|
| Kafka topics | Records are only appended and never edited in place | Admins can still delete topics and retention removes old segments |
| SQL Server ledger tables | Every change is recorded with cryptographic digests that can be verified later | Protects history inside the database and not against deleting the whole database |
| immudb | An open source database that keeps every change and offers proofs of integrity | A separate system to run |
| Event stores | Every state change is stored as a new event | Depends on permissions to stop deletes |

These give tamper evidence and a full history. For protection against someone with full admin rights combine them with WORM storage. A common design streams the ledger or the audit log into a locked bucket every few minutes.

---

## 8. Immutability in Application Design

Applications can embrace immutability even without special storage.

- **Corrections as new entries:** accounting never erases a wrong entry. It adds a reversing entry and a new correct one so the full story stays visible.
- **Event sourcing:** store every change as an event and build current state from the events. The **Event Sourcing** topic covers this pattern.
- **Versioned objects:** write a new version instead of overwriting so every past version can be read.
- **Audit tables:** insert only tables that record who changed what with database permissions that forbid updates and deletes.

---

## 9. Costs and Conflicts

Immutability is powerful and unforgiving.

- **Mistakes stay:** upload the wrong 50 TB with a seven year compliance lock and you pay for 50 TB for seven years.
- **Storage grows:** nothing can be cleaned up early so capacity planning must include the full retention period.
- **Conflict with erasure rights:** privacy laws may require deleting personal data. Keep personal data out of long WORM locks where possible or encrypt it with per person keys so destroying the key makes it unreadable as the **Data Retention and Lifecycle Policies** topic explains.
- **Operational friction:** routine cleanups and migrations must wait for locks to expire.

Choose retention periods deliberately. Backups usually need weeks to a few months. Regulated records need whatever the rule requires and no more.

| Data | Typical Lock Period |
|---|---|
| Backups for ransomware recovery | 30 to 90 days |
| Security and audit logs | 1 to 7 years depending on policy |
| Regulated financial records | Whatever the regulator requires |
| Data under a legal hold | Until the matter is closed |

---

## 10. Watching Over Immutable Storage

Locks are only useful if they stay configured and backups keep arriving.

- **Check settings regularly:** confirm the default retention and mode on every backup bucket have not drifted.
- **Alert on refused deletes:** a burst of denied delete attempts on locked objects often signals an attacker.
- **Alert on missing backups:** a lock protects nothing if the nightly job silently stopped a week ago.
- **Track restore drills:** record when the last successful restore test ran and how long it took.

---

## 11. A Worked Example

The Thrissur bank rebuilds its backup design after the incident. Its core banking database is 4 TB and nightly backups are incremental after a weekly full backup.

> 💡 **Dry Run**
> 
> - **Backup bucket:** a new cloud account just for backups with Object Lock in compliance mode and a default retention of 45 days.
> - **Why 45 days:** the attackers stayed hidden for 21 days. A 45 day lock leaves room for slow detection plus a safety margin.
> - **Storage needed:** 7 weekly full backups of 4 TB is 28 TB plus about 45 nightly incrementals of 100 GB which is 4.5 TB. Total is about 33 TB held under lock.
> - **Credentials:** the backup job can only write. No human account in the main environment can reach the backup account.
> - **Offline copy:** one full backup a month goes to tape stored at a branch in another city.
> - **Audit log:** every transaction log entry carries a hash of the previous entry and the day's final hash is written to a separate locked bucket.
> - **Repeat attack:** stolen admin credentials from the main environment cannot reach the backup account. Even with backup account credentials deletes and lock changes are refused.

| Threat | Old Design | New Design |
|---|---|---|
| Attacker deletes backups | All backups lost | Refused by compliance mode |
| Attacker overwrites backups | Backups replaced | New versions only and locked versions stay |
| Insider edits old transactions | Hard to detect | Hash chain breaks and alerts |
| Whole cloud account compromised | No clean copy | Monthly tape copy offline |

---

## 12. Common Mistakes

Immutable storage fails when the details are wrong.

- **Governance mode for ransomware protection:** stolen admin credentials may include bypass rights.
- **Locks shorter than attacker dwell time:** backups expire before the attack is noticed.
- **Same account and same admins:** one stolen login reaches both production and backups.
- **Never testing restores:** locked backups that do not restore give false comfort.
- **Locking personal data for years:** deletion requests become impossible to honour.
- **Compliance mode on day one:** a wrong setting cannot be undone until the date passes.
- **Hash chains with the latest hash stored only locally:** an attacker can rewrite the whole chain.

---

## 13. Questions Interviewers Ask

Immutable storage comes up in designs for backups and audit logs and financial ledgers. These answers cover the usual follow ups.

- **What is WORM storage?** Write once read many storage where data cannot be changed or deleted until its retention ends.
- **Governance or compliance mode?** Governance allows special users to override. Compliance allows nobody so it suits ransomware protection and regulated records.
- **How do you protect backups from ransomware?** Immutable locks longer than attacker dwell time in a separate account plus an offline copy and tested restores.
- **How do you make a log tamper evident?** Chain records by hash and publish the latest hash somewhere independent.
- **What is a legal hold?** An open ended lock that blocks deletion until it is removed.
- **What are the downsides?** Mistakes are permanent and storage keeps growing and it can conflict with deletion rights.

> **Golden Rule**
> 
> Make the most important copies impossible to change and keep them away from everyday credentials. Choose lock periods on purpose because nobody can undo them early.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Immutable storage | Cannot be changed or deleted until retention ends |
| WORM | Data written once and then only read |
| Enforced by | The storage system and not the application |
| Object Lock | Versioning plus retain until dates |
| Governance mode | Special users can bypass |
| Compliance mode | Nobody can delete or shorten |
| Legal hold | Open ended lock until removed |
| Backups | Extended backup rule and locks longer than dwell time |
| Hash chain | Each record holds the previous hash |
| Downsides | Permanent mistakes and growth and erasure conflicts |
