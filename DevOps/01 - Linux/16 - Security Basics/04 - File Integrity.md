# File Integrity

*Linux › Security Basics*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-file-integrity

Aarav was the second DevOps engineer at a logistics startup in Ahmedabad that tracked 9,000 trucks for transport companies. Eighteen Ubuntu servers ran on AWS. One Monday at 9:15 AM, the cost alert fired: six t3.large instances had sat at 100% CPU all weekend. They were in unlimited burst mode, so the extra CPU had already cost about ₹38,000.

`top` showed a process called `kworkerds` in `/usr/local/bin`, a crypto miner pretending to be a kernel thread. Someone had got in through an old Jenkins plugin. Aarav found a new line in `/etc/crontab` and an extra key in `/root/.ssh/authorized_keys`, then got stuck on the real question the CTO asked: "What else did they change?" Nobody could say. With no record of what the files looked like before, the only safe answer was to rebuild all six servers, which took two days and pushed back a customer launch.

![Map of this topic. A black header node reads File Integrity and points to six parts in two rows. First row: Hashes, fingerprints for files, in yellow. AIDE baseline, what changed since day one, in yellow. Daily automation, systemd timer and alerts. Second row: Package checks, dpkg --verify and rpm -Va. auditd watches, who changed it and when. Interview questions, what they really ask, in grey.](../images/linux-file-integrity/1796028079878-204410111.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What File Integrity Monitoring Is

> 💡 **In one line**
> 
> File integrity monitoring records a trusted fingerprint of important files, such as binaries, configs and SSH keys, and regularly compares the live files against it, so any unexpected change is detected, reported and explained.

Attackers almost always change files. They drop a binary, add a cron job, plant an SSH key or edit a config. Operators do too, by accident or in a rushed hotfix. File integrity monitoring, usually shortened to FIM, does not stop those changes. It makes sure they never go unnoticed, and it gives you a precise list when something does happen.

FIM is also a compliance requirement. PCI DSS, which applies to anyone handling card payments, explicitly asks for change detection on critical files, and auditors for ISO 27001 and SOC 2 commonly ask for it.

---

## 2. Hashes: The Building Block

A cryptographic hash such as SHA-256 turns any file into a fixed 64 character fingerprint. Change one byte and the fingerprint changes completely. Every FIM tool is built on this idea.

```bash
sha256sum /etc/crontab /usr/bin/ssh
```

```plaintext
8f2c4e1a9b7d3c5e6f0a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f6a  /etc/crontab
0c9b1d7a3e5f2846b1c0d9e8f7a6b5c4d3e2f1a0b9c8d7e6f5a4b3c2d1e0f9a8  /usr/bin/ssh
```

*Example output; real hashes depend on the exact file.*

The most common daily use is checking downloads before you run them. This is the pattern from the official Kubernetes docs for installing kubectl:

```bash
curl -LO "https://dl.k8s.io/release/v1.34.2/bin/linux/amd64/kubectl"
curl -LO "https://dl.k8s.io/release/v1.34.2/bin/linux/amd64/kubectl.sha256"
echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check
```

*`--check` reads a hash and file name pair and reports OK or FAILED.*

```plaintext
kubectl: OK
```

> **Note**
> 
> Avoid MD5 and SHA-1 for security checks. Both have practical collision attacks, which means two different files can be crafted to share a fingerprint. Use SHA-256 or SHA-512.

---

## 3. Checking Files Against the Package Manager

Every package records the hashes of the files it installs. That gives you a free first check with no setup: does `/usr/bin/ps` still match what the package shipped?

```bash
sudo dpkg --verify
sudo rpm -Va
```

*`dpkg --verify` on Debian and Ubuntu, `rpm -Va` on RHEL, Rocky and Amazon Linux. Both print only files that differ.*

On an Ubuntu 24.04 server the output looks like this. A 5 in the third column means the MD5 digest changed, and `c` marks a config file, which you expect to edit.

```plaintext
??5?????? c /etc/ssh/sshd_config
??5??????   /usr/bin/ps
```

The first line is normal. The second is a red flag: a system binary that no longer matches its package is a classic sign of a rootkit. On RHEL the same idea reads `S.5....T.`, where S is size, 5 is digest and T is modification time.

- **Strength:** zero setup, works on every server today.
- **Weakness:** the stored hashes live on the same disk, so an attacker with root can change them too, and files outside packages, such as `/usr/local/bin` or cron jobs, are never checked.

---

## 4. AIDE: A Baseline of Everything That Matters

AIDE, the Advanced Intrusion Detection Environment, fills those gaps. It builds a database of hashes, owners, permissions and timestamps for the paths you choose, then compares the live system against it whenever you ask.

![AIDE workflow in two rows. First row: a clean, freshly built server, then aideinit, highlighted in yellow, hashes every file, then the database is copied off the server. An arrow goes down to the second row: a daily aide --check scans files again, the compare step, highlighted in yellow, looks at hash, owner and mode, and the report in black lists added, removed and changed entries.](../images/linux-file-integrity/1796028080877-942342218.png)

*The baseline is only trustworthy if it was built on a clean server and kept somewhere an attacker cannot rewrite it.*

```bash
sudo apt install aide
sudo aideinit
sudo aide --config /etc/aide/aide.conf --check
```

*`aideinit` is Ubuntu's wrapper that builds `/var/lib/aide/aide.db`. On RHEL use `aide --init`, then move `aide.db.new.gz` to `aide.db.gz`, and run `aide --check`.*

The default rules already cover `/etc`, `/bin`, `/usr` and more. Add your own rules for the places attackers love, in a file under `/etc/aide/aide.conf.d/`.

```plaintext
LOCAL = p+u+g+s+m+c+sha256
/usr/local/bin LOCAL
/etc/crontab$ LOCAL
/etc/cron.d LOCAL
/root/.ssh LOCAL
!/var/log
```

*/etc/aide/aide.conf.d/90_local_rules. p is permissions, u and g are owner and group, s is size, m and c are times, sha256 is the hash. A line starting with ! excludes a path that changes all the time.*

If AIDE had been running before Aarav's incident, the Monday check would have answered the CTO in one screen:

```plaintext
AIDE found differences between database and filesystem!!

Summary:
  Total number of entries:	187342
  Added entries:		1
  Removed entries:		0
  Changed entries:		2

---------------------------------------------------
Added entries:
---------------------------------------------------

f++++++++++++++++: /usr/local/bin/kworkerds

---------------------------------------------------
Changed entries:
---------------------------------------------------

f   ...    .C... : /etc/crontab
f   ...    .C... : /root/.ssh/authorized_keys
```

*Trimmed; the exact columns vary slightly between AIDE versions. C means the checksum changed.*

After every planned change, such as a package upgrade, you review the report and update the baseline with `aide --update`, so the next report shows only new surprises.

---

## 5. auditd: Who Changed It, and When

AIDE tells you *what* changed since the last check. The Linux audit system tells you *who* changed it, with which program, at the moment it happened. On Ubuntu install the `auditd` package; RHEL has it by default.

```plaintext
-w /etc/crontab -p wa -k cron_changes
-w /etc/cron.d/ -p wa -k cron_changes
-w /root/.ssh/ -p wa -k root_ssh
-w /usr/local/bin/ -p wa -k local_bin
```

*/etc/audit/rules.d/50-integrity.rules. -w watches a path, -p wa logs writes and attribute changes, and -k sets a key you can search by.*

```bash
sudo augenrules --load
sudo ausearch -k cron_changes -i | tail -3
```

*`augenrules` merges the rules files and loads them. `-i` turns numeric IDs into names.*

Here is what a test edit by Aarav looked like. Notice `auid=aarav` even though the edit ran as root through sudo. The audit ID stays tied to the person who logged in.

```plaintext
type=PATH msg=audit(30/11/26 11:42:07.318:2291) : item=0 name=/etc/crontab inode=262174 nametype=NORMAL
type=SYSCALL msg=audit(30/11/26 11:42:07.318:2291) : arch=x86_64 syscall=openat success=yes exit=3 auid=aarav uid=root gid=root comm=vim exe=/usr/bin/vim.basic key=cron_changes
```

*Trimmed output; real records carry more fields.*

---

## 6. Locking Files and Picking Tools

For a few files that should almost never change, the ext4 and XFS immutable flag adds a speed bump. Even root cannot edit or delete the file until the flag is removed.

```bash
sudo chattr +i /etc/ssh/sshd_config
lsattr /etc/ssh/sshd_config
```

```plaintext
----i---------e------- /etc/ssh/sshd_config
```

Root can still run `chattr -i`, and package upgrades fail on immutable files, so use it sparingly. The stronger version of the same idea is immutable infrastructure: servers built from images, never edited by hand, and replaced instead of patched.

| Tool | Answers | When it runs | Good for |
|---|---|---|---|
| sha256sum | Is this exact file the one I expect? | On demand | Downloads, release artefacts |
| dpkg --verify, rpm -Va | Do packaged files still match? | On demand | Quick rootkit and tamper check |
| AIDE | What changed since the baseline? | Scheduled, often daily | Full FIM on single servers |
| auditd watch rules | Who changed it, with what, when? | Real time | Investigation and audit trails |
| Wazuh FIM | Same questions across hundreds of hosts | Real time or scheduled | Central dashboards and alerts |

---

## 7. Automating the Daily Check

A check nobody reads is worthless. Aarav wrapped AIDE in a small script that alerts Slack only when something changed. AIDE's exit code is a bit mask: 1 means files were added, 2 removed, 4 changed, and values of 14 and above mean AIDE itself failed.

```bash
#!/usr/bin/env bash
set -uo pipefail

report=$(mktemp)
aide --config /etc/aide/aide.conf --check > "$report" 2>&1
rc=$?

if (( rc >= 1 && rc <= 7 )); then
  summary=$(grep -E 'entries:' "$report" | tr '\n\t' '  ' | tr -s ' ')
  curl -fsS -X POST -H 'Content-Type: application/json' \
    --data "{\"text\":\"AIDE on $(hostname): ${summary}\"}" \
    "$SLACK_WEBHOOK_URL"
elif (( rc > 7 )); then
  logger -t aide-check "AIDE failed with exit code $rc"
fi

rm -f "$report"
exit "$rc"
```

*/usr/local/sbin/aide-check.sh. `set -e` is left out on purpose, because AIDE exits non zero whenever it finds changes.*

```plaintext
[Unit]
Description=Daily AIDE file integrity check

[Service]
Type=oneshot
EnvironmentFile=/etc/aide-check.env
ExecStart=/usr/local/sbin/aide-check.sh
```

*/etc/systemd/system/aide-check.service. The env file holds SLACK_WEBHOOK_URL with mode 600.*

```plaintext
[Unit]
Description=Run the AIDE check every morning

[Timer]
OnCalendar=*-*-* 06:00:00
RandomizedDelaySec=15m
Persistent=true

[Install]
WantedBy=timers.target
```

*/etc/systemd/system/aide-check.timer. Enable it with `sudo systemctl enable --now aide-check.timer`.*

---

## 8. Aarav's Fix, Done Properly

After the rebuild, Aarav set up layers so the next question would have an answer within minutes.

![Detection layers. At the top, in black: a protected file changes, such as /etc/crontab or a binary. Three branches below it: auditd records who and when, live. AIDE, highlighted in yellow, finds what changed, daily. dpkg or rpm verify checks whether files still match the package. All three lead to the final black node: alert and investigate, then rebuild from a clean image.](../images/linux-file-integrity/1796028081535-920621774.png)

*Each layer answers a different question, and together they cover the whole story.*

1. **Clean images:** all eighteen servers were rebuilt from a hardened image made with Packer, with AIDE installed.
2. **Baseline at build time:** `aideinit` ran inside the image build, and the database was copied to a versioned, write protected S3 bucket.
3. **Watches:** auditd rules for cron, root's SSH folder, `/usr/local/bin` and the sudoers files went into the Ansible role.
4. **Daily check:** the systemd timer ran at 6 AM and posted to the #infra-alerts Slack channel only on changes.
5. **Planned changes:** every deploy ended with `aide --update` and a fresh copy of the database.

Four months later the alert fired at 6:07 AM on one server: one added file in `/usr/local/bin`. `ausearch -k local_bin` showed it came from a teammate's late night debugging tool, not an attacker. It took eight minutes to confirm, instead of two days of rebuilding on a guess.

> 💡 **What changed**
> 
> The servers were never made impossible to change. What changed was that every change now left a trace: a fingerprint difference, an audit record with a name, and an alert someone read. That turned "what else did they touch?" from a mystery into a list.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: FIM detects and explains changes; prevention comes from patching, least privilege and MAC.
- Reality: package checks miss everything outside packages, like cron jobs and /usr/local.
- Reality: a baseline kept off the server is what makes the report trustworthy.

**❌ Cons**

- Myth: once AIDE is installed the server cannot be compromised.
- Myth: dpkg --verify alone is enough to prove a server is clean.
- Myth: storing the AIDE database on the same disk is fine.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Building the baseline after an incident | You record the attacker's files as normal | Build it on a clean, freshly built server |
| Watching /var/log and /tmp | Thousands of changes daily hide real ones | Exclude paths that change constantly |
| Never updating after deploys | Every report is full of known changes, so people stop reading | Run aide --update after planned changes |
| Keeping the only database on the server | Root can rewrite it to hide changes | Copy it to write protected storage |
| Using MD5 for security checks | Crafted collisions can fool the check | Use SHA-256 or stronger |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is file integrity monitoring? | Trusted baseline of hashes and attributes, regular comparison, alerts |
| AIDE versus auditd? | AIDE finds what changed; auditd records who, when and with what, in real time |
| How do you know a system binary was replaced? | dpkg --verify or rpm -Va, AIDE report, compare with a clean image |
| Where should the baseline live? | Built on a clean host, stored off the server, write protected |
| How do you stop alert fatigue? | Exclude noisy paths, update after planned changes, alert only on differences |

#### A weak answer and a strong one

> We install an antivirus and check the logs if something looks wrong.

> I build an AIDE baseline in the server image, keep the database in write protected storage and run a daily check that alerts only on differences. auditd watch rules on cron, SSH keys and local binaries tell me who made a change. After a miner incident we used exactly this, and the next unexpected file took eight minutes to explain.

---

## 11. Try This Today

Use any free Ubuntu VM, WSL or a free tier EC2 instance. About 30 minutes.

- **Hash it:** run `sha256sum /etc/hosts`, add a blank line to the file, and hash it again.
- **Verify packages:** run `sudo dpkg --verify` and explain every line you see.
- **Baseline:** install AIDE, run `sudo aideinit`, then create `/usr/local/bin/test-tool` and run a check.
- **Watch:** install auditd, add a watch on `/etc/hosts` with a key, edit the file with sudo and find your own auid with `ausearch -k`.

---

## 12. Key Takeaways

- File integrity monitoring compares live files with a trusted fingerprint and reports every change.
- SHA-256 hashes are the building block; use sha256sum --check for every download you run.
- dpkg --verify and rpm -Va give a free check of packaged files but miss cron jobs and /usr/local.
- AIDE finds what changed, auditd records who changed it, and a daily timer with alerts makes both useful.
- Build the baseline on a clean server and keep it off the server.
- Next up is **Least Privilege Principle**, which shows how to give every user, service and key only the access it truly needs.
