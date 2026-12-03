# apt (Debian/Ubuntu)

*Linux › Package Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-apt-debianubuntu

Trisha was the only DevOps engineer at a healthtech startup in Pune. The company ran 18 Ubuntu 24.04 servers on AWS in the Mumbai region, serving about 9,000 clinic staff who booked appointments and printed prescriptions all day. On a Thursday evening a security scanner flagged an OpenSSL vulnerability on every one of those servers, and a hospital client wanted proof of the fix before their audit on Monday.

Trisha connected to the first server and typed what every blog post suggested: `sudo apt upgrade -y`. The command pulled 142 packages, including a PostgreSQL patch that restarted the local database in the middle of evening traffic. The app's connection pool took 6 minutes to recover, and the support team got 40 calls. On the second server apt refused to run at all, complaining about a lock. Trisha realised that typing apt commands was not the same as understanding apt, and spent that weekend learning it properly.

![Map of this topic. A black header node, apt (Debian/Ubuntu), points to six parts arranged in two columns. The apt family: apt, apt-get and dpkg. How it works: sources, index and cache. Find and install: search, install and purge. Upgrade safely: simulate, hold and patch. Scripts and Docker: no prompts and small images. Interview questions: what they really ask.](../images/linux-apt-debianubuntu/1796021322532-411334619.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What apt Actually Is

> 💡 **In one line**
> 
> apt is the package manager on Debian and Ubuntu that downloads software from trusted repositories, works out every dependency it needs, and hands the files to dpkg to install, upgrade or remove.

On Debian based systems software comes as **.deb packages**. A package is an archive with the program files, a list of other packages it depends on, and small scripts that run before and after installation. Three tools work together to manage them.

- **dpkg:** the low level tool. It installs a single .deb file and keeps the database of what is installed, but it does not download anything or fetch missing dependencies.
- **apt-get and apt-cache:** the older high level tools. They talk to repositories, resolve dependencies and call dpkg. Their output format is stable, so scripts use them.
- **apt:** the friendlier front end added in 2014. It combines the common parts of apt-get and apt-cache, adds a progress bar and colours, and is meant for humans at a terminal.

The same commands work on Debian, Ubuntu, Linux Mint, Kali and most cloud images based on them. If you SSH into an EC2 instance launched from an Ubuntu AMI, or exec into a container built `FROM ubuntu:24.04` or `FROM debian:12`, apt is your package manager.

---

## 2. How apt Works Under the Hood

apt never searches the internet when you type a package name. It reads a local copy of the repository index, decides what to download, and only then talks to the network.

![Flow of an apt install in two rows. Top row: you run apt install nginx, then apt reads the sources in sources.list.d, then the index in /var/lib/apt/lists, highlighted in yellow. Bottom row: apt resolves dependencies and adds nginx-common, highlighted in yellow. Then it downloads the .deb files into the apt archives cache. Finally dpkg installs them, unpacking and configuring each package, shown in black.](../images/linux-apt-debianubuntu/1796021323292-159670772.png)

*apt plans and downloads. dpkg does the actual installing.*

| Path | What lives there |
|---|---|
| /etc/apt/sources.list.d/ubuntu.sources | Repository list on Ubuntu 24.04 (the newer deb822 format) |
| /etc/apt/sources.list | Older one line format, still used on many Debian and older Ubuntu systems |
| /var/lib/apt/lists/ | Downloaded package indexes, refreshed by apt update |
| /var/cache/apt/archives/ | Downloaded .deb files waiting to be installed or kept as cache |
| /var/lib/dpkg/status | The database of every installed package and its version |
| /var/log/apt/history.log | Who ran which apt command, when, and what changed |

That last file answered a question Trisha had on Friday morning: exactly which 142 packages had changed the night before, and at what time.

---

## 3. Finding Packages Before You Install Them

Always refresh the index first. `apt update` does not upgrade anything. It only downloads fresh package lists so apt knows the latest versions. The output below is from an Ubuntu 24.04 EC2 instance in Mumbai; your numbers will differ.

```bash
sudo apt update
```

*Refreshes the local index from every repository in your sources.*

```plaintext
Hit:1 http://ap-south-1.ec2.archive.ubuntu.com/ubuntu noble InRelease
Get:2 http://ap-south-1.ec2.archive.ubuntu.com/ubuntu noble-updates InRelease [126 kB]
Get:3 http://ap-south-1.ec2.archive.ubuntu.com/ubuntu noble-backports InRelease [126 kB]
Get:4 http://security.ubuntu.com/ubuntu noble-security InRelease [126 kB]
Get:5 http://ap-south-1.ec2.archive.ubuntu.com/ubuntu noble-updates/main amd64 Packages [1,042 kB]
Fetched 3,615 kB in 2s (1,804 kB/s)
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
142 packages can be upgraded. Run 'apt list --upgradable' to see them.
```

*Hit* means the index was already current, *Get* means apt downloaded a newer one. `noble` is the code name for Ubuntu 24.04, and `noble-security` is where security fixes land first.

#### Search, inspect and compare versions

```bash
apt search --names-only '^nginx'
apt show nginx
apt policy openssl
```

*`apt search` looks through names and descriptions, `apt show` prints package details, and `apt policy` shows installed and candidate versions.*

```plaintext
openssl:
  Installed: 3.0.13-0ubuntu3.4
  Candidate: 3.0.13-0ubuntu3.5
  Version table:
     3.0.13-0ubuntu3.5 500
        500 http://ap-south-1.ec2.archive.ubuntu.com/ubuntu noble-updates/main amd64 Packages
        500 http://security.ubuntu.com/ubuntu noble-security/main amd64 Packages
 *** 3.0.13-0ubuntu3.4 100
        100 /var/lib/dpkg/status
     3.0.13-0ubuntu3 500
        500 http://ap-south-1.ec2.archive.ubuntu.com/ubuntu noble/main amd64 Packages
```

This one output tells you a lot. **Installed** is what runs now, **Candidate** is what apt would install next, and `***` marks the current version. The number 500 is the repository priority, which you will meet again in the Package Repositories topic.

---

## 4. Installing and Removing Packages

```bash
sudo apt install -y nginx
sudo apt install --no-install-recommends -y python3-pip
sudo apt install -y curl=8.5.0-2ubuntu10.6
sudo apt install ./node-exporter_1.8.2_amd64.deb
```

*Install with a yes answer, skip recommended extras, pin an exact version, or install a local .deb file and still let apt fetch its dependencies.*

The `./` in the last line matters. Without it apt thinks you mean a package name in the repository. With it, apt installs the local file and pulls any missing dependencies, which plain `dpkg -i` will not do.

#### Remove versus purge

```bash
sudo apt remove nginx
sudo apt purge nginx
sudo apt autoremove
```

*remove keeps config files in /etc, purge deletes them too, autoremove cleans dependencies nothing needs any more.*

#### Ask dpkg what is on the disk

```bash
dpkg -l openssl
dpkg -L curl | head -n 4
dpkg -S /usr/bin/curl
```

*`-l` lists status, `-L` lists the files a package installed, and `-S` finds which package owns a file.*

```plaintext
Desired=Unknown/Install/Remove/Purge/Hold
| Status=Not/Inst/Conf-files/Unpacked/halF-conf/Half-inst/trig-aWait/Trig-pend
|/ Err?=(none)/Reinst-required (Status,Err: uppercase=bad)
||/ Name           Version            Architecture Description
+++-==============-==================-============-=================================
ii  openssl        3.0.13-0ubuntu3.4  amd64        Secure Sockets Layer toolkit
/.
/usr
/usr/bin
/usr/bin/curl
curl: /usr/bin/curl
```

The two letters `ii` mean desired state install and current state installed. If you see `rc`, the package was removed but its config files are still there, which is exactly what `purge` cleans up.

---

## 5. Upgrading Without Surprises

This is where Trisha got hurt. There are three upgrade commands and they behave differently.

| Command | What it does | When to use it |
|---|---|---|
| apt upgrade | Upgrades installed packages, may add new dependencies, never removes anything | Routine patching in a maintenance window |
| apt full-upgrade | Upgrades everything and may remove packages to resolve conflicts | Planned upgrades after reading the plan carefully |
| apt install --only-upgrade pkg | Upgrades only the named packages if already installed | Targeted security fixes like Trisha's OpenSSL patch |
| apt-get upgrade | Like apt upgrade, but holds back any upgrade that needs a new package | Older scripts and conservative automation |

![Decision flow for patching from top to bottom. A black node, security alert: openssl needs a patch. Then sudo apt update to refresh the index. Then apt list --upgradable to see what is pending. Then a yellow node, decide the scope: one package or many? If one, install --only-upgrade and touch nothing else. If many, run apt upgrade -s to simulate and hold risky packages. Both paths end at a black node: verify the versions and the reboot flag.](../images/linux-apt-debianubuntu/1796021324006-540843581.png)

*Decide the scope of the change before apt touches anything.*

```bash
apt list --upgradable 2>/dev/null | grep -E 'ssl|postgresql'
sudo apt upgrade -s | grep '^Inst' | wc -l
sudo apt-mark hold postgresql-16
apt-mark showhold
```

*`-s` simulates without changing anything, and `apt-mark hold` stops a package from being upgraded until you unhold it.*

```plaintext
libssl3t64/noble-updates,noble-security 3.0.13-0ubuntu3.5 amd64 [upgradable from: 3.0.13-0ubuntu3.4]
openssl/noble-updates,noble-security 3.0.13-0ubuntu3.5 amd64 [upgradable from: 3.0.13-0ubuntu3.4]
postgresql-16/noble-updates,noble-security 16.10-0ubuntu0.24.04.1 amd64 [upgradable from: 16.9-0ubuntu0.24.04.1]
142
postgresql-16 set on hold.
postgresql-16
```

> **Note**
> 
> On Ubuntu, `apt upgrade` may say some packages are *kept back* or *deferred due to phasing*. Phased updates roll a new version out to a growing share of machines over a few days. That is normal and not an error.

---

## 6. apt in Scripts and Dockerfiles

Run `apt` inside a pipe and it prints *WARNING: apt does not have a stable CLI interface*. That warning is honest. For scripts, CI jobs and Dockerfiles, use `apt-get`, and make sure nothing stops to ask a question.

```bash
#!/usr/bin/env bash
set -euo pipefail

packages=(openssl libssl3t64)
apt_opts=(-q -y -o DPkg::Lock::Timeout=300)

sudo apt-get update -q
sudo DEBIAN_FRONTEND=noninteractive apt-get install "${apt_opts[@]}" --only-upgrade "${packages[@]}"
dpkg-query -W "${packages[@]}"

if [ -f /var/run/reboot-required ]; then
  echo "reboot needed on $(hostname)"
fi
```

*patch.sh: `DEBIAN_FRONTEND=noninteractive` stops config prompts, and the lock timeout waits up to 300 seconds if unattended-upgrades is already running instead of failing.*

The lock error Trisha hit on the second server looked like this. It means another apt or dpkg process, usually the nightly `unattended-upgrades` job, is busy. Never delete the lock file; wait for the other process or use the timeout option above.

```plaintext
E: Could not get lock /var/lib/dpkg/lock-frontend. It is held by process 2143 (unattended-upgr)
N: Be aware that removing the lock file is not a solution and may break your system.
E: Unable to acquire the dpkg frontend lock (/var/lib/dpkg/lock-frontend), is another process using it?
```

#### The Dockerfile pattern

```dockerfile
FROM ubuntu:24.04

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       ca-certificates=20240203 \
       curl=8.5.0-2ubuntu10.6 \
    && rm -rf /var/lib/apt/lists/*

CMD ["curl", "--version"]
```

*update and install in one RUN so the cache layer is never stale, skip recommends to save space, and delete the lists to shrink the image.*

Version pins make builds repeatable, but Ubuntu keeps only the latest version in each pocket. When a newer patch replaces the pinned one, the build fails and someone has to bump it. Many teams accept that trade, because a failing build is easier to notice than a silently changed image.

---

## 7. Trisha's Patch Rollout, Done Properly

On Monday morning Trisha ran the OpenSSL fix again on the remaining servers, this time with a plan.

1. **Check the scope:** `apt policy openssl` on one server confirmed the fixed version was in `noble-security`.
2. **Protect the database:** `sudo apt-mark hold postgresql-16` on the database hosts, to be patched later in a proper window.
3. **Patch only what was flagged:** the `patch.sh` script above upgraded just `openssl` and `libssl3t64`.
4. **Roll out one host at a time:** a small loop sent the script over SSH to each host listed in a text file.
5. **Verify:** `dpkg-query -W openssl` printed the fixed version on every host, and the scanner turned green.
6. **Restart what needs it:** services using the old library were restarted one by one behind the load balancer, so no user saw an error.

```bash
#!/usr/bin/env bash
set -euo pipefail

while read -r host; do
  echo "== ${host}"
  ssh "ubuntu@${host}" 'bash -s' < patch.sh
done < hosts.txt
```

*rollout.sh: ssh reads patch.sh on its standard input, so the loop keeps reading hosts.txt safely.*

```plaintext
== 10.0.1.14
openssl	3.0.13-0ubuntu3.5
libssl3t64	3.0.13-0ubuntu3.5
== 10.0.1.15
openssl	3.0.13-0ubuntu3.5
libssl3t64	3.0.13-0ubuntu3.5
```

> 💡 **What changed**
> 
> Trisha used the same apt as on Thursday. The difference was scope. Thursday's command said "change everything". Monday's commands said "change exactly these two packages, wait politely for locks, and prove it worked". All 17 servers were patched in 25 minutes with zero support calls.

---

## 8. Common Myths

**✅ Pros**

- Reality: apt update only refreshes the package lists; nothing installed changes.
- Reality: apt and apt-get share the same engine; apt is for people, apt-get for scripts.
- Reality: apt upgrade never removes packages; full-upgrade is the one that can.
- Reality: removing a lock file can corrupt the dpkg database; waiting is the fix.

**❌ Cons**

- Myth: apt update upgrades your software.
- Myth: apt replaced apt-get, so apt-get is deprecated.
- Myth: apt upgrade and full-upgrade are the same thing.
- Myth: when apt is locked, delete /var/lib/dpkg/lock and carry on.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running apt upgrade -y on production at peak time | Unrelated services restart mid traffic | Simulate with -s, patch in a window or use --only-upgrade |
| Installing without apt update first | 404 errors for versions that no longer exist | Run apt update just before installing |
| Separate RUN lines for update and install in Docker | A cached old index breaks later builds | Put update and install in the same RUN |
| Using dpkg -i for a .deb with dependencies | Package left half configured | Use apt install ./file.deb |
| Deleting dpkg lock files | Broken package database | Wait, or use -o DPkg::Lock::Timeout |
| Using remove when you meant a clean reinstall | Old config in /etc comes back | Use purge, then install again |

---

## 10. Interview Questions on This Topic

Package management questions come up early in Linux and DevOps rounds, often as a lead in to patching and Docker image questions.

| Question | What a strong answer includes |
|---|---|
| apt vs apt-get vs dpkg? | dpkg installs single files; apt-get and apt resolve dependencies from repos; apt for humans, apt-get for scripts |
| apt update vs apt upgrade? | update refreshes indexes only; upgrade installs newer versions |
| upgrade vs full-upgrade? | full-upgrade may remove packages to resolve conflicts; upgrade never removes |
| How do you stop one package upgrading? | apt-mark hold, checked with apt-mark showhold |
| How do you keep a Docker image small with apt? | One RUN, --no-install-recommends, rm -rf /var/lib/apt/lists/* |

#### A weak answer and a strong one

> apt is used to install software on Ubuntu. I use apt update and apt upgrade to keep servers updated.

> apt resolves dependencies from the repositories in sources.list.d and hands .deb files to dpkg, which records them in /var/lib/dpkg/status. For production patching I avoid a blind upgrade. I check apt policy, simulate with -s, hold packages like the database, and use install --only-upgrade for targeted fixes. In scripts I use apt-get with DEBIAN_FRONTEND=noninteractive and a lock timeout.

The strong answer shows the layers, a real patching method and script habits. Each part opens a follow up the candidate can handle.

---

## 11. Try This Today

This takes about 20 minutes on any free Ubuntu environment: WSL on Windows, Multipass on a Mac, a free tier EC2 instance, or simply `docker run -it ubuntu:24.04 bash`.

- **Refresh and inspect:** run `apt update`, then `apt list --upgradable` and `apt policy openssl`. Note the installed and candidate versions.
- **Install and trace:** install `tree`, then run `dpkg -L tree` and `dpkg -S /usr/bin/tree`.
- **Remove two ways:** run `apt remove tree`, check `dpkg -l tree`, then `apt purge tree` and check again.
- **Practise safety:** run `apt upgrade -s`, hold one package with `apt-mark hold`, and confirm it disappears from the simulated plan.
- **Read the history:** open `/var/log/apt/history.log` and find every command you just ran.

---

## 12. Key Takeaways

- dpkg installs single .deb files; apt and apt-get add repositories and dependency resolution on top.
- apt update refreshes the index; apt upgrade, full-upgrade and install --only-upgrade change software with different scope.
- apt policy, dpkg -l, dpkg -L and dpkg -S answer most "what is installed and why" questions.
- Use apt-get, DEBIAN_FRONTEND=noninteractive and a lock timeout in scripts, and one RUN with cleaned lists in Dockerfiles.
- Hold risky packages, simulate first, and patch only what you need on production.
- Next up is **yum/dnf (RHEL/CentOS)**, which shows how the Red Hat family installs, upgrades and rolls back packages with rpm underneath.
