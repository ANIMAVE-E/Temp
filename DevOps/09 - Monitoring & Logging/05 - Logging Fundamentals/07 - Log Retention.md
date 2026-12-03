# Log Retention

*Monitoring & Logging › Logging Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-log-retention

Viraj was a platform engineer at a digital lending company in Pune. Twelve microservices sent about 120 GB of logs a day into an Amazon OpenSearch Service domain. When the domain was set up, nobody set a retention policy, because there was a launch to ship. Eleven months later the cluster held about 80 TB including replicas, and the storage part of the AWS bill had crept up to roughly ₹9 lakh a month.

Then on a Tuesday afternoon the data nodes crossed 95% disk. OpenSearch did what it is designed to do at that point: it blocked writes to protect itself. For 47 minutes no new logs arrived while a loan disbursal bug was live. In a panic, someone deleted the oldest six months of indices by hand. A week later the security team asked for login logs from five months earlier for an internal investigation. They were gone.

Viraj had two problems at once: too much data that nobody needed, and missing data that somebody did. Both came from the same root cause. The company had never decided how long each kind of log should live.

![Map of this topic. A black header node, Log Retention, points to six parts in two columns. What retention is: how long and where. Policies in tools: ISM, CloudWatch and S3. Storage tiers: hot, warm and archive. Viraj's cluster: 80 TB down to 5 TB. Choosing the numbers: who needs which log. Interview questions: what they really ask.](../images/monitoring-logging-log-retention/1796026343835-696657058.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Retention Actually Is

> 💡 **In one line**
> 
> Log retention is a written, automated rule that says how long each kind of log is kept, in which storage tier, and when it is finally deleted.

Retention answers three questions for every log stream. **How long** must it exist at all? **Where** does it live during that time, fast and searchable or cheap and slow? And **what happens at the end**, deletion or a locked archive?

It is different from log rotation, which you met earlier. Rotation stops one file on one server from growing forever. Retention is the company wide decision about how many days, months or years of logs you keep in the central store and the archive behind it.

> Keeping everything forever is not a retention policy. It is a bill and a risk that grows every day.

---

## 2. Why Retention Matters: Cost, Safety and the Law

- **Cost:** searchable log storage is expensive. With one replica, every GB is stored twice on fast disks, and the cluster needs headroom on top of that.
- **Stability:** a full cluster stops accepting logs exactly when you need them, as Viraj saw during the 47 minute gap.
- **Investigations:** security incidents are often found weeks or months later, so some logs must outlive the debugging window.
- **Regulation:** in India, the CERT-In directions of April 2022 ask covered organisations to keep logs of their ICT systems for a rolling 180 days within Indian jurisdiction. Sector regulators and contracts can ask for more.
- **Privacy:** logs often contain phone numbers, IP addresses and user IDs. Keeping personal data longer than you need it adds risk under privacy laws like India's DPDP Act.

So retention is not "delete old stuff to save money". It is a balance: long enough for security and the law, short enough for cost and privacy.

---

## 3. Storage Tiers: Hot, Warm, Archive, Delete

Not every day of logs needs the same speed. Most searches look at the last few days. Older logs are read rarely, so they can sit on cheaper storage.

![Log lifecycle in two rows. First row from left to right: new log lines, 120 GB a day. Hot tier, highlighted in yellow, for days 0 to 7 on SSD with a replica. Warm tier for days 7 to 30 with no replica. Second row: S3 archive, compressed, for days 30 to 90. Deep Archive for days 90 to 400. Finally deleted, in black, by rule and not by panic.](../images/monitoring-logging-log-retention/1796026345574-343466147.png)

*Logs get cheaper and slower as they age, then leave by rule.*

| Tier | Typical age | Where it lives | Search speed | Relative cost |
|---|---|---|---|---|
| Hot | 0 to 7 days | OpenSearch or Elasticsearch data nodes on SSD, with replicas | Milliseconds to seconds | Highest |
| Warm | 7 to 30 days | Same cluster, fewer or no replicas, or UltraWarm on Amazon OpenSearch Service | Seconds | Medium |
| Archive | 30 days to a year | Compressed files in S3 Standard IA or Glacier classes | Minutes to hours, after a restore | Low |
| Deep Archive | Months to years | S3 Glacier Deep Archive | Up to about 12 hours to restore | Lowest |
| Delete | End of life | Nowhere | None | Zero |

> **Note**
> 
> Dropping the replica in the warm tier halves its disk use. The trade off is that losing a node can lose that data, which is acceptable only if the same logs are also archived in S3.

---

## 4. Choosing the Numbers

Viraj stopped asking "how many days?" and started asking "who needs this log, and for how long?".

![Decision diagram. A black node at the top asks who needs this log and for how long. It splits into three. Engineers debugging need 3 to 30 days searchable. The security team, highlighted in yellow, needs 180 days or more. Auditors and regulators need what the rule says, kept locked. All three lead to a black node: one written policy applied by automation.](../images/monitoring-logging-log-retention/1796026346716-282261094.png)

*Each audience sets its own window. The policy writes them all down.*

| Log type | Searchable (hot plus warm) | Archive | Why |
|---|---|---|---|
| Debug level app logs | 3 days | None | Only useful while a bug is fresh |
| Info and error app logs | 30 days | Optional | Covers most incident reviews |
| nginx and load balancer access logs | 30 days | Up to 400 days | Security investigations and the CERT-In 180 day rule |
| Authentication and admin audit logs | 90 days | 1 year or more, locked | Fraud and insider investigations |
| Payment and loan records | Not a log problem | As compliance decides | Belongs in a database, not only in logs |

These numbers are Viraj's company's choices, not universal rules. Your compliance or legal team owns the minimums. Engineering owns everything else.

---

## 5. OpenSearch: Index State Management

In OpenSearch, retention is done by the Index State Management plugin, or ISM. A policy is a small state machine: each index starts in one state and moves on when a condition such as age is met. Elasticsearch has the same idea under the name Index Lifecycle Management, or ILM, with phases instead of states. Viraj's app log policy looked like this.

```json
{
  "policy": {
    "description": "App logs: 7 days hot, warm until 30 days, then delete",
    "default_state": "hot",
    "states": [
      {
        "name": "hot",
        "actions": [],
        "transitions": [{ "state_name": "warm", "conditions": { "min_index_age": "7d" } }]
      },
      {
        "name": "warm",
        "actions": [
          { "replica_count": { "number_of_replicas": 0 } },
          { "force_merge": { "max_num_segments": 1 } }
        ],
        "transitions": [{ "state_name": "delete", "conditions": { "min_index_age": "30d" } }]
      },
      {
        "name": "delete",
        "actions": [{ "delete": {} }],
        "transitions": []
      }
    ],
    "ism_template": [{ "index_patterns": ["app-logs-*"], "priority": 100 }]
  }
}
```

*ism.json: hot for 7 days, then drop the replica and merge segments, then delete at 30 days. ism_template attaches the policy to every new app-logs-* index automatically.*

```bash
curl -s -u "$OS_USER:$OS_PASS" -H 'Content-Type: application/json' \
  -X PUT "https://logs.internal:9200/_plugins/_ism/policies/app-logs-retention" \
  -d @ism.json
curl -s -u "$OS_USER:$OS_PASS" "https://logs.internal:9200/_cat/indices/app-logs-*?v&s=index&h=index,rep,docs.count,store.size"
```

*Create the policy, then list indices with replica count and size. ism_template only applies to indices created after the policy exists; attach older ones once with the _plugins/_ism/add API.*

A few days after the policy is in place, the index list on Viraj's cluster looked like this. Your sizes will differ.

```plaintext
index               rep docs.count store.size
app-logs-2026.11.01   0  402118811    117.6gb
app-logs-2026.11.02   0  398004127    116.4gb
...
app-logs-2026.11.23   0  411550032    118.9gb
app-logs-2026.11.24   1  409871226    238.1gb
...
app-logs-2026.11.30   1  171230445     99.7gb
```

Indices older than 7 days show `rep 0` and about half the size. Today's index is still filling up. Nothing older than 30 days exists any more, and that is the point.

---

## 6. CloudWatch Logs, S3 Archives and Loki

#### CloudWatch Logs

New CloudWatch log groups default to **Never expire**. That one default quietly costs many teams money. First find groups with no retention, then set one.

```bash
aws logs describe-log-groups --query 'logGroups[?!retentionInDays].logGroupName' --output text
aws logs put-retention-policy --log-group-name /ecs/orders --retention-in-days 30
```

```plaintext
/aws/lambda/kyc-check	/ecs/notifications	/ecs/orders	/ecs/payments
```

*Output of the first command: four log groups that keep logs forever.*

Retention days must be one of the allowed values such as 1, 3, 7, 14, 30, 90, 180, 365 or longer steps up to 10 years.

#### S3 archive with a lifecycle rule

For the long tail, Viraj shipped compressed access logs to S3 and let a lifecycle rule move and expire them.

```json
{
  "Rules": [
    {
      "ID": "archive-access-logs",
      "Filter": { "Prefix": "access-logs/" },
      "Status": "Enabled",
      "Transitions": [
        { "Days": 30, "StorageClass": "STANDARD_IA" },
        { "Days": 90, "StorageClass": "DEEP_ARCHIVE" }
      ],
      "Expiration": { "Days": 400 }
    }
  ]
}
```

*lifecycle.json: Standard IA after 30 days, Glacier Deep Archive after 90, deleted after 400.*

```bash
aws s3api put-bucket-lifecycle-configuration --bucket app-logs-archive-prod --lifecycle-configuration file://lifecycle.json
```

For audit logs that must not be changed or deleted early, add S3 Object Lock in compliance mode. Then not even an admin can delete them before the retain date.

#### Grafana Loki

```yaml
compactor:
  working_directory: /loki/compactor
  retention_enabled: true
  delete_request_store: s3

limits_config:
  retention_period: 744h
  retention_stream:
    - selector: '{level="debug"}'
      priority: 1
      period: 72h
```

*Loki keeps 31 days by default here, but debug streams only 3 days. The compactor does the actual deleting, so retention_enabled must be true.*

---

## 7. Viraj's Cluster, Fixed Properly

Here is how Viraj rolled out retention over two weeks without losing anything that mattered.

1. **Inventory:** list every index pattern and log group with its daily volume and owner.
2. **Agree the numbers:** a one page table, signed off by security and compliance, like the one in section 4.
3. **Archive first:** start shipping access and audit logs to S3 before deleting anything from the cluster.
4. **Apply policies:** ISM for app logs, lifecycle rules for S3, retention on every CloudWatch log group.
5. **Attach old indices:** add existing indices to the policy so the backlog drains on schedule, not by hand.
6. **Alert:** page at 75% cluster disk, well before the 95% flood stage that blocks writes.

> 💡 **What changed**
> 
> Ingestion stayed at 120 GB a day. The cluster shrank from about 80 TB to under 5 TB, because only 7 days carry replicas and nothing searchable is older than 30 days. Storage cost fell to roughly ₹1.5 lakh a month. When security asked for old login logs again, Viraj restored them from S3 in a few hours instead of saying they were gone.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving CloudWatch groups on Never expire | Cost grows every month with no limit | Set retention on every group and check for new ones |
| One retention period for all logs | Debug noise kept for a year, audit logs dropped at 30 days | Set retention per log type |
| Deleting indices by hand in an emergency | Security and compliance data vanish with the noise | Automate deletes through ISM or ILM |
| Removing replicas without an archive | A node failure loses those days for good | Archive to S3 before dropping replicas |
| Forgetting old indices after adding a policy | ism_template only catches new indices | Attach existing indices once with the add API |
| Never testing a restore | The archive exists but nobody can read it in time | Restore one old day every quarter |

---

## 9. Common Myths

**✅ Pros**

- Reality: most searches touch the last few days, so a short hot window costs little in practice.
- Reality: archived logs in S3 can be restored and searched again when an investigation needs them.
- Reality: retention is a joint decision; compliance sets the floor and engineering sets the rest.
- Reality: keeping personal data longer than needed is a risk, not a safety net.

**❌ Cons**

- Myth: engineers will miss old logs if the searchable window is short.
- Myth: once logs leave the cluster they are lost forever.
- Myth: the DevOps team alone should decide how long logs are kept.
- Myth: keeping everything forever is the safest choice.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is log retention? | How long, which tier, what happens at the end, set per log type and automated |
| How do you implement it in OpenSearch? | ISM policy with states and min_index_age, ism_template, attaching old indices |
| How would you cut logging cost by half? | Shorter hot window, no warm replicas, archive to S3, drop debug logs early |
| What sets the minimum retention? | Security needs, CERT-In 180 days in India, sector rules and contracts |
| What happens when an OpenSearch cluster fills up? | Flood stage watermark blocks writes; alert well before it |

#### A weak answer and a strong one

> We keep logs for 30 days and then delete them to save space.

> We set retention per log type. Debug logs live 3 days, app logs 30 days searchable, access and audit logs go to S3 with a lifecycle rule for 400 days because security and the CERT-In 180 day rule need them. ISM drops replicas after 7 days and deletes at 30. That took our cluster from 80 TB to under 5 TB, and we test a restore every quarter.

The strong answer shows tiers, the reasons behind each number, the tool, and a measurable result.

---

## 11. Try This Today

All of this works on the AWS free tier or on your laptop, in about 30 minutes.

- **CloudWatch audit:** in a free tier account, run the `describe-log-groups` query from section 6 and set 7 day retention on any group it lists.
- **S3 lifecycle:** create a test bucket, apply the lifecycle JSON with shorter numbers, and read it back with `aws s3api get-bucket-lifecycle-configuration`.
- **OpenSearch locally:** run the official OpenSearch container, create the ISM policy with `min_index_age` set to `1m` and watch a test index move through states with `GET _plugins/_ism/explain/app-logs-*`.
- **Write your table:** list five log types from your own project and choose a searchable window and an archive window for each.

---

## 12. Key Takeaways

- Retention says how long each log type lives, in which tier, and how it ends.
- Hot, warm, archive and delete tiers keep recent logs fast and old logs cheap.
- Security and the law set minimums; cost and privacy set maximums.
- Use ISM or ILM, CloudWatch retention, S3 lifecycle rules and Loki's compactor instead of manual deletes.
- Archive before you delete, and test restores so the archive is real.
- Next up is **Elasticsearch / OpenSearch**, which opens the ELK module by showing how these engines store, index and search all those logs.
