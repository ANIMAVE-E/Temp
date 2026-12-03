# Dependency Management

*Linux › Package Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-dependency-management

Jiya was a DevOps engineer at a logistics startup in Pune that ran 14 Ubuntu 24.04 servers for its delivery tracking API. A vendor sent a monitoring agent as a single `.deb` file, and a teammate installed it on every server with `sudo dpkg -i` late on a Thursday. Nobody noticed the warning lines at the end of the output. The agent never started, but that was the smaller problem.

The next morning, Jiya started the monthly security patch run for an OpenSSL fix. On every single server, `apt upgrade` stopped with *Unmet dependencies* and refused to install anything. The patch window was 90 minutes, the security team wanted a report by noon, and Jiya spent the first hour logging into servers one by one, reading errors that all pointed to a package nobody remembered installing. The fix took two commands per server once Jiya understood what had gone wrong. This lesson is about that understanding.

![Map of this topic. A black header node labelled Dependency Management points to a dashed box with six parts. What it means, packages need packages. Kinds of links, Depends, Recommends and more. Reading the tree, with apt-cache and ldd. Broken dependencies, reading and fixing them. Holding and pinning, to freeze a version. And interview questions, what they really ask.](../images/linux-dependency-management/1796021324545-177822082.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Dependency Management Means

> 💡 **In one line**
> 
> Dependency management is how a package manager works out which other packages and library versions a package needs, installs them in the right order, and refuses changes that would leave the system in a broken state.

Almost no Linux program stands alone. `curl` needs the `libcurl` library, which needs OpenSSL for HTTPS, and nearly everything needs `libc6`, the C library. Instead of every program carrying its own copy of these libraries, Linux distributions share one copy and record the relationships in package metadata.

One OpenSSL update then patches every program that uses it, but someone has to track the whole web of relationships. On Ubuntu and Debian that job belongs to **apt**, which sits on top of the low level tool **dpkg**. On RHEL, Rocky Linux, Fedora and Amazon Linux it belongs to **dnf**, which sits on top of **rpm**.

> dpkg and rpm install exactly what you hand them. apt and dnf go and fetch everything else the package needs.

---

## 2. The Kinds of Dependency Links

A package does not just say "I need these". It declares several kinds of relationships, and each one changes what the package manager does.

| Field | Meaning | What apt does by default | Example |
|---|---|---|---|
| Depends | Hard requirement, the package will not work without it | Always installs it | curl Depends on libcurl4t64 |
| Pre-Depends | Must be fully installed before this package even unpacks | Installs and configures it first | Some core packages on libc6 |
| Recommends | Found together in almost all normal setups | Installs it unless told not to | Many tools recommend ca-certificates |
| Suggests | Nice extras | Does not install it | Documentation or plugins |
| Conflicts / Breaks | Cannot be installed together, or breaks a version | Removes or refuses one side | Two mail servers that both want port 25 |
| Provides | Offers a virtual name other packages can depend on | Lets any provider satisfy the need | Postfix provides mail-transport-agent |

Versions matter too. A Depends line often carries a version rule such as `libc6 (>= 2.34)` or an exact match like `libcurl4t64 (= 8.5.0-2ubuntu10.6)`. On RHEL the hard version is called `Requires`, and dnf also installs weak dependencies like Recommends by default.

---

## 3. How apt Resolves a Dependency Tree

When you install one package, apt does a lot of work before a single file lands on disk. It reads the package index that `apt update` downloaded, walks every Depends line recursively, checks that all the versions fit together, and only then hands the .deb files to dpkg in a safe order.

![How apt resolves dependencies, in two rows. First row: you ask with apt install nginx, apt reads the package index saved by apt update, then builds the tree from every Depends line, highlighted in yellow. Second row: apt checks the plan for versions and Conflicts, highlighted in yellow, then downloads the .deb files to the cache, and finally dpkg installs libraries first, shown in black.](../images/linux-dependency-management/1796021325181-568352281.png)

*apt plans the whole install first. dpkg only does the unpacking and configuring.*

The tree for nginx on Ubuntu 24.04 is small and shows the pattern clearly. Several branches end at the same shared library.

![Dependency tree for nginx, top to bottom. nginx, the package you asked for, shown in black, depends, among others, on three libraries: zlib1g, which gives gzip compression; libssl3t64, which gives TLS for HTTPS; and libpcre2-8-0, which handles regex in location blocks. All three point down to libc6, highlighted in yellow, which is shared by almost everything.](../images/linux-dependency-management/1796021325863-866374895.png)

*Many branches lead to the same shared library, which is why one library update can affect dozens of programs.*

> **Note**
> 
> The t64 suffix in names like libssl3t64 and libcurl4t64 comes from the 64 bit time_t transition in Ubuntu 24.04 and Debian 13. It is the same library, renamed so that old and new builds cannot be mixed by accident.

---

## 4. Reading Dependencies on Ubuntu and Debian

These commands only read metadata, so they are safe to run on any server. The outputs are from an Ubuntu 24.04 server; your versions will differ.

#### What does a package need?

```bash
apt-cache depends curl
```

*Lists the direct dependencies of curl from the package index.*

```plaintext
curl
  Depends: libc6
  Depends: libcurl4t64
  Depends: zlib1g
```

```bash
apt show curl 2>/dev/null | grep -E '^(Version|Depends):'
```

*`apt show` gives the full record with version rules. `2>/dev/null` hides the warning that apt has no stable CLI interface.*

```plaintext
Version: 8.5.0-2ubuntu10.6
Depends: libc6 (>= 2.34), libcurl4t64 (= 8.5.0-2ubuntu10.6), zlib1g (>= 1:1.1.4)
```

#### Who needs this package?

```bash
apt-cache rdepends --installed libjq1
```

*Reverse dependencies: which installed packages would break if this one went away.*

```plaintext
libjq1
Reverse Depends:
  jq
```

#### What would an install really pull in?

```bash
apt-get install -s imagemagick | grep -c '^Inst'
apt-get install -s --no-install-recommends imagemagick | grep -c '^Inst'
```

*`-s` simulates the install without changing anything. Counting the Inst lines shows how many packages would land.*

```plaintext
112
38
```

On a minimal Ubuntu 24.04 server, skipping Recommends cut the install from 112 packages to 38 in this test.

#### Which shared libraries does a binary load?

```bash
ldd /usr/bin/curl | head -4
```

*`ldd` works below the package level and shows the actual .so files a program loads at run time.*

```plaintext
	linux-vdso.so.1 (0x00007ffc6a1f2000)
	libcurl.so.4 => /lib/x86_64-linux-gnu/libcurl.so.4 (0x00007f3b1c6a5000)
	libz.so.1 => /lib/x86_64-linux-gnu/libz.so.1 (0x00007f3b1c689000)
	libc.so.6 => /lib/x86_64-linux-gnu/libc.so.6 (0x00007f3b1c400000)
```

If a library is missing, ldd prints a line like `libjq.so.1 => not found`. That one line explains most "error while loading shared libraries" crashes.

---

## 5. The Same Jobs on RHEL, Rocky and Amazon Linux

The ideas carry over directly to the RPM world. Only the commands change.

| Job | Ubuntu / Debian | RHEL 9, Rocky, Amazon Linux 2023 |
|---|---|---|
| Direct dependencies | apt-cache depends nginx | dnf repoquery --requires nginx |
| Dependencies of an installed package | dpkg -s nginx | rpm -qR nginx |
| Reverse dependencies | apt-cache rdepends --installed pkg | dnf repoquery --installed --whatrequires pkg |
| Which package provides a file | dpkg -S /usr/bin/jq (installed only) | dnf provides /usr/bin/jq |
| Install a local file with its deps | apt install ./file.deb | dnf install ./file.rpm |
| Repair a half finished install | apt --fix-broken install | dnf check, then dnf history undo |
| Remove unused dependencies | apt autoremove | dnf autoremove |
| Freeze a version | apt-mark hold pkg | dnf versionlock add pkg (versionlock plugin) |

---

## 6. Fixing Broken Dependencies: Jiya's Patch Run, Replayed

Here is what had actually happened. `dpkg -i` unpacked the agent but could not configure it, because the agent depended on `libjq1` and dpkg does not download anything. The package sat half installed, and apt refuses to make any other change while the system has an unmet dependency.

```plaintext
dpkg: dependency problems prevent configuration of monitor-agent:
 monitor-agent depends on libjq1 (>= 1.6); however:
  Package libjq1 is not installed.

dpkg: error processing package monitor-agent (--install):
 dependency problems - leaving unconfigured
Errors were encountered while processing:
 monitor-agent
```

This is the part of Thursday's output that nobody read. On Friday, `apt upgrade` printed this on every server:

```plaintext
You might want to run 'apt --fix-broken install' to correct these.
The following packages have unmet dependencies:
 monitor-agent : Depends: libjq1 (>= 1.6) but it is not installed
E: Unmet dependencies. Try 'apt --fix-broken install' with no packages (or specify a solution).
```

Once Jiya read the message instead of skimming it, the fix took about two minutes per server.

1. **See the state:** `dpkg -l monitor-agent` shows `iU`, meaning installed but unpacked and not configured.
2. **Preview the repair:** `apt-get -s --fix-broken install` shows apt plans to install libjq1 and libonig5 and remove nothing.
3. **Repair:** `sudo apt --fix-broken install -y` pulls in the missing libraries and finishes configuring the agent.
4. **Patch:** `sudo apt upgrade -y` now runs and installs the OpenSSL fix.
5. **Verify:** `apt list --upgradable` is empty and `systemctl is-active monitor-agent` prints *active*.
6. **Prevent it:** the team runbook now says to install vendor files with `sudo apt install ./monitor-agent_2.4.1_amd64.deb`.

```bash
sudo apt install ./monitor-agent_2.4.1_amd64.deb
```

*The leading ./ tells apt this is a local file. apt then resolves its dependencies from your repositories.*

```plaintext
Note, selecting 'monitor-agent' instead of './monitor-agent_2.4.1_amd64.deb'
The following NEW packages will be installed:
  libjq1 libonig5 monitor-agent
0 upgraded, 3 newly installed, 0 to remove and 0 not upgraded.
```

Jiya then ran the repair across all 14 servers with Ansible in under ten minutes and sent the patch report at 11:40.

> 💡 **What changed**
> 
> The servers were never really broken. apt was protecting them by refusing to stack new changes on top of a half finished one. The skill is reading the dependency message, previewing the fix with -s, and installing local files through apt so the tree is resolved before anything is unpacked.

---

## 7. Holding, Pinning and Lean Installs

Sometimes you want apt to leave a version alone, for example when an app is certified only on a particular nginx version.

```bash
sudo apt-mark hold nginx nginx-common
apt-mark showhold
```

*A hold stops upgrades of these packages until you run `apt-mark unhold`.*

```plaintext
nginx set on hold.
nginx-common set on hold.
nginx
nginx-common
```

For finer control, an apt preferences file pins a version pattern. A priority above 1000 even allows a downgrade to that version.

```plaintext
Package: nginx nginx-common
Pin: version 1.24.0*
Pin-Priority: 1001
```

*Saved as /etc/apt/preferences.d/nginx. Check the effect with apt-cache policy nginx.*

To stop Recommends from piling up on every server, add a one line apt setting.

```plaintext
APT::Install-Recommends "false";
```

*Saved as /etc/apt/apt.conf.d/99-no-recommends.*

In Dockerfiles, the same idea keeps images small. Each install skips Recommends and cleans the package lists in the same layer.

```dockerfile
FROM ubuntu:24.04
RUN apt-get update \
    && apt-get install -y --no-install-recommends imagemagick \
    && rm -rf /var/lib/apt/lists/*
```

*Pin exact package versions too when you need builds to be fully repeatable.*

> **Note**
> 
> A hold is a promise to come back. Held packages miss security updates, so write down why each hold exists and review the list with apt-mark showhold every patch cycle.

---

## 8. Common Myths

**✅ Pros**

- Reality: apt refusing to continue is a safety feature that keeps the system consistent.
- Reality: dpkg -i never fetches dependencies; apt install ./file.deb does.
- Reality: Recommends are optional, and skipping them is normal on servers and in images.
- Reality: apt autoremove only removes packages that were pulled in automatically and are no longer needed.

**❌ Cons**

- Myth: Unmet dependencies means the server is broken and needs a rebuild.
- Myth: dpkg -i and apt install do the same thing for a local file.
- Myth: every package apt suggests installing is required for the program to work.
- Myth: autoremove deletes random packages, so it should never be run.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Installing vendor files with dpkg -i | Missing dependencies leave the package half installed and block apt | Use apt install ./file.deb or dnf install ./file.rpm |
| Forcing with --force-depends | The program installs but crashes at run time | Find and install the real dependency |
| Downloading random .so files from the internet | Wrong versions, security risk, apt does not track them | Use dpkg -S or dnf provides to find the right package |
| Holding packages and forgetting | Security patches silently skipped for months | Document every hold and review apt-mark showhold |
| Installing with Recommends in images | Images grow by hundreds of MB | Use --no-install-recommends |
| Mixing repos from different releases | Version conflicts and t64 style name clashes | Use repos built for your exact release |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it shows whether you understand package managers or just copy install commands.

| Question | What a strong answer includes |
|---|---|
| What is the difference between dpkg and apt? | dpkg installs one file and only checks deps; apt resolves and downloads them from repos |
| apt says Unmet dependencies. What do you do? | Read the package named, preview with -s, run apt --fix-broken install |
| Depends vs Recommends? | Hard requirement versus default extra; --no-install-recommends skips the second |
| How do you find which package gives a missing library? | ldd to see not found, then dnf provides or apt-file search |
| How do you stop a package from upgrading? | apt-mark hold or a preferences pin; dnf versionlock; and the patching risk |

#### A weak answer and a strong one

> If dependencies break, I run apt --fix-broken install and it fixes everything.

> First I read which package has the unmet dependency. Usually someone installed a local file with dpkg -i, which does not fetch dependencies. I run apt-get -s --fix-broken install to see what apt plans, and if it only adds libraries I let it run. If it wants to remove something important, I stop and look at holds and repo mismatches. Going forward, local files go through apt install ./file.deb. I fixed exactly this on 14 servers during a patch window.

The strong answer finds the cause, previews before acting, knows when the fix itself is dangerous and ends with real experience.

---

## 11. Try This Today

Use a free Ubuntu environment: WSL, a Multipass VM or a free tier cloud instance. Everything here is safe to undo.

- **Read a tree:** run `apt-cache depends curl` and `apt-cache rdepends --installed libc6 | wc -l` to see how many packages lean on libc6.
- **Simulate:** compare `apt-get install -s imagemagick | grep -c '^Inst'` with the same command plus `--no-install-recommends`.
- **Break and fix:** run `apt download jq`, then `sudo dpkg -i jq_*.deb` on a system without libjq1, read the error, and fix it with `sudo apt --fix-broken install`.
- **Hold:** run `sudo apt-mark hold curl`, check `apt-mark showhold`, then `sudo apt-mark unhold curl`.

---

## 12. Key Takeaways

- Packages declare Depends, Recommends, Suggests, Conflicts and Provides, and the package manager acts on each one differently.
- dpkg and rpm install single files; apt and dnf resolve the whole dependency tree from repositories.
- Install local package files with apt install ./file.deb or dnf install ./file.rpm, never dpkg -i alone.
- Unmet dependencies is apt protecting you; preview the repair with -s, then run apt --fix-broken install.
- Holds and pins freeze versions on purpose, and every one of them needs a review date.
- Next up is **Shell Types**, which starts the shell scripting module by explaining sh, bash, zsh and the other shells you will meet on servers.
