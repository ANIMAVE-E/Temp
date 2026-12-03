# init vs systemd

*Linux › systemd & Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-init-vs-systemd

Arjun managed Linux servers for a general insurance company in Chennai. The claims processing app, an in house Java service, ran on 40 CentOS 6 virtual machines that nobody had touched in years. CentOS 6 had reached end of life in November 2020, and the audit team finally gave a deadline: move to Rocky Linux 9 within one quarter.

Arjun did not need the audit to see the problem. Two incidents that year told the story. First, the app crashed at 3:10 AM on a Sunday and stayed down for 2 hours 40 minutes, because nothing on the server noticed. Second, after a 4 minute power blip in the data centre, 6 servers came back up but the app did not start on any of them. The old start script found a leftover PID file, printed "already running" and exited. Around 1,800 claims waited until someone came in. Both problems came from how the server started and watched its programs, which is the job of **init**.

![Map of this topic. A black header node reads init vs systemd. It points to a dashed box with six parts: what PID 1 does, it starts and adopts all processes; a short history of SysV, Upstart and systemd; how SysV init boots using inittab and rc scripts; how systemd boots with units, targets and parallel starts; runlevels to targets and everyday commands; and interview questions, what they really ask.](../images/linux-init-vs-systemd/1796021627252-376469526.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What init and systemd Actually Are

> 💡 **In one line**
> 
> **init** is the first user space program the kernel starts, always PID 1, and its job is to start every other service, adopt orphaned processes and shut the system down; **systemd** is the modern init system that replaced the old SysV init on almost every major distribution.

When the kernel finishes loading, it runs exactly one program: `/sbin/init`. Everything else on the server, from `sshd` to your app, is a child or grandchild of that process. If PID 1 dies, the kernel panics. So whatever sits at PID 1 decides how services start, in which order, what happens when they crash, and how the machine shuts down.

"init vs systemd" really means *the old way of being PID 1* versus *the new way*. You can check which one a server uses in two seconds.

```bash
ps -p 1 -o comm=
ls -l /sbin/init
```

*The first line prints the name of PID 1. The second shows what /sbin/init really points to.*

On a Rocky Linux 9 server the output looks like this; dates and sizes will differ.

```plaintext
systemd
lrwxrwxrwx. 1 root root 22 Oct  2 10:14 /sbin/init -> ../lib/systemd/systemd
```

On Arjun's CentOS 6 servers, the first command printed `init` instead.

> Whatever runs as PID 1 is the parent of everything else on the machine.

---

## 2. From SysV init to systemd: A Short History

Linux borrowed its first init design from UNIX System V, hence the name **SysV init**. It was simple: a config file, a set of numbered runlevels and a folder of shell scripts. It also started services one after another and did not watch them after they started.

Ubuntu built **Upstart**, an event based init, and used it from Ubuntu 6.10 to 14.10. RHEL 6 and CentOS 6 also shipped Upstart as PID 1, but nearly all services there were still classic SysV scripts in `/etc/init.d`, managed with `service` and `chkconfig`. That is why people still call CentOS 6 a SysV system.

**systemd**, started in 2010 by Lennart Poettering and Kay Sievers, became the default in Fedora 15 in 2011, RHEL 7 in 2014, and Debian 8 and Ubuntu 15.04 in 2015. Today it is PID 1 on RHEL, Rocky, AlmaLinux, Amazon Linux, Debian, Ubuntu, SUSE and Fedora. Alpine Linux, popular for small container images, uses OpenRC instead.

|  | SysV init | Upstart | systemd |
|---|---|---|---|
| Start order | Numbered scripts, one at a time | Reacts to events | Dependency graph, many in parallel |
| Service definition | Shell scripts in /etc/init.d | Job files in /etc/init | Unit files in /usr/lib/systemd/system and /etc/systemd/system |
| Restart on crash | No | Yes, with respawn | Yes, with Restart= |
| Tracking processes | PID files | Following forks | cgroups, every child is tracked |
| Logs | Files written by syslog | Mostly syslog | journald, plus syslog if installed |
| Where you meet it | Old RHEL 5, legacy Debian | Ubuntu 6.10 to 14.10, RHEL 6 | Almost every current distribution |

---

## 3. How SysV init Boots a Server

On a SysV style system, init reads `/etc/inittab` to find the default **runlevel**, a number from 0 to 6 that describes the system state. Runlevel 3 meant multi user with networking and no GUI, which is what servers used.

```bash
grep initdefault /etc/inittab
ls /etc/rc.d/rc3.d | head -8
```

*Run on one of Arjun's CentOS 6 servers.*

```plaintext
id:3:initdefault:
K10saslauthd
K15httpd
K50netconsole
S10network
S12rsyslog
S55sshd
S80postfix
S99claims-app
```

Each entry in `rc3.d` is a symlink to a script in `/etc/init.d`. Scripts starting with `K` are run with `stop`, scripts starting with `S` are run with `start`, and the number sets the order. `S10network` runs before `S55sshd`, which runs before `S99claims-app`. If one script hangs, everything after it waits.

![SysV init boot sequence in two rows. First row: the kernel boots and mounts root; /sbin/init starts as PID 1, highlighted in yellow; /etc/inittab sets runlevel 3. Second row: rc3.d runs the S scripts in order; one at a time, S10, S55 and so on; and finally S99claims-app starts last and unwatched, shown in black.](../images/linux-init-vs-systemd/1796021627933-694246654.png)

*SysV init walks a numbered list of scripts, one after another.*

This was the script that started the claims app. It is short, readable, and quietly broken.

```bash
#!/bin/bash
PIDFILE=/var/run/claims-app.pid
case "$1" in
  start)
    if [ -f "$PIDFILE" ]; then
      echo "claims-app is already running"
      exit 0
    fi
    nohup java -jar /opt/claims/claims.jar >> /var/log/claims.log 2>&1 &
    echo $! > "$PIDFILE"
    ;;
  stop)
    kill "$(cat "$PIDFILE")" && rm -f "$PIDFILE"
    ;;
  status)
    if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
      echo "claims-app is running"
    else
      echo "claims-app is stopped"
    fi
    ;;
  *)
    echo "Usage: $0 {start|stop|status}"
    exit 1
    ;;
esac
```

*/etc/init.d/claims-app: the start branch trusts the PID file, and nothing restarts java if it dies.*

You can see both incidents in this code. If java crashes, nobody is told, because init only ran the script and moved on. And after a power cut the PID file is still on disk, so `start` believes the app is running and exits. Every SysV service carried its own version of these bugs.

---

## 4. How systemd Boots a Server

systemd does not use numbered scripts. It reads **unit files**, small declarative config files, and builds a dependency graph. Units come in types: `.service` for programs, `.socket`, `.timer`, `.mount` and `.target`, which is a named group of units used as a goal, such as `multi-user.target`.

![systemd boot flow. The kernel boots and starts /sbin/init. systemd runs as PID 1 and reads unit files, highlighted in yellow. It aims for default.target, which is multi-user.target. From there three units start in parallel: network-online.target, meaning the network is up, sshd.service and chronyd.service. claims.service, shown in black, starts after network-online.target because of its After= line, and has a Restart= policy.](../images/linux-init-vs-systemd/1796021628506-569785028.png)

*systemd starts everything that does not depend on each other at the same time.*

Because units declare what they need with lines like `Wants=` and `After=`, systemd can start independent services together and wait only where an order really matters. It also places every service in its own **cgroup**, so it knows every process a service has started, even ones that forked twice. No PID files are needed.

```bash
systemd-analyze
systemd-analyze blame | head -4
```

*`systemd-analyze` reports boot time; `blame` lists units by how long they took to start.*

On one of the new Rocky Linux 9 servers the output looks like this; your numbers will differ.

```plaintext
Startup finished in 1.204s (kernel) + 2.937s (initrd) + 9.512s (userspace) = 13.653s
multi-user.target reached after 9.488s in userspace.
3.104s NetworkManager-wait-online.service
1.211s tuned.service
 812ms kdump.service
 623ms firewalld.service
```

> **Note**
> 
> systemd is more than an init. The same project ships journald for logs, logind for sessions, timers that replace many cron jobs, and tools like hostnamectl and timedatectl. This is why some admins love it and some find it too big.

---

## 5. Runlevels, Targets and Everyday Commands

systemd kept runlevels alive as targets, so old habits still map cleanly.

| SysV runlevel | systemd target | Meaning |
|---|---|---|
| 0 | poweroff.target | Shut down |
| 1 | rescue.target | Single user rescue mode |
| 3 | multi-user.target | Normal server, no GUI |
| 5 | graphical.target | Multi user with a desktop |
| 6 | reboot.target | Reboot |

```bash
systemctl get-default
sudo systemctl set-default multi-user.target
sudo systemctl isolate rescue.target
```

*Show the default target, set it, and switch to rescue mode now. Only run the last one on a test machine with console access.*

Most daily SysV commands have a direct systemd equivalent. Old commands like `service` and `runlevel` still exist on many systems as compatibility wrappers, but you should learn the new ones.

| Task | SysV style | systemd |
|---|---|---|
| Start a service | service claims-app start | systemctl start claims.service |
| Check status | /etc/init.d/claims-app status | systemctl status claims.service |
| Start at boot | chkconfig claims-app on | systemctl enable claims.service |
| List boot settings | chkconfig --list | systemctl list-unit-files --type=service |
| Read the logs | tail -f /var/log/messages | journalctl -u claims.service -f |
| Current level | runlevel | systemctl get-default |

---

## 6. Arjun's Migration, Replayed Properly

On Rocky Linux 9, Arjun replaced the 26 line init script with a 13 line unit file.

```bash
sudo tee /etc/systemd/system/claims.service > /dev/null <<'EOF'
[Unit]
Description=Claims processing app
Wants=network-online.target
After=network-online.target

[Service]
User=claims
ExecStart=/usr/bin/java -jar /opt/claims/claims.jar
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now claims.service
```

*`After=` sets order, `Restart=on-failure` brings the app back after a crash, and `WantedBy=` makes it start at boot.*

```plaintext
Created symlink /etc/systemd/system/multi-user.target.wants/claims.service → /etc/systemd/system/claims.service.
```

Then Arjun tested the exact failure from that Sunday by killing the app on purpose.

```bash
sudo systemctl kill -s SIGKILL claims.service
sleep 6
journalctl -u claims.service -n 5 --no-pager
```

```plaintext
Nov 28 10:42:11 claims-01 systemd[1]: claims.service: Main process exited, code=killed, status=9/KILL
Nov 28 10:42:11 claims-01 systemd[1]: claims.service: Failed with result 'signal'.
Nov 28 10:42:16 claims-01 systemd[1]: claims.service: Scheduled restart job, restart counter is at 1.
Nov 28 10:42:16 claims-01 systemd[1]: Stopped claims.service - Claims processing app.
Nov 28 10:42:16 claims-01 systemd[1]: Started claims.service - Claims processing app.
```

1. **Inventory:** listed every custom script in `/etc/init.d` across the 40 servers. There were 7.
2. **Rewrite:** turned each one into a unit file with `User=`, `After=` and `Restart=`, and no PID file.
3. **Test crashes:** used `systemctl kill` and checked `journalctl` for the automatic restart.
4. **Test power loss:** hard reset a staging VM from the hypervisor and confirmed the app came up on its own.
5. **Measure boot:** `systemd-analyze` showed multi-user.target in under 10 seconds of userspace time.
6. **Roll out:** migrated 5 servers a week, behind the load balancer, with no downtime for users.

> 💡 **What actually fixed the incidents**
> 
> Not faster hardware and not a better script. The fix was letting PID 1 own the service. systemd tracks the app through its cgroup, so a stale PID file cannot fool it, and Restart= turns a 2 hour 40 minute outage into a 5 second blip. In the six months after the move, the claims app restarted itself twice and nobody was woken up.

---

## 7. Common Myths

**✅ Pros**

- Reality: every Linux system has an init; on most of them today it is systemd.
- Reality: service and runlevel often still work, as wrappers over systemctl.
- Reality: systemd parallel start is a big part of faster boots, but slow units like wait-online still add time.
- Reality: containers usually have no systemd; the app or a tiny init like tini is PID 1.

**❌ Cons**

- Myth: init and systemd are two unrelated tools you can install side by side.
- Myth: old SysV commands stopped working the day systemd arrived.
- Myth: systemd makes every boot instant no matter what services you have.
- Myth: every Docker container runs systemd inside it.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying an old init.d script as is | PID file bugs and no restarts come along with it | Write a real unit file with Restart= and no PID file |
| Editing a unit and not reloading | systemd keeps using the old version | Run systemctl daemon-reload after every unit change |
| Using After= without Wants= | Order is set but the network target may never be pulled in | Use Wants= and After= together for network-online.target |
| Starting apps with nohup and & | systemd cannot supervise or restart them | Let ExecStart run the app in the foreground |
| Editing files in /usr/lib/systemd/system | Package updates overwrite the change | Use systemctl edit or files in /etc/systemd/system |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is init? | First user space process, PID 1, starts services, adopts orphans, handles shutdown |
| How is systemd different from SysV init? | Unit files and a dependency graph instead of numbered scripts, parallel start, cgroups, restarts, journald |
| Map runlevels to targets. | 0 poweroff, 1 rescue, 3 multi-user, 5 graphical, 6 reboot |
| How do you find what slows boot? | systemd-analyze, systemd-analyze blame and critical-chain |
| How do you check which init a box uses? | ps -p 1 -o comm= and where /sbin/init points |

#### A weak answer and a strong one

> init is old and systemd is new. systemd is faster.

> Both are PID 1, the first process the kernel starts. SysV init reads inittab and runs numbered shell scripts in rc.d one at a time, tracks services by PID file and never restarts them. systemd reads unit files, builds a dependency graph, starts independent units in parallel, tracks every process in a cgroup and can restart a crashed service with Restart=. When I moved a Java app from CentOS 6 to Rocky Linux 9, replacing its init script with a unit file fixed a stale PID file bug and cut crash recovery from hours to seconds.

The strong answer compares the two on mechanism, not on opinion, and closes with a migration the candidate actually did.

---

## 10. Try This Today

On any free tier Ubuntu or Rocky Linux instance, or a local VM, in about 20 minutes:

- **Find PID 1:** run `ps -p 1 -o comm=` and `ls -l /sbin/init`.
- **Read your boot:** run `systemd-analyze` and `systemd-analyze blame | head`, and look up the slowest unit.
- **Write a unit:** create `/etc/systemd/system/hello.service` with `ExecStart=/usr/bin/sleep 600` and `Restart=on-failure`, then `daemon-reload` and `start` it.
- **Break it:** run `sudo systemctl kill -s SIGKILL hello.service` and watch it come back in `journalctl -u hello.service`.
- **Clean up:** run `sudo systemctl disable --now hello.service` and delete the unit file.

---

## 11. Key Takeaways

- init is PID 1: it starts every service, adopts orphans and shuts the system down.
- SysV init runs numbered shell scripts from rc.d one at a time, trusts PID files and never restarts crashed services.
- systemd uses unit files and a dependency graph, starts units in parallel, tracks processes with cgroups and restarts them with Restart=.
- Runlevels map to targets: 3 is multi-user.target, 5 is graphical.target, 1 is rescue.target.
- Check PID 1 with ps -p 1 -o comm=, and measure boot with systemd-analyze and blame.
- Next up is **systemctl**, which covers the everyday commands to start, stop, enable, inspect and troubleshoot systemd services.
