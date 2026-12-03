# Lift and Shift

*AWS › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-lift-and-shift

Saanvi was a Linux admin turned DevOps engineer at a logistics company in Ahmedabad. The transport management system, which planned routes for about 900 trucks a day, ran on 40 VMs in a small server room behind the accounts office. The hardware was seven years old. The annual maintenance renewal quote came in at ₹22 lakh, and in the same week one storage controller threw errors twice. Management gave a clear target: be on AWS in 10 weeks, before the maintenance contract ran out.

Saanvi started by doing one server by hand. Export the VM disk, upload 300 GB over a 100 Mbps office line, import it as an AMI, fix the boot issues. It took two days and the app was down for 6 hours during the final copy. When it finally booted on EC2, the app could not reach its database, because the database IP was hard coded in three config files. At that rate, 40 servers would take most of a year.

This lesson is about doing lift and shift the way it is meant to be done: fast, repeatable and with a few minutes of downtime per server instead of hours.

![Map of this topic. At the top is Lift and Shift. Below it are six parts: what it means, same app on a new host. Test and cutover, the MGN lifecycle. When it fits, deadlines and stable apps. What breaks after, IPs, disks and licences. How MGN copies, block level replication. And interview questions, what they really ask.](../images/aws-lift-and-shift/1796033682688-884343634.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Lift and Shift Really Means

> 💡 **In one line**
> 
> Lift and shift, also called rehost, moves a server and its application to the cloud as it is, same operating system, same app, same configuration, so that it runs on Amazon EC2 instead of your own hardware.

Nothing about the application changes. The Java app still runs on Tomcat, the database still runs on the same VM, the cron jobs still fire at 2 AM. What changes is everything underneath: the hardware, the hypervisor, the network and the disks now belong to AWS.

Lift and shift is the Rehost strategy from the 6 Rs. Its value is speed and low risk. Because the app is not touched, the people who know it do not need to rewrite or retest business logic. Its cost is that you also bring along every inefficiency: oversized VMs, manual patching, a database you still run yourself.

---

## 2. When It Fits and When It Does Not

| Situation | Lift and shift? | Why |
|---|---|---|
| Hardware contract or lease ending soon | Yes | Fastest way off the hardware with low risk |
| Stable app with few changes planned | Yes | Little to gain from rewriting it now |
| Vendor app you cannot modify | Yes | Rehost is often the only option |
| App already struggling with scale or uptime | Usually not alone | The same problems arrive on AWS; plan a replatform or refactor |
| Licence tied to physical cores or specific hardware | Check first | Some licences need Dedicated Hosts or cost more on shared tenancy |
| Very old OS that AWS does not support | Check first | Confirm the OS is on the supported list before planning |

For Saanvi's estate, 34 of the 40 VMs were stable Linux and Windows servers that nobody planned to change. Those were perfect for lift and shift. The other six, including the main PostgreSQL server, were later candidates for replatforming.

---

## 3. How AWS Application Migration Service Moves a Server

AWS Application Migration Service, usually called **MGN**, is the AWS tool built for lift and shift. It works on physical servers, VMware, Hyper-V and other clouds, because it copies at the disk block level rather than relying on the hypervisor.

![How MGN replicates, from top to bottom. The source server with the replication agent installed sends data over TCP port 1500, encrypted, to a replication server in a staging subnet on AWS, shown in yellow. The replication server writes to staging EBS volumes, a block level copy. From those volumes MGN launches a test instance for checks, and later a cutover instance, the final EC2 in the target VPC, shown as the black box.](../images/aws-lift-and-shift/1796033685412-282527426.png)

*The source keeps running the whole time. Only the final cutover needs a short pause.*

- **Replication agent:** a small agent on each source server that reads every disk write and streams it to AWS.
- **Staging area:** a subnet you choose, holding lightweight replication servers and cheap EBS volumes that mirror your disks.
- **Continuous sync:** after the first full copy, only changed blocks are sent, so the copy on AWS stays seconds behind the source.
- **Launch settings:** an EC2 launch template per server decides instance type, subnet, security groups and tags for test and cutover instances.

> **Note**
> 
> MGN converts boot and driver settings so the server can start on EC2. That is exactly the work that took Saanvi two days by hand.

---

## 4. Installing the Agent and Watching Replication

First the service is initialised once per region in the MGN console, which creates its default IAM roles and replication template. Then, on each Linux source server, Saanvi downloaded and ran the installer for the Mumbai region.

```bash
wget -O ./aws-replication-installer-init https://aws-application-migration-service-ap-south-1.s3.ap-south-1.amazonaws.com/latest/linux/aws-replication-installer-init
chmod +x aws-replication-installer-init
sudo ./aws-replication-installer-init --region ap-south-1
```

*The installer asks for the access key of an IAM identity that has the `AWSApplicationMigrationAgentInstallationPolicy` managed policy, then asks which disks to replicate.*

```plaintext
The installation of the AWS Replication Agent has started.
Identifying volumes for replication.
Identified volume for replication: /dev/sdb of size 200 GiB
Identified volume for replication: /dev/sda of size 50 GiB
All volumes for replication were successfully identified.
Downloading the AWS Replication Agent onto the source server... Finished.
Installing the AWS Replication Agent onto the source server... Finished.
Syncing the source server with the Application Migration Service Console... Finished.
The following is the source server ID: s-1a2b3c4d5e6f70809.
The AWS Replication Agent was successfully installed.
```

*Example output from a RHEL 8 source server, trimmed. Your server ID will differ.*

The first sync of a 250 GB server over the office line took about 7 hours, but the app kept running the whole time. From the AWS CLI, Saanvi could check every server's state and replication lag at once.

```bash
aws mgn describe-source-servers --region ap-south-1 \
  --query 'items[].{host:sourceProperties.identificationHints.hostname,state:lifeCycle.state,lag:dataReplicationInfo.lagDuration}'
```

```plaintext
[
    {
        "host": "tms-app-01",
        "state": "READY_FOR_TEST",
        "lag": "PT0S"
    },
    {
        "host": "tms-db-01",
        "state": "NOT_READY",
        "lag": "PT2H14M"
    }
]
```

*Example output. PT0S means zero lag. The database server is still in its first full copy.*

---

## 5. Test, Cutover, Finalize

Every server goes through the same lifecycle. Skipping the test step is the most common way a lift and shift turns into a long night.

![MGN lifecycle in two rows. First row: not ready, while the initial sync runs. Ready for testing, once lag is near zero. Test launched, where the app is checked on EC2, in yellow. Second row: ready for cutover, after the test instance is removed. Cutover, a short downtime window, in yellow. Finalized, shown as the black box, after which the source can be retired.](../images/aws-lift-and-shift/1796033692831-308557855.png)

*A test launch costs a little and catches most surprises before real users see them.*

```bash
aws mgn start-test --source-server-ids s-1a2b3c4d5e6f70809 --region ap-south-1
aws mgn start-cutover --source-server-ids s-1a2b3c4d5e6f70809 --region ap-south-1
aws mgn finalize-cutover --source-server-id s-1a2b3c4d5e6f70809 --region ap-south-1
```

*Launch a test instance, later launch the cutover instance, and once it is verified, finalize so MGN stops replicating that server.*

Saanvi wrote one runbook and used it for every wave of 6 to 8 servers.

1. **Two days before:** lower the DNS TTL of every hostname in the wave to 60 seconds.
2. **Test launch:** start test instances, run the smoke test, fix launch settings, then mark the test as done.
3. **Freeze:** at the agreed time, stop the app on the source servers so no new writes arrive.
4. **Cutover:** wait until lag is zero, then start the cutover for the wave.
5. **Switch traffic:** update DNS records to the new private IPs and run the smoke test again.
6. **Keep a way back:** leave the source VMs powered off but intact for a week before finalizing.

---

## 6. What Breaks After a Move

The app is the same, but its surroundings are not. Saanvi's first manual attempt failed on hard coded IPs, so the team searched every config directory before each wave.

```bash
sudo grep -rnE '([0-9]{1,3}\.){3}[0-9]{1,3}' /etc/tms /opt/tms/conf
```

*Finds IPv4 addresses written directly into config files. Replace them with DNS names before cutover.*

```plaintext
/opt/tms/conf/app.properties:12:db.url=jdbc:postgresql://192.168.10.21:5432/tms
/opt/tms/conf/app.properties:31:smtp.host=192.168.10.5
/etc/tms/route-engine.yaml:8:  cache: 192.168.10.33:6379
```

*Example output. Three dependencies that would have broken on AWS.*

After each cutover, this short script ran on every new instance.

```bash
#!/usr/bin/env bash
set -euo pipefail
for svc in tomcat9 nginx; do
  printf '%-8s %s\n' "$svc" "$(systemctl is-active "$svc" || true)"
done
getent hosts db01.tms.internal
df -h / /data | tail -n +2
curl -fsS -o /dev/null -w 'health %{http_code} in %{time_total}s\n' http://localhost:8080/health
```

*`smoke.sh`: are the services up, does the database name resolve, are both disks mounted, and does the app answer its health check.*

```plaintext
tomcat9  active
nginx    active
10.40.2.15      db01.tms.internal
/dev/nvme0n1p1   50G   18G   33G  36% /
/dev/nvme1n1    200G  141G   60G  71% /data
health 200 in 0.042s
```

*Example output on the migrated EC2 instance. Notice the disks now appear as nvme devices, not sda and sdb.*

---

## 7. After the Move: Right Size, Then Improve

A rehosted server is usually oversized. On premises, VMs got 16 GB of RAM because the hardware was already paid for. On AWS, every unused gigabyte is billed every hour.

- **Right size:** after two weeks of real traffic, check AWS Compute Optimizer and CloudWatch metrics, then move to smaller instance types.
- **Switch disks to gp3:** gp3 volumes let you set IOPS and throughput separately and usually cost less than gp2.
- **Commit for steady load:** once sizes settle, Savings Plans or Reserved Instances lower the cost of servers that run all month.
- **Plan the next step:** mark which servers to replatform next, such as a self run database to Amazon RDS.

Saanvi's team moved all 40 servers in 7 weeks across six waves. Each cutover window was about 25 minutes, against 6 hours for the first manual attempt. Right sizing two weeks later cut the monthly EC2 estimate by 31%. The server room was switched off before the maintenance contract was due, and the ₹22 lakh renewal was never signed.

> 💡 **Why the second attempt worked**
> 
> Saanvi did not change the application at all. The difference was the method: continuous block replication instead of a one time copy, a test launch before every cutover, and a written runbook that made the sixth wave as boring as the first.

---

## 8. Common Myths

**✅ Pros**

- Reality: rehost is a sensible first step when a deadline is close; improve later.
- Reality: with continuous replication, downtime is usually minutes per server.
- Reality: costs drop only after right sizing and commitments.
- Reality: IPs, disk names and licences often change, so test before cutover.

**❌ Cons**

- Myth: lift and shift is always lazy engineering.
- Myth: moving a server means hours of downtime.
- Myth: the cloud bill is lower the day you move.
- Myth: if nothing in the app changes, nothing can break.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coded IPs in config files | The app cannot reach its database after cutover | grep for IPs and switch to DNS names before the wave |
| fstab entries using /dev/sdb | Disks show up as nvme devices and the mount fails at boot | Mount by UUID or filesystem label |
| Skipping the test launch | Launch settings or security groups fail during the real cutover | Always run a test instance and the smoke test first |
| Keeping on premises instance sizes | The monthly bill is far higher than needed | Right size from real metrics after two weeks |
| Finalizing too early | No quick way back if a problem appears days later | Keep the source intact for a week, then finalize |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is lift and shift? | Rehost: same OS and app on EC2; fast, low risk, few cloud benefits |
| When would you choose it? | Deadlines, stable or vendor apps; not for apps already failing at scale |
| How does MGN work? | Agent, block level replication to a staging area, test and cutover launches |
| How do you reduce downtime? | Continuous sync, low DNS TTL, freeze, cutover at zero lag |
| What do you do after the move? | Right size, gp3, Savings Plans, then replatform candidates |

#### A weak answer and a strong one

> Lift and shift means taking the server and putting it on AWS. You just copy the VM and start it.

> Lift and shift is rehosting: the same app and OS moved to EC2 without changes. I used AWS Application Migration Service, which replicates disks at block level to a staging area, so each server needed only a 25 minute cutover. We tested every server first, found hard coded IPs and nvme disk naming issues, and right sized after two weeks, which cut EC2 cost by 31%.

The strong answer explains the method, names the tool, mentions the real problems found and ends with a number.

---

## 11. Try This Today

A free practice run of the thinking behind a lift and shift, using a local VM and the AWS Free Tier.

- **Build a source:** on your laptop, run `multipass launch --name src`, install nginx and a small app, and put a fake database IP in its config file.
- **Audit it:** run the grep command from this lesson and `sudo ss -tnp state established`, and write down every dependency you find.
- **Rehost by hand:** launch a free tier EC2 instance with the same OS, copy the app and config across with `scp`, and fix the IP to a name.
- **Smoke test:** adapt `smoke.sh`, run it on the new instance, then terminate the instance so nothing keeps billing.

---

## 12. Key Takeaways

- Lift and shift, or rehost, moves a server and its app to EC2 without changing the app.
- It suits deadlines, stable apps and vendor software; it does not fix apps that already struggle.
- AWS Application Migration Service replicates disks continuously, so cutover downtime is minutes.
- Always run a test launch and a smoke test before the real cutover.
- Hard coded IPs, disk device names and licences are the usual things that break.
- Right size and add commitments after the move, or the cloud bill stays high.
- Next up is **Replatforming**, which shows how to make small, high value changes during a move, such as switching a self run database to Amazon RDS.
