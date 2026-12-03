# Application Migration

*AWS › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-application-migration

Kabir was the only platform engineer at a logistics company in Pune. The company ran 38 virtual machines on VMware in a rented colocation cage: a shipment tracking API, a billing system, two PostgreSQL servers, a Redis cache and a pile of small internal tools. In September the finance team announced that the colocation lease would not be renewed. Everything had to be on AWS in 9 weeks.

Kabir already had a scar from the last attempt. A year earlier the team had moved one billing server by exporting the VM disk, uploading 180 GB over the office link and importing it by hand. The server was down for 11 hours, the upload failed twice, and about 2,300 shipment invoices went out a day late. This time the rule from management was simple: no application could be down for more than 30 minutes. Kabir had to find a way to move 38 servers without repeating that night 38 times.

![Map of this topic. A black header node, Application Migration, points to six parts in a dashed box. The moving parts: agent, staging and conversion. Test then cutover: the server lifecycle. Waves and dependencies: what moves together. Kabir's 38 servers: done in five waves. Agent and templates: install, replicate, launch. And interview questions: what they really ask.](../images/aws-application-migration/1796023766567-627993508.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Application Migration Means on AWS

> 💡 **In one line**
> 
> Application migration is moving the servers that run an application from a data centre or another cloud into AWS, and on AWS the standard tool for doing it with very little downtime is AWS Application Migration Service, which keeps a live copy of each server in sync until you are ready to switch.

In the previous topic you saw the R strategies of migration. **Application migration** in this module mostly means **rehost**, also called lift and shift: the same operating system, the same app and the same config, now running on EC2. You can still change things later. The goal of this step is to get out of the old data centre safely.

**AWS Application Migration Service**, usually shortened to **MGN**, does this with block level replication. It copies every disk of the source server, then keeps sending each new write, so the AWS copy is only seconds behind. It works for physical servers, VMware, Hyper V and VMs in other clouds, for both Linux and Windows. MGN replaced the older CloudEndure Migration and AWS Server Migration Service, so tutorials that mention those are out of date.

---

## 2. How MGN Works: The Moving Parts

Before Kabir installed anything, it helped to know which pieces MGN creates in the AWS account and what each one does.

![MGN architecture in two rows. Top row from left: the source server running the replication agent sends data on TCP port 1500 to a replication server, highlighted in yellow, which writes to staging disks, EBS volumes and snapshots. Bottom row: a conversion server fixes boot settings and drivers, then the target EC2 instance is launched from the launch template, shown in black as the final outcome.](../images/aws-application-migration/1796023769594-964292843.png)

*Data flows from the source disk to cheap staging disks, and only becomes a real EC2 instance when you launch a test or a cutover.*

- **AWS Replication Agent:** a small program on each source server. It reads the disks at block level and streams changes. It talks to the MGN endpoint on TCP 443 and to the replication servers on TCP 1500.
- **Staging area subnet:** a subnet you choose in your AWS account where MGN runs its replication servers. Keep it separate from production.
- **Replication servers:** small EC2 instances (t3.small by default) that receive data from many source servers and write it to staging EBS volumes.
- **Conversion server:** a short lived instance that makes the copied disk bootable on EC2, for example by adding the right network and storage drivers.
- **Launch template:** an EC2 launch template per source server that decides instance type, subnet, security groups and tags for the test and cutover instances.

> **Note**
> 
> The source server keeps running normally the whole time. Replication only reads its disks, so users of the old system notice nothing until the cutover.

---

## 3. Before Any Agent: Inventory, Dependencies and Waves

Most failed migrations are surprises, not tool failures: the billing app quietly calls a reporting server nobody remembered. Kabir started with an inventory spreadsheet and then checked real network connections on every server.

```bash
sudo ss -tn state established | awk 'NR>1 {n=split($4,p,":"); if (p[n] < 10000) print $4}' | sort | uniq -c | sort -rn
```

*Lists the remote services this server is talking to right now, grouped by address and port. Run it a few times across a busy day.*

```plaintext
     24 10.20.4.11:5432
      8 10.20.4.30:6379
      3 10.20.9.5:443
```

This output, from the tracking API server, shows it depends on PostgreSQL at 10.20.4.11, Redis at 10.20.4.30 and an internal HTTPS service. Servers that talk to each other a lot should move in the same **wave**, or the app will suffer from latency across the VPN between the data centre and AWS.

| Wave | What moved | Why in this order |
|---|---|---|
| 1 | Two internal tools, a wiki server | Low risk, used to practise the whole process |
| 2 | Monitoring and log servers | Needed on AWS before the important apps arrive |
| 3 | Tracking API, its Redis and PostgreSQL | They talk constantly, so they move together |
| 4 | Billing app and reporting server | Hidden dependency found with ss |
| 5 | Everything left, then shutdown | Clean up and stop paying for the cage |

---

## 4. Installing the Agent and Setting the Templates

Kabir first initialised MGN once in the Mumbai region (ap-south-1) from the console, which creates the service roles and a default replication template. The installer asks for AWS credentials; use a dedicated IAM user or role with the `AWSApplicationMigrationAgentInstallationPolicy` managed policy, never an admin key.

```bash
wget -O ./aws-replication-installer-init https://aws-application-migration-service-ap-south-1.s3.ap-south-1.amazonaws.com/latest/linux/aws-replication-installer-init
sudo chmod +x aws-replication-installer-init
sudo ./aws-replication-installer-init --region ap-south-1
```

*Download the installer for your region, make it executable and run it. Windows servers use a separate .exe installer.*

On the tracking API server the output looked like this, trimmed; your disk names and server ID will differ.

```plaintext
The installation of the AWS Replication Agent has started.
Identifying volumes for replication.
Identified volume for replication: /dev/sdb of size 200 GiB
Identified volume for replication: /dev/sda of size 60 GiB
All volumes for replication were successfully identified.
Downloading the AWS Replication Agent onto the source server... Finished.
Installing the AWS Replication Agent onto the source server... Finished.
Syncing the source server with the Application Migration Service Console... Finished.
The following is the source server ID: s-0a1b2c3d4e5f67890.
The AWS Replication Agent was successfully installed.
```

Replication settings apply to all new servers through the replication configuration template. Kabir kept data on private IPs over the site to site VPN and capped bandwidth so office users would not feel it.

```bash
aws mgn update-replication-configuration-template \
  --replication-configuration-template-id rct-0a1b2c3d4e5f67890 \
  --staging-area-subnet-id subnet-0f3e2d1c0b9a87654 \
  --replication-server-instance-type t3.small \
  --default-large-staging-disk-type GP3 \
  --data-plane-routing PRIVATE_IP \
  --no-create-public-ip \
  --bandwidth-throttling 200
```

*Bandwidth throttling is in Mbps per source server. PRIVATE_IP sends replication traffic over your VPN or Direct Connect instead of the internet.*

Each server's launch template sets the real target: instance type, subnet, security groups and tags. MGN can also run **post launch actions** through Systems Manager, such as installing the SSM agent or the CloudWatch agent on every launched instance.

---

## 5. The Lifecycle: Test, Then Cutover

Every source server in MGN moves through the same states. The console shows them, and so does the CLI.

![Lifecycle of a source server in two rows. Top row: Not ready while the initial sync runs, then Ready for testing with continuous replication, then Test in progress with a test instance launched, highlighted in yellow. Bottom row: Ready for cutover after the test instance is removed, then Cutover where the final launch happens and traffic moves, highlighted in yellow, then Finalized and archived with replication stopped, shown in black.](../images/aws-application-migration/1796023772795-400050781.png)

*You always test before you cut over, and the source stays untouched until you finalize.*

```bash
aws mgn describe-source-servers \
  --filters '{"isArchived": false}' \
  --query 'items[].[sourceProperties.identificationHints.hostname, lifeCycle.state, dataReplicationInfo.dataReplicationState]' \
  --output text
```

*A quick status board for a wave: host name, lifecycle state and replication state.*

```plaintext
trk-api-01	READY_FOR_TEST	CONTINUOUS
trk-api-02	READY_FOR_TEST	CONTINUOUS
trk-db-01	NOT_READY	INITIAL_SYNC
```

`CONTINUOUS` means the initial copy is done and only new writes are flowing. Once every server in the wave is there, launch test instances and check them.

```bash
aws mgn start-test --source-server-ids s-0a1b2c3d4e5f67890 s-0b2c3d4e5f6a78901
./smoke.sh 10.30.12.47
```

*Launch test instances, then run a smoke test against one of them.*

```bash
#!/usr/bin/env bash
set -euo pipefail

host="${1:?usage: smoke.sh <test-instance-ip>}"

check() {
  local name="$1" url="$2" code
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$url" || true)
  if [[ "$code" == "200" ]]; then
    echo "PASS $name"
  else
    echo "FAIL $name (HTTP $code)"
    return 1
  fi
}

check "tracking api" "http://${host}:8080/health"
check "nginx" "http://${host}/"
ssh -o BatchMode=yes "ubuntu@${host}" 'systemctl is-active tracking-api nginx'
```

*smoke.sh: checks the health endpoint, the web server and the two systemd services on a launched instance.*

```plaintext
PASS tracking api
PASS nginx
active
active
```

When tests pass, terminate the test instances, mark the servers ready for cutover, and in the agreed window launch the cutover instances. After traffic has moved and the app looks healthy, finalize and archive.

```bash
aws mgn terminate-target-instances --source-server-ids s-0a1b2c3d4e5f67890
aws mgn change-server-life-cycle-state --source-server-id s-0a1b2c3d4e5f67890 --life-cycle state=READY_FOR_CUTOVER
aws mgn start-cutover --source-server-ids s-0a1b2c3d4e5f67890
aws mgn finalize-cutover --source-server-id s-0a1b2c3d4e5f67890
aws mgn mark-as-archived --source-server-id s-0a1b2c3d4e5f67890
```

*Run finalize only after you are sure, because it stops replication and removes that server's staging resources.*

> 💡 **Why the downtime is so short**
> 
> The hours of copying happen days before the cutover, while users keep working on the old server. The cutover window only covers stopping the app on the source, letting the last few seconds of writes replicate, launching the instance and switching DNS. Rollback is equally short: point DNS back at the source, which never stopped existing.

---

## 6. MGN Compared With Other Ways to Move an App

| Approach | How it works | Downtime | Best for |
|---|---|---|---|
| Application Migration Service | Continuous block replication, then test and cutover launches | Minutes | Rehosting many servers quickly |
| VM Import/Export | Upload a VM image to S3 and import it as an AMI | Hours, data goes stale during upload | One off images, golden VM templates |
| Rebuild with automation | Fresh EC2 or containers built by Terraform and Ansible, data copied separately | Depends on the data move | Replatform or refactor when you want clean servers |
| Manual copy | rsync or scp files to a new instance | Long and risky | Tiny, unimportant servers only |

MGN can replicate a database server as a whole VM, which is fine for a lift and shift. Moving to Amazon RDS or changing engines needs a database migration tool instead, the next topic.

---

## 7. Kabir's Migration, Done Properly

Here is how the 38 servers actually moved in 7 weeks, with 2 weeks to spare.

1. **Map:** built the inventory and checked connections with `ss` on every server, which exposed the billing to reporting dependency.
2. **Prepare AWS:** VPN to the colocation cage, a staging subnet, and launch templates with right sized instance types.
3. **Replicate early:** installed agents a full week before each wave, with bandwidth capped at 200 Mbps per server.
4. **Test:** launched test instances, ran `smoke.sh` and had the operations team click through the tracking screens.
5. **Cut over:** lowered the DNS TTL to 60 seconds a day earlier, stopped the app at 11 PM, launched cutover instances and switched DNS.
6. **Keep a way back:** left the old VMs powered off but intact for 7 days before finalizing and archiving.

The tracking API wave, the riskiest one, was down for 14 minutes. Not one invoice was late. The colocation cage was empty with time to spare, and the monthly rent stopped.

---

## 8. Common Myths

**✅ Pros**

- Reality: rehosting first and optimising later is a valid plan when a deadline is fixed.
- Reality: with continuous replication, the downtime is the cutover window, often minutes.
- Reality: MGN is free for 90 days per server, but staging instances, disks and snapshots are billed.
- Reality: the tool moves disks; you still have to find dependencies and test the app.

**❌ Cons**

- Myth: lift and shift is always wrong because it does not use cloud native services.
- Myth: moving a server always means hours of downtime while the disk copies.
- Myth: migration with MGN costs nothing at all.
- Myth: if replication shows healthy, the application will work on AWS.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping dependency mapping | One app moves, its partner stays, everything slows or breaks | Check connections and move chatty servers in one wave |
| Blocking TCP 1500 in the firewall | Agent installs but replication never starts | Open 443 to MGN and 1500 to the staging subnet |
| Keeping the default instance size | Bills too high or apps too slow on EC2 | Size the launch template from real CPU and memory use |
| Finalizing on cutover night | No quick way back if a bug shows up next morning | Keep the source intact for a few days, then finalize |
| Forgetting the DNS TTL | Users hit the old server for hours after cutover | Lower the TTL a day before the cutover |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does AWS Application Migration Service work? | Agent, block level continuous replication, staging area, conversion, launch templates |
| How do you keep downtime low when rehosting? | Replicate ahead, test launch, short cutover window, low DNS TTL |
| How would you plan migrating 40 servers? | Inventory, dependency mapping, waves starting with low risk apps |
| What is your rollback plan? | Source stays intact until finalize, switch DNS back |
| When would you not use MGN? | Moving to managed databases, changing engines, or rebuilding as containers |

#### A weak answer and a strong one

> I would use AWS Application Migration Service to copy the servers to AWS and then switch over.

> I would inventory the servers and map real dependencies with tools like ss, then group them into waves. MGN replicates each server's disks continuously to a staging subnet, so I can test launch, run smoke tests and only then cut over in a short window with a low DNS TTL. The source stays intact until I finalize, which is my rollback path. On my last migration our riskiest app was down for 14 minutes.

---

## 11. Try This Today

You can practise the whole lifecycle in about an hour with a tiny source server. MGN itself is free for 90 days per server; keep the replication server small and delete everything at the end so the few staging charges stay tiny.

- **Make a source:** launch a free tier eligible Ubuntu instance in one region, for example Singapore, and install nginx on it.
- **Set up MGN:** in ap-south-1 open Application Migration Service, initialise it, and set the replication server instance type to a free tier eligible size.
- **Replicate:** install the agent on the source with the command above and watch it reach Ready for testing.
- **Test:** launch a test instance and open the nginx page on its IP.
- **Clean up:** terminate the test instance, disconnect and archive the source server, and terminate the source instance.

---

## 12. Key Takeaways

- Application migration on AWS usually starts as a rehost, and AWS Application Migration Service is the standard tool for it.
- The agent replicates disks continuously to a staging area, so the slow copying happens before the cutover.
- Map dependencies and move servers in waves; most migration failures are surprises, not tool bugs.
- Always test launch, then cut over in a short window, and keep the source intact until you finalize.
- Downtime becomes minutes because only the last writes and a DNS switch happen during the window.
- Next up is **Database Migration**, which shows how AWS Database Migration Service moves live databases into Amazon RDS and Aurora with continuous change replication.
