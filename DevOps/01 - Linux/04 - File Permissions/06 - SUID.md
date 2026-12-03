# SUID

*Linux › File Permissions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-suid

Siya worked as a site reliability engineer at a healthtech startup in Hyderabad that ran appointment and lab report systems for hospitals. A large hospital chain was about to sign a contract worth ₹1.2 crore a year, but only after an external penetration test of the staging environment. Siya expected a few findings about old TLS settings. Nothing serious.

The tester's report arrived on a Thursday. Starting from a low privilege `support` account, the tester had a root shell on a staging server in 6 minutes. The cause was one permission bit. Two years earlier, someone had run `chmod u+s /usr/bin/find` so the support team could search root owned log folders without asking for sudo. That bit turned `find` into a program that runs as root for anyone, and `find` can start other programs. The same golden image had been used for all 40 servers, staging and production.

Siya had one week to fix every server and prove it would not happen again. This topic follows that week, starting with what the bit actually does.

![Map of this topic. At the top is SUID in a black box. Below it, inside a dashed box, are six parts: the special bit, run as the file owner. How passwd works, real and effective UID. Setting and reading it, chmod u+s and the s and S letters. Finding SUID files, find with -perm -4000. Siya's audit, root in 6 minutes. And interview questions, what they really ask.](../images/linux-suid/1796020826100-465947704.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SUID Actually Is

> 💡 **In one line**
> 
> SUID (set user ID) is a special permission bit on an executable file that makes the program run with the privileges of the file's owner instead of the user who started it, which for root owned files means running as root.

Normally a process runs as you. If you start `cat`, the kernel gives that process your user ID, and it can only open files you are allowed to open. SUID changes one rule: when an executable with the SUID bit starts, the kernel sets the process **effective user ID** to the owner of the file.

Every process carries two IDs that matter here:

- **Real UID:** who actually started the process. With SUID this is still you.
- **Effective UID:** whose permissions the kernel checks when the process opens files or does privileged work. With SUID this becomes the file owner.

SUID exists because some ordinary tasks need privileged access. Changing your own password means writing to `/etc/shadow`, which only root can modify. Rather than giving every user root, Linux gives the `passwd` program the SUID bit and trusts that program to only let you change your own password.

---

## 2. How passwd Uses SUID

![How SUID lets a normal user change a password, from top to bottom. User siya runs passwd with real UID 1001. The kernel sees the SUID bit and that the file owner is root, highlighted in yellow. The passwd process runs with effective UID 0, also yellow. passwd checks that siya changes only their own password. At the bottom in black, /etc/shadow, a root only file, is updated.](../images/linux-suid/1796020826802-498138895.png)

*The kernel grants the privilege. The program itself decides what the user may do with it.*

This split is the whole security story. The kernel hands root power to the program, and the program's own code is the only thing standing between the user and the rest of the system. That is safe for `passwd`, which is small and audited. It is dangerous for any tool that can read arbitrary files, write anywhere or start a shell.

You can see both IDs while `passwd` waits for input. Run `passwd` in one terminal and this in another. The output is from an Ubuntu 24.04 server; your PIDs will differ.

```bash
ps -o pid,ruser,euser,comm -C passwd
```

*`ruser` is the real user and `euser` the effective user.*

```plaintext
    PID RUSER    EUSER    COMMAND
   4127 siya     root     passwd
```

---

## 3. Setting and Reading the SUID Bit

#### Reading it in ls

```bash
ls -l /usr/bin/passwd
stat -c '%A %a %U %n' /usr/bin/passwd
```

*`stat` shows the same bit as the leading 4 in the octal mode. Your sizes and dates will differ.*

```plaintext
-rwsr-xr-x 1 root root 64152 May 30  2024 /usr/bin/passwd
-rwsr-xr-x 4755 root /usr/bin/passwd
```

The `s` in the owner execute position means SUID is on and the owner can execute. A capital `S` means SUID is set but owner execute is missing, which is almost always a mistake because the bit then does nothing useful.

| Owner execute slot | Meaning | Octal example |
|---|---|---|
| x | Executable, no SUID | 0755 |
| s | Executable with SUID | 4755 |
| S | SUID set but not executable, a broken setup | 4644 |

#### Setting and removing it

```bash
sudo chmod u+s /opt/tools/report-helper
sudo chmod 4755 /opt/tools/report-helper
sudo chmod u-s /opt/tools/report-helper
```

*Symbolic and octal forms both set the bit. `u-s` removes it.*

#### Seeing the effect safely

On a throwaway VM, copy `id`, give the copy to root and add SUID. Never do this on a shared server.

```bash
cp /usr/bin/id /tmp/myid
sudo chown root:root /tmp/myid
sudo chmod 4755 /tmp/myid
/tmp/myid
sudo rm /tmp/myid
```

```plaintext
uid=1001(siya) gid=1001(siya) euid=0(root) groups=1001(siya)
```

The `euid=0(root)` field is SUID at work. The real user is still siya, but the kernel now treats the process as root.

---

## 4. Rules and Limits You Should Know

- **Only on executables:** SUID matters on binary programs. Linux ignores it on shell, Python and other interpreted scripts, because the race between reading the shebang and running the script made them unsafe.
- **Ignored on directories:** on Linux the SUID bit on a directory has no effect. SGID and the sticky bit do matter on directories, as the next topics show.
- **Cleared on change:** when a non-root user writes to a SUID file, or anyone runs `chown` on it, the kernel clears the bit.
- **Blocked by nosuid:** a filesystem mounted with `nosuid` ignores the bit for every file on it. Use it for `/tmp`, `/home`, data volumes and USB disks.

```bash
findmnt -no OPTIONS /data
```

*Check whether a mount ignores SUID. Here `/data` is a data volume listed in `/etc/fstab` with `defaults,nosuid,nodev`.*

```plaintext
rw,nosuid,nodev,relatime
```

> **Note**
> 
> Containers add another guard. Docker can start a container with `--security-opt no-new-privileges`, and Kubernetes has `allowPrivilegeEscalation: false`. Both stop SUID binaries inside the container from raising privileges.

---

## 5. Finding Every SUID File

Auditing SUID files is a standard hardening step and part of benchmarks like the CIS Benchmarks. The search is one command.

```bash
sudo find / -xdev -type f -perm -4000 2>/dev/null | sort
```

*`-perm -4000` matches files with the SUID bit. `-xdev` stays on one filesystem, so run it for each mounted filesystem you care about.*

On Siya's staging server the list looked like this, trimmed to the interesting lines:

```plaintext
/usr/bin/chfn
/usr/bin/chsh
/usr/bin/find
/usr/bin/gpasswd
/usr/bin/mount
/usr/bin/newgrp
/usr/bin/passwd
/usr/bin/su
/usr/bin/sudo
/usr/bin/umount
/usr/lib/openssh/ssh-keysign
```

Every line except one is expected on Ubuntu. `/usr/bin/find` does not belong there. Any tool that can run commands, edit files or open a shell becomes a root shell for anyone when it has SUID root. The community project GTFOBins lists many such tools, including `find`, `vim`, `less`, `python3` and `bash`.

Siya used a simple decision for every unexpected file:

![Decision for each SUID file, from top to bottom. A SUID file is found from the weekly scan. A yellow decision asks whether it is in the baseline, the reviewed list of expected distro files. If yes, keep it and record it in the baseline. If no, a second yellow decision asks whether it is truly needed. If not needed, remove the bit with chmod u-s, shown in black. If needed, replace it with a sudo rule or a capability, also shown in black.](../images/linux-suid/1796020827388-460250078.png)

*Unexpected SUID files are either removed or replaced with something narrower.*

---

## 6. Better Options Than SUID

Most of the time when someone reaches for SUID, a narrower tool does the job.

| Option | What it grants | Good for | Watch out |
|---|---|---|---|
| SUID root binary | Full root for the whole program | A few audited system tools like passwd | Any bug or shell escape gives root |
| sudo rule | One command, for named users, logged | Support and ops tasks | Allowing editors or shells in the rule |
| File capability | One kernel privilege, such as binding port 80 | Services that need a single power | cap_sys_admin is nearly root |
| Group permissions | Read or write on specific files | Letting a team read logs | Group membership needs a new login |

```bash
sudo setcap cap_net_bind_service=+ep /opt/app/server
getcap /opt/app/server
```

*A capability lets this binary bind ports below 1024 without being root at all.*

```plaintext
/opt/app/server cap_net_bind_service=ep
```

---

## 7. Siya's Week, Done Properly

The support team only ever needed to search application logs for a request ID. Siya gave them exactly that and nothing more.

1. **Remove the hole:** `sudo chmod u-s /usr/bin/find` on all 40 servers, then fix the golden image so new servers are clean.
2. **Write a narrow helper:** a root owned script that takes one request ID and searches only `/var/log/app`.
3. **Allow it through sudo:** one sudoers rule for the `support` group, checked with `visudo -c`.
4. **Mount data paths with nosuid:** add `nosuid,nodev` to `/tmp`, `/home` and `/data` in `/etc/fstab`.
5. **Record a baseline and check it weekly:** any new SUID file raises an alert.

```bash
#!/usr/bin/env bash
set -euo pipefail
if [[ $# -ne 1 || ! $1 =~ ^[A-Za-z0-9._-]+$ ]]; then
  echo "usage: search-logs <request-id>" >&2
  exit 1
fi
grep -rF -- "$1" /var/log/app/
```

*/usr/local/bin/search-logs, owned by root with mode 755. It accepts one plain ID and can only read one folder.*

```plaintext
%support ALL=(root) NOPASSWD: /usr/local/bin/search-logs
```

*/etc/sudoers.d/support-logs, created with `sudo visudo -f /etc/sudoers.d/support-logs`.*

```bash
#!/usr/bin/env bash
set -euo pipefail
baseline=/etc/security/suid-baseline.txt
current=$(mktemp)
trap 'rm -f "$current"' EXIT
{ find / -xdev -type f -perm -4000 2>/dev/null || true; } | sort > "$current"
if ! diff -u "$baseline" "$current"; then
  echo "SUID files changed on $(hostname)" >&2
  exit 1
fi
echo "SUID baseline OK on $(hostname)"
```

*suid-check.sh, run weekly by a systemd timer. The baseline file is the reviewed list from a clean server.*

```plaintext
SUID baseline OK on stg-app-03
```

The retest a week later found no path to root. The tester confirmed the fix, and the hospital contract was signed. The scan also caught two more unexpected SUID files on older production servers, which were removed the same day.

> 💡 **What changed**
> 
> The support team did not lose anything. They could still search logs for a request ID. What disappeared was the accidental root access that came along with it. SUID gives a whole program root; good access design gives a person one task.

---

## 8. Common Myths

**✅ Pros**

- Reality: SUID gives the owner's identity to the whole program, so any shell escape in it becomes a root shell.
- Reality: Linux ignores SUID on shell scripts, so a SUID script runs as the caller.
- Reality: a handful of SUID files like passwd and sudo are normal and expected.
- Reality: nosuid on a mount makes the kernel ignore the bit on every file there.

**❌ Cons**

- Myth: SUID on a harmless tool like find only lets people search files.
- Myth: chmod u+s on a Bash script makes it run as root.
- Myth: a secure server should have zero SUID files.
- Myth: SUID files work the same no matter where they are mounted.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding SUID to find, vim or python to save time | Any user can get a root shell | Use a narrow sudo rule for one command |
| Putting SUID on scripts | Linux ignores it, so the script fails or misleads | Use sudo with a root owned script |
| Never auditing SUID files | Old shortcuts stay in golden images for years | Keep a baseline and scan weekly |
| Leaving /tmp and data disks without nosuid | Users can bring their own SUID binaries | Mount them with nosuid,nodev |
| Using SUID root just to bind port 80 | The whole service runs as root | Use cap_net_bind_service or a reverse proxy |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is SUID? | Program runs with the file owner's effective UID, shown as s in the owner execute slot |
| Why does passwd need SUID? | It writes /etc/shadow, which only root can modify, and checks the user itself |
| What does a capital S mean? | SUID is set but owner execute is missing, so it is a broken setup |
| How do you find SUID files? | find / -xdev -type f -perm -4000, compared with a known baseline |
| Why is SUID on find dangerous? | find can run commands, so it becomes a root shell; use sudo rules instead |

#### A weak answer and a strong one

> SUID means the file runs as root. passwd uses it.

> SUID makes an executable run with its owner's effective UID, so a root owned SUID binary runs as root while the real UID stays the caller. passwd needs it to write /etc/shadow, and its own code limits users to their own password. Linux ignores SUID on scripts, and nosuid mounts disable it. In an audit I found SUID on find, which gave any user a root shell; we removed it, gave support a sudo rule for one script and added a weekly baseline scan.

The strong answer explains real versus effective UID, names the risk and shows that the candidate has audited a real system.

---

## 11. Try This Today

Use a throwaway Ubuntu VM on Multipass, WSL or a free tier cloud instance, never a shared server.

- **List what is there:** run `sudo find / -xdev -type f -perm -4000 2>/dev/null | sort` and look up any file you do not recognise.
- **Watch the IDs change:** run the `/tmp/myid` demo from section 3, then remove the copy.
- **See the capital S:** create a file, run `chmod 4644` on it and check `ls -l`.
- **Build a baseline:** save the find output to a file, then write the `suid-check.sh` script and run it.

---

## 12. Key Takeaways

- SUID makes an executable run with its owner's effective UID; root owned SUID programs run as root.
- The real UID stays the caller, and the program itself must limit what the caller can do.
- s means SUID with execute, S means SUID without execute; set with chmod u+s or 4755.
- Linux ignores SUID on scripts and directories, and nosuid mounts disable it.
- Audit with find -perm -4000 against a baseline, and prefer sudo rules or capabilities over new SUID files.
- Next up is **SGID**, which runs programs with a group's privileges and, on directories, makes new files inherit the folder's group.
