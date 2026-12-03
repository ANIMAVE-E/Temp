# yum/dnf (RHEL/CentOS)

*Linux › Package Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-yumdnf-rhelcentos

Kartik had spent four years as a Linux admin at an insurance company in Gurugram before moving into the new DevOps team. The company ran 40 RHEL 9 virtual machines in its own data centre, and 12 of them served the agent portal that about 2,000 sales agents used to issue policies every day. Patching happened once a month on a Tuesday night, and the job had just become Kartik's.

Kartik logged in to the app servers and ran the command from the old runbook: `yum update -y`. It upgraded 87 packages on each server, including a newer build of the Java runtime. The vendor of their policy engine supported only one exact Java build, and the engine refused to start on the new one. The portal threw errors for 35 minutes while Kartik searched for a way to go back. The fix existed all along, one command away, inside dnf itself.

![Map of this topic. A black header node, yum/dnf (RHEL/CentOS), points to six parts arranged in two columns. yum became dnf, with rpm underneath. How dnf works: repos, metadata and the rpm database. Daily commands: install, provides and rpm -qf. History and rollback: dnf history undo. Patching a fleet: security only updates and versionlock. Interview questions: what they really ask.](../images/linux-yumdnf-rhelcentos/1796021512658-940469952.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What yum and dnf Actually Are

> 💡 **In one line**
> 
> dnf is the package manager of the Red Hat family that installs, upgrades and removes rpm packages from repositories, resolves their dependencies, and records every transaction so it can be undone; yum is its older predecessor and today mostly a name that points to dnf.

Red Hat style systems package software as **.rpm** files. Like Debian, there are two layers.

- **rpm:** the low level tool. It installs, queries and verifies single rpm files and keeps the rpm database in `/var/lib/rpm`. It does not download anything or fetch dependencies.
- **yum:** the original high level manager, written in Python 2. It is what CentOS 7 and Amazon Linux 2 used.
- **dnf:** the rewrite that replaced yum from RHEL 8 onwards, with a faster dependency solver called libsolv. Fedora has since moved to dnf5, a newer C++ version with the same core commands.

On RHEL 8, RHEL 9, RHEL 10, Rocky Linux, AlmaLinux, CentOS Stream and Amazon Linux 2023, typing `yum` still works because it simply runs dnf. That is why Kartik's old runbook did not fail. It just did more than anyone intended.

```bash
ls -l /usr/bin/yum
dnf --version | head -n 1
```

*On a RHEL 9 server; your exact versions will differ.*

```plaintext
lrwxrwxrwx. 1 root root 5 Jun 18 10:12 /usr/bin/yum -> dnf-3
4.14.0
```

---

## 2. How dnf Works Under the Hood

dnf reads repository definitions, downloads metadata about every available package, solves the dependency puzzle, checks signatures, and then asks rpm to do the real install.

![Flow of a dnf install in two rows. Top row: you run dnf install nginx, then dnf reads the repo files in /etc/yum.repos.d, then the metadata cache in /var/cache/dnf, highlighted in yellow. Bottom row: dnf resolves dependencies, with libsolv picking versions, highlighted in yellow. Then it downloads the rpm files and checks their GPG signatures. Finally rpm installs them and records the change in the rpm database and dnf history, shown in black.](../images/linux-yumdnf-rhelcentos/1796021513326-362908763.png)

*dnf plans, downloads and verifies. rpm writes the files and the database.*

| Path | What lives there |
|---|---|
| /etc/dnf/dnf.conf | Global settings such as gpgcheck, installonly_limit and exclude |
| /etc/yum.repos.d/*.repo | One file per repository; the name stayed the same after the move to dnf |
| /var/cache/dnf/ | Downloaded metadata and, if keepcache is on, rpm files |
| /var/lib/rpm/ | The rpm database of installed packages |
| /var/lib/dnf/history.sqlite | Every dnf transaction, used by dnf history |
| /var/log/dnf.log | Detailed log of what dnf did and when |

Here is the default `dnf.conf` on a RHEL 9 server. `installonly_limit=3` is why you always find exactly three kernels installed: dnf keeps the newest three and removes older ones.

```plaintext
[main]
gpgcheck=1
installonly_limit=3
clean_requirements_on_remove=True
best=True
skip_if_unavailable=False
```

---

## 3. Everyday dnf Commands

```bash
sudo dnf install -y nginx
dnf search postgresql
dnf info nginx
dnf provides /usr/bin/dig
dnf list installed | wc -l
dnf repolist
sudo dnf remove nginx
```

*Install, search, inspect, find which package gives a file, count installed packages, list enabled repos, and remove.*

`dnf provides` is the one that saves time during incidents. A teammate says *dig is not installed*, and you do not need to guess the package name. The output below is from a RHEL 9 server; your versions will differ.

```plaintext
bind-utils-32:9.16.23-24.el9_5.x86_64 : Utilities for querying DNS name servers
Repo        : rhel-9-for-x86_64-appstream-rpms
Matched from:
Filename    : /usr/bin/dig
```

The `32:` is the **epoch**, a number that overrides normal version comparison when a project changes its versioning scheme. The `el9_5` part means the build is for Enterprise Linux 9, with an update from the 9.5 cycle.

| Task | Debian and Ubuntu | RHEL family |
|---|---|---|
| Refresh metadata | apt update | dnf makecache (dnf also refreshes on its own) |
| Check for updates | apt list --upgradable | dnf check-update |
| Install | apt install nginx | dnf install nginx |
| Which package owns a file | dpkg -S /usr/bin/dig | rpm -qf /usr/bin/dig |
| Find a package for a missing file | apt-file search dig | dnf provides /usr/bin/dig |
| Stop a package upgrading | apt-mark hold | dnf versionlock add or exclude= |
| Undo the last change | No built in undo | dnf history undo |

---

## 4. rpm: Asking the Database Directly

rpm queries are fast, work offline and are perfect for checking what a server really has.

```bash
rpm -q kernel
rpm -qf /usr/sbin/sshd
rpm -ql openssh-server | head -n 3
rpm -V openssh-server
```

*`-q` queries a package, `-qf` finds the owner of a file, `-ql` lists its files, and `-V` verifies files against the database.*

```plaintext
kernel-5.14.0-503.38.1.el9_5.x86_64
kernel-5.14.0-570.26.1.el9_6.x86_64
kernel-5.14.0-611.5.1.el9_7.x86_64
openssh-server-8.7p1-45.el9.x86_64
/etc/pam.d/sshd
/etc/ssh/sshd_config
/etc/ssh/sshd_config.d
S.5....T.  c /etc/ssh/sshd_config
```

The last line is a small security tool on its own. `S` means size changed, `5` means the checksum changed, `T` means the modification time changed, and `c` marks a config file. Someone edited `sshd_config`, which is expected. The same output on a binary like `/usr/sbin/sshd` would be a serious red flag.

---

## 5. Security Updates and Version Locks

RHEL publishes fixes as advisories. Security ones start with **RHSA**, bug fixes with RHBA and enhancements with RHEA. Rocky and AlmaLinux use their own prefixes for the same idea. dnf can filter updates by these advisories, which is how you patch without dragging in everything else.

```bash
dnf check-update; echo "exit code $?"
dnf updateinfo list --security
sudo dnf upgrade --security -y
```

*`check-update` exits with 100 when updates exist, which makes it handy in scripts. The advisory IDs below are examples; yours will differ.*

```plaintext
Last metadata expiration check: 0:41:12 ago on Tue 10 Nov 2026 09:58:30 PM IST.

kernel.x86_64               5.14.0-611.9.1.el9_7        rhel-9-for-x86_64-baseos-rpms
libxml2.x86_64              2.9.13-12.el9_7             rhel-9-for-x86_64-baseos-rpms
exit code 100
RHSA-2026:0412 Important/Sec. kernel-5.14.0-611.9.1.el9_7.x86_64
RHSA-2026:0388 Moderate/Sec.  libxml2-2.9.13-12.el9_7.x86_64
```

#### Freeze what must not move

```bash
sudo dnf install -y python3-dnf-plugin-versionlock
sudo dnf versionlock add java-17-openjdk-headless
dnf versionlock list
```

*The versionlock plugin pins a package at its installed version until you run `dnf versionlock delete`.*

```plaintext
Adding versionlock on: java-17-openjdk-headless-1:17.0.13.0.11-3.el9.*
java-17-openjdk-headless-1:17.0.13.0.11-3.el9.*
```

A simpler but blunter option is a line like `exclude=java-17-openjdk*` in `/etc/dnf/dnf.conf`. It hides those packages from every dnf command, including installs, so it is easy to forget about. versionlock is clearer because `dnf versionlock list` shows exactly what is frozen.

> **Note**
> 
> RHEL 8 and 9 also have module streams, such as choosing between Node.js 18 and 20 with `dnf module`. RHEL 10 dropped modularity and ships alternative versions as normal packages, so check which release you are on before copying older guides.

---

## 6. History and Rollback

This is the feature Kartik needed on that Tuesday night. Every dnf transaction gets an ID.

```bash
sudo dnf history
sudo dnf history info 14
sudo dnf history undo 14 -y
```

*`history` lists transactions, `info` shows exactly what one changed, and `undo` reverses it.*

```plaintext
ID     | Command line             | Date and time    | Action(s)      | Altered
--------------------------------------------------------------------------------
    14 | update -y                | 2026-11-10 22:41 | I, U           |   87
    13 | install -y nginx         | 2026-10-21 11:05 | Install        |    4
    12 | upgrade --security -y    | 2026-10-13 22:30 | I, U           |   23
```

`undo 14` downgrades the 87 upgraded packages and removes anything that transaction installed. It works only when the older versions are still available in your repositories or cache, which is usually true for RHEL within the same minor release. Test it on a staging server once so you trust it before you need it.

![Patch night flow. Top row: a black node, patch night in a monthly window, then updateinfo to list security fixes, then versionlock to freeze the certified Java build, highlighted in yellow. Second row: upgrade --security, staging first and then production, then a yellow health check with the app and smoke tests. If healthy, a black node: needs-restarting -r, reboot if required. If broken, dnf history undo brings the server back in minutes.](../images/linux-yumdnf-rhelcentos/1796021513968-678163886.png)

*Lock what is certified, patch only security fixes, and keep undo as the safety net.*

---

## 7. Kartik's Patch Night, Done Properly

The next month Kartik rewrote the runbook and turned it into an Ansible playbook so all 12 app servers got the same treatment, two at a time behind the load balancer.

1. **Read the advisories:** `dnf updateinfo list --security` on a staging server showed 23 packages with security fixes.
2. **Freeze the certified runtime:** versionlock on `java-17-openjdk-headless`, with a ticket to the vendor for the next certified build.
3. **Patch staging first:** `dnf upgrade --security`, then the portal's smoke tests.
4. **Roll production in pairs:** the playbook below, with `serial: 2` so the other ten servers keep serving agents.
5. **Reboot only when required:** `dnf needs-restarting -r` returns exit code 1 when a new kernel or core library needs a reboot.
6. **Keep the escape hatch:** note each transaction ID so `dnf history undo` is ready if a health check fails.

```yaml
- name: Monthly security patching
  hosts: app_servers
  become: true
  serial: 2
  tasks:
    - name: Apply security updates only
      ansible.builtin.dnf:
        name: "*"
        state: latest
        security: true
        exclude:
          - java-17-openjdk*

    - name: Check whether a reboot is needed
      ansible.builtin.command: dnf needs-restarting -r
      register: reboot_check
      changed_when: false
      failed_when: reboot_check.rc > 1

    - name: Reboot when needed
      ansible.builtin.reboot:
        reboot_timeout: 600
      when: reboot_check.rc == 1
```

*patch.yml: security updates only, Java excluded, and a reboot only where dnf says one is needed.*

```plaintext
Core libraries or services have been updated since boot-up:
  * kernel

Reboot is required to fully utilize these updates.
More information: https://access.redhat.com/solutions/27943
```

> 💡 **What changed**
> 
> Kartik did not need a new tool. The same dnf that broke the portal also had security filters, version locks and an undo button. The whole patch night took 50 minutes, the portal stayed up, and the vendor's Java build never moved.

---

## 8. Common Myths

**✅ Pros**

- Reality: on RHEL 8 and later, yum is just a link to dnf.
- Reality: dnf upgrade --security can apply only security fixes.
- Reality: dnf history undo can roll back a whole transaction.
- Reality: rpm alone cannot fetch dependencies; dnf exists for that.

**❌ Cons**

- Myth: yum and dnf are two different tools that behave differently on RHEL 9.
- Myth: patching always means updating every package.
- Myth: once dnf upgrades something, there is no going back.
- Myth: rpm -i is the best way to install software on RHEL.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| yum update -y on production with no filter | Certified or sensitive packages change | Use --security and versionlock what must not move |
| Installing with rpm -i and chasing dependencies by hand | Missing libraries and broken installs | Use dnf install ./file.rpm |
| Turning off gpgcheck to get past an error | Unsigned or tampered packages get installed | Import the correct GPG key for the repo |
| Using exclude= and forgetting it | Security fixes silently skipped for months | Prefer versionlock and review the list each month |
| Rebooting every server after every patch | Needless downtime | Use dnf needs-restarting -r |
| Never testing history undo | Rollback fails during the real incident | Practise undo on staging once |

---

## 10. Interview Questions on This Topic

Red Hat family questions are common in banks, insurance companies and large enterprises, where RHEL is the standard server OS.

| Question | What a strong answer includes |
|---|---|
| yum vs dnf? | dnf replaced yum from RHEL 8, faster libsolv solver, yum is now a link to dnf |
| rpm vs dnf? | rpm handles single files and the database; dnf adds repos and dependency resolution |
| How do you apply only security patches? | dnf updateinfo list --security, then dnf upgrade --security |
| How do you roll back an update? | dnf history, history info ID, history undo ID, and its limits |
| How do you know if a reboot is needed? | dnf needs-restarting -r and its exit code |

#### A weak answer and a strong one

> I use yum install to install packages and yum update to update the server.

> On RHEL 8 and later yum is an alias for dnf, which resolves dependencies with libsolv and hands rpm files to rpm after a GPG check. For patching I list advisories with dnf updateinfo, apply only security fixes, versionlock anything a vendor certifies, and check dnf needs-restarting before rebooting. If an update breaks an app, I find the transaction in dnf history and undo it.

The strong answer shows the layers, a safe patching routine and a rollback plan. Interviewers for production roles care most about that last part.

---

## 11. Try This Today

This is free and takes about 20 minutes. Use `docker run -it --rm almalinux:9 bash`, or a free tier Amazon Linux 2023 instance, which also uses dnf.

- **Look around:** run `dnf repolist`, `cat /etc/dnf/dnf.conf` and `ls /etc/yum.repos.d`.
- **Install and trace:** install `tree`, then run `rpm -qf /usr/bin/tree` and `rpm -ql tree`.
- **Find by file:** run `dnf provides /usr/bin/dig` and install the package it names.
- **Undo it:** run `dnf history`, pick the ID of your last install, and run `dnf history undo` on it. Confirm with `rpm -q tree`.
- **Lock a package:** install the versionlock plugin, lock `tree`, and check `dnf versionlock list`.

---

## 12. Key Takeaways

- rpm installs and queries single packages; dnf adds repositories, dependency solving, GPG checks and history.
- On RHEL 8 and later, yum runs dnf, so old commands work but behave like dnf.
- dnf provides, rpm -qf and rpm -V answer most questions about what is on a server.
- Patch with dnf upgrade --security, freeze certified packages with versionlock, and reboot only when needs-restarting says so.
- dnf history undo is your rollback; practise it before you need it.
- Next up is **Package Repositories**, which explains where apt and dnf actually get packages from and how to add, trust and mirror them.
