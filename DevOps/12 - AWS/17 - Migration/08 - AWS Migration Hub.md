# AWS Migration Hub

*AWS › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aws-migration-hub

Ishaan was a cloud engineer at an IT services company in Pune. The team had a big contract: move 140 virtual machines of a logistics client from a rented data centre in Chennai to AWS in Mumbai before the data centre lease ended in six months. The lease cost the client about ₹18 lakh a month, so every month of delay was real money.

The tools were fine. Application Migration Service was replicating servers, Database Migration Service was moving four Oracle and MySQL databases, and a few file shares were being copied with rsync. The problem was the Monday status call. Ishaan kept a spreadsheet with six tabs, updated by hand from three consoles. One Monday the client's CFO asked a simple question: "Are we 60% done?" The spreadsheet said 71 servers were migrated. The Application Migration Service console said 58 had been cut over. The call ran for 90 minutes and nobody could give a straight answer.

That evening Ishaan's manager asked for one view that everybody trusted, updated by the tools themselves. That view is what AWS Migration Hub is for.

![Map of this topic. A black header node, AWS Migration Hub, points to six parts. One tracking view, all tools on one screen. Home region, where tracking data lives. Discovery and grouping, servers into apps. Tool progress from MGN, DMS and custom streams. Ishaan's 140 servers, Chennai to Mumbai. And interview questions, what they ask.](../images/aws-aws-migration-hub/1796023715110-942555376.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS Migration Hub Actually Is

> 💡 **In one line**
> 
> AWS Migration Hub is a free tracking service that collects discovery data about your source servers, lets you group them into applications, and shows the migration status reported by tools like Application Migration Service and Database Migration Service in one place.

Migration Hub does not copy a single byte. It is a **coordination and reporting layer**. The real work is done by migration tools, and each tool sends status updates to Migration Hub. Migration Hub joins those updates to the servers you discovered and rolls them up per application.

There is no charge for Migration Hub itself. You pay for the tools that do the moving, such as replication servers for Application Migration Service or the replication instance for DMS.

> **Note**
> 
> AWS has been moving new migration planning work towards **AWS Transform**, and some Migration Hub features are no longer open to accounts that have not used them before. Accounts that already use Migration Hub keep access. If you start a fresh project, check what your account can enable in the console before you plan around it. The concepts in this lesson, discovery, grouping and central tracking, apply whichever console you end up using.

---

## 2. Where It Fits in a Migration

A real migration uses several tools at once. Migration Hub sits above them.

| Piece | What it does | How it relates to Migration Hub |
|---|---|---|
| Application Discovery Service | Collects server specs, utilisation, processes and network connections | Stores discovery data in your Migration Hub home region |
| Application Migration Service (MGN) | Replicates and launches servers on EC2 (rehost) | Reports replication and cutover status automatically |
| Database Migration Service (DMS) | Moves and replicates databases | Reports task progress once you allow the integration |
| Custom progress stream | Your own scripts, rsync, vendor tools | You push status with the mgh API |
| Migration Hub | Groups servers into applications and shows status | The single dashboard everyone reads |

The idea from the earlier topics in this module, picking a strategy per application using the 6 Rs, fits naturally here. Each application in Migration Hub can follow a different path: one is rehosted with MGN, another only needs its database moved with DMS, and a third is retired and never moves.

---

## 3. How the Pieces Connect

![Architecture of Migration Hub. Three discovery sources sit in the top row: the Discovery Agent on each server, the Agentless Collector that reads vCenter, and a CSV import from a CMDB export. They feed discovery data, highlighted in yellow, holding servers, specs and connections. Discovery data is grouped into applications, servers grouped by business app, also yellow. Applications are migrated by three tools in a row: MGN, Application Migration Service, which rehosts servers, DMS, Database Migration Service, which moves databases, and a custom stream for your scripts. All three report to the Migration Hub dashboard in black, which shows status per application.](../images/aws-aws-migration-hub/1796023715977-289962811.png)

*Discovery builds the inventory, grouping gives it business meaning, and the tools report progress back.*

- **Discovery Agent:** a small agent you install on Linux or Windows servers. It collects CPU, memory, running processes and inbound and outbound network connections. Best when you need dependency data.
- **Agentless Collector:** a virtual appliance you deploy in VMware. It reads VM inventory and utilisation from vCenter without touching each guest. Quick for large VMware estates.
- **CSV import:** upload a file built from your CMDB or an existing inventory. Fastest start, but only as good as the data in it.
- **Home region:** the one AWS Region where Migration Hub stores discovery and tracking data for your account. Your servers can still migrate to any Region.

---

## 4. Set the Home Region and Load Your Servers

Before anything else, the account needs a home region. You choose it once from the list the console offers. It only decides where the tracking data lives, so Ishaan's team could keep tracking data there and still launch every migrated server in Mumbai.

```bash
aws migrationhub-config get-home-region --region us-west-2
```

*Shows the home region already set for this account. If none is set, choose one in the Migration Hub console settings.*

```plaintext
{
    "HomeRegion": "us-west-2"
}
```

#### Import an inventory from a CSV file

The client had a CMDB export, so Ishaan started with an import. Migration Hub provides a template; here are a few of its columns.

```plaintext
ExternalId,HostName,IPAddress,OS.Name,OS.Version,CPU.NumberOfCores,RAM.TotalSizeInMB
chn-vm-001,ord-api-01,10.20.1.11,Red Hat Enterprise Linux,8.6,4,16384
chn-vm-002,ord-api-02,10.20.1.12,Red Hat Enterprise Linux,8.6,4,16384
chn-vm-003,ord-db-01,10.20.2.21,Oracle Linux,7.9,16,131072
```

*servers.csv, a cut down version of the 140 row file.*

```bash
aws s3 cp servers.csv s3://ishaan-migration-imports/servers.csv
aws discovery start-import-task \
  --name chennai-dc-inventory \
  --import-url s3://ishaan-migration-imports/servers.csv \
  --region us-west-2
aws discovery describe-import-tasks --region us-west-2 \
  --query 'tasks[0].[name,status,serverImportSuccess,serverImportFailure]' --output text
```

*Upload the file, start the import in the home region, then check how many rows made it.*

```plaintext
chennai-dc-inventory	IMPORT_COMPLETE_WITH_ERRORS	138	2
```

Two rows failed. The error file the import produces showed both had a blank IP address. Ishaan fixed them in the CMDB and imported again. A failed row is quiet, so always read the counts.

#### Check the agents on servers that need dependency data

The CSV gave the inventory, but nobody knew which servers talked to which. For the 30 most tangled servers, the team installed the Discovery Agent and started data collection.

```bash
aws discovery describe-agents --region us-west-2 \
  --query 'agentsInfo[].[hostName,health,version]' --output text
```

*Lists each agent with its host and health. An agent must be healthy before its data is useful.*

```plaintext
ord-api-01	HEALTHY	2.0.2232.0
ord-api-02	HEALTHY	2.0.2232.0
ord-mq-01	UNHEALTHY	2.0.2232.0
```

The unhealthy agent on `ord-mq-01` could not reach AWS on port 443 because of a proxy rule. After a firewall change it turned healthy. Two weeks of collected connections later, the network view showed that the order API also called an old reporting server nobody had listed. That server was added to the plan before cutover, not after an outage.

---

## 5. Group Servers into Applications

Leadership does not think in servers. They think in applications: order tracking, billing, driver app. Grouping is where Migration Hub becomes useful to them.

```bash
aws discovery create-application --name order-tracking \
  --description "Order API, MQ and Oracle DB" --region us-west-2
aws discovery list-configurations --configuration-type SERVER --region us-west-2 \
  --filters name=server.hostName,values=ord-,condition=CONTAINS \
  --query 'configurations[].["server.configurationId","server.hostName"]' --output text
```

*Create the application, then find the server IDs whose host names contain ord-.*

```plaintext
{
    "configurationId": "d-application-0b7c91e2f4a36d5c8"
}
d-server-01a2b3c4d5e6f7a8b	ord-api-01
d-server-0c9d8e7f6a5b4c3d2	ord-api-02
d-server-04f1c2a9b7e35d18a	ord-nfs-01
d-server-0e1f2a3b4c5d6e7f8	ord-db-01
```

```bash
aws discovery associate-configuration-items-to-application --region us-west-2 \
  --application-configuration-id d-application-0b7c91e2f4a36d5c8 \
  --configuration-ids d-server-01a2b3c4d5e6f7a8b d-server-0c9d8e7f6a5b4c3d2 \
    d-server-04f1c2a9b7e35d18a d-server-0e1f2a3b4c5d6e7f8
```

*Attach the four servers to the order-tracking application.*

Ishaan's team ended up with 14 applications. Each server belonged to exactly one, which forced the useful argument of who owns which box before the move, not during it.

---

## 6. Track Progress from Every Tool

![Flow of a status update. Top row: a tool works, copying data. The tool reports status and percent. The task is linked to a discovered server, highlighted in yellow. Bottom row: the application status, also yellow, rolls up from its servers. Then the dashboard in black shows status per application: not started, in progress or completed.](../images/aws-aws-migration-hub/1796023716925-735654476.png)

*Tools report tasks, tasks map to servers, servers roll up to applications.*

Application Migration Service reports to Migration Hub on its own. DMS reports once you allow the integration. Anything else, like the rsync jobs for file shares, can use a **progress update stream**, which is simply a named channel for your own status messages.

```bash
#!/usr/bin/env bash
set -euo pipefail

STREAM="rsync-file-shares"
TASK="ord-nfs-01-reports-share"
SERVER_ID="d-server-04f1c2a9b7e35d18a"
NOW="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

aws mgh create-progress-update-stream --progress-update-stream-name "$STREAM"

aws mgh import-migration-task \
  --progress-update-stream "$STREAM" \
  --migration-task-name "$TASK"

aws mgh associate-discovered-resource \
  --progress-update-stream "$STREAM" \
  --migration-task-name "$TASK" \
  --discovered-resource ConfigurationId="$SERVER_ID"

aws mgh notify-migration-task-state \
  --progress-update-stream "$STREAM" \
  --migration-task-name "$TASK" \
  --task Status=IN_PROGRESS,StatusDetail="1.2 TB of 2 TB copied",ProgressPercent=60 \
  --update-date-time "$NOW" \
  --next-update-seconds 3600
```

*A custom stream for the rsync copy of the reports share. The status is linked to the discovered server ord-nfs-01.*

Run the last command again from cron or from the copy script after each chunk. If no update arrives within `--next-update-seconds`, the task shows as stale, which is a useful alarm in itself.

```bash
aws mgh list-migration-tasks --region us-west-2 \
  --query 'MigrationTaskSummaryList[].[MigrationTaskName,Status,ProgressPercent]' --output text
aws mgh list-application-states --region us-west-2 \
  --query 'ApplicationStateList[].[ApplicationId,ApplicationStatus]' --output text
```

*Read task progress and application status from the command line, handy for a weekly report.*

```plaintext
ord-nfs-01-reports-share	IN_PROGRESS	60
ord-api-01	COMPLETED	100
ord-api-02	COMPLETED	100
d-application-0b7c91e2f4a36d5c8	IN_PROGRESS
d-application-05e4d3c2b1a0f9e8d	COMPLETED
d-application-0a9b8c7d6e5f4a3b2	NOT_STARTED
```

*Sample output from Ishaan's account; your IDs and numbers will differ.*

You can also set an application's status by hand with `aws mgh notify-application-state --application-id ID --status COMPLETED`. Use it when the application is truly done, for example after the old servers are switched off, so "completed" means the same thing for every team.

---

## 7. Ishaan's Migration, Replayed Properly

Here is how the next four months went once Migration Hub was in place.

1. **Home region set** once in the console, with every team told where the tracking data lives.
2. **Inventory imported** from the CMDB: 140 servers, two bad rows fixed on the second try.
3. **Agents installed** on 30 tightly coupled servers for two weeks to capture network connections.
4. **Fourteen applications created**, each with an owner and a 6 Rs decision. Six servers were retired.
5. **Tools connected:** MGN reported servers, DMS reported the four databases, a custom stream reported rsync jobs.
6. **Done defined clearly:** an application was marked completed only after cutover and a week of stable running.

> 💡 **What changed**
> 
> The Monday call shrank from 90 minutes to 20. When the CFO asked about progress, Ishaan shared one screen: 9 of 14 applications completed, 4 in progress, 1 not started. Nobody argued about the number because no human typed it. The Chennai lease ended on time.

---

## 8. Common Myths

**✅ Pros**

- Reality: Migration Hub only tracks; MGN, DMS and other tools do the copying.
- Reality: Migration Hub itself is free; you pay for the tools and resources they use.
- Reality: the home region stores tracking data only; servers can move to any Region.
- Reality: a CSV import gets you started in an hour; agents add dependency detail later.

**❌ Cons**

- Myth: Migration Hub migrates servers for you.
- Myth: a central dashboard must cost extra per server.
- Myth: migrated servers must live in the home region.
- Myth: you must install agents on every server before you can begin.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping the home region decision | Discovery data and tracking end up split or blocked | Set the home region first and tell every team |
| Tracking servers but never grouping them | Leadership sees 140 rows and no answer | Group servers into applications with an owner each |
| Trusting the import without reading counts | Missing servers are never migrated | Check serverImportFailure and fix the error file |
| Collecting agent data for one day | Weekly or monthly jobs and their connections are missed | Collect for two weeks or across a month end |
| Marking applications done at cutover | Rollbacks happen after the status says completed | Mark completed after a stable period and decommission |

---

## 10. Interview Questions on This Topic

Migration Hub comes up in cloud migration and solutions architect interviews, usually as part of a larger migration story.

| Question | What a strong answer includes |
|---|---|
| What does Migration Hub do? | Central tracking, discovery data, grouping into applications, status from tools; it does not move data |
| What is the home region? | One Region per account that stores discovery and tracking data; targets can be anywhere |
| Agent versus agentless discovery? | Agent gives processes and connections; agentless reads vCenter quickly; CSV for a fast start |
| How do non AWS tools report progress? | A progress update stream with import-migration-task and notify-migration-task-state |
| How do you find hidden dependencies? | Agent network connection data over a long enough window, then review with app owners |

#### A weak answer and a strong one

> Migration Hub is the AWS service used to migrate servers to the cloud.

> Migration Hub is the tracking layer, not the mover. We imported 140 servers from the CMDB, ran discovery agents on 30 coupled ones to catch dependencies, and grouped everything into 14 applications. MGN and DMS reported progress automatically, and our rsync jobs used a custom progress stream. Leadership read status per application, and we marked an application completed only after a week of stable running.

The second answer separates tracking from moving, names the real tools and shows how "done" was defined, which is the part interviewers love to probe.

---

## 11. Try This Today

You can practise the whole tracking flow for free, because Migration Hub and Application Discovery Service have no charge. Use a sandbox account and keep it read only for tools that would create resources.

- **Check access:** open the Migration Hub console. If your account can use it, note the home region it shows or asks you to choose.
- **Import:** download the import template, fill in five made up servers, upload it to an S3 bucket and run `aws discovery start-import-task`.
- **Group:** create two applications with `aws discovery create-application` and attach your servers.
- **Report:** create a progress update stream and send a task at 30% and then 100% with `notify-migration-task-state`, and watch the console update.
- **Clean up:** delete the applications, the import task data and the S3 bucket.

---

## 12. Key Takeaways

- Migration Hub tracks migrations; tools like MGN and DMS do the actual moving.
- Set the home region first. It holds tracking data, not your migrated servers.
- Discovery can come from agents, the Agentless Collector or a CSV import, and you can mix them.
- Grouping servers into applications turns a server list into an answer leadership can use.
- Custom progress streams let any script report status, so nothing is tracked by hand.
- Next up is **Design a Highly Available Web Application**, which takes everything from this course and builds a web app that survives the loss of a server or a whole Availability Zone.
