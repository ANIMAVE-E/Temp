# Targets (Runlevels)

*Linux › systemd & Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-targets-runlevels

Manav managed Linux servers for a general insurance company in Mumbai. Once a month, at 1:00 AM on a Saturday, the team patched 40 Rocky Linux 9 VMs on VMware and rebooted them. It was routine work, usually done by 1:45 AM.

That night 37 servers came back. Three did not, and all three ran the claims portal that 600 field agents would open at 9:00 AM. The VMware console showed a strange screen: `You are in emergency mode`, followed by a request for the root password. Manav had never seen it before. The team rebooted the three VMs twice, hoping the problem would go away, then spent another hour searching forums. The portal was finally back at 3:50 AM, two hours and twenty minutes late, and the change review on Monday was not pleasant.

The cause turned out to be one line in `/etc/fstab`. The reason the server stopped where it did, and the way out, is the topic of this lesson: systemd **targets**.

![Map of this topic. A black header node reads Targets (Runlevels) and points into a dashed box of six parts. What a target is, a named boot goal. Runlevels mapped, 0 to 6 in systemd terms. Default and isolate, with get-default and set-default. Rescue and emergency, fixing a broken boot. Manav's patch night, where 3 servers did not return. Interview questions, what they really ask.](../images/linux-targets-runlevels/1796021617458-902077750.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Target Actually Is

> 💡 **In one line**
> 
> A target is a systemd unit that groups other units into a named state the system should reach, such as multi-user.target for a normal server or rescue.target for repairs, and it replaces the numbered runlevels of the old SysV init.

A target runs no program of its own. It is a meeting point. Services say "start me when the system reaches multi-user.target", and targets say "before me, these other targets must be reached". At boot, systemd picks one goal, called `default.target`, and starts everything that goal needs, in parallel where it can.

You have already used targets without noticing. The line `WantedBy=multi-user.target` in a unit file's `[Install]` section is what makes `systemctl enable` create a symlink in `/etc/systemd/system/multi-user.target.wants/`.

---

## 2. Runlevels and Their Target Names

Before systemd, SysV init used numbered runlevels. systemd keeps compatibility names, so old habits and scripts still work.

| Runlevel | Old meaning | systemd target | Compatibility alias |
|---|---|---|---|
| 0 | Halt the system | poweroff.target | runlevel0.target |
| 1 or S | Single user, for repairs | rescue.target | runlevel1.target |
| 2, 3, 4 | Multi user, text only | multi-user.target | runlevel2.target to runlevel4.target |
| 5 | Multi user with a desktop | graphical.target | runlevel5.target |
| 6 | Reboot | reboot.target | runlevel6.target |
| None | No old equivalent | emergency.target | None |

On RHEL and its family, runlevel 3 meant a text server and 5 meant a desktop, so admins still say "runlevel 3". On Debian, 2 to 5 were all the same. The old commands still work as wrappers. The outputs in this lesson are from a Rocky Linux 9 VM; your list will differ slightly.

```bash
runlevel
who -r
```

*Both print the previous and current runlevel equivalents.*

```plaintext
N 3
         run-level 3  2026-11-29 01:14
```

`N` means there was no previous runlevel since boot. Treat these as read only curiosities. Use `systemctl` for real work.

---

## 3. How Targets Chain Together at Boot

![Target chain from top to bottom. graphical.target, the desktop login screen, pulls in multi-user.target, the normal server state, highlighted in yellow. multi-user.target pulls in the services that want it, such as sshd, nginx and crond, and also basic.target, which brings sockets, timers and paths. basic.target needs sysinit.target, early system setup, which needs local-fs.target, the local mounts in fstab, highlighted in yellow. A dotted arrow labelled mount fails leads from local-fs.target to emergency.target, in black, a root shell with little else.](../images/linux-targets-runlevels/1796021618072-832517320.png)

*Each target needs the ones below it. A failure low in the chain stops the whole climb.*

This picture explains Manav's night. `local-fs.target` waits for every local mount listed in fstab. If one of them fails and is not marked optional, local-fs.target fails, and systemd falls back to `emergency.target` instead of continuing up to multi-user.target.

```bash
systemctl list-units --type=target --no-pager --no-legend
```

*Targets that are active right now. Trimmed to the most useful lines.*

```plaintext
  basic.target           loaded active active Basic System
  getty.target           loaded active active Login Prompts
  local-fs.target        loaded active active Local File Systems
  multi-user.target      loaded active active Multi-User System
  network-online.target  loaded active active Network is Online
  network.target         loaded active active Network
  sysinit.target         loaded active active System Initialization
  timers.target          loaded active active Timer Units
```

```bash
systemctl list-dependencies multi-user.target --no-pager | head -8
```

```plaintext
multi-user.target
● ├─auditd.service
● ├─chronyd.service
● ├─crond.service
● ├─nginx.service
● ├─sshd.service
● ├─basic.target
● │ ├─-.mount
```

---

## 4. The Default Target and Switching Targets

#### See and change what the server boots into

```bash
systemctl get-default
sudo systemctl set-default multi-user.target
```

*`set-default` just repoints the `/etc/systemd/system/default.target` symlink.*

```plaintext
graphical.target
Removed "/etc/systemd/system/default.target".
Created symlink /etc/systemd/system/default.target → /usr/lib/systemd/system/multi-user.target.
```

Manav found that six of the 40 VMs had been cloned from a template installed with "Server with GUI", so they booted into graphical.target and ran a full desktop nobody used. Setting multi-user.target saved a few hundred MB of RAM on each and removed packages from the attack surface.

#### Switch right now, without rebooting

```bash
sudo systemctl isolate multi-user.target
```

*`isolate` starts the target and stops every unit it does not need. Only targets with `AllowIsolate=yes` allow this.*

| Command | What it does | When to use it |
|---|---|---|
| systemctl get-default | Shows the boot target | Auditing a server |
| systemctl set-default X.target | Changes the boot target | Server should boot without a desktop |
| systemctl isolate X.target | Switches now and stops the rest | Dropping to rescue for maintenance |
| systemctl rescue | Isolates rescue.target | Planned single user work |
| systemctl emergency | Isolates emergency.target | Bare minimum shell |
| systemctl default | Goes to the default target | Leaving rescue or emergency |

> **Note**
> 
> Never run systemctl isolate rescue.target over SSH on a remote server. rescue.target stops sshd and networking, and your session ends with no way back in except the console.

---

## 5. Rescue Mode vs Emergency Mode

|  | rescue.target | emergency.target | multi-user.target |
|---|---|---|---|
| Old name | Runlevel 1, single user | No runlevel equivalent | Runlevel 3 |
| File systems | Local fs from fstab mounted | Only root, often read only | Everything |
| Services | Basic system only | Almost none | All enabled services |
| Network and SSH | No | No | Yes |
| Needs root password | Yes, on the console | Yes, on the console | Normal logins |
| Use it for | Fixing services, resetting things | Fixing fstab or a broken disk | Normal running |

You can also ask for either one at boot. At the GRUB menu press `e`, go to the line that starts with `linux`, add one of these at the end and press Ctrl+X.

```plaintext
systemd.unit=rescue.target
systemd.unit=emergency.target
```

*Kernel command line parameters. They apply to this one boot only.*

---

## 6. Manav's Patch Night, Replayed Properly

The broken line in fstab mounted a data disk by its device name.

```plaintext
/dev/sdb1  /data  xfs  defaults  0 0
```

*The old line. Device names like sdb are handed out at boot and are not guaranteed to stay the same.*

After the patch, the VM's disks were detected in a different order, `/dev/sdb1` did not exist, the mount timed out after 90 seconds, local-fs.target failed and the server dropped into emergency mode. Here is how Manav handles it now, in about ten minutes.

![Recovery flow in two rows. First row, left to right: boot stops with You are in emergency mode, in black. Read the reason with journalctl -xb -p err. Make root writable with mount -o remount,rw /. Second row: fix fstab using UUID and nofail, highlighted in yellow. Continue the boot with systemctl default, highlighted in yellow. The server reaches multi-user.target, in black.](../images/linux-targets-runlevels/1796021618750-984290454.png)

*From the emergency prompt back to a working server without a single blind reboot.*

1. **Log in at the console:** enter the root password from the team vault at the emergency prompt.
2. **Read the reason:** `journalctl -xb -p err` shows what failed in this boot.
3. **Make root writable:** `mount -o remount,rw /`, because it may be read only here.
4. **Find the real disk:** `lsblk -f` shows each partition with its UUID.
5. **Fix fstab:** switch to the UUID and add `nofail`, then run `systemctl daemon-reload`.
6. **Test before going on:** `findmnt --verify` and `mount -a` should both run clean.
7. **Continue:** `systemctl default` carries on to multi-user.target without another reboot.

```plaintext
Nov 29 01:14:52 claims-app-07 systemd[1]: Timed out waiting for device /dev/sdb1.
Nov 29 01:14:52 claims-app-07 systemd[1]: Dependency failed for /data.
Nov 29 01:14:52 claims-app-07 systemd[1]: Dependency failed for Local File Systems.
```

*What journalctl -xb -p err showed on the stuck VM.*

```plaintext
UUID=3f1c9b2e-8d47-4a61-9e0b-5c2d7a8f1e64  /data  xfs  defaults,nofail,x-systemd.device-timeout=10s  0 0
```

*The fixed line. nofail keeps a missing data disk from blocking the boot, and the timeout stops it waiting 90 seconds.*

```bash
sudo findmnt --verify
sudo systemctl daemon-reload
sudo mount -a
```

*Run these after every fstab edit, before any reboot.*

```plaintext
Success, no errors or warnings detected
```

> 💡 **What changed**
> 
> The servers were the same and the patches were the same. What changed was that Manav knew emergency mode is just a target systemd falls back to when local-fs.target fails, so the prompt was a clue rather than a mystery. The next month all 40 VMs were back by 1:40 AM, and a pre reboot findmnt --verify check is now part of the runbook.

---

## 7. Common Myths

**✅ Pros**

- Reality: runlevels survive only as aliases; targets are the real mechanism.
- Reality: emergency mode is a normal target systemd falls back to, with a clear reason in the journal.
- Reality: targets only group units; the services do the work.
- Reality: several targets are active at once, such as basic, network and multi-user.

**❌ Cons**

- Myth: Linux still boots by runlevel numbers.
- Myth: emergency mode means the server is corrupted beyond repair.
- Myth: a target is a special kind of service that runs a program.
- Myth: a system can only be in one target at a time.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Isolating rescue.target over SSH | Network and sshd stop, the session dies | Use the console, or plan an out of band path |
| Mounting data disks by /dev/sdX | Names change and the boot stops | Mount by UUID or LABEL |
| No nofail on optional disks | One missing disk blocks the whole boot | Add nofail to disks the OS can live without |
| Rebooting a server in emergency mode | It stops at the same place again | Read journalctl -xb first and fix the cause |
| Leaving graphical.target on servers | Wasted RAM and extra packages to patch | set-default multi-user.target |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What replaced runlevels in systemd? | Targets; runlevelN.target aliases map to poweroff, rescue, multi-user, graphical, reboot |
| How do you make a server boot without a GUI? | systemctl set-default multi-user.target, which repoints the default.target symlink |
| Rescue vs emergency target? | Rescue mounts local file systems and basic services; emergency gives only root, often read only |
| A server boots into emergency mode. What do you do? | Console login, journalctl -xb, remount rw, fix fstab, findmnt --verify, systemctl default |
| What does WantedBy=multi-user.target do? | enable creates a symlink in multi-user.target.wants so the unit starts with that target |

#### A weak answer and a strong one

> Targets are like runlevels. Runlevel 3 is text mode and 5 is GUI.

> A target is a unit that groups other units into a state systemd should reach. Runlevels map to targets through aliases, so 3 is multi-user.target and 5 is graphical.target. The default lives in the default.target symlink, which set-default changes. When a local mount fails, local-fs.target fails and systemd drops to emergency.target. I fixed exactly that on three VMs by reading journalctl -xb, switching fstab to UUIDs with nofail, and running systemctl default.

The strong answer explains the mechanism, links runlevels to targets and shows a real recovery the candidate has done.

---

## 10. Try This Today

Use a local VM with a real console, not a cloud instance or an SSH only shell, because rescue mode stops networking. A Rocky Linux 9 or Ubuntu VM in VirtualBox, UTM on a Mac or Hyper-V all work. Set a root password first with `sudo passwd root` so the rescue prompt lets you in. The exercise takes about 25 minutes.

- **Look around:** `systemctl get-default`, `systemctl list-units --type=target` and `systemctl list-dependencies multi-user.target`.
- **Read a target:** `systemctl cat multi-user.target` and find Requires=basic.target and AllowIsolate=yes.
- **Visit rescue mode:** from the VM console, run `sudo systemctl rescue`, log in as root, run `systemctl list-units --type=target`, then `systemctl default` to return.
- **Practise the safe fstab habit:** add a line for a disk that does not exist with `nofail`, run `sudo findmnt --verify`, reboot and confirm the VM still boots, then remove the line.

---

## 11. Key Takeaways

- A target is a named goal that groups units; it replaced SysV runlevels, which now exist only as aliases.
- multi-user.target is the normal server state, graphical.target adds a desktop, and default.target points at one of them.
- get-default and set-default read and change the boot goal; isolate switches the running system.
- rescue.target is single user with local disks mounted; emergency.target is the bare minimum when even that fails.
- A failed local mount drops the boot into emergency mode, so use UUIDs, nofail and findmnt --verify before rebooting.
- Next up is **apt (Debian/Ubuntu)**, which shows how to install, upgrade and remove software safely on Debian and Ubuntu servers.
