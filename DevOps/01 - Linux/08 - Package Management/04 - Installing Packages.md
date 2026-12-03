# Installing Packages

*Linux › Package Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-installing-packages

Pranav was the only DevOps engineer at a logistics startup in Pune that tracked about 40,000 parcels a day. Sales had closed a big ecommerce client, and the team needed 12 new Ubuntu servers on AWS by Monday. Pranav had a checklist on a Google Doc: SSH in, run `sudo apt install nginx`, install curl and jq, copy the config, restart. Each server took about 25 minutes because the commands were typed by hand and every now and then a purple screen popped up asking a question.

By Sunday night 11 servers were fine and one was not. On that box the config test failed with an unknown directive error. Pranav spent two hours comparing files before noticing the real difference: an engineer had added the official nginx.org repository on that machine a month earlier, so `apt install nginx` pulled a newer nginx with a different module set. Same command, different result. On Monday the client's first traffic hit the load balancer, and one in twelve requests failed for 40 minutes.

Nothing about apt was broken. Pranav simply did not know what an install really does, where the version comes from, and how to make every server end up identical. This lesson covers exactly that.

![Map of this topic. A black header node says Installing Packages and points to six parts in two rows. Top row: what install does, resolve, download and unpack, in yellow. apt and dnf, the daily commands. Local package files, .deb and .rpm safely. Bottom row: pinning versions, the same build on every server, in yellow. Scripts and images, bash, Dockerfile and Ansible. And interview questions, what they really ask, in grey.](../images/linux-installing-packages/1796021264732-31853262.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Installing a Package Means

> 💡 **In one line**
> 
> Installing a package means asking the package manager to find the software in a repository, work out every dependency it needs, download them, and hand them to the low level tool (dpkg or rpm) that places the files, records them in a database and runs the setup scripts.

A package is an archive with three things inside: the files themselves (binaries, default configs, man pages), metadata (name, version, architecture, dependencies) and small scripts that run before and after the files land. On Debian and Ubuntu the format is `.deb`. On RHEL, Rocky Linux, AlmaLinux, Fedora and Amazon Linux it is `.rpm`.

There are two layers of tools. The low level tools, `dpkg` and `rpm`, install one file you give them and do not fetch anything. The high level tools, `apt` and `dnf`, talk to repositories, solve dependencies and then call the low level tool for you. In daily work you almost always use the high level tool.

---

## 2. What Happens When You Press Enter

Pranav's mystery made sense once the steps were clear. The version you get depends on the index your server has, and the index depends on which repositories that server trusts.

![Flow of one install in two rows. Top row from left to right: you run apt install nginx. apt reads the local package index in /var/lib/apt/lists. apt resolves dependencies, for example nginx needs nginx-common, highlighted in yellow. Bottom row: apt downloads the .deb files into /var/cache/apt/archives. dpkg unpacks them and runs the postinst scripts, highlighted in yellow. The final black node says installed, with the binary, config and service in place.](../images/linux-installing-packages/1796021265368-859343078.png)

*apt plans the install. dpkg does the actual work on disk.*

- **Index:** `apt update` downloads the list of available packages from every configured repository. apt never searches the internet during an install; it reads this local copy.
- **Candidate:** if two repositories offer the same package, apt picks the one with the higher priority, then the higher version. That is how Pranav's odd server ended up with a different nginx.
- **Cache:** downloaded files sit in `/var/cache/apt/archives` on Debian family systems and under `/var/cache/dnf` on RHEL family systems.
- **Maintainer scripts:** `preinst` and `postinst` create users, set permissions and, on Ubuntu, usually enable and start the service.

---

## 3. Installing with apt on Ubuntu and Debian

The basic flow is refresh the index, look before you leap, then install. The output below is from an Ubuntu 24.04 server on AWS in Mumbai; your version numbers may be newer.

```bash
sudo apt update
apt-cache policy nginx
```

*`apt-cache policy` shows the installed version, the candidate apt will pick, and which repository each version comes from.*

```plaintext
nginx:
  Installed: (none)
  Candidate: 1.24.0-2ubuntu7.1
  Version table:
     1.24.0-2ubuntu7.1 500
        500 http://ap-south-1.ec2.archive.ubuntu.com/ubuntu noble-updates/main amd64 Packages
     1.24.0-2ubuntu7 500
        500 http://ap-south-1.ec2.archive.ubuntu.com/ubuntu noble/main amd64 Packages
```

If Pranav had run this on the odd server, a third line pointing at `nginx.org` with a higher version would have explained everything in ten seconds.

```bash
sudo apt install nginx
```

*Install the candidate version plus anything it depends on. apt shows a plan and asks for confirmation.*

```plaintext
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
The following additional packages will be installed:
  nginx-common
Suggested packages:
  fcgiwrap nginx-doc ssl-cert
The following NEW packages will be installed:
  nginx nginx-common
0 upgraded, 2 newly installed, 0 to remove and 0 not upgraded.
Need to get 564 kB of archives.
After this operation, 1596 kB of additional disk space will be used.
Do you want to continue? [Y/n]
```

#### Flags you will use every week

| Command or flag | What it does | When to use it |
|---|---|---|
| `apt install -y pkg` | Answers yes to the confirmation | Scripts and automation |
| `apt install pkg=VERSION` | Installs an exact version | Production, so every server matches |
| `--no-install-recommends` | Skips recommended extras, keeps hard dependencies | Containers and small servers |
| `apt-get install -s pkg` | Simulates and prints the plan, changes nothing | Before touching a production box |
| `apt show pkg` | Shows description, size and dependencies | Checking what you are about to add |
| `apt install --reinstall pkg` | Puts the package files back | Someone deleted a binary by mistake |

> **Note**
> 
> Use `apt` when you type commands yourself and `apt-get` in scripts. apt prints "WARNING: apt does not have a stable CLI interface. Use with caution in scripts." because its output format can change between releases, while apt-get stays stable.

---

## 4. Installing with dnf on RHEL, Rocky and Amazon Linux

On the RHEL family the idea is the same, but dnf refreshes its metadata on its own when the cache is old, so there is no separate update step before an install. The output below is from an Amazon Linux 2023 instance; versions and sizes will differ on your machine.

```bash
dnf info nginx
sudo dnf install nginx
```

*`dnf info` shows the version and repository. `dnf install` prints a transaction table and asks before it changes anything.*

```plaintext
Dependencies resolved.
================================================================================
 Package                 Arch     Version                  Repository      Size
================================================================================
Installing:
 nginx                   x86_64   1:1.24.0-1.amzn2023.0.4  amazonlinux     32 k
Installing dependencies:
 generic-logos-httpd     noarch   18.0.0-12.amzn2023.0.3   amazonlinux     19 k
 gperftools-libs         x86_64   2.9.1-1.amzn2023.0.3     amazonlinux    308 k
 libunwind               x86_64   1.4.0-5.amzn2023.0.2     amazonlinux     66 k
 nginx-core              x86_64   1:1.24.0-1.amzn2023.0.4  amazonlinux    586 k
 nginx-filesystem        noarch   1:1.24.0-1.amzn2023.0.4  amazonlinux    9.1 k
 nginx-mimetypes         noarch   2.1.49-3.amzn2023.0.3    amazonlinux     21 k

Transaction Summary
================================================================================
Install  7 Packages

Total download size: 1.0 M
Installed size: 3.4 M
Is this ok [y/N]:
```

Notice the `1:` before the version. That is the **epoch**, a number that overrides normal version comparison when a project changes its numbering scheme. Debian packages have epochs too, written the same way.

| Task | Debian and Ubuntu | RHEL, Rocky, Amazon Linux |
|---|---|---|
| Refresh index | `sudo apt update` | Automatic, or `sudo dnf makecache` |
| Install | `sudo apt install nginx` | `sudo dnf install nginx` |
| Exact version | `nginx=1.24.0-2ubuntu7.1` | `nginx-1.24.0-1.amzn2023.0.4` |
| Skip optional extras | `--no-install-recommends` | `--setopt=install_weak_deps=False` |
| Dry run | `apt-get install -s` | `dnf install --assumeno` |
| Service after install | Usually enabled and started | Installed but stopped; run `systemctl enable --now` |

---

## 5. Installing a Local .deb or .rpm File

Some tools, such as vendor agents or internal builds, come as a single file. The wrong way is to hand it straight to the low level tool, because dpkg and rpm do not fetch dependencies.

```bash
sha256sum mongodb-database-tools-ubuntu2404-x86_64-100.10.0.deb
sudo apt install ./mongodb-database-tools-ubuntu2404-x86_64-100.10.0.deb
```

*Check the checksum against the vendor's page first. The `./` tells apt this is a file, not a package name, and apt resolves its dependencies from your repositories.*

```bash
sudo dnf install ./datadog-agent-7.60.0-1.x86_64.rpm
```

*The same idea on the RHEL family. dnf pulls any missing dependencies from your enabled repositories.*

If someone already ran `sudo dpkg -i` and it failed with "dependency problems", the package is left half configured. `sudo apt -f install` (fix broken) pulls in the missing dependencies and finishes the job.

---

## 6. Checking What Got Installed

An install is not finished until you have checked the version and the files. On Ubuntu 24.04 these commands give output like this.

```bash
dpkg -s nginx | grep -E '^(Status|Version)'
dpkg -L nginx-common | grep -E 'nginx.conf|nginx.service'
systemctl is-active nginx
```

```plaintext
Status: install ok installed
Version: 1.24.0-2ubuntu7.1
/etc/nginx/nginx.conf
/usr/lib/systemd/system/nginx.service
active
```

On the RHEL family, `rpm -q nginx` prints the full name and version, and `rpm -ql nginx-core` lists every file the package owns. To go the other way and find which package owns a file, use `dpkg -S /usr/sbin/nginx` or `rpm -qf /usr/sbin/nginx`.

---

## 7. Installing Without a Human: Scripts, Images and Ansible

Pranav's purple screens came from packages that ask questions during setup, such as tzdata or iptables-persistent. A script that waits for an answer nobody will type just hangs. The fix is to say clearly that no human is present.

```bash
#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
PACKAGES=(nginx=1.24.0-2ubuntu7.1 curl jq)
apt-get update -q
apt-get install -y -q --no-install-recommends "${PACKAGES[@]}"
nginx -v
```

*Run as root, for example from cloud init user data. `set -euo pipefail` stops at the first failure, and `DEBIAN_FRONTEND=noninteractive` makes packages use default answers.*

Container images follow the same rules, plus one more: clean the index in the same layer so the image stays small.

```dockerfile
FROM ubuntu:24.04
RUN apt-get update \
    && apt-get install -y --no-install-recommends nginx=1.24.0-2ubuntu7.1 \
    && rm -rf /var/lib/apt/lists/*
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

*update and install sit in one RUN so a cached old index is never reused. hadolint passes this file because the version is pinned and recommends are skipped.*

For a fleet of servers, a configuration tool describes the end state instead of the steps. Running it twice changes nothing the second time.

```yaml
- name: Install web packages
  hosts: web
  become: true
  tasks:
    - name: Install nginx and curl
      ansible.builtin.apt:
        name:
          - nginx=1.24.0-2ubuntu7.1
          - curl
        state: present
        update_cache: true
        cache_valid_time: 3600
        install_recommends: false
```

*`cache_valid_time: 3600` skips the index refresh if it already ran in the last hour.*

> 💡 **Why pinning matters**
> 
> Without a version, apt install means "whatever is newest in the repositories this server trusts, right now". Two servers built a week apart, or with one extra repository, can get different software from the same command. Pinning turns an install into a promise.

---

## 8. Choosing How to Install Something

![Decision flow. A black node says need new software on a server. A yellow decision asks: is it in the distro repos, checked with apt-cache policy? If yes, use apt or dnf install and pin the version. If no, a second yellow decision asks: does a signed vendor repo with updates exist? If yes, add the signed repo, then install by name. If no, a grey node says apt or dnf install ./file, and check the checksum first.](../images/linux-installing-packages/1796021265980-311937404.png)

*Prefer the distro repos, then a signed vendor repo, and only then a single file.*

Distro packages get security fixes from the distribution for years. A signed vendor repository gives you newer versions and future updates through the same tool. A single downloaded file gets no updates at all unless someone remembers, so it is the last choice. Tools like `curl ... | bash` installers skip the package manager completely, which means nothing records what was put where.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the same command can install different versions on different servers.
- Reality: apt install ./file.deb resolves dependencies, dpkg -i does not.
- Reality: a pinned version in a script or Dockerfile is what makes servers identical.
- Reality: Ubuntu usually starts a service on install, the RHEL family does not.

**❌ Cons**

- Myth: apt install nginx always gives you the same nginx.
- Myth: dpkg -i and apt install ./file are the same thing.
- Myth: pinning versions is only for big companies.
- Myth: once installed, every service is already running.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Installing without apt update on a new server | 404 errors or an old candidate version | Run apt-get update first in every script |
| Separate RUN lines for update and install | Docker reuses a stale cached index | Put both in one RUN and clean the lists |
| No -y or DEBIAN_FRONTEND in automation | The script hangs on a prompt forever | Use -y and noninteractive mode |
| Using dpkg -i on a downloaded file | Half installed package with missing dependencies | Use apt install ./file.deb |
| Never checking the candidate | A surprise repository wins | Run apt-cache policy or dnf info first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| apt vs apt-get vs dpkg? | dpkg installs files, apt-get resolves dependencies with a stable CLI, apt is the friendly interactive front end |
| How do you install an exact version? | pkg=version on apt, name-version on dnf, check the candidate with apt-cache policy |
| Why does a Dockerfile combine update and install? | Layer caching would reuse an old index; clean lists to keep the image small |
| Install hangs in cloud init. Why? | An interactive prompt; fix with -y and DEBIAN_FRONTEND=noninteractive |
| How do you find which package owns a file? | dpkg -S or rpm -qf |

#### A weak answer and a strong one

> To install software on Linux I run sudo apt install and the package name, and it installs it.

> apt reads the local index that apt update downloaded, picks a candidate by priority and version, resolves dependencies, downloads the .deb files and hands them to dpkg, which runs the maintainer scripts. In production I pin versions, run apt-get with -y and noninteractive mode in scripts, and check apt-cache policy when servers disagree. I once traced a broken server to an extra nginx.org repository that won the candidate.

The strong answer explains the mechanism, shows production habits and ends with a real debugging story the interviewer can dig into.

---

## 11. Pranav's Rebuild and Try This Today

After the Monday incident, Pranav rebuilt the fleet the proper way. The whole rollout now takes about 6 minutes for all 12 servers instead of 5 hours.

1. **Find the truth:** ran `apt-cache policy nginx` on all 12 servers and found the extra nginx.org source on one.
2. **Decide the version:** picked the Ubuntu 24.04 nginx from noble-updates for every server.
3. **Write it down:** put the pinned list into the bootstrap script and the Ansible playbook above.
4. **Remove prompts:** added `-y` and `DEBIAN_FRONTEND=noninteractive`.
5. **Verify:** the playbook ends with `nginx -t` and a check that `dpkg -s nginx` shows the pinned version.

Try this on a free tier Ubuntu instance, WSL or a Multipass VM in about 20 minutes:

- Run `sudo apt update` and `apt-cache policy nginx`, and note the candidate.
- Run `apt-get install -s nginx` and read the plan without installing.
- Install with `sudo apt install -y --no-install-recommends nginx` and confirm with `dpkg -s nginx` and `systemctl is-active nginx`.
- Use `dpkg -L nginx-common` to find the config file, then `dpkg -S /usr/sbin/nginx` to find the package that owns the binary.

---

## 12. Key Takeaways

- apt and dnf plan the install from a local index; dpkg and rpm put the files on disk.
- The version you get is the candidate from the repositories that server trusts, so check it with apt-cache policy or dnf info.
- Pin versions in scripts, Dockerfiles and playbooks so every server gets identical software.
- Automation needs -y and DEBIAN_FRONTEND=noninteractive, and apt-get rather than apt.
- Install local files with apt install ./file.deb or dnf install ./file.rpm so dependencies are resolved.
- Next up is **Removing Packages**, which shows how remove, purge and autoremove differ and how to clean a server without breaking it.
