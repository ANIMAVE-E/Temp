# Tenant Data Export and Deletion

*Master High Level Design › Multi-Tenancy*

Source: https://algorithmxlr8.io/hld/tenant-data-export-and-deletion

A property CRM company in Nagercoil serves 2,000 real estate agencies across South India. It stores their buyers and sellers and phone numbers and site visit notes. One large agency decided to leave for a rival product. Its owner asked for two things. Give us all our data and then delete it from your systems.

Nobody had planned for that. An engineer wrote scripts by hand and the export took eleven days. It missed the site visit photos and came out as 40 CSV files with internal column names. The agency's lawyer wrote an angry letter. Deletion went worse. The engineer ran a delete on the main tables but left data in Elasticsearch and in S3 and in the analytics warehouse and with the SMS vendor. Three months later the agency's old buyers were still receiving messages.

In the same month a support agent deleted the wrong tenant by mistake. A similar company name was one row above in the admin panel. The team spent a whole night restoring it from a backup.

The company built a proper offboarding flow. A tenant admin can request an export and receive a clear archive in about 90 minutes. After cancellation the tenant stays recoverable for 30 days. A deletion job then removes data from every known store and records proof. Nobody can delete a tenant with one click any more.

![When a customer cancels the system exports all data and shares a link then waits a grace period of 30 days in which the tenant can be restored then deletes from every store and finally issues a certificate while backups expire](../images/tenant-data-export-and-deletion/overview.png)

*Offboarding is a planned flow with several stages*

This topic explains **tenant data export and deletion**. You will learn why these features matter and how to find every copy of the data. You will also learn how to run a large export without hurting other tenants and how to delete safely. Finally you will see how to handle backups and what to do when one person asks for erasure.

---

## 1. Why This Matters

Getting data out is as important as getting it in. Four forces make it a real requirement.

| Force | What It Demands |
|---|---|
| Law | India's DPDP Act 2023 and Europe's GDPR give people rights over their data including erasure |
| Contracts | Business customers require return and deletion of data at the end of a contract |
| Trust | A clear exit path helps buyers choose you in the first place |
| Audits | SOC 2 and ISO 27001 reviewers ask how data is removed |

> 💡 **Think of Vacating a Rented Flat**
> 
> When a tenant leaves a flat the owner returns everything that belongs to the tenant. Boxes in the loft and spare keys and the deposit papers all get handed over.
> 
> The owner then clears the flat properly. Old post stops and the name comes off the door and the society register gets updated. The owner also waits a few days in case the tenant forgot something.
> 
> **A good SaaS exit works the same way. Hand everything back and then clear every trace with a short safety period between the two.**

---

## 2. Kinds of Requests

Several requests look alike but need different handling.

| Request | Scope | Who Asks | Example |
|---|---|---|---|
| Tenant export | All tenant data | Tenant admin | Moving to another vendor |
| Tenant deletion | All tenant data | Tenant admin | End of contract |
| Person export | One person's data | Person through the tenant | A buyer asks for their records |
| Person erasure | One person's data | Person through the tenant | A buyer asks to be removed |
| Retention expiry | Old data | Automatic rule | Leads older than 3 years |

In most SaaS products the tenant is the **data controller** and you are the **data processor**. A person's request goes to the tenant first and your product should give the tenant tools to act on it. The **Data Retention and Lifecycle Policies** topic covers automatic rules.

---

## 3. Know Where the Data Lives

You cannot export or delete what you cannot find. Keep a **data map** that lists every store and how to reach a tenant's data in it.

![A deletion job for tenant 812 reaches the main database and search index and cache and then file storage and the warehouse and email and SMS vendors and finally backups which expire or have their key destroyed](../images/tenant-data-export-and-deletion/stores.png)

*Customer data lives in far more places than the main database*

| Store | Tenant Key | How to Remove |
|---|---|---|
| Main database | tenant_id column | Batched deletes or drop a partition |
| Search index | Filter or separate index | Delete by query or drop the index |
| Cache | Tenant prefix | Version bump and TTL |
| File storage | Tenant prefix | Lifecycle rule or batch delete |
| Warehouse | tenant_id column | Scheduled purge |
| Logs and traces | Tenant label | Short retention |
| Queues and streams | Field in the message | Topic retention expires |
| Third party vendors | Tenant id on their side | Deletion API |
| Backups | Not removable by row | Expiry or crypto shredding |

Make this map part of engineering. A new service that stores tenant data must add itself or the release does not pass review. A small shared interface helps a lot. Each service exposes export and delete actions for one tenant and the job simply calls them all.

---

## 4. Exporting a Tenant

A full export is a large background job that reads a lot of data. It must not slow down the product.

![A tenant admin requests a full export and the API replies 202 Accepted with job id 55 and queues it for a worker that reads a snapshot in small chunks and encrypts the archive then the admin gets an email with a signed link for 7 days](../images/tenant-data-export-and-deletion/export.png)

*An export runs as a background job and ends with a secure link*

### 4.1 Doing It Well

- **Read from a replica:** leave the primary to serve users.
- **Use a consistent snapshot:** all files reflect one moment in time.
- **Page by key:** read in chunks by id and never with a large offset.
- **Limit concurrency:** one export per tenant and a few across the platform. The **Noisy Neighbor Problem** topic explains why.
- **Make it resumable:** a job that fails at 80 percent should not restart from zero.

### 4.2 What to Hand Over

| Choice | Good Practice |
|---|---|
| Format | JSON or CSV with clear field names plus the original files |
| Schema | A readme that explains each file and its links |
| Delivery | Encrypted archive in private storage |
| Access | Signed URL that expires and an audit log entry |
| Who may ask | Tenant owner only and with a fresh login check |

An export is a very attractive target because it holds everything in one file. Treat the request like a password change. Require a second factor and notify all admins. The **Signed URLs and Signed Cookies** topic explains how to share a private file safely.

### 4.3 Regular Exports

Large customers often want a copy on a schedule and not only when they leave. A nightly or weekly export into the customer's own storage bucket gives them comfort. It also reduces support work because they already hold their data. Send only what changed since the last run so that each job stays small. Limit these jobs like any other background work.

---

## 5. Deleting a Tenant Safely

Deletion is the most dangerous button in a SaaS product. Build it to be slow and careful.

### 5.1 Stages

1. **Request:** the owner confirms by typing the tenant name.
2. **Suspend:** logins stop and the tenant is marked offboarding.
3. **Grace period:** data stays for perhaps 30 days and can be restored.
4. **Reminders:** send an email before the final step.
5. **Purge:** the job removes data from each store in the data map.
6. **Verify:** count remaining rows in each store and expect zero.
7. **Record:** keep a small proof that deletion took place.

### 5.2 Guarding Against Mistakes

- **Two person rule:** staff deletions need a second approval.
- **Dry run first:** show how many rows would go in each store.
- **Never accept a blank tenant id:** a missing value must stop the job and never mean all tenants.
- **Block protected tenants:** active paid accounts cannot be purged by a job.
- **Scope the role:** the job connects with rights limited to one tenant.

### 5.3 Restoring During the Grace Period

A restore should be one simple action. Since nothing has been removed yet the system only flips the status back to active and logins work again. Scheduled jobs that were paused start up again. Make sure the purge job checks the status once more just before it runs so that a tenant restored at the last minute is safe.

### 5.4 Deleting From Shared Tables

A single delete of 3 crore rows would hold locks and fill the transaction log for hours. Delete in small batches of perhaps 5,000 rows with a short pause between them. Run at quiet hours. If a table is partitioned by tenant then dropping a partition is nearly instant. In PostgreSQL large deletes also leave dead rows for vacuum to clean. In a dedicated database the job is easier because you just drop it.

---

## 6. Backups

Backups are the hard part. A backup is one large block and you cannot remove one tenant's rows from it.

| Approach | How It Works | Trade Off |
|---|---|---|
| Wait for expiry | Backups age out in 35 or 90 days | Simple but data lingers for a while |
| Crypto shredding | Destroy the tenant's data key | Instant but needs per tenant keys |
| Deletion list | Replay deletions after any restore | Needs careful process |
| Rewrite backups | Restore and clean and save again | Very slow and rarely used |

Most companies state their backup retention in their contract and privacy policy and let backups expire. They also keep a **deletion list**. If a backup is ever restored the list is applied first so that deleted tenants do not come back from the dead. With per tenant keys **crypto shredding** makes the data unreadable at once. The **Tenant Configuration and Encryption** topic explains how.

---

## 7. Erasing One Person

A single buyer may ask a tenant to erase their details. This needs more care than removing a whole tenant because other records depend on that person.

- **Find the person:** search by phone or email across tenant data.
- **Delete or anonymise:** replace name and phone with a neutral value and keep totals correct.
- **Respect legal holds:** tax records such as invoices must be kept for a set number of years.
- **Tell downstream systems:** publish an event so that search and vendors clean up too.
- **Separate identity from activity:** a design with personal data in one place makes erasure far simpler.

Anonymised data must truly be anonymous. Removing a name while keeping a unique address and date of birth may still identify someone. The **Data Masking and PII Protection** topic covers this in detail.

---

## 8. Proof and Records

Customers and auditors will ask you to prove what happened.

- **Audit log:** who asked and who approved and when each step finished.
- **Certificate:** a short statement of what was deleted and when.
- **Minimal record:** keep the tenant id and date and not any personal data.
- **Billing history:** invoices may need to stay for tax reasons so say this clearly.

Test the whole flow regularly. Create a fake tenant and fill every store and delete it and then look for any trace left behind. A deletion path that runs rarely is a path that quietly breaks.

---

## 9. A Worked Example

Here is the Nagercoil system in numbers.

> 💡 **Dry Run**
> 
> - **Large tenant:** 3 crore rows and 80 GB of files.
> - **Export rate:** reading from a replica at about 20 MB a second takes about 67 minutes for the files.
> - **Rows:** 3 crore rows at 20,000 rows a second take about 25 minutes.
> - **Delivery:** an encrypted archive with a link that lasts 7 days.
> - **Grace period:** 30 days. About 1 in 12 cancelled tenants come back during this time.
> - **Delete rate:** 5,000 rows per batch and 2 batches a second is 10,000 rows a second. So 3 crore rows take about 50 minutes.
> - **Lock impact:** each batch holds locks for about 100 ms so other tenants feel nothing.
> - **Verification:** all 9 stores in the data map report zero rows.
> - **Backups:** the key is destroyed so 35 days of backups become unreadable at once.

| Measure | By Hand | Built In Flow |
|---|---|---|
| Export time | Eleven days | About 1.5 hours |
| Missing data | Photos left out | All stores covered |
| Old data left behind | In four systems | Verified as zero |
| Wrong tenant deleted | Possible with one click | Blocked by checks and a grace period |
| Proof for an auditor | None | Certificate and audit log |

---

## 10. Real World Examples

Well known products offer these tools.

| Product | Feature |
|---|---|
| Google Takeout | People can export data from many Google products |
| Slack | Workspace owners can export messages |
| Salesforce | Scheduled data export for an org |
| Google Cloud | Publishes a deletion timeline that includes backups |
| GitHub | Organisation data export and clear account deletion |

---

## 11. Common Mistakes

These mistakes create legal and customer problems.

- **Deleting only the main database:** copies stay in search and files and vendors.
- **Instant permanent delete:** no way back after a mistake.
- **One click for staff:** a similar name leads to disaster.
- **Blank tenant id in a job:** a bug can touch everyone.
- **Large single delete:** locks hurt all tenants.
- **Restoring a backup without a deletion list:** removed data returns.
- **Exports with internal field names:** the customer cannot use them.
- **Long lived export links:** a forwarded email exposes everything.
- **Never testing the flow:** it breaks silently.

---

## 12. Questions Interviewers Ask

These questions come up in SaaS and privacy design rounds.

- **How do you find all of a tenant's data?** A data map with an export and delete interface in each service.
- **How do you run a large export safely?** A background job on a replica with paging and limits.
- **How do you share the export?** An encrypted archive and a short lived signed URL.
- **Why add a grace period?** It protects against mistakes and many customers come back.
- **How do you delete crores of shared rows?** Small batches at quiet hours or dropping a partition.
- **What about backups?** Let them age out or destroy the key and keep a deletion list for restores.
- **How do you erase one person?** Delete or anonymise and respect legal holds and notify other systems.
- **How do you prove deletion?** Verification counts and an audit log and a certificate.

> **Golden Rule**
> 
> Plan the exit on the day you plan the entry. Know every place that holds customer data and make deletion slow and verified and impossible to run by accident.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Drivers | Law and contracts and trust |
| Data map | Every store and how to reach a tenant |
| Export | Background job on a replica |
| Delivery | Encrypted archive and signed link |
| Stages | Suspend then grace then purge then verify |
| Grace period | Often 30 days |
| Shared tables | Small batches or drop a partition |
| Safety | Two person rule and dry run |
| Backups | Expiry or crypto shredding |
| Restores | Apply the deletion list |
| One person | Delete or anonymise with legal holds |
| Proof | Audit log and certificate |
