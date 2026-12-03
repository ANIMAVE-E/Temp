# Audit Logging

*Master High Level Design › Advanced Security*

Source: https://algorithmxlr8.io/hld/audit-logging

A hospital chain in Kottayam keeps electronic records for about 6 lakh patients. One morning a well known local politician complained that details of her treatment had appeared on social media. The hospital had to find out who had opened her record.

The answer was hard to find. The application wrote debug logs mixed with errors and kept them for only 7 days. Some screens did not log views at all. The logs that existed showed a user id but no reason and no patient name. A database admin could also edit any row and leave no trace. After two weeks of searching the hospital still could not say for certain who had seen the record. A regulator asked for proof and the hospital had none.

The hospital built a proper **audit log**. Every view and change of a patient record now writes an event that says who did what to which record and when and from where. Events go to an append only store that nobody can edit. Every event carries the hash of the one before it so tampering would show. Viewing a high profile record raises an alert. The next time a leak was suspected the team found the staff member in 10 minutes.

![An action by a user or service produces an audit event that records who and what and when and where and goes to an append only store with no edits or deletes which feeds search and alerts and an archive kept for years in locked storage](../images/audit-logging/overview.png)

*Audit events flow into a store nobody can change*

This topic explains **audit logging**. You will learn how audit logs differ from normal logs and what to record in each event. You will also learn how to make logs tamper evident and how to store them for years. Finally you will see how to use them for alerts and investigations without leaking sensitive data.

---

## 1. What Is an Audit Log?

An audit log is a trustworthy record of who did what and when in a system. Its job is accountability. It must answer questions such as who opened this record or who changed this price or who granted admin rights to this account.

Normal application logs help engineers debug. Audit logs help security teams and auditors and lawyers. That difference changes almost everything about how they are built.

| Point | Application Logs | Audit Logs |
|---|---|---|
| Purpose | Debugging and operations | Accountability and evidence |
| Readers | Engineers | Security and compliance and legal teams |
| Content | Errors and timings and stack traces | Who and what and when and where |
| Completeness | Sampled or best effort | Every important action |
| Retention | Days or weeks | Years |
| Changes | Often rotated and deleted | Never edited or deleted |

> 💡 **Think of a Bank Locker Register**
> 
> A bank keeps a register at the locker room. Every visit is written down with the locker number and the visitor's name and the time in and out and a signature. Pages are numbered and bound so none can be torn out quietly.
> 
> If a customer later says something went missing the bank can show exactly who opened that locker and when. Nobody can change an old entry without it being obvious.
> 
> **An audit log is that bound register for software. It records every important visit and cannot be quietly rewritten.**

---

## 2. What to Audit

You cannot record everything at audit quality. Focus on actions that matter for security and for the business.

| Category | Examples |
|---|---|
| Authentication | Logins and failed logins and logouts and password resets and MFA changes |
| Access to sensitive data | Viewing patient records or salaries or ID documents |
| Changes to important data | Prices and bank details and payouts and medical notes |
| Permission changes | Granting roles and creating admins and API keys |
| Configuration changes | Feature flags and security settings and integrations |
| Data movement | Exports and bulk downloads and deletions |
| Admin and support actions | Impersonation and manual overrides |

Reads are often forgotten. Many breaches involve someone looking at data they should not see without changing anything. In healthcare and finance recording who viewed a record is as important as recording who edited it.

---

## 3. What Goes Into an Event

A good audit event answers six questions. Who and what and which object and when and where and with what result.

| Field | Example | Why |
|---|---|---|
| Event id | ae-90231 | Unique reference |
| Timestamp | 2026-10-31 22:14:05 UTC | When it happened |
| Actor | staff 88 or service billing | Who did it |
| Actor type | user or service or system | Humans and machines differ |
| Action | patient.record.view | What was done |
| Target | patient 5521 | Which object |
| Tenant | hospital Kottayam main | Which customer in a shared system |
| Source | IP and device and location | Where from |
| Result | success or denied | Whether it worked |
| Reason | ticket 4521 or appointment 77 | Why it was needed |
| Changes | old and new values for edits | What exactly changed |
| Correlation id | req 55a | Links to traces and logs |

### 3.1 Good Practice

- **Use a fixed schema:** the same fields for every event so search is easy.
- **Use named actions:** patient.record.view is clearer than event 17.
- **Record the real person:** when support impersonates a user log both identities.
- **Record denials:** failed attempts often matter more than successes.
- **Use server time in UTC:** never trust the client clock.

---

## 4. Writing Audit Events Reliably

An audit log that misses events is worse than useless because it gives false confidence.

![Staff ask the patient service to open the record of patient 5521 and the service writes an audit event for the view by staff 88 at 22:14 which is stored with the hash of the previous event and then the record is shown and nobody can change this event later](../images/audit-logging/write.png)

*The event is written before the record is shown*

### 4.1 Not Losing Events

| Approach | How It Works | Trade Off |
|---|---|---|
| Write in the same transaction | Data change and audit row commit together | Strong but ties audit to the main database |
| Transactional outbox | Save the event with the data and ship it later | Reliable and decoupled |
| Write before acting | Refuse the action if the audit write fails | Safest for sensitive reads |
| Fire and forget | Send the event asynchronously with no check | Fast but events can be lost |

For sensitive reads such as viewing a patient record many systems refuse to show data if the audit write fails. For changes the outbox from the **Database per Service** topic gives reliability without slowing the request.

### 4.2 Database Level Capture

Application events capture meaning. Database triggers or change data capture catch every change even from scripts and admin tools. Use both. Database audit features such as pgAudit for PostgreSQL record what admins run directly on the database. The **Change Data Capture** topic covers this approach.

---

## 5. Making Logs Tamper Evident

An attacker who breaks in will try to delete their tracks. An insider may try to hide what they did. The log must make tampering visible.

### 5.1 Append Only Storage

- **Separate store:** audit logs live away from the main application database.
- **Write only rights:** services can add events but never change or remove them.
- **Locked storage:** S3 Object Lock or similar write once storage keeps copies safe for a set period.
- **Separate account:** logs go to a cloud account that application admins cannot reach.

### 5.2 Hash Chains

Each event stores a hash of the previous event along with its own content. Changing or deleting one event breaks every hash after it. A daily root hash saved elsewhere lets anyone verify the chain later.

![Event 1001 has hash a91f and event 1002 stores prev a91f with hash 3c7d and event 1003 stores prev 3c7d with hash e48b and a daily root hash is stored separately](../images/audit-logging/chain.png)

*Each event links to the one before so edits show*

This is the same idea used in Git commits and blockchains. AWS CloudTrail offers log file integrity validation built on it. The **Immutable Storage** topic goes deeper into write once storage.

---

## 6. Storing Logs for Years

Regulations often require long retention. RBI rules for payment data and healthcare rules commonly ask for several years. Audit logs also grow large.

| Tier | Age | Storage | Use |
|---|---|---|---|
| Hot | Last 90 days | Search engine or column store | Fast search and alerts |
| Warm | Up to 1 year | Compressed files in object storage | Investigations |
| Cold | Several years | Archive class with object lock | Legal and audit requests |

Write audit logs in a column format such as Parquet in the warm and cold tiers. Query engines such as Athena or ClickHouse can still search them when needed. The **Storage Tiering** and **Data Retention and Lifecycle Policies** topics explain tier choices.

---

## 7. Using Audit Logs

A log nobody reads protects nobody. Put it to work.

### 7.1 Alerts

- A staff member views a record flagged as high profile.
- One account views far more records than usual in an hour.
- Admin rights are granted outside office hours.
- Many failed logins are followed by a success.
- A bulk export of customer data starts.

### 7.2 Investigations and Reviews

Investigators search by actor or target or time. They ask questions such as everything staff 88 did last week or everyone who touched patient 5521. Regular reviews also help. Managers can confirm every month that recent access by their team looks right.

### 7.3 Linking With Other Signals

Audit events become far more useful next to other data. A correlation id links an audit event to the traces and application logs of the same request. HR data shows whether the actor still works in that team. Shift rosters show whether a nurse was on duty when a record was opened. Security tools called SIEM systems such as Splunk or Elastic Security collect all of these in one place and run rules across them. The **Correlation IDs** and **Log Aggregation** topics explain how the pieces connect.

### 7.4 Showing Users Their Own History

Many products show customers an audit trail of their own account. GitHub and Google Workspace and Slack offer audit logs to organisation admins. Showing a patient who viewed their record builds trust and deters snooping. The **Tenant-Level Monitoring** topic explains why customers value this view.

---

## 8. Keeping Sensitive Data Out

Audit logs record actions on sensitive data. They must not become a second copy of that data.

- **Record references:** store patient 5521 and not the diagnosis.
- **Mask changes:** for a bank account edit store the last four digits.
- **Never log secrets:** passwords and tokens and full card numbers stay out.
- **Limit who can read:** audit access itself is audited.
- **Plan for deletion requests:** keep identity fields separate so they can be pseudonymised when the law allows.

Privacy laws and audit rules can pull in different directions. A person may ask to be forgotten while a regulator requires records to be kept. Legal teams decide the balance and the design should make both possible. The **Data Masking and PII Protection** topic covers masking techniques.

---

## 9. A Worked Example

Here is the Kottayam hospital system in numbers.

> 💡 **Dry Run**
> 
> - **Volume:** about 4,000 staff open about 3 lakh records a day and make about 1 lakh changes.
> - **Events:** with logins and other actions about 5 lakh audit events a day.
> - **Size:** about 1 KB each is about 500 MB a day or about 180 GB a year raw.
> - **Compressed:** about 10 times smaller in Parquet so about 18 GB a year.
> - **Retention:** 90 days hot in OpenSearch and 7 years in S3 with Object Lock.
> - **Cost:** about ₹25,000 a month for the hot tier and a few hundred rupees for the archive.
> - **Write path:** the audit write adds about 3 ms to opening a record.
> - **Alert:** opening a flagged record pages the privacy officer within a minute.
> - **Investigation:** who opened patient 5521 in the last month returns in about 2 seconds.

| Measure | Debug Logs Only | Audit Logging |
|---|---|---|
| Record views logged | Some screens | Every screen |
| Retention | 7 days | 7 years |
| Can admins edit logs | Yes | No |
| Time to find who viewed a record | Two weeks and unsure | About 10 minutes |
| Proof for a regulator | None | Verifiable chain |

---

## 10. Real World Examples

Audit logging is built into many platforms.

| Platform | Audit Feature |
|---|---|
| AWS CloudTrail | Records API calls with integrity validation |
| Google Cloud Audit Logs | Admin activity and data access logs |
| GitHub | Organisation audit log of member and repository actions |
| Salesforce Shield | Field audit trail kept for up to 10 years |
| PostgreSQL pgAudit | Detailed logging of database statements |

---

## 11. Common Mistakes

These mistakes make audit logs useless when they are needed.

- **Mixing audit events with debug logs:** they get rotated away.
- **Not logging reads:** snooping goes unrecorded.
- **Missing the real actor:** impersonation hides who acted.
- **Logs that admins can edit:** evidence can be erased.
- **Short retention:** investigations start after the logs are gone.
- **Sensitive data in events:** the log becomes a breach target.
- **Fire and forget writes:** events vanish under load.
- **No alerts:** problems are found months later.

---

## 12. Questions Interviewers Ask

These questions come up in security and compliance focused designs.

- **What is an audit log?** A trustworthy record of who did what and when.
- **How is it different from application logs?** It is complete and kept for years and never edited.
- **What should an event contain?** Actor and action and target and time and source and result.
- **How do you make it tamper evident?** Append only storage and hash chains and a separate account.
- **How do you avoid losing events?** Write in the same transaction or use an outbox.
- **Should reads be audited?** Yes for sensitive data such as health and finance records.
- **How do you store logs for years cheaply?** Tier them into compressed object storage with locks.
- **How do you keep audit logs from leaking data?** Store references and mask values and restrict access.

> **Golden Rule**
> 
> Record every important action as if it will be read in court one day. Make it complete and make it impossible to change quietly.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Purpose | Accountability and evidence |
| Six questions | Who what which when where result |
| Audit reads | Especially for sensitive data |
| Real actor | Log both during impersonation |
| Reliable writes | Transaction or outbox |
| Append only | No edits or deletes |
| Hash chain | Each event links to the previous |
| Separate account | Out of reach of app admins |
| Retention | Hot then warm then cold for years |
| Alerts | Unusual access and admin changes |
| Privacy | References and masking |
| Access | Reading audit logs is audited too |
