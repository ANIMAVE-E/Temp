# Bucket Lock

*Google Cloud › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-bucket-lock

Imagine an auditor asks your company to prove that seven years of financial records have never been altered or deleted since the day they were written. A normal bucket with normal IAM permissions cannot truly prove that even if nobody really touched the data.

Bucket lock makes a retention policy permanently unchangeable and enforced by the platform itself rather than by trust. Once locked not even a project owner can delete that data early or shorten the retention period.

This topic covers how bucket lock and retention policies work why locking is irreversible by design and when a compliance requirement truly calls for this level of enforcement.

![Once a bucket is locked any attempt to delete data before its retention period ends gets rejected directly by the platform rather than relying on trust](../images/gcp-bucket-lock/1786812012227-215859774.png)

*Once a bucket is locked any attempt to delete data before its retention period ends gets rejected directly by the platform rather than relying on trust*

---

## 1. Core Concepts

A handful of core ideas explain how bucket lock turns a retention policy into a real enforceable guarantee.

### 1.1 A retention policy sets a minimum age before deletion

A retention policy defines a minimum number of days an object must exist before it can be deleted or overwritten which by itself is just a normal configurable setting like any other.

### 1.2 Locking is what makes the policy truly permanent

Locking a bucket's retention policy makes it permanently unchangeable meaning nobody including a project owner can shorten the retention period or remove the policy ever again.

### 1.3 Why locking is deliberately irreversible

The entire value of bucket lock as a compliance tool comes from its irreversibility since a lock that could be undone would provide no stronger guarantee than an unlocked policy relying on trust alone.

### 1.4 A locked bucket can still be deleted once truly empty

Bucket lock prevents deleting individual objects before their retention period ends but the bucket itself can still be deleted once every object inside has naturally aged past its own retention requirement.

### 1.5 Object holds versus a bucket level retention policy

An object hold covered in an earlier topic protects one specific object indefinitely until manually released while a bucket level retention policy applies a fixed minimum age uniformly to every object in that bucket.

### 1.6 An unlocked retention policy still has real value

An unlocked retention policy still blocks accidental early deletion during normal operation and can be adjusted or removed later making it a sensible starting point before a team commits to permanently locking it.

### 1.7 How retention applies when versioning is also enabled

When versioning is enabled alongside a retention policy each individual object generation must satisfy the retention period independently before it can be permanently purged.

### 1.8 How this compares to similar features elsewhere

Bucket lock's write once read many model mirrors similar compliance retention features offered by other major cloud storage providers giving a team a familiar concept if they have worked with those systems before.

### 1.9 Why there is no partial or gradual locking option

Locking applies to the bucket's entire retention policy as a single all or nothing action rather than allowing a team to lock only part of the configuration which keeps the guarantee simple and unambiguous.

| Mechanism | Scope |
|---|---|
| Retention policy | Applies a minimum age to every object in a bucket |
| Bucket lock | Makes that retention policy permanently unchangeable |
| Object hold | Protects one specific object until manually released |

---

## 2. How It Works

Setting up a locked bucket for a real compliance requirement follows a careful deliberate process.

> 💡 **Setting up a locked bucket for compliance**
> 
> Confirm the exact retention period a real regulation or policy requires.Create the bucket and set a retention policy matching that exact period.Test the policy thoroughly on a non locked bucket first to confirm behavior.Lock the bucket only once fully confident the retention period is correct.Document the decision and the regulation driving it for future reference.

### 2.1 Why testing before locking matters so much

Since locking cannot be undone thoroughly testing the retention period on an unlocked bucket first is the only real safety net a team has before committing to a truly permanent decision.

### 2.2 Involving legal or compliance before locking

Given the permanence of the action looping in a legal or compliance stakeholder to confirm the exact retention period matches the real regulation avoids locking in a number that turns out to be wrong later.

### 2.3 A staged approach starting unlocked before locking

Running with an unlocked retention policy for a probationary period before finally locking it lets a team catch any real issue with the chosen period while it is still possible to adjust.

---

## 3. Architecture

Bucket lock commonly pairs with versioning and audit logging to build a complete tamper evident compliance architecture.

![Combining versioning with a locked retention policy builds a tamper evident compliance record that no single identity can quietly alter](../images/gcp-bucket-lock/1786812012874-951168995.png)

*Combining versioning with a locked retention policy builds a tamper evident compliance record that no single identity can quietly alter*

### 3.1 A typical regulated industry compliance architecture

Financial and healthcare companies commonly combine bucket lock versioning and audit logging together into one architecture giving them concrete technical evidence to satisfy a regulator's retention requirements.

### 3.2 Using separate buckets for different retention periods

A company with data under several different regulatory retention periods typically uses a separate locked bucket per retention length rather than trying to force one bucket to serve multiple conflicting requirements.

### 3.3 Building a true write once architecture

Combining bucket lock with versioning and uniform bucket level access creates a real write once read many architecture where data can be added but never truly altered or removed before its required retention ends.

### 3.4 Structuring buckets to produce clean audit evidence

Organizing locked buckets by year or record type makes it far easier to produce clean scoped audit evidence when a regulator asks for records from a specific period rather than searching through one giant undifferentiated bucket.

### 3.5 Baking compliance defaults into a landing zone

A company handling regulated data across many projects can bake standard bucket lock templates into their landing zone so every new regulated workload starts with the correct retention configuration automatically.

---

## 4. Key Features

- Enforced directly by the platform rather than relying on IAM permissions alone
- Cannot be bypassed even by a project owner or organization administrator
- Works seamlessly alongside versioning for a complete tamper evident record
- The bucket itself remains deletable once every object naturally ages out

### 4.1 A retention effective time confirming when lock took hold

Cloud Storage records the exact moment a retention policy was locked giving concrete verifiable proof of exactly when the permanent guarantee began applying.

### 4.2 Per object retention independent of the bucket policy

Beyond a bucket wide policy an individual object can carry its own longer retention period letting a team protect a specific sensitive record beyond what the bucket's general policy already requires.

### 4.3 Full read access remains completely unaffected

A locked bucket only restricts deletion and overwriting so reading data remains exactly as fast and unrestricted as any other bucket which matters for a workload needing regular access to its own retained records.

---

## 5. Hands-on / CLI

Setting a retention policy and locking a bucket from the CLI follows a short deliberate set of commands.

### 5.1 Setting a retention policy on a bucket

```bash
# Sets a retention policy requiring objects to exist for at least seven years
gcloud storage buckets update gs://financial-records \
  --retention-period=2555d
```

### 5.2 Reviewing the retention policy before locking

```bash
# Shows the current retention policy configuration for review
gcloud storage buckets describe gs://financial-records --format="value(retentionPolicy)"
```

### 5.3 Locking the bucket permanently

```bash
# Permanently locks the retention policy with no way to undo this action
gcloud storage buckets update gs://financial-records --lock-retention-period
```

### 5.4 Confirming an early delete gets rejected

```bash
# Attempting to delete an object before its retention period ends is rejected
gcloud storage rm gs://financial-records/2024-report.pdf
# Error: object retention has not been satisfied
```

### 5.5 Checking whether a bucket's retention policy is locked

```bash
# Shows whether the retention policy on a bucket is currently locked
gcloud storage buckets describe gs://financial-records --format="value(retentionPolicy.isLocked)"
```

### 5.6 Setting a longer retention on one specific object

```bash
# Sets an object specific retention period longer than the bucket default
gcloud storage objects update gs://financial-records/critical-audit.pdf \
  --retain-until=2035-01-01T00:00:00Z
```

---

## 6. IAM & Security

Bucket lock exists specifically as a security control stronger than IAM alone since it removes even a fully privileged identity's ability to delete data early.

### 6.1 Why this protects against more than an external attacker

Bucket lock protects against an insider threat or an honest mistake by a fully privileged administrator too since the enforcement comes from the platform itself rather than depending on that person's access being correctly scoped.

### 6.2 Requiring real approval before ever locking a bucket

Given how permanent locking is a team should require a documented approval step from someone who truly understands the underlying regulatory requirement before that irreversible action is taken.

### 6.4 Combining retention policy with legal holds

A record can be protected by both a locked retention policy and a separate legal hold at once with the object staying protected until both requirements are satisfied giving overlapping layers of real protection.

- Require a formal review before locking any bucket since the action cannot be undone
- Restrict who can even set a retention policy to a small trusted compliance focused group

### 6.3 Every retention policy change is recorded

Cloud Audit Logs record every change to a bucket's retention policy including the moment it gets locked giving a clear record showing exactly who made that irreversible decision and when.

---

## 7. Networking

Bucket lock has no networking dimension since it operates purely as a data retention enforcement mechanism.

### 7.1 Why this topic has no real networking angle

Reading or writing to a locked bucket uses the exact same network path as any other bucket so bucket lock introduces no new networking consideration at all.

### 7.2 Pairing with VPC Service Controls for a stronger boundary

A locked bucket combined with a VPC Service Controls perimeter covered in an earlier topic protects both against data being deleted early and against data being exfiltrated outside an approved boundary.

---

## 8. Scaling & Availability

Bucket lock scales automatically across any number of objects with the same enforcement applying consistently regardless of bucket size.

### 8.1 Combining bucket lock with cross region replication

A locked bucket can also use dual or multi region placement covered in the previous topic giving a team both permanent tamper protection and resilience against a full regional outage at the same time.

### 8.2 Applying consistent locking policy across many projects

A large company managing compliance across many projects benefits from a standardized template for locked buckets ensuring every project handles regulated data with the same consistent retention approach.

### 8.3 Bucket lock does not affect availability guarantees

Locking a retention policy has no bearing on a bucket's underlying availability which continues to depend entirely on its location type covered in the previous topic rather than anything related to retention.

---

## 9. Pricing & Cost Optimization

Bucket lock itself adds no direct cost beyond the normal storage cost of the retained data though a long retention period naturally means paying for that storage the whole time.

### 9.1 Combining bucket lock with a colder storage class

Since retained data is rarely accessed pairing bucket lock with Archive or Coldline covered in earlier topics keeps the mandatory long term storage cost as low as possible while still meeting the retention requirement.

### 9.2 Budgeting for a truly long mandatory retention period

A seven or ten year retention requirement represents a real long term cost commitment worth budgeting for explicitly rather than treating it as an afterthought at the time a bucket first gets locked.

---

## 10. Monitoring & Troubleshooting

Debugging an unexpected deletion failure on a locked bucket almost always means the retention period truly has not yet elapsed rather than a real bug.

### 10.1 Debugging a rejected delete on a locked bucket

A delete rejected on a locked bucket is working exactly as intended so the real troubleshooting step is confirming the object's retention period against the current date rather than looking for a configuration problem.

- Confirm the object's real age against the retention period before assuming a bug
- Keep a clear internal record of exactly which buckets are locked and why

> **Common beginner mistake**
> 
> Locking a bucket before fully testing and confirming the retention period is correct is a common mistake since there is truly no way to undo a lock once applied.

### 10.2 Periodically verifying compliance with real regulations

Reviewing locked bucket configurations against current regulatory requirements on a recurring schedule confirms a retention period set years ago still truly matches what the law requires today.

---

## 11. Real-World Use Cases

Financial institutions under regulations requiring seven years of unaltered transaction records use bucket lock to give regulators concrete technical proof of compliance rather than relying on policy alone.

Healthcare companies retaining patient records under a legal minimum retention period use locked buckets to guarantee that data cannot be deleted early even by mistake.

Legal teams preserving litigation hold documents use bucket lock combined with object holds to create an unimpeachable record that could withstand scrutiny in court.

Government agencies retaining public records under freedom of information laws use locked buckets to guarantee those records stay available and unaltered for the full period the law requires.

Insurance companies retaining claims records under state mandated retention periods use bucket lock to demonstrate compliance during a regulatory examination without depending entirely on internal process discipline.

---

## 12. Common Mistakes

A few mistakes repeat often when teams consider bucket lock.

- Locking a bucket before fully confirming the retention period is truly correct
- Using bucket lock for data that never really needed this level of permanent enforcement
- Forgetting that the bucket itself can still be deleted once every object naturally ages out
- Never documenting the specific regulation or policy that justified locking a bucket
- Skipping a legal or compliance review before taking such a permanent irreversible action

Bucket lock exists for the narrow but real case where a retention guarantee needs to be truly unbreakable and its irreversibility is exactly what makes it valuable for that specific purpose.

The next topic on signed URLs shifts focus entirely from permanent retention to temporary controlled access covering how to share private content safely for a short window.
