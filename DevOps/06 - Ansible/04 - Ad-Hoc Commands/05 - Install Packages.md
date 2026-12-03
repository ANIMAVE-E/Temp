# Install Packages

*Ansible › Ad-Hoc Commands*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-install-packages

Aadhya was a DevOps engineer at an edtech company in Pune that ran board exam mock tests. Results for 2.3 lakh students were due at 10 AM on a Saturday, so the night before, the team added 30 fresh Ubuntu servers behind the load balancer. Each one needed `nginx`, `chrony` and `jq`. A teammate ran a quick ad-hoc command using the shell module and `apt-get install -y`, watched the green text scroll past and went to sleep.

At 10:02 AM the error rate jumped. Six servers were returning 502 errors because nginx was never installed on them. On a fresh cloud server, the automatic security update service grabs the package lock in its first few minutes, and on those six hosts `apt-get` had failed straight away. The red lines were there in the output, buried among 30 hosts of text. For 20 minutes about 14,000 students saw an error page on results day. Aadhya was asked to make sure it never happened again, and the answer was the proper package modules, used the right way.

![Map of this topic. At the top is a black header node, Install Packages, pointing to a dashed box with six parts. Package modules: apt, dnf and package. States and versions: present, latest and absent. Your first install, nginx on many servers. Locks and speed: lock_timeout and forks. Mixed fleets, Ubuntu next to RHEL. And Aadhya's results day, six silent failures.](../images/ansible-install-packages/1796031691674-880180657.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Installing Packages with Ansible Means

> 💡 **In one line**
> 
> To install packages with Ansible you call a package module such as `ansible.builtin.apt`, `ansible.builtin.dnf` or the generic `ansible.builtin.package`, give it the package names and a state, and it installs only what is missing on each host.

Every Linux family has its own package manager. Ubuntu and Debian use **apt**. Red Hat Enterprise Linux, Rocky Linux, AlmaLinux, Fedora and Amazon Linux 2023 use **dnf**. Ansible wraps each one in a module, so you stop typing package manager commands and start describing what should be installed.

Like every good Ansible module, the package modules check first. If nginx is already present, nothing runs and the host reports SUCCESS. That one property is why a package module beats `apt-get install -y` inside the shell module.

---

## 2. Your First Install: nginx with apt

Here is the command Aadhya now uses for the web group, run from the control node.

```bash
ansible web -i inventory.ini -b -m ansible.builtin.apt \
  -a "name=nginx state=present update_cache=true cache_valid_time=3600"
```

*Install nginx on every host in the web group, refreshing the package index only if it is older than one hour.*

On an Ubuntu 24.04 host where nginx is missing, the result looks like this. It is trimmed, and your timestamps and counts will differ.

```plaintext
web01 | CHANGED => {
    "cache_update_time": 1764479012,
    "cache_updated": true,
    "changed": true,
    "stdout_lines": [
        "Reading package lists...",
        "Building dependency tree...",
        "Reading state information...",
        "The following NEW packages will be installed:",
        "  nginx nginx-common",
        "0 upgraded, 2 newly installed, 0 to remove and 23 not upgraded."
    ]
}
```

`cache_updated` tells you the package index was refreshed, and `changed` tells you something was installed. Run the same command again a minute later:

```plaintext
web01 | SUCCESS => {
    "cache_update_time": 1764479012,
    "cache_updated": false,
    "changed": false
}
```

Nothing ran. The cache was less than an hour old, so it was not refreshed, and nginx was already present. A green SUCCESS on every host is your proof that the whole group matches.

#### Several packages in one call

```bash
ansible web -i inventory.ini -b -m ansible.builtin.apt \
  -a "name=nginx,chrony,jq state=present update_cache=true cache_valid_time=3600"
```

*A comma separated list installs all three in a single apt transaction.*

One transaction is faster than three separate commands, and apt resolves the dependencies for all three together.

---

## 3. The States and Options That Matter

| Option | Example | What it does |
|---|---|---|
| `name` | `name=nginx,jq` | One or more packages, optionally with a version |
| `state=present` | the default | Install if missing; never upgrade an installed package |
| `state=latest` | `state=latest` | Install or upgrade to the newest version in the repos |
| `state=absent` | `state=absent purge=true` | Remove the package; purge also removes its config files (apt) |
| `update_cache` | `update_cache=true` | Run the equivalent of apt-get update first |
| `cache_valid_time` | `cache_valid_time=3600` | Only refresh if the cache is older than this many seconds |
| `lock_timeout` | `lock_timeout=300` | Seconds to wait for the apt lock; the default is 60 |

#### Pinning a version

In production you often want the same version everywhere. The apt module accepts a version after an equals sign, and version wildcards too.

```bash
ansible web -i inventory.ini -b -m ansible.builtin.apt \
  -a "name=nginx=1.24* state=present"
```

*Install any 1.24 build of nginx. Do not wrap the version in extra quotes inside the name.*

> **Note**
> 
> `state=present` never upgrades. If a host already has an older nginx, present leaves it alone. That is usually what you want, because upgrades should be a decision, not a side effect of a rerun.

---

## 4. What the apt Module Does on Each Host

The module runs as a small Python program on each host and follows the same steps every time.

![Steps inside the apt module in two rows. Top row, left to right: is the cache fresh, checked with cache_valid_time. Wait for the dpkg lock, up to lock_timeout, highlighted in yellow. Is the package already installed, comparing name and version. Bottom row, left to right: install what is missing with one apt-get run, then report per host, CHANGED or SUCCESS, in a black box.](../images/ansible-install-packages/1796031698886-586142719.png)

*The module checks the cache, waits politely for the lock, and installs only what is missing.*

1. **Refresh the cache if asked:** skipped when the cache is younger than `cache_valid_time`.
2. **Wait for the lock:** if another process such as unattended-upgrades holds the dpkg lock, retry until `lock_timeout` runs out.
3. **Compare:** check which requested packages are missing or at the wrong version.
4. **Install once:** run a single apt transaction for everything missing.
5. **Report:** CHANGED if anything was installed, SUCCESS if not.

Step 2 is exactly what Aadhya's teammate lost by using the shell module. Here is what one of the six failed hosts had printed that night:

```plaintext
web07 | FAILED | rc=100 >>
E: Could not get lock /var/lib/dpkg/lock-frontend. It is held by process 1873 (unattended-upgr)
N: Be aware that removing the lock file is not a solution and may break your system.
E: Unable to acquire the dpkg frontend lock (/var/lib/dpkg/lock-frontend), is another process using it?non-zero return code
```

`apt-get` gave up at once. The apt module would have waited up to 60 seconds by default, and with `lock_timeout=300` it would have waited out the update service on all six hosts.

---

## 5. Red Hat Family Servers: dnf

On RHEL 9, Rocky Linux 9 or Amazon Linux 2023, the command is almost the same with the dnf module.

```bash
ansible rhel -i inventory.ini -b -m ansible.builtin.dnf \
  -a "name=nginx,chrony state=present"
```

*dnf refreshes its metadata on its own schedule, so there is no update_cache needed for a normal install.*

You may still see `-m yum` in old blog posts. In current ansible-core, `ansible.builtin.yum` is only a redirect to the dnf module, so write `dnf` directly. Package names can also differ between families: Ubuntu calls the Apache web server `apache2`, while the Red Hat family calls it `httpd`.

---

## 6. Mixed Fleets: the package Module

When one group holds both Ubuntu and RHEL hosts, the generic `ansible.builtin.package` module picks the right backend for each host.

![How the package module works, from top to bottom. A black box shows ansible.builtin.package with name=chrony state=present. It reads the ansible_pkg_mgr fact, gathering facts if needed, highlighted in yellow. From there it branches to three modules: the apt module for Ubuntu and Debian, the dnf module for RHEL, Rocky and Amazon Linux 2023, and other modules such as zypper and apk in grey. All three lead to the native package manager, which does the real install, in a black box.](../images/ansible-install-packages/1796031697488-957870932.png)

*package is a proxy. It hands your request to the real module for each host's package manager.*

```bash
ansible all -i inventory.ini -b -m ansible.builtin.package \
  -a "name=chrony,jq state=present"
```

*Works on Ubuntu and RHEL hosts alike, because chrony and jq have the same name in both families.*

|  | apt | dnf | package |
|---|---|---|---|
| Works on | Ubuntu, Debian | RHEL, Rocky, Alma, Fedora, Amazon Linux 2023 | Any supported family |
| Refresh index | update_cache, cache_valid_time | update_cache | Not in the common options |
| Version pinning | nginx=1.24* | nginx-1.20.1 | Syntax depends on the backend |
| Translates package names | No | No | No, apache2 stays apache2 |
| Best for | Ubuntu only groups | Red Hat family groups | Packages with the same name everywhere |

---

## 7. Running It Fast and Safely on 30 Servers

By default Ansible talks to 5 hosts at a time. For 30 fresh servers, raise the number of forks with `-f`, and preview first with `--check`, which the apt module supports.

```bash
ansible web -i inventory.ini -b -f 30 -m ansible.builtin.apt \
  -a "name=nginx,chrony,jq state=present update_cache=true cache_valid_time=3600 lock_timeout=300" \
  --check
```

*Preview on all 30 hosts in parallel. Drop --check to apply.*

After the real run, prove the result from the servers themselves. `nginx -v` prints to stderr, which the ad-hoc output shows as well.

```bash
ansible web -i inventory.ini -f 30 -m ansible.builtin.command -a "nginx -v"
```

```plaintext
web01 | CHANGED | rc=0 >>
nginx version: nginx/1.24.0 (Ubuntu)
web02 | CHANGED | rc=0 >>
nginx version: nginx/1.24.0 (Ubuntu)
```

*Trimmed to two hosts. The command module always says CHANGED because it cannot know what a command did.*

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using shell with apt-get install -y | No lock waiting, always CHANGED, failures hide in the output | Use the apt or dnf module |
| Forgetting `-b` | The install fails because only root can install packages | Add -b, and -K if sudo asks for a password |
| Skipping update_cache on new servers | apt cannot find packages on a fresh image | Use update_cache=true with cache_valid_time |
| Using state=latest everywhere | Every rerun may upgrade something you did not plan | Use present, and upgrade on purpose |
| Expecting package to translate names | apache2 fails on RHEL hosts | Use per family modules or matching names |
| Installing packages one per command | Slow, and dependencies resolve separately | Pass a comma separated list in one call |

---

## 9. Common Myths

**✅ Pros**

- Reality: state=present leaves an installed package alone, even if a newer version exists.
- Reality: the yum name only redirects to dnf now, so dnf is the module to learn.
- Reality: package is a proxy and passes names through unchanged.
- Reality: rerunning an install is safe and is the easiest way to prove a fleet matches.

**❌ Cons**

- Myth: running the install again will upgrade everything.
- Myth: Red Hat servers need the yum module.
- Myth: the package module knows that apache2 and httpd are the same thing.
- Myth: you should never rerun an install command on production.

---

## 10. Aadhya's Next Results Day

Three months later the company added 30 more servers before the next results day. Aadhya's checklist took about four minutes in total.

1. **Preview:** ran the apt command with `-f 30 --check`; all 30 hosts said they would change.
2. **Apply:** ran it for real with `lock_timeout=300`; 4 hosts paused for the update service, then finished.
3. **Rerun:** ran the same command again; all 30 came back SUCCESS with changed false.
4. **Verify:** checked `nginx -v` on every host before adding them to the load balancer.

> 💡 **What changed**
> 
> Same servers, same packages, same unattended-upgrades service holding the lock. The difference was a module that waits for the lock, installs only what is missing, and turns a silent failure into a clear red FAILED that a rerun can fix.

At 10 AM the results went live, and the error rate stayed flat.

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you install nginx on 50 Ubuntu servers? | apt module, state=present, update_cache with cache_valid_time, -b, a host pattern |
| present versus latest? | present never upgrades; latest upgrades on every run and causes drift |
| Why not use shell with apt-get? | No idempotence, no lock waiting, always CHANGED, no check mode |
| When would you use the package module? | Mixed fleets where the package name is the same in every family |
| An apt task fails with a dpkg lock error. What do you do? | Find the process holding it, raise lock_timeout, never delete the lock file |

#### A weak answer and a strong one

> I would run apt-get install nginx on all the servers using Ansible's shell module.

> I would use the apt module with state=present, update_cache=true and cache_valid_time=3600, with become and more forks for a big group. present keeps versions stable; latest only when we choose to upgrade. On fresh cloud servers I raise lock_timeout because unattended-upgrades holds the dpkg lock at boot. Then I rerun to see every host report SUCCESS. We once lost 20 minutes on a results day because a shell based install failed silently on six hosts.

---

## 12. Try This Today and Key Takeaways

Practise on two free tier Ubuntu instances on AWS, or two local VMs, in about 20 minutes.

- **Install:** run the apt module to install `tree,jq` with `update_cache=true cache_valid_time=3600`, and note CHANGED.
- **Rerun:** run it again and confirm SUCCESS with changed false on both hosts.
- **Remove:** remove `tree` with `state=absent`, then check with `-m ansible.builtin.command -a "which tree"`, which should now fail.
- **Preview:** add `--check` to an install of `htop` and confirm nothing was actually installed.

#### Key Takeaways

- Use the apt or dnf module, never apt-get inside the shell module.
- state=present installs if missing and never upgrades; state=latest upgrades on every run.
- Pair update_cache with cache_valid_time, and raise lock_timeout on fresh cloud servers.
- The package module picks apt or dnf for each host but does not translate package names.
- A rerun that shows SUCCESS on every host is proof the whole group matches.
- Next up is **Manage Services**, which starts, stops, restarts and enables the services you just installed, like nginx, across every server.
