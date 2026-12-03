# Forensics Basics

*Security (DevSecOps) › Monitoring & Incident Response*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-forensics-basics

Saanvi worked as a cloud security engineer at a healthtech company in Chennai that booked diagnostic lab tests online. The platform held about 2 lakh patient records. One Wednesday morning the monitoring dashboard showed a web server, web-03, at 100% CPU for six hours, with steady outbound traffic to an IP address the team had never seen.

The year before, something similar had happened on another server. An engineer rebooted it, then rebuilt it from a fresh image, and the CPU problem vanished. A week later the compliance team asked a simple question: were patient reports accessed? Nobody could answer, because every trace of the attacker had been wiped by the reboot and the rebuild. The company had to treat all 2 lakh records as possibly exposed and send notices to every patient. This time Saanvi wanted an answer backed by evidence. That is what forensics gives you.

![Map of this topic. A black header node, Forensics Basics, points to six parts. Core principles, volatility, hashes and chain of custody. Disk in the cloud, snapshot and mount read only. Live response, processes, sockets and users. Building a timeline, Saanvi's web server. Memory capture with AVML and Volatility. And interview questions, what they really ask.](../images/security-devsecops-forensics-basics/1796024960915-126530712.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Digital Forensics Is

> 💡 **In one line**
> 
> Digital forensics is the careful collection, preservation and analysis of evidence from computers, disks, memory and logs, done in a way that keeps the evidence unchanged and provable, so you can say what happened, when and how.

Incident response, the previous topic, is about stopping the damage. Forensics answers the questions that come after: how did the attacker get in, what did they touch, are they still here, and what data left the building. Those answers decide whether you notify 20 people or 2 lakh, and whether the fix actually closes the door.

A DevOps engineer is usually not the final forensic examiner. You are, however, often the first person on the server. What you do in the first 30 minutes decides whether any evidence survives for the examiner, the auditors or the police.

---

## 2. Core Principles: Volatility, Integrity and Custody

RFC 3227, the classic guide for evidence collection, says to collect from the most volatile source to the least volatile. Volatile data disappears when power goes or time passes.

| Order | Source | How long it lasts | Lost by |
|---|---|---|---|
| 1 | CPU registers, cache | Nanoseconds | Anything at all |
| 2 | Memory: processes, network connections, keys | Until reboot | Reboot, stop, terminate |
| 3 | Temporary files, /tmp, /dev/shm | Until reboot or cleanup | Reboot, cron cleanup |
| 4 | Disk: files, logs, deleted file remnants | Weeks to months | Rebuild, overwrites, log rotation |
| 5 | Remote logs: CloudTrail, VPC Flow Logs, SIEM | Per retention policy | Retention expiry |
| 6 | Backups and archives | Months to years | Rarely lost quickly |

- **Integrity:** record a SHA-256 hash of every evidence file when you collect it. Later anyone can recompute the hash and prove nothing changed.
- **Chain of custody:** a written record of who collected each item, when, where it was stored and who touched it since.
- **Work on copies:** analyse a copy of the disk or memory image, never the original.
- **Minimal footprint:** every command you run on a live system changes it a little, so run few, known, read only commands and write output to a separate volume.

> 💡 **Your actions are evidence too**
> 
> Logging in, running commands and copying files all leave traces on the system. That is fine if you write down exactly what you ran and when. An examiner can then separate your footprints from the attacker's.

---

## 3. Live Response on a Linux Server

Saanvi did not reboot web-03. The first step was to move it into a quarantine security group, as in the Incident Response topic, while keeping SSH access from the bastion. Then came a few targeted questions. The outputs below are from an Ubuntu 22.04 EC2 instance; your values will differ.

```bash
sudo ss -tanp state established
```

*Which processes hold open network connections right now?*

```plaintext
Recv-Q Send-Q   Local Address:Port      Peer Address:Port  Process
0      0           10.0.2.15:41872     203.0.113.50:3333   users:(("kworkerds",pid=23114,fd=12))
0      0           10.0.2.15:22          10.0.1.10:52814  users:(("sshd",pid=24410,fd=4))
```

A process called `kworkerds` talking to port 3333, a port commonly used by mining pools. Real kernel worker threads are named `kworker` and do not open network connections. Next, find where the binary lives.

```bash
sudo ls -l /proc/23114/exe
sudo cat /proc/23114/cmdline | tr '\0' ' '
```

```plaintext
lrwxrwxrwx 1 www-data www-data 0 Nov 20 06:41 /proc/23114/exe -> /tmp/.cache/kworkerds (deleted)
/tmp/.cache/kworkerds -o 203.0.113.50:3333 --donate-level 1 -B
```

The file was deleted from disk but the process still runs, so the kernel keeps the content. `sudo cp /proc/23114/exe /mnt/ir/kworkerds.bin` recovers the binary for analysis. It also runs as `www-data`, the web server user, which points at the web application as the way in.

#### A small triage script

Saanvi attached an empty EBS volume, mounted it at `/mnt/ir`, and ran a short script that saves the volatile state there with hashes. Nothing is written to the suspect disk.

```bash
#!/bin/bash
set -euo pipefail

out="/mnt/ir/$(hostname)-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$out"

run() {
  local name="$1"
  shift
  "$@" > "$out/$name.txt" 2>&1 || true
}

run date date -u
run uptime uptime
run who w
run last last -F -n 50
run processes ps auxwwf
run sockets ss -tanp
run listening ss -tulpn
run mounts findmnt
run modules lsmod
run cron-www crontab -l -u www-data
run tmp-files ls -la /tmp /var/tmp /dev/shm

(cd "$out" && sha256sum ./*.txt > SHA256SUMS)
echo "collected $(find "$out" -type f | wc -l) files in $out"
```

*triage.sh: collect volatile data to a separate volume and hash every file.*

```plaintext
collected 12 files in /mnt/ir/web-03-20261120T063512Z
```

> **Note**
> 
> An attacker with root can replace tools like ps and ss with fake versions. Serious teams keep trusted static binaries on a read only volume and run those instead. If the results look too clean, trust the memory image more than the live commands.

---

## 4. Capturing Memory

Memory holds things the disk never sees: running processes, decrypted data, network connections, command history that was never saved. Capture it before anything is stopped. AVML, an open source tool from Microsoft, is a single static binary that dumps Linux memory without loading a kernel module.

```bash
sudo ./avml /mnt/ir/web-03-memory.lime
sha256sum /mnt/ir/web-03-memory.lime | tee /mnt/ir/web-03-memory.lime.sha256
```

*Dump RAM to the evidence volume, then hash it straight away.*

```plaintext
9c1f5e0b7a2d48c6e13f0a9b5d7e2c4186f3a0b9d2e5c7f1a4b6d8e0c2f4a6b8  /mnt/ir/web-03-memory.lime
```

The image is analysed later with Volatility 3 on a separate machine, using plugins such as `linux.pslist`, `linux.bash` and `linux.sockstat`. Volatility needs a symbol table that matches the exact kernel version of the server, so note `uname -r` in your collection.

```bash
vol -f web-03-memory.lime linux.bash
```

*List bash command history recovered from memory, including commands never written to .bash_history.*

---

## 5. Disk Evidence in the Cloud

Cloud makes disk forensics easier than physical servers. Instead of pulling a hard drive, you take an EBS snapshot, build a new volume from it and attach that copy to a separate forensic instance.

![Evidence flow in two rows. Top row from left: live response with ps, ss, who and last; then a memory image taken with AVML to a separate volume, in yellow; then a disk snapshot, an EBS snapshot that is tagged, in yellow. The snapshot leads down to the bottom row: a forensic instance where the copy is mounted read only; analysis of the timeline, logs and binaries; and finally a black node, the report, facts with hashes.](../images/security-devsecops-forensics-basics/1796024961912-55904094.png)

*Most volatile first, then the disk, then analysis on a copy, never on the original.*

```bash
aws ec2 create-volume \
  --snapshot-id snap-0abc1234def567890 \
  --availability-zone ap-south-1a \
  --volume-type gp3 \
  --tag-specifications 'ResourceType=volume,Tags=[{Key=case,Value=IR-2026-052}]'

aws ec2 attach-volume \
  --volume-id vol-0fed9876cba543210 \
  --instance-id i-0f0e0d0c0b0a09080 \
  --device /dev/sdf
```

*Build a volume from the evidence snapshot and attach it to the forensic instance in the same Availability Zone.*

On the forensic instance, find the new disk and mount it read only. For ext4, `noload` stops the kernel from replaying the journal, which would otherwise write to the disk. For XFS, use `ro,norecovery` instead.

```bash
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINT
sudo mkdir -p /mnt/evidence
sudo mount -o ro,noload /dev/nvme1n1p1 /mnt/evidence
```

```plaintext
NAME          SIZE FSTYPE MOUNTPOINT
nvme0n1        30G
└─nvme0n1p1     30G ext4   /
nvme1n1        20G
└─nvme1n1p1     20G ext4
```

Keep the forensic instance in an isolated VPC, ideally in a separate security account, with no route to production. Malware on the evidence disk should never get a chance to talk to anything.

---

## 6. Building a Timeline

A timeline is the backbone of every forensic report. You list file changes and log entries in time order and look for the story. Start with files modified in the suspect window.

```bash
sudo find /mnt/evidence -xdev -type f \
  -newermt '2026-11-20 02:00' ! -newermt '2026-11-20 03:00' \
  -printf '%TY-%Tm-%Td %TH:%TM  %u  %p\n' | sort
```

*Files modified between 2 and 3 AM on the suspect day, with owner, sorted by time.*

```plaintext
2026-11-20 02:15  www-data  /mnt/evidence/var/www/html/wp-content/uploads/2026/11/thumb.php
2026-11-20 02:21  www-data  /mnt/evidence/tmp/.cache/config.json
2026-11-20 02:22  www-data  /mnt/evidence/var/spool/cron/crontabs/www-data
```

Then match file times with logs. The web server access log shows the upload, and the systemd journal on the copied disk can be read directly with `journalctl -D`.

```bash
sudo grep -E 'POST .*(upload|thumb\.php)' /mnt/evidence/var/log/nginx/access.log
sudo journalctl -D /mnt/evidence/var/log/journal --since '2026-11-20 02:00' --until '2026-11-20 03:00' -u cron
```

![Attack timeline in two rows. Top row from left: 02:14 upload, a POST request to an old plugin; 02:15 web shell, a file in the uploads folder, in yellow; 02:21 miner starts, a binary in /tmp/.cache, in yellow. Then the bottom row: 02:22 persistence, a cron entry added; and a black node, no DB access, because flow logs show none.](../images/security-devsecops-forensics-basics/1796024962831-678466381.png)

*Saanvi's timeline: four facts, each backed by a file time and a log line.*

Timestamps can be faked with tools like `touch`, so never rely on one source. File times, web logs, the journal and CloudTrail or VPC Flow Logs stored outside the server should agree. For larger cases, tools like The Sleuth Kit and plaso build a full super timeline automatically.

#### Containers

For a suspicious container, do not delete the pod. `docker diff` lists files added (A), changed (C) or deleted (D) compared with the image, and `docker export` saves the whole container file system as a tar file for analysis.

```bash
docker diff payments-api
```

```plaintext
C /tmp
A /tmp/.x
A /tmp/.x/xmrig
C /etc
C /etc/passwd
```

---

## 7. Saanvi's Investigation, Step by Step

1. **Isolate, do not reboot:** move web-03 to the quarantine security group, keep bastion SSH.
2. **Live response:** run triage.sh to a separate volume; copy the deleted miner binary from /proc.
3. **Memory:** capture RAM with AVML and hash it.
4. **Disk:** snapshot the root volume, tag it with the case number, and write a chain of custody entry.
5. **Analyse a copy:** mount the copy read only on a forensic instance in an isolated VPC and build the timeline.
6. **Check data access:** VPC Flow Logs show web-03 opened no connections to the database subnet during the window.
7. **Report and fix:** patch the outdated plugin, rebuild from a clean image, and hand the report with hashes to compliance.

This time the report could state, with evidence, that the attacker ran a crypto miner through an old upload plugin and never reached the patient database. No patient notices were needed, the plugin was removed from every server, and the whole investigation took under two days.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebooting the server to stop the attack | Memory, running processes and /tmp are lost | Isolate the network, then collect memory first |
| Saving evidence to the suspect disk | You overwrite deleted file remnants | Write to a separate attached volume |
| Mounting the copy read write | Journal replay and access times change the disk | Mount with ro,noload for ext4 |
| Skipping hashes | Nobody can prove the evidence is unchanged | sha256sum every file as you collect it |
| Trusting one timestamp | Attackers can change file times | Confirm with logs stored off the server |

---

## 9. Common Myths

**✅ Pros**

- Reality: a few disciplined steps by the first responder preserve most of the evidence.
- Reality: memory often holds the clearest proof, such as deleted binaries and live connections.
- Reality: in the cloud, snapshots and logs make solid forensics practical for small teams.
- Reality: evidence can prove a negative, such as no database connections, which limits the damage.

**❌ Cons**

- Myth: forensics is only for specialist examiners, not DevOps engineers.
- Myth: everything important is on the disk, so memory can be skipped.
- Myth: cloud servers are disposable, so there is nothing to investigate.
- Myth: forensics can only show what an attacker did, never what they did not do.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the order of volatility? | Collect memory and network state before disk, then remote logs and backups, as in RFC 3227 |
| How do you preserve evidence from an EC2 instance? | Isolate with a security group, capture memory, EBS snapshot, analyse a copy read only |
| What is chain of custody? | A record of who collected, stored and accessed each item, with hashes |
| A process binary shows as deleted. Can you recover it? | Yes, copy /proc/PID/exe while the process runs |
| Why mount evidence with noload? | Stops ext4 journal replay from writing to the evidence disk |

#### A weak answer and a strong one

> I would log in, look around, delete the malware and restart the server so it is clean again.

> I would isolate the instance with a quarantine security group but keep it running, run a small triage script that writes to a separate volume, capture memory with AVML and hash it, then take an EBS snapshot. Analysis happens on a read only copy in an isolated account, and I build a timeline from file times, web logs and VPC Flow Logs so the report can say exactly what was and was not accessed.

---

## 11. Try This Today

Practise on a free tier Ubuntu instance in about 40 minutes.

- **Plant a fake suspect:** run `cp /bin/sleep /tmp/.cache-test && /tmp/.cache-test 3600 &`, then delete the file with `rm /tmp/.cache-test`.
- **Find and recover it:** use `ps aux` to find the PID, check `ls -l /proc/PID/exe` for (deleted), and copy it back from /proc.
- **Collect:** attach a small extra EBS volume, mount it at /mnt/ir and run the triage.sh script from Section 3.
- **Snapshot and mount:** snapshot the root volume, create a volume from it, attach it to the same instance and mount it with `ro,noload`.
- **Timeline:** run the find command from Section 6 over the last hour and spot your own files. Delete the extra volumes and snapshot afterwards.

---

## 12. Key Takeaways

- Forensics answers what happened, when and how, with evidence that can be proven unchanged.
- Collect in order of volatility: memory and connections before disk, disk before remote logs.
- Hash everything, keep a chain of custody, and analyse copies, never originals.
- In AWS: quarantine security group, AVML memory image, EBS snapshot, read only mount in an isolated account.
- A timeline built from several independent sources can prove what an attacker did and did not touch.
- Next up is **OWASP Top 10 (Overview)**, which covers the most common web application weaknesses, like the outdated upload plugin that let Saanvi's attacker in.
