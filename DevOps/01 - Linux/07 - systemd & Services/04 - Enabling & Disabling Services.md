# Enabling & Disabling Services

*Linux › systemd & Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-enabling-disabling-services

Kashvi was an infrastructure engineer at a payments company in Chennai, two months away from its yearly PCI DSS assessment. The assessor's network scan came back with one finding repeated 120 times: TCP port 111, the rpcbind portmapper, open on every Ubuntu server. None of them used NFS. It was just there because a package had pulled it in years ago.

Kashvi wrote a quick loop, ran `sudo systemctl disable --now rpcbind` on all 120 servers, and the rescan came back clean. A warning line had flashed past on every server, but the scan was green, so nobody read it. Two weeks later the monthly patch window rebooted 37 of those servers. The next scan found port 111 open again on exactly those 37. The extra assessor visit cost the company about ₹1.2 lakh and pushed the certification back by two weeks.

The service had been disabled correctly. What Kashvi had missed was that something else could still start it. This lesson explains what enabling and disabling really do, and the one extra command that would have closed port 111 for good.

![Map of this topic. A black header node reads Enabling & Disabling Services and points to a dashed box with six parts in two rows. Yellow: What enable means, symlinks and not starting. Yellow: Disable vs mask, and the socket trap. White: What changes on disk, target .wants folders. White: Kashvi's failed audit, port 111 on 37 servers. White: Commands and states, enabled, static and masked. Grey: Interview questions, what they really ask.](../images/linux-enabling-disabling-services/1796021598252-196053805.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Enabling Actually Means

> 💡 **In one line**
> 
> Enabling a service tells systemd to start it automatically at boot by creating a symlink from a target's .wants folder to the unit file, and disabling removes that symlink; neither one starts or stops the service right now unless you add --now.

This is the most common confusion in this whole module. `start` and `stop` change what is running *now*. `enable` and `disable` change what happens at the *next boot*. They are completely independent, which gives four possible combinations.

|  | Enabled | Disabled |
|---|---|---|
| Running now | Normal for a production service | Runs until the next reboot, then vanishes |
| Stopped now | Comes up at the next reboot | Off now and off after reboot |

The top right cell is the classic outage: someone started a service by hand and forgot to enable it. The bottom left cell surprises people too: a service you stopped for maintenance comes back on its own after a reboot.

---

## 2. What Enable Changes on Disk

Enabling reads the `[Install]` section you met in the Unit Files topic. If it says `WantedBy=multi-user.target`, systemd creates a symlink inside `/etc/systemd/system/multi-user.target.wants/`. On an Ubuntu 24.04 server:

```bash
sudo systemctl enable settlement-worker
sudo systemctl disable settlement-worker
```

```plaintext
Created symlink /etc/systemd/system/multi-user.target.wants/settlement-worker.service → /etc/systemd/system/settlement-worker.service.
Removed "/etc/systemd/system/multi-user.target.wants/settlement-worker.service".
```

That is all enable does. You can look at the links yourself; this list is trimmed and your dates will differ:

```bash
ls -l /etc/systemd/system/multi-user.target.wants/
```

```plaintext
lrwxrwxrwx 1 root root 36 Oct 14 09:21 cron.service -> /usr/lib/systemd/system/cron.service
lrwxrwxrwx 1 root root 37 Oct 14 09:30 nginx.service -> /usr/lib/systemd/system/nginx.service
lrwxrwxrwx 1 root root 45 Nov 30 10:15 settlement-worker.service -> /etc/systemd/system/settlement-worker.service
```

At boot, systemd starts the default target, which on servers is usually `multi-user.target`. It looks in that target's `.wants` folder and starts everything linked there. Sockets work the same way through `sockets.target`, and that is where Kashvi's problem was hiding.

![How enabled units start at boot, top to bottom. A black box, Boot, the kernel starts systemd. Next a yellow box, default.target, usually multi-user.target. From it two branches. Left: multi-user.target.wants, enabled services, leading to started at boot: nginx, cron and your own apps such as settlement-worker. Right: sockets.target.wants, enabled sockets, leading to a yellow box, rpcbind.socket, where systemd listens on port 111, which leads to a grey box, rpcbind.service, which starts on the first connection.](../images/linux-enabling-disabling-services/1796021598897-448587358.png)

*Enabled services and enabled sockets are both pulled in at boot. A socket can start its service later.*

---

## 3. The Commands and the States They Report

| Command | What it does |
|---|---|
| sudo systemctl enable app | Creates the boot symlinks listed in [Install] |
| sudo systemctl enable --now app | Enables and starts in one step |
| sudo systemctl disable app | Removes the boot symlinks; does not stop it |
| sudo systemctl disable --now app | Disables and stops in one step |
| sudo systemctl mask app | Links the unit to /dev/null so nothing can start it |
| sudo systemctl unmask app | Removes that /dev/null link |
| sudo systemctl reenable app | Disables then enables, useful after changing [Install] |
| systemctl is-enabled app | Prints the boot state |
| systemctl list-unit-files --state=enabled | Lists every unit file that is enabled |

#### What is-enabled can print

| State | Meaning | Exit code |
|---|---|---|
| enabled | Symlinks exist, starts at boot | 0 |
| disabled | Has an [Install] section but no links | Non zero |
| static | No [Install] section, only started by other units | 0 |
| indirect | Not enabled itself, but listed with Also= or started through another unit | 0 |
| masked | Linked to /dev/null, cannot be started at all | Non zero |
| enabled-runtime | Enabled with --runtime, gone after reboot | 0 |

> **Note**
> 
> *static* returns exit code 0 just like *enabled*. A script that only checks `is-enabled --quiet` treats a static unit as enabled. When the exact state matters, compare the printed word instead.

---

## 4. Disable vs Mask, and the Socket Trap

Disabling only removes the links from `[Install]`. The unit can still be started by hand, by another unit that needs it, by a timer, or by its **socket**. With socket activation, systemd itself listens on the port and starts the service when the first connection arrives. rpcbind on Ubuntu ships as both `rpcbind.service` and `rpcbind.socket`.

This is the warning line that flashed past on Kashvi's terminal:

```plaintext
Warning: Stopping rpcbind.service, but it can still be activated by:
  rpcbind.socket
```

systemd was saying it plainly: the service is stopped and disabled, but the socket is still enabled. After a reboot, `sockets.target` brought the socket back, and systemd PID 1 was listening on port 111 again. On one of the rebooted servers:

```bash
sudo ss -tlnp 'sport = :111'
```

```plaintext
State  Recv-Q Send-Q Local Address:Port  Peer Address:Port Process
LISTEN 0      4096         0.0.0.0:111        0.0.0.0:*     users:(("systemd",pid=1,fd=58))
```

A port owned by `systemd` with pid 1 is the fingerprint of socket activation. The fix is **mask**, which points the unit name at `/dev/null`. A masked unit cannot be started by anyone or anything until it is unmasked.

```bash
sudo systemctl mask --now rpcbind.service rpcbind.socket
sudo systemctl start rpcbind
```

```plaintext
Created symlink /etc/systemd/system/rpcbind.service → /dev/null.
Created symlink /etc/systemd/system/rpcbind.socket → /dev/null.
Failed to start rpcbind.service: Unit rpcbind.service is masked.
```

![Decision flow for boot behaviour, top to bottom. A yellow question: should it run at boot? If yes, a white box: enable --now, start now and at boot. If no, a second yellow question: can something else start it, such as a socket, timer or dependency? If no, a white box: disable --now, off until started by hand. If yes, a black box: mask --now, the service and its socket.](../images/linux-enabling-disabling-services/1796021599537-533463333.png)

*Disable when nothing else can start the unit. Mask when something can, and it must stay off.*

Mask with care. If another service genuinely *requires* a masked unit, that service will fail to start too. Masking is for things you are sure must never run, such as an unused network daemon or a second firewall that conflicts with the one you use.

---

## 5. Presets: Why Ubuntu and RHEL Behave Differently

When you install a package, should its service be enabled straight away? Distributions answer that differently, using **preset** files.

|  | Ubuntu and Debian | RHEL, Rocky, Fedora |
|---|---|---|
| After apt or dnf install | Most services are enabled and started | Most services stay disabled and stopped |
| Why | Package scripts enable by default | 99-default-disable.preset says disable * |
| What you do next | Disable or mask what you do not need | Run enable --now for what you need |
| Status line shows | preset: enabled | preset: disabled |

Preset files live in `/usr/lib/systemd/system-preset/`, and you can add your own in `/etc/systemd/system-preset/`. Running `sudo systemctl preset nginx` resets a unit's enabled state to whatever the preset says, which is handy when building golden images. This difference is why an engineer moving from Ubuntu to RHEL often installs a package and wonders why nothing is listening.

---

## 6. Auditing Boot State Across Servers

For an audit, list everything enabled and then check the units you care about by name. This script prints the exact state, so *static* and *masked* are never confused with *enabled*.

```bash
#!/usr/bin/env bash
set -euo pipefail

UNITS=(rpcbind.service rpcbind.socket avahi-daemon.service avahi-daemon.socket cups.service)

for unit in "${UNITS[@]}"; do
  state=$(systemctl is-enabled "$unit" 2>/dev/null || true)
  printf '%-22s %s\n' "$unit" "${state:-not-found}"
done
```

*audit-units.sh: passes shellcheck. The || true keeps set -e from stopping on a disabled unit.*

On a hardened Ubuntu 24.04 server the output looks like this:

```plaintext
rpcbind.service        masked
rpcbind.socket         masked
avahi-daemon.service   not-found
avahi-daemon.socket    not-found
cups.service           not-found
```

For 120 servers, Kashvi moved the fix into Ansible, so the same state is enforced on every run instead of typed once:

```yaml
- name: Turn off rpcbind on all payment servers
  hosts: all
  become: true
  tasks:
    - name: Stop and mask rpcbind socket and service
      ansible.builtin.systemd_service:
        name: "{{ item }}"
        state: stopped
        masked: true
      loop:
        - rpcbind.socket
        - rpcbind.service
```

*rpcbind-off.yml: passes ansible-playbook --syntax-check. The socket is stopped first so it cannot restart the service.*

---

## 7. Kashvi's Audit, Replayed Properly

1. **Read the warning:** the *can still be activated by rpcbind.socket* line names the real culprit.
2. **Confirm the listener:** `ss -tlnp` shows port 111 owned by systemd pid 1.
3. **Mask both units:** run the Ansible play across all 120 servers.
4. **Prove it survives a reboot:** reboot two canary servers and run the audit script and `ss` again.
5. **Keep it fixed:** schedule the play weekly so a new package cannot quietly bring rpcbind back.

> 💡 **What changed**
> 
> disable was never wrong. It did exactly what it promises: remove the boot links for rpcbind.service. Kashvi's mistake was assuming that removing the service's links meant nothing could start it. Asking one more question, what else can start this unit, turned a fix that lasted two weeks into one that has survived every patch window since.

The next scan, run after two patch reboots, showed port 111 closed on all 120 servers, and the certification went through.

---

## 8. Common Myths

**✅ Pros**

- Reality: enable only creates boot symlinks; use enable --now to start it as well.
- Reality: a disabled unit can still be started by a socket, a timer or another unit.
- Reality: static units have no [Install] section and are meant to be started by others.
- Reality: mask is reversible with unmask; it just blocks every way of starting the unit.

**❌ Cons**

- Myth: running enable starts the service immediately.
- Myth: once a service is disabled it can never run again until you enable it.
- Myth: a unit that says static is broken and needs to be enabled.
- Myth: mask deletes the unit file from the server.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using start without enable | Service is gone after the next reboot | Use enable --now |
| Using disable without stop | Service keeps running until reboot | Use disable --now |
| Disabling only the .service | The .socket brings it back | Check for sockets and timers, then mask both |
| Trying to enable a static unit | systemctl explains it has no [Install] section | Start it through the unit that needs it |
| Treating is-enabled exit 0 as enabled | static and indirect also return 0 | Compare the printed state word |
| Masking something others require | Dependent services fail to start | Check list-dependencies --reverse first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does systemctl enable actually do? | Creates symlinks in a target's .wants folder from [Install]; does not start it |
| Difference between disable and mask? | disable removes boot links; mask links to /dev/null so nothing can start it |
| You disabled a service but it is running after reboot. Why? | Socket, timer or dependency activation; check the warning and mask |
| What does static mean? | No [Install] section; started only as a dependency or by another unit |
| Why does a service start on Ubuntu but not RHEL after install? | Presets: RHEL disables by default, Debian based distributions enable |

#### A weak answer and a strong one

> enable makes a service start automatically and disable stops it.

> enable reads the [Install] section and creates a symlink, for example in multi-user.target.wants, so the unit starts at boot. It does not start it now unless I add --now. disable removes those links, but a socket, timer or dependency can still start the unit, so for something that must never run I use mask, which links it to /dev/null. I learnt that when rpcbind came back after a reboot through rpcbind.socket.

The strong answer separates boot state from runtime state, explains the mechanism, and shows the candidate knows the socket activation edge case.

---

## 11. Try This Today

On a free Ubuntu VM, WSL or free tier instance, spend 15 minutes watching enable and mask change the disk.

- **Install a service:** `sudo apt install -y nginx`, then run `systemctl is-enabled nginx` and note the preset in `systemctl status nginx`.
- **Watch the symlink:** `sudo systemctl disable nginx`, then `ls -l /etc/systemd/system/multi-user.target.wants/`, then enable it again.
- **Try mask:** `sudo systemctl mask --now nginx`, try to start it and read the error, then unmask and start it.
- **Find sockets:** run `systemctl list-units --type=socket` and pick one service that is started by its socket.
- **Check static units:** run `systemctl list-unit-files --state=static | head` and open one with `systemctl cat`.

---

## 12. Key Takeaways

- start and stop affect now; enable and disable affect the next boot. Add --now to do both.
- enable creates symlinks in a target's .wants folder based on the [Install] section.
- A disabled unit can still be started by a socket, a timer or another unit.
- mask links a unit to /dev/null so nothing can start it; mask the socket as well as the service.
- Presets explain why Ubuntu enables new services and RHEL leaves them disabled.
- Next up is **journalctl**, which shows how to read, filter and follow the logs systemd collects for every one of these services.
