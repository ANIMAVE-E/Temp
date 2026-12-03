# Unit Files

*Linux › systemd & Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-unit-files

Parth was a backend engineer at a hyperlocal delivery startup in Hyderabad. The rider app talked to a Python FastAPI service called `order-tracker`, which ran on one EC2 instance. Someone had set it up two years earlier with a single line in crontab: `@reboot nohup python3 run.py &`. It had worked well enough that nobody questioned it.

At 3:05 AM on a Saturday, a slow memory leak finally used up all 4 GB of RAM. The kernel's out of memory killer stopped the Python process, and nothing brought it back. About 1,800 riders on the night and early morning shifts could not mark orders as picked up or delivered. The dashboard showed 2,300 orders stuck at *out for delivery* until the operations lead called Parth at 5:10 AM. Two hours of downtime, and the fix was typing one command.

The real problem was not the leak. It was that the service had no supervisor. On Linux, the supervisor is systemd, and you tell systemd how to look after your app by writing a **unit file**. This lesson walks through writing the one Parth should have had from day one.

![Map of this topic. A black header node reads Unit Files and points to a dashed box with six parts in two rows. Yellow: What a unit file is, a recipe for systemd. Yellow: Restart policies, on-failure and always. White: Where they live, /etc beats /usr/lib. White: Parth's 3 AM outage, 2 hours and 1,800 riders. White: Three sections, Unit, Service and Install. Grey: Interview questions, what they really ask.](../images/linux-unit-files/1796021435622-758607875.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Unit File Actually Is

> 💡 **In one line**
> 
> A unit file is a small plain text configuration file that tells systemd what a unit is, how to start and stop it, what it depends on, how to restart it when it fails and when it should start during boot.

In the previous topic you used `systemctl` to control services. Every one of those services is described by a unit file. When you install nginx with apt, the package drops `nginx.service` on disk. When you deploy your own app, you write the file yourself.

The format is INI style: section names in square brackets, then `Key=Value` lines. There is no programming involved. The file name decides the unit name and type, so `order-tracker.service` is a service called order-tracker, and `backup.timer` is a timer called backup.

| Suffix | What it describes | Real example |
|---|---|---|
| .service | A process to run and supervise | nginx.service, sshd.service |
| .timer | A schedule that triggers another unit | logrotate.timer, apt-daily.timer |
| .socket | A socket that starts a service on first connection | docker.socket |
| .mount | A file system mount point | var-lib-data.mount |
| .target | A named group of units, like a run level | multi-user.target |
| .path | Watches a path and triggers a unit on change | a config-reload.path you write |

---

## 2. Where Unit Files Live

systemd reads unit files from several folders. When the same name exists in more than one, the higher priority folder wins. This is how you change a vendor unit without touching the copy the package manager owns.

| Folder | Who writes here | Priority |
|---|---|---|
| /etc/systemd/system | You, the administrator | Highest, always wins |
| /run/systemd/system | Runtime generators, gone after reboot | Middle |
| /usr/lib/systemd/system | Packages such as nginx or docker | Lowest |

On older Debian and Ubuntu releases you will also see `/lib/systemd/system`, which on current releases points to the same place as `/usr/lib`. To find out exactly which file systemd is using, ask it:

```bash
systemctl show -p FragmentPath,DropInPaths nginx
```

```plaintext
FragmentPath=/usr/lib/systemd/system/nginx.service
DropInPaths=
```

> **Note**
> 
> Never edit files under /usr/lib/systemd/system. The next package upgrade overwrites them and your change disappears without warning. Put your own units and overrides in /etc/systemd/system.

---

## 3. The Three Sections

A service unit almost always has three sections, each with a clear job.

![Anatomy of a service unit file. A black box at the top reads order-tracker.service and points to three sections side by side.  Unit , what it is and its start order, leads to an example box with Description, After and Wants.  Service , highlighted in yellow, how to run and restart, leads to ExecStart, User, Restart and MemoryMax.  Install , what enable hooks into, leads to WantedBy=multi-user.target.](../images/linux-unit-files/1796021436277-218601824.png)

*[Unit] describes, [Service] runs, [Install] decides boot behaviour.*

- **[Unit]:** a human description and ordering. `After=` controls order only. `Wants=` and `Requires=` pull other units in. You usually need both an order and a pull.
- **[Service]:** the command to run, the user, the environment, the restart policy and resource limits. This is where most of your work goes.
- **[Install]:** read only by `systemctl enable`. `WantedBy=multi-user.target` means start this during a normal server boot.

---

## 4. Writing Parth's Service

Here is the unit Parth wrote, saved as `/etc/systemd/system/order-tracker.service`.

```plaintext
[Unit]
Description=Order tracking API
After=network-online.target
Wants=network-online.target

[Service]
Type=exec
User=tracker
Group=tracker
WorkingDirectory=/opt/order-tracker
EnvironmentFile=/etc/order-tracker/env
ExecStart=/opt/order-tracker/venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 8000 --workers 2
Restart=on-failure
RestartSec=5
TimeoutStopSec=20
MemoryMax=1536M
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=full

[Install]
WantedBy=multi-user.target
```

*order-tracker.service*

- **After and Wants network-online.target:** wait until the network is actually up, so the app can reach its database on start.
- **User and Group:** run as a locked down system user, never root.
- **EnvironmentFile:** load secrets like `DATABASE_URL` from a file readable only by root and the tracker group, not hardcoded in the unit.
- **ExecStart:** the full absolute path to the binary. systemd does not use your shell, so no `~`, no aliases and no `&` at the end.
- **Restart and RestartSec:** if the process dies with an error or a signal, wait 5 seconds and start it again.
- **MemoryMax:** a hard memory cap for the whole cgroup. A leak now kills only this service, not the whole machine.
- **NoNewPrivileges, PrivateTmp, ProtectSystem:** cheap hardening: no privilege escalation, a private /tmp, and /usr, /boot and /etc mounted read only for this service.

The supporting setup, run once per server:

```bash
sudo useradd --system --no-create-home --shell /usr/sbin/nologin tracker
sudo install -d -o root -g tracker -m 0750 /etc/order-tracker
sudo install -o root -g tracker -m 0640 env /etc/order-tracker/env
```

*Creates the service user and places the environment file with tight permissions.*

---

## 5. Service Types and Restart Policies

`Type=` tells systemd when to consider the service started. Getting it wrong is a common reason a unit hangs in *activating* or is marked failed while the app is fine.

| Type | Started when | Use it for |
|---|---|---|
| simple | Immediately after the process is forked (default) | Most apps that stay in the foreground |
| exec | After the binary has actually been executed | Foreground apps; catches a wrong ExecStart path |
| forking | After the parent process exits and leaves a daemon | Old style daemons that background themselves |
| oneshot | After the command finishes | Setup or migration scripts, often with RemainAfterExit=yes |
| notify | When the app sends READY=1 to systemd | Apps built with sd_notify support |

`Restart=` decides what happens when the main process ends. The default is `no`, which is exactly why a plain unit without this line will not save you at 3 AM.

| Restart value | Restarts after | Typical use |
|---|---|---|
| no | Never (default) | One shot jobs |
| on-failure | Non zero exit, signal, timeout or watchdog | Most web services and workers |
| always | Any exit, even a clean exit code 0 | Agents that must never stay down |
| on-abnormal | Signal, timeout or watchdog, not exit codes | Apps that exit non zero on purpose |

systemd also has a safety brake. By default, if a unit starts more than 5 times in 10 seconds, systemd gives up and marks it failed with *start request repeated too quickly*. You can tune it with `StartLimitIntervalSec=` and `StartLimitBurst=` in the [Unit] section. `RestartSec=5` keeps Parth's service well under that limit.

---

## 6. Changing Units Safely With Drop-ins

To change one setting, you do not copy the whole file. You add a **drop-in**: a small file in a folder named after the unit with `.d` on the end. `systemctl edit` creates it and runs daemon-reload when you save.

```bash
sudo systemctl edit order-tracker
```

*Opens /etc/systemd/system/order-tracker.service.d/override.conf in your editor.*

```plaintext
[Service]
MemoryMax=2G
ExecStart=
ExecStart=/opt/order-tracker/venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 8000 --workers 4
```

*override.conf: the empty ExecStart= line clears the old command before setting a new one.*

Most settings in a drop-in simply replace the old value. List style settings like `ExecStart=` add to the list instead, so you must clear them first with an empty assignment. Forget that line and systemd refuses to start the service because only oneshot services may have more than one ExecStart. Check the merged result with `systemctl cat order-tracker`, which prints the main file and then every drop-in under a comment line showing its path.

---

## 7. Load, Verify and Test the Unit

A unit file is only useful once systemd has loaded it and you have watched it survive a crash.

![Lifecycle of a new unit file in two rows. First row, left to right: write the file under /etc/systemd, then verify in yellow to catch typos early with systemd-analyze, then daemon-reload to reread from disk. An arrow drops to the second row: enable --now, which starts it plus creates the boot link, then test a crash in yellow with kill -9 and watch the restart, then the black final box, ready, survives a crash and a reboot.](../images/linux-unit-files/1796021436991-57994721.png)

*Verify before loading, and prove the restart works before trusting it.*

1. **Verify:** `sudo systemd-analyze verify /etc/systemd/system/order-tracker.service` usually prints nothing when the file is clean.
2. **Load:** `sudo systemctl daemon-reload` so systemd sees the new file.
3. **Start and enable:** `sudo systemctl enable --now order-tracker`.
4. **Check:** `systemctl status order-tracker` shows *active (running)* and *enabled*.
5. **Break it on purpose:** kill the main process with signal 9 and confirm systemd brings it back.

When Parth first ran verify, a typo showed up straight away. On Ubuntu 24.04 the output was:

```plaintext
/etc/systemd/system/order-tracker.service:13: Failed to parse service restart specifier, ignoring: on-faliure
```

Note the word *ignoring*. Without verify, systemd would have loaded the unit with no restart policy at all, and the 3 AM outage would have happened again. After fixing the spelling, Parth tested a crash:

```bash
sudo kill -9 "$(systemctl show -p MainPID --value order-tracker)"
sleep 7
journalctl -u order-tracker -n 4 --no-pager
```

```plaintext
Nov 30 11:42:07 track-01 systemd[1]: order-tracker.service: Main process exited, code=killed, status=9/KILL
Nov 30 11:42:07 track-01 systemd[1]: order-tracker.service: Failed with result 'signal'.
Nov 30 11:42:12 track-01 systemd[1]: order-tracker.service: Scheduled restart job, restart counter is at 1.
Nov 30 11:42:12 track-01 systemd[1]: Started order-tracker.service - Order tracking API.
```

> 💡 **What changed**
> 
> The leak was still there for another week. But two Saturdays later at 3 AM, the service hit MemoryMax, the journal logged that a process had been killed by the OOM killer, and systemd restarted it 5 seconds later. Riders saw one slow request instead of a two hour outage, and Parth fixed the leak on Monday using the oom-kill entries as evidence.

---

## 8. Common Myths

**✅ Pros**

- Reality: Restart defaults to no, so you must set it for systemd to bring a service back.
- Reality: After only orders startup; Wants or Requires is what actually pulls a unit in.
- Reality: a drop-in in /etc survives package upgrades; edits under /usr/lib do not.
- Reality: ExecStart runs without a shell, so pipes, & and ~ need a wrapper script or bash -c.

**❌ Cons**

- Myth: any service managed by systemd restarts automatically when it crashes.
- Myth: After=postgresql.service makes systemd start PostgreSQL for you.
- Myth: the quickest fix is to edit the vendor unit file under /usr/lib.
- Myth: ExecStart behaves just like typing the command into bash.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving out Restart= | A crash at night stays down until someone notices | Set Restart=on-failure and RestartSec |
| Relative path in ExecStart | Unit fails to load or start | Use the full absolute path to the binary |
| Running as root | A bug in the app can change the whole server | Create a system user and set User= |
| Putting secrets in the unit file | Anyone who can read the unit sees them | Use EnvironmentFile with 0640 permissions |
| Forgetting daemon-reload | systemd keeps running the old definition | Run daemon-reload after every manual edit |
| Type=forking for a foreground app | systemd waits for a fork that never comes, then times out | Use Type=exec or simple |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where should custom unit files go? | /etc/systemd/system, because it overrides /usr/lib and survives upgrades |
| What are the three main sections? | [Unit] for description and ordering, [Service] for how to run, [Install] for enable |
| After vs Wants vs Requires? | After is ordering only; Wants is a soft dependency; Requires fails this unit if the dependency fails |
| How do you override one setting of a vendor unit? | systemctl edit to create a drop-in; clear list settings like ExecStart= first |
| simple vs forking vs oneshot? | When systemd considers the unit started, with an example of each |

#### A weak answer and a strong one

> A unit file is a config file for a service. You put the command in ExecStart and then start it.

> A unit file tells systemd how to run and supervise something. For a service I write it in /etc/systemd/system with three sections: [Unit] for ordering like After=network-online.target, [Service] with an absolute ExecStart, a non root User, EnvironmentFile for secrets, Restart=on-failure and MemoryMax, and [Install] with WantedBy=multi-user.target so enable works. I run systemd-analyze verify, daemon-reload, then kill the process once to prove the restart works.

The strong answer covers placement, all three sections, safety settings and a habit of testing the failure path, which is what an interviewer is really probing.

---

## 11. Try This Today

On any free Ubuntu VM, WSL or free tier instance, write a unit for a tiny Python web server. It takes about 20 minutes.

- **Create the unit:** write `/etc/systemd/system/hello.service` with `ExecStart=/usr/bin/python3 -m http.server 8080`, `WorkingDirectory=/tmp`, `User=nobody`, `Restart=on-failure` and `WantedBy=multi-user.target`.
- **Verify and load:** run `sudo systemd-analyze verify` on it, then `sudo systemctl daemon-reload` and `sudo systemctl enable --now hello`.
- **Test it:** `curl -I localhost:8080` should return 200 OK.
- **Crash it:** kill the main PID with `-9` and watch `journalctl -u hello -f` show the restart.
- **Override it:** use `sudo systemctl edit hello` to add `MemoryMax=100M`, then read `systemctl cat hello`.

---

## 12. Key Takeaways

- A unit file is an INI style recipe that tells systemd how to run, restart and start a unit at boot.
- Your own units and overrides belong in /etc/systemd/system, never under /usr/lib.
- [Unit] describes and orders, [Service] runs and supervises, [Install] is read by enable.
- Restart defaults to no. Set Restart=on-failure, RestartSec and MemoryMax for real services.
- Use drop-ins to change one setting, and run systemd-analyze verify before every daemon-reload.
- Next up is **Enabling & Disabling Services**, which shows what enable really changes on disk and how disable, mask and presets control what starts at boot.
