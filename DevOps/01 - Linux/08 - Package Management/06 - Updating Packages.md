# Updating Packages

*Linux › Package Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-updating-packages

Siddhant ran infrastructure for a D2C fashion brand in Bengaluru that did most of its sales between 7 PM and 11 PM. A security audit had just flagged the 20 Ubuntu app servers: no package updates for five months, more than 180 pending, including OpenSSL fixes. The auditor wanted proof of patching by Friday. On Thursday at 7:15 PM, Siddhant opened a parallel SSH tool and ran `sudo apt update && sudo apt upgrade -y` on all 20 servers at once.

The list of 180 packages included `docker-ce` and `containerd.io`. Upgrading Docker restarts the Docker daemon, and the app ran in containers on every server. All 20 servers restarted their containers within the same minute. Checkout returned 502 errors for six minutes at peak time, and roughly 3,800 orders worth about ₹14 lakh failed. Two servers also showed *System restart required* for a new kernel, which nobody noticed for another month.

Patching was the right goal. Patching everything, everywhere, at peak time with no plan was the problem. This lesson shows how updates really work and how teams keep servers current without outages.

![Map of this topic. A black header node says Updating Packages and points to six parts in two rows. Top row: update vs upgrade, index first then software, in yellow. Holding versions, apt-mark and versionlock. Reboots and restarts, knowing when they matter. Bottom row: security updates, automatic and nightly, in yellow. Rolling a fleet, batches with health checks. And interview questions, what they really ask, in grey.](../images/linux-updating-packages/1796021617112-22673827.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Updating Packages Means

> 💡 **In one line**
> 
> Updating packages means refreshing the list of available versions from your repositories and then replacing installed packages with newer versions, so you get security fixes and bug fixes while controlling which software changes, when, and on how many servers at a time.

Two words cause endless confusion. On Debian and Ubuntu, `apt update` only downloads the latest package lists. It changes no software. `apt upgrade` is the step that actually installs newer versions. On the RHEL family, `dnf upgrade` does the real work, and `dnf update` is an old alias for the same thing.

Most updates on a stable distribution like Ubuntu 24.04 LTS or RHEL 9 are not new features. They are security patches and bug fixes backported to the same major version. That is why regular updating is low risk when done in small, steady steps, and high risk when you let 180 of them pile up.

---

## 2. The apt Update Flow

![Update flow on Ubuntu. A black node, apt update, refreshes the package index. It leads to a yellow node, apt list --upgradable, read what will change. From there three options: apt upgrade, which never removes packages. apt full-upgrade, which may remove packages to resolve changes. And held packages in grey, skipped on purpose. Both upgrade paths lead to a yellow reboot check node, /var/run/reboot-required.](../images/linux-updating-packages/1796021617962-887289314.png)

*Refresh, read, upgrade, then check whether a reboot is needed.*

```bash
sudo apt update
apt list --upgradable
```

*Always read the list first. This is where Siddhant would have spotted docker-ce.*

On an Ubuntu 24.04 server with the Docker repository added, the output looks like this. Your versions will differ.

```plaintext
Listing... Done
containerd.io/noble 1.7.28-1~ubuntu.24.04~noble amd64 [upgradable from: 1.7.27-1]
docker-ce/noble 5:28.5.1-1~ubuntu.24.04~noble amd64 [upgradable from: 5:28.4.0-1~ubuntu.24.04~noble]
libssl3t64/noble-updates,noble-security 3.0.13-0ubuntu3.6 amd64 [upgradable from: 3.0.13-0ubuntu3.5]
openssl/noble-updates,noble-security 3.0.13-0ubuntu3.6 amd64 [upgradable from: 3.0.13-0ubuntu3.5]
```

Lines that mention `noble-security` are security fixes. The repository name tells you where every update comes from.

| Command | What it does | Removes packages? |
|---|---|---|
| `apt update` | Refreshes the package lists only | No, changes no software |
| `apt upgrade` | Upgrades installed packages, may install new dependencies | Never |
| `apt-get upgrade` | Upgrades but never installs new packages; some get kept back | Never |
| `apt full-upgrade` | Upgrades and may remove packages to resolve conflicts | Yes, when needed |
| `apt install --only-upgrade pkg` | Upgrades one package if it is already installed | No |

> **Note**
> 
> "The following packages have been kept back" usually means an upgrade needs a new package (common with kernels when using apt-get upgrade) or the update is a phased update that Ubuntu is rolling out gradually. It is not an error. Read why before forcing anything.

---

## 3. Holding Packages That Must Not Move

Some packages should only change in a planned window: Docker, database servers, Kubernetes components like kubelet and kubeadm. Holding them tells apt to skip them during normal upgrades.

```bash
sudo apt-mark hold docker-ce docker-ce-cli containerd.io
apt-mark showhold
```

```plaintext
docker-ce set on hold.
docker-ce-cli set on hold.
containerd.io set on hold.
containerd.io
docker-ce
docker-ce-cli
```

When the Docker upgrade is planned, run `sudo apt-mark unhold`, upgrade during the window, and hold again. On the RHEL family the same job is done by the versionlock plugin.

```bash
sudo dnf install python3-dnf-plugin-versionlock
sudo dnf versionlock add docker-ce containerd.io
dnf versionlock list
```

*On RHEL 9 and Rocky 9 the plugin package is python3-dnf-plugin-versionlock. Locked packages stay at their current version during dnf upgrade.*

---

## 4. Updating on RHEL, Rocky and Amazon Linux

dnf makes it easy to see and apply only security fixes, because RHEL family repositories publish advisory metadata.

```bash
dnf check-update
echo "exit code: $?"
dnf updateinfo list --security
sudo dnf upgrade --security
```

*`dnf check-update` exits with code 100 when updates are available, 0 when there are none and 1 on error, which makes it handy in scripts and monitoring.*

```plaintext
openssl-libs.x86_64          1:3.2.2-6.el9_5.1        baseos
openssl.x86_64               1:3.2.2-6.el9_5.1        baseos
exit code: 100
RLSA-2025:1330 Important/Sec. openssl-1:3.2.2-6.el9_5.1.x86_64
RLSA-2025:1330 Important/Sec. openssl-libs-1:3.2.2-6.el9_5.1.x86_64
```

That output is from a Rocky Linux 9 server; your advisory IDs and versions will differ. On Rocky, advisories start with RLSA; on RHEL they start with RHSA. To check whether a reboot is needed afterwards, run `sudo dnf needs-restarting -r`, which exits with 1 when the kernel or core libraries changed.

Amazon Linux 2023 is different in one important way. Its repositories are locked to a release version, so `dnf upgrade` only brings updates within that release. To move to a newer release you run `sudo dnf check-release-update` to see what is available and then `sudo dnf upgrade --releasever=VERSION` with the version it prints. This makes AL2023 servers predictable, but it also means they never jump forward on their own.

---

## 5. Automatic Security Updates

Security fixes should not wait for a human to remember them. Ubuntu Server ships `unattended-upgrades`, which installs updates from the security pocket every day. Two files control it.

```plaintext
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
```

*/etc/apt/apt.conf.d/20auto-upgrades turns the daily refresh and the daily upgrade on.*

```plaintext
Unattended-Upgrade::Allowed-Origins {
        "${distro_id}:${distro_codename}-security";
};
Unattended-Upgrade::Package-Blacklist {
        "docker-ce";
        "containerd.io";
};
Unattended-Upgrade::Automatic-Reboot "false";
```

*/etc/apt/apt.conf.d/50unattended-upgrades decides which origins are allowed and which packages are never touched automatically.*

```bash
sudo unattended-upgrade --dry-run --debug
ls /var/log/unattended-upgrades/
```

*Test the setup without changing anything, and check the logs it writes every run.*

On RHEL family servers the equivalent is `dnf-automatic`. Set `upgrade_type = security` and `apply_updates = yes` in `/etc/dnf/automatic.conf`, then enable it with `sudo systemctl enable --now dnf-automatic.timer`.

> 💡 **Small and often beats big and rare**
> 
> Five months of skipped updates meant 180 changes landing at once, with no way to tell which one caused trouble. A few security packages every night are easy to test, easy to roll back and almost never noticed by users.

---

## 6. Reboots and Service Restarts

Updating files on disk does not change programs already running in memory. A patched OpenSSL only protects you after the services using it restart, and a new kernel only runs after a reboot.

```bash
cat /var/run/reboot-required
cat /var/run/reboot-required.pkgs
```

*Ubuntu creates these files when an update needs a reboot. The second lists which packages asked for it.*

```plaintext
*** System restart required ***
linux-image-6.8.0-1040-aws
linux-base
```

Ubuntu also runs `needrestart` after upgrades to find services still using old libraries and restart them. On a server you care about, decide in advance which services may restart automatically, exactly like Docker in Siddhant's story.

---

## 7. Rolling Updates Across a Fleet

![Rolling update in two rows. Top row from left to right: drain 25 percent of servers out of the load balancer. Upgrade, with holds respected, highlighted in yellow. Reboot if flagged, because the kernel or libc changed. Bottom row: health check, HTTP 200 on /health, in yellow. Back in rotation, serving traffic again. The final black node is next batch, until the fleet is done.](../images/linux-updating-packages/1796021618660-941291819.png)

*Never update every server at once. Update a slice, prove it is healthy, then move on.*

Here the load balancer health check reads a file called `/var/www/health/ready`. Deleting it drains the server; touching it brings the server back. `serial: "25%"` updates five of twenty servers at a time, and `max_fail_percentage: 0` stops the whole run if any server fails.

```yaml
- name: Rolling package updates
  hosts: app
  become: true
  serial: "25%"
  max_fail_percentage: 0
  tasks:
    - name: Take the server out of the load balancer
      ansible.builtin.file:
        path: /var/www/health/ready
        state: absent

    - name: Wait for open connections to drain
      ansible.builtin.pause:
        seconds: 30

    - name: Upgrade packages, holds are respected
      ansible.builtin.apt:
        upgrade: safe
        update_cache: true

    - name: Check whether a reboot is needed
      ansible.builtin.stat:
        path: /var/run/reboot-required
      register: reboot_flag

    - name: Reboot when required
      ansible.builtin.reboot:
        reboot_timeout: 600
      when: reboot_flag.stat.exists

    - name: Wait for the app health check
      ansible.builtin.uri:
        url: http://localhost:8080/health
        status_code: 200
      register: health
      retries: 10
      delay: 6
      until: health.status == 200

    - name: Put the server back in the load balancer
      ansible.builtin.file:
        path: /var/www/health/ready
        state: touch
        mode: "0644"
```

In cloud setups many teams go one step further and never patch running servers at all. They bake a fresh image with the updates, roll it out through an Auto Scaling group or a Kubernetes node pool, and throw the old servers away. The same rule applies: one slice at a time, with health checks.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: apt update only refreshes lists; apt upgrade changes software.
- Reality: small regular updates are safer than rare big ones.
- Reality: patched libraries protect you only after services restart.
- Reality: holds and versionlock keep critical packages on your schedule.

**❌ Cons**

- Myth: running apt update installs the latest software.
- Myth: if it works, never touch it, updates only break things.
- Myth: once the package is upgraded, the fix is active everywhere.
- Myth: you have to choose between patching and stability.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Upgrading every server at once | A bad update or restart takes down the whole service | Roll in batches with health checks |
| Upgrading at peak hours | Restarts hit real users | Use a low traffic window |
| Never reading apt list --upgradable | Docker or the database restarts by surprise | Read the list and hold critical packages |
| Ignoring reboot-required | Old vulnerable kernel keeps running | Check the flag and plan reboots |
| Using full-upgrade by habit | Packages get removed without you noticing | Use upgrade, and read any removal list |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| apt update vs apt upgrade? | Index refresh vs installing newer versions; neither removes packages |
| upgrade vs full-upgrade? | full-upgrade may remove packages to resolve dependencies |
| How do you patch 100 servers without downtime? | Batches, drain from load balancer, health checks, stop on failure |
| How do you stop one package from updating? | apt-mark hold, dnf versionlock, unattended-upgrades blacklist |
| How do you know a reboot is needed? | /var/run/reboot-required on Ubuntu, dnf needs-restarting -r on RHEL |

#### A weak answer and a strong one

> I run apt update and apt upgrade every few months on all the servers to keep them updated.

> apt update refreshes the index and apt upgrade installs newer versions. Security updates install nightly through unattended-upgrades or dnf-automatic, while critical packages like Docker and the database are held and upgraded in planned windows. Full updates roll out with Ansible in 25% batches: drain, upgrade, reboot if the reboot-required flag exists, health check, then the next batch. I learned this after a Docker upgrade restarted containers on every server at once.

The strong answer covers the mechanics, automation, control over risky packages and a fleet strategy, then ends with a real reason the candidate cares.

---

## 10. Siddhant's Patching, Done Properly

1. **Hold the risky ones:** `apt-mark hold` on docker-ce, docker-ce-cli and containerd.io on all 20 servers.
2. **Automate security:** unattended-upgrades on for the security pocket, with Docker in the blacklist.
3. **Clear the backlog safely:** the rolling playbook at 3 AM on Tuesday, five servers per batch.
4. **Handle reboots:** the two servers with the reboot flag rebooted inside their batch.
5. **Docker separately:** a planned window a week later with live restore enabled in the Docker daemon config, one batch at a time.

The backlog cleared in 40 minutes with zero failed orders, the auditor got the unattended-upgrades logs as proof, and pending security updates now stay close to zero.

#### Try This Today

On a free tier Ubuntu instance, WSL or a Multipass VM, in about 20 minutes:

- Run `sudo apt update` and `apt list --upgradable`, and count how many lines mention `-security`.
- Hold one package with `sudo apt-mark hold`, run `sudo apt upgrade` and confirm it was skipped, then unhold it.
- Run `sudo unattended-upgrade --dry-run --debug` and read what it would install.
- Check `ls /var/run/reboot-required*` and explain why the file is or is not there.

---

## 11. Key Takeaways

- apt update refreshes the index; apt upgrade installs newer versions; full-upgrade may remove packages.
- Read apt list --upgradable before every manual upgrade.
- Hold Docker, databases and Kubernetes components and upgrade them in planned windows.
- Automate security updates with unattended-upgrades or dnf-automatic, and watch the reboot flag.
- Roll updates across a fleet in batches with draining and health checks.
- Next up is **Dependency Management**, which explains how packages declare what they need, why conflicts happen and how to fix broken dependencies.
