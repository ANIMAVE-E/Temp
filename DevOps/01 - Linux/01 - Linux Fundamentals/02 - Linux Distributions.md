# Linux Distributions

*Linux › Linux Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-linux-distributions

Aarav joined a logistics startup in Pune as its first platform engineer. The company ran 22 servers on AWS that four different developers had launched over three years. Nobody had a list. When Aarav finally checked them one by one, the fleet looked like a museum: 9 servers on Ubuntu 20.04, 7 on Amazon Linux 2, 4 on CentOS 7 and 2 on Ubuntu 22.04.

The trouble started with a bank that wanted to use the startup's delivery tracking API. The bank's security team sent a questionnaire, and one question was simple: are all servers on a supported operating system that still gets security patches? Aarav checked. CentOS 7 had stopped getting updates on 30 June 2024. Ubuntu 20.04 had left standard support in May 2025. A contract worth ₹40 lakh a year depended on the answer, and the honest answer was no.

To make it worse, Aarav's new setup script used `apt-get` and failed on 11 of the 22 servers, because Amazon Linux and CentOS do not have apt at all. Same kernel underneath, different tools on top. This topic explains why, and how to pick a distro you will not regret.

![Map of this topic. At the top is Linux Distributions. Below it are six parts: what a distro is, the kernel plus everything else. The big families, Debian, Red Hat and others. Which one am I on, using /etc/os-release. Package managers, apt, dnf and apk. Release cycles, LTS, rolling and end of life. And interview questions, what they really ask.](../images/linux-linux-distributions/1796020711330-431193547.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Distribution Actually Is

> 💡 **In one line**
> 
> A Linux distribution, or distro, is a complete operating system built around the Linux kernel, bundling system tools, libraries, an init system, a package manager, default settings and a promise of updates for a fixed number of years.

With just a kernel you cannot log in, list files or install nginx. A distribution adds everything else and tests it together. Ubuntu, Debian, Red Hat Enterprise Linux (RHEL), Rocky Linux, Amazon Linux and Alpine all share the same kernel project, but each makes its own choices.

- **Kernel:** the same Linux kernel everywhere, though each distro picks a version and adds its own patches.
- **C library:** glibc on almost every server distro; Alpine uses the smaller musl instead.
- **Core tools:** bash, coreutils (ls, cp, cat), grep, sed. Alpine uses BusyBox, a single small binary that provides most of these.
- **Init system:** systemd on Ubuntu, Debian, RHEL and Amazon Linux. It starts services at boot and gives you `systemctl`.
- **Package manager:** apt with .deb files, dnf with .rpm files, apk on Alpine, zypper on SUSE.
- **Support promise:** how long security patches arrive. For servers, this matters more than anything else on the list.

---

## 2. The Big Families

There are hundreds of distributions, but on servers you meet only a handful, and they fall into a few families. Once you know the family, you know the package manager, the config file paths and most of the commands.

![Family tree of server distributions. At the top is the Linux kernel plus GNU and open source tools. Two branches come from it: Debian, community run with .deb and apt, and Fedora, community run with .rpm and dnf. Debian leads to Ubuntu, from Canonical with LTS releases. Fedora leads to CentOS Stream, the preview of the next RHEL, and to Amazon Linux 2023, built for AWS. CentOS Stream leads to RHEL, with paid support for 10 years. RHEL leads to Rocky Linux and AlmaLinux, free RHEL rebuilds.](../images/linux-linux-distributions/1796020712117-310305953.png)

*Know the family and you know the package manager, the paths and most of the commands.*

| Family | Common members | Packages and tool | Where you meet it |
|---|---|---|---|
| Debian | Debian, Ubuntu | .deb with apt and dpkg | Cloud VMs, startups, CI runners, many container images |
| Red Hat | RHEL, Rocky Linux, AlmaLinux, CentOS Stream, Fedora | .rpm with dnf and rpm | Banks, telecom, government, OpenShift clusters |
| Amazon | Amazon Linux 2023 | .rpm with dnf | EC2, ECS and EKS nodes on AWS |
| Alpine | Alpine Linux | .apk with apk | Small container images |
| SUSE | SUSE Linux Enterprise Server, openSUSE | .rpm with zypper | SAP workloads, some European enterprises |

> 💡 **Same kernel, different everything else**
> 
> When a script works on one server and fails on another, do not blame Linux. Check the distribution first. The package names, the package manager, even the default firewall tool can differ while the kernel underneath behaves the same way.

A history note that helps in interviews: CentOS Linux used to be a free rebuild of RHEL. Red Hat ended CentOS Linux 8 in December 2021 and CentOS Linux 7 in June 2024. **CentOS Stream** now sits just ahead of RHEL instead of after it, and Rocky Linux and AlmaLinux filled the gap as free, RHEL compatible rebuilds.

---

## 3. Which Distro Am I On?

Check this first on any unfamiliar server. Every modern distro has `/etc/os-release`.

```bash
cat /etc/os-release
```

*The standard place for the distro name, version and family.*

On an Ubuntu 24.04 server on AWS the output looks like this; your point release will differ.

```plaintext
PRETTY_NAME="Ubuntu 24.04.3 LTS"
NAME="Ubuntu"
VERSION_ID="24.04"
VERSION="24.04.3 LTS (Noble Numbat)"
VERSION_CODENAME=noble
ID=ubuntu
ID_LIKE=debian
HOME_URL="https://www.ubuntu.com/"
```

On an Amazon Linux 2023 instance the same command shows a different family:

```plaintext
NAME="Amazon Linux"
VERSION="2023"
ID="amzn"
ID_LIKE="fedora"
VERSION_ID="2023"
PLATFORM_ID="platform:al2023"
PRETTY_NAME="Amazon Linux 2023.9.20251110"
```

Two fields matter most. `ID` is the exact distro, and `ID_LIKE` names the family it follows. Ubuntu says it is like Debian, Amazon Linux says it is like Fedora, and Rocky Linux says `ID_LIKE="rhel centos fedora"`. Scripts should read these fields instead of guessing.

#### Two quicker checks

```bash
hostnamectl | grep -E 'Operating System|Kernel'
cat /etc/debian_version /etc/redhat-release 2>/dev/null
```

*`hostnamectl` works on any systemd distro. The family specific files exist only on their own family.*

```plaintext
  Operating System: Ubuntu 24.04.3 LTS
            Kernel: Linux 6.14.0-1015-aws
trixie/sid
```

The last line surprises people. Ubuntu is built from Debian's testing branch, so `/etc/debian_version` shows a Debian codename. Trust `/etc/os-release`.

---

## 4. Package Managers Side by Side

| Task | Debian and Ubuntu | RHEL, Rocky, Amazon Linux | Alpine |
|---|---|---|---|
| Refresh package lists | sudo apt update | sudo dnf makecache | apk update |
| Install a package | sudo apt install nginx | sudo dnf install nginx | apk add nginx |
| Upgrade everything | sudo apt upgrade | sudo dnf upgrade | apk upgrade |
| Search | apt search redis | dnf search redis | apk search redis |
| List installed | dpkg -l or apt list --installed | rpm -qa or dnf list --installed | apk info |
| Remove | sudo apt remove nginx | sudo dnf remove nginx | apk del nginx |

Package *names* also differ. The Apache web server is `apache2` on Ubuntu and `httpd` on RHEL family systems, and its config lives in `/etc/apache2` on one and `/etc/httpd` on the other. This is exactly the kind of thing that broke Aarav's script.

#### A script that works across families

Here is the fixed version of Aarav's setup script. It reads `ID` and `ID_LIKE` from `/etc/os-release` and picks the right package manager.

```bash
#!/usr/bin/env bash
set -euo pipefail

pkg="${1:-nginx}"

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root or with sudo" >&2
  exit 1
fi

distro=$(awk -F= '$1=="ID"{gsub(/"/,"",$2); print $2}' /etc/os-release)
like=$(awk -F= '$1=="ID_LIKE"{gsub(/"/,"",$2); print $2}' /etc/os-release)

case " $distro $like " in
  *" debian "*|*" ubuntu "*)
    apt-get update -q
    apt-get install -y "$pkg"
    ;;
  *" rhel "*|*" fedora "*|*" amzn "*)
    dnf install -y "$pkg"
    ;;
  *" alpine "*)
    apk add --no-cache "$pkg"
    ;;
  *" suse "*)
    zypper --non-interactive install "$pkg"
    ;;
  *)
    echo "Unsupported distro: $distro" >&2
    exit 1
    ;;
esac

echo "Installed $pkg on $distro"
```

*install-pkg.sh: `awk` pulls the value after `ID=` and strips quotes. Wrapping the values in spaces lets `case` match whole words inside `ID_LIKE`.*

```bash
chmod +x install-pkg.sh
sudo ./install-pkg.sh nginx
```

On an Amazon Linux 2023 instance the end of the output looks like this (trimmed); your package versions will differ:

```plaintext
Dependencies resolved.
...
Installed:
  nginx-1:1.28.0-1.amzn2023.0.2.x86_64
  nginx-core-1:1.28.0-1.amzn2023.0.2.x86_64
  nginx-filesystem-1:1.28.0-1.amzn2023.0.2.noarch

Complete!
Installed nginx on amzn
```

---

## 5. Release Cycles and End of Life

Every distro release has an **end of life** (EOL) date. After that date, no more security patches arrive. A server on an EOL release keeps running, which is exactly why teams forget about it until an audit or a breach.

| Distro | Release style | Support length (standard) |
|---|---|---|
| Ubuntu LTS (22.04, 24.04, 26.04) | New LTS every 2 years in April | 5 years, up to 10 or more with Ubuntu Pro |
| Ubuntu interim (for example 25.10) | Every 6 months | 9 months only, not for servers |
| Debian stable (12, 13) | Roughly every 2 years | About 3 years, then about 2 more through Debian LTS |
| RHEL (9, 10) | Major release about every 3 years | 10 years, extendable with paid add ons |
| Rocky Linux, AlmaLinux | Follow RHEL releases | Match the RHEL major version's life |
| Amazon Linux 2023 | Quarterly minor updates | Until 2029 |
| Alpine | Twice a year | About 2 years per branch |

Ubuntu Pro is free for personal use on up to five machines. For company servers it is paid, so the cheaper habit is to upgrade before standard support ends.

---

## 6. Choosing a Distro for the Job

There is no single best distro, only a best fit for each job.

![Decision flow for choosing a distro. First question in yellow: need vendor support and certifications? If yes, pick RHEL or SUSE Linux Enterprise. If no, next question: is it a container base image? If yes, pick Debian slim or Alpine, small and patched. If no, next question: AWS only and AWS tooling first? If yes, pick Amazon Linux 2023. If no, pick Ubuntu LTS or Rocky Linux and AlmaLinux. Every final choice is in black.](../images/linux-linux-distributions/1796020712977-367211043.png)

*Three questions settle most distro choices.*

- **Enterprise with compliance needs:** RHEL is common in banks, insurance and telecom because of paid support, long life and certifications. OpenShift runs on Red Hat Enterprise Linux CoreOS.
- **Startups and general servers:** Ubuntu LTS, with a huge community and fresh packages.
- **AWS heavy teams:** Amazon Linux 2023 is tuned for EC2 and ships with AWS tools. It is built mainly for AWS, so the skills transfer less to other clouds.
- **Container images:** debian slim images give glibc compatibility at a small size. Alpine is even smaller, but its musl library can break some prebuilt binaries and Python wheels.

---

## 7. Aarav's Fleet, Fixed Properly

Aarav did not fix all 22 servers in one weekend. The plan took three weeks.

1. **Inventory first:** ran `grep PRETTY_NAME /etc/os-release` on every server through AWS Systems Manager Run Command and saved the list in a sheet with EOL dates.
2. **Pick one standard:** Ubuntu 24.04 LTS for all app servers, so there is one package manager and one set of paths to learn.
3. **Replace, do not upgrade in place:** the 4 CentOS 7 servers had no supported upgrade path to Ubuntu, so new servers were built and traffic moved behind the load balancer.
4. **Upgrade the Ubuntu 20.04 servers:** rebuilt from a fresh 24.04 image with the new setup script, then switched over one at a time.
5. **Retire Amazon Linux 2:** its support window was ending, so those 7 servers moved to Ubuntu 24.04 as well.
6. **Prevent drift:** the launch template now allows only the approved Ubuntu 24.04 image, and a calendar reminder sits 12 months before its standard support ends in 2029.

The bank's questionnaire went back with a clean yes. Patching dropped from four separate procedures to one.

---

## 8. Common Myths

**✅ Pros**

- Reality: once you know two families, Debian and Red Hat, you can work on almost any server.
- Reality: Ubuntu is used in production by many large companies, not just on laptops.
- Reality: CentOS Stream is a real project, but it runs ahead of RHEL, so it is not a drop in rebuild.
- Reality: Alpine is great for small images, but musl differences mean you must test, not assume.

**❌ Cons**

- Myth: every distro is so different that you must learn each one from scratch.
- Myth: Ubuntu is a desktop distro and serious companies never run it on servers.
- Myth: CentOS is still the free copy of RHEL, just renamed.
- Myth: Alpine is always the best base image because it is the smallest.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using an interim Ubuntu release on a server | Support ends after 9 months | Use an LTS release for anything long lived |
| Ignoring end of life dates | No security patches, failed audits | Track every server's distro and EOL date in one place |
| Hardcoding apt in scripts | Script fails on dnf based servers | Read ID and ID_LIKE from /etc/os-release, or use Ansible |
| Running five distros in one fleet | Five patching processes, five sets of paths | Standardise on one, two at most |
| Switching every image to Alpine blindly | musl breaks some binaries and Python wheels | Test first, or use a debian slim image |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Linux distribution? | Kernel plus tools, libraries, init system, package manager and a support promise |
| Debian family vs Red Hat family? | apt and .deb versus dnf and .rpm, different package names and paths |
| How do you find the distro on a server? | cat /etc/os-release, the ID and ID_LIKE fields |
| What happened to CentOS? | CentOS Linux ended, CentOS Stream is upstream of RHEL, Rocky and AlmaLinux replace the old role |
| Which distro would you choose for production? | Depends on support needs, cloud, containers; always an LTS or enterprise release |

#### A weak answer and a strong one

> A distribution is a type of Linux, like Ubuntu or CentOS. I mostly use Ubuntu because it is easy.

> A distribution is the Linux kernel plus the tools, libraries, systemd and a package manager, released with a support window. The main server families are Debian with apt and Red Hat with dnf. I check /etc/os-release first on any new server. In my last role I found four CentOS 7 servers that had stopped getting patches in June 2024 and moved them to Ubuntu 24.04 LTS.

The strong answer defines the term, names the families, shows a habit and ends with real work, including awareness of end of life.

---

## 11. Try This Today

If Docker is installed, you can explore four distros in ten minutes without creating a single VM.

```bash
docker run --rm ubuntu:24.04 cat /etc/os-release
docker run --rm debian:trixie-slim cat /etc/os-release
docker run --rm amazonlinux:2023 cat /etc/os-release
docker run --rm alpine:3.22 cat /etc/os-release
```

- **Compare:** write down ID and ID_LIKE for each one.
- **Install curl in each:** `apt-get update && apt-get install -y curl` on Ubuntu and Debian, `dnf install -y curl` on Amazon Linux, `apk add curl` on Alpine. Run each inside `docker run --rm -it IMAGE sh`.
- **Check the size:** run `docker images` and note how much smaller Alpine is.
- **No Docker?:** use a free Killercoda playground or a free tier EC2 instance.

---

## 12. Key Takeaways

- A distribution is the Linux kernel plus tools, libraries, an init system, a package manager and a support promise.
- The two families you must know are Debian (apt, .deb) and Red Hat (dnf, .rpm).
- `/etc/os-release` tells you the distro; ID and ID_LIKE are what scripts should read.
- Use LTS or enterprise releases on servers and track every end of life date.
- Pick by job: RHEL for support and compliance, Ubuntu LTS as a general default, Amazon Linux 2023 on AWS, slim or Alpine images for containers.
- Next up is **Linux Kernel**, which opens up the core every distribution shares and shows what it actually does for your apps.
