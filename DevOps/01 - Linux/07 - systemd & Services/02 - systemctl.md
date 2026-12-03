# systemctl

*Linux › systemd & Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-systemctl

Vanya worked as a platform engineer at an edtech company in Pune that ran board exam result pages for coaching institutes. Six Ubuntu servers sat behind a load balancer, each running nginx in front of a Node.js service called `exam-api`. On results day the traffic jumped from a few hundred users to about 40,000 students refreshing the page every few seconds.

At 6 AM that morning, the cloud team applied a kernel patch and rebooted all six servers. nginx came back on every machine. `exam-api` came back on only two. The other four returned *502 Bad Gateway*, the load balancer kept sending traffic to them, and for 25 minutes two out of three students saw an error page instead of their marks. Vanya logged in, typed `ps aux | grep node`, found nothing, and started the app by hand with `nohup`. It worked, but nobody knew why it had broken.

The answer was one word in one line of output that nobody had read: *disabled*. Months earlier someone had started the service with `systemctl start` and never enabled it. This lesson is about the tool that would have shown that in two seconds, and about using it properly.

![Map of this topic. A black header node reads systemctl and points to a dashed box with six parts in two rows. Yellow: What systemctl is, the remote for systemd. Yellow: Scripting checks, is-active and is-enabled. White: Reading status, every line explained. White: Vanya's results day, 4 servers and 25 minutes. White: Core verbs, start, stop, restart and reload. Grey: Interview questions, what they really ask.](../images/linux-systemctl/1796021253788-664255472.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What systemctl Actually Is

> 💡 **In one line**
> 
> systemctl is the command line tool you use to talk to systemd, the service manager that runs as PID 1 on almost every modern Linux server, so you can start, stop, restart, inspect and enable services and other units.

When a Linux server boots, the kernel starts exactly one program first. On Ubuntu, Debian, RHEL, Rocky Linux, Amazon Linux 2023 and most other current distributions, that program is **systemd**. It starts everything else, tracks every service, restarts crashed ones when told to, and collects their logs.

systemd itself does not take commands from your keyboard. **systemctl** is the remote control. When you type a systemctl command, it sends a request over D-Bus to systemd, and systemd does the real work.

Everything systemd manages is a **unit**. A web server is a `.service` unit, a scheduled job is a `.timer`, a disk mount is a `.mount`, and a group of units started together is a `.target`. If you leave out the suffix, systemctl assumes `.service`, so `systemctl status nginx` and `systemctl status nginx.service` mean the same thing.

![How one systemctl command travels, from top to bottom. You run sudo systemctl restart exam-api. A D-Bus request is sent to the service manager. systemd, running as PID 1 and highlighted in yellow, reads the unit and tracks its state. From systemd two arrows go out: one to the cgroup, one group per service, and one to journald, which stores the service's stdout and stderr. The cgroup leads to the main process, node server.js with PID 1841, shown in black.](../images/linux-systemctl/1796021254552-367442550.png)

*systemctl only sends the request. systemd starts the process, puts it in its own cgroup and sends its output to the journal.*

---

## 2. Reading systemctl status Line by Line

This is the command you will type more than any other. On an Ubuntu 24.04 server with nginx installed, the output looks like this; your PIDs, times and memory numbers will differ.

```bash
systemctl status nginx
```

*No sudo needed to read status. Add `--no-pager` in scripts and `-l` to stop long lines being cut.*

```plaintext
● nginx.service - A high performance web server and a reverse proxy server
     Loaded: loaded (/usr/lib/systemd/system/nginx.service; enabled; preset: enabled)
     Active: active (running) since Mon 2026-11-30 06:02:41 UTC; 3h 12min ago
       Docs: man:nginx(8)
    Process: 812 ExecStartPre=/usr/sbin/nginx -t -q -g daemon on; master_process on; (code=exited, status=0/SUCCESS)
    Process: 818 ExecStart=/usr/sbin/nginx -g daemon on; master_process on; (code=exited, status=0/SUCCESS)
   Main PID: 821 (nginx)
      Tasks: 3 (limit: 4558)
     Memory: 4.8M (peak: 5.3M)
        CPU: 41ms
     CGroup: /system.slice/nginx.service
             ├─821 "nginx: master process /usr/sbin/nginx -g daemon on; master_process on;"
             ├─822 "nginx: worker process"
             └─823 "nginx: worker process"

Nov 30 06:02:41 web-01 systemd[1]: Starting nginx.service - A high performance web server and a reverse proxy server...
Nov 30 06:02:41 web-01 systemd[1]: Started nginx.service - A high performance web server and a reverse proxy server.
```

- **The dot:** a green ● means active, a red × means failed, a white ○ means inactive.
- **Loaded:** where the unit file lives, then whether it is **enabled** (starts at boot) and the vendor preset. This is the line Vanya's team never read.
- **Active:** the current state and since when. `active (running)` is healthy. `active (exited)` is normal for one shot jobs. `failed` means it stopped with an error.
- **Main PID and CGroup:** the process systemd watches and every child process in the same control group.
- **Log lines:** the last few journal entries for this unit. Often the error is sitting right here.

Here is what one of Vanya's broken servers showed after the reboot.

```plaintext
○ exam-api.service - Exam results API
     Loaded: loaded (/etc/systemd/system/exam-api.service; disabled; preset: enabled)
     Active: inactive (dead)
```

Inactive, and *disabled*. Nothing had crashed. systemd had simply never been asked to start it at boot.

---

## 3. The Core Verbs: start, stop, restart, reload

Commands that change a service need root, so they run with `sudo`. On success they print nothing at all, which surprises beginners. No output means it worked; check with `status` if you want proof.

| Command | What it does | When to use it |
|---|---|---|
| sudo systemctl start exam-api | Starts the service now, only for this boot | Bringing up something that is stopped |
| sudo systemctl stop exam-api | Stops it (SIGTERM, then SIGKILL after a timeout) | Maintenance, freeing a port |
| sudo systemctl restart exam-api | Stops then starts; open connections drop | New code or a config the app reads only at startup |
| sudo systemctl reload nginx | Asks the running process to reread config, no downtime | nginx, HAProxy, Apache config changes |
| sudo systemctl reload-or-restart app | Reloads if the unit supports it, else restarts | Scripts that handle many different services |
| sudo systemctl enable --now app | Enables at boot and starts right away | Every new service you install |
| sudo systemctl daemon-reload | Rereads changed unit files from disk | After editing a unit file by hand |
| sudo systemctl reset-failed app | Clears the failed state and counters | After fixing a crash looping unit |

The difference between **restart** and **reload** matters in production. A restart kills the process and starts a new one, so every open connection drops. A reload runs the unit's `ExecReload` command, which for nginx sends SIGHUP: the master process reads the new config and replaces its workers gracefully. If a unit has no `ExecReload`, `reload` fails with an error.

```bash
sudo nginx -t && sudo systemctl reload nginx
```

*Always test nginx config first. If the test fails, the reload never runs and the old config keeps serving traffic.*

```plaintext
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

> **Note**
> 
> `daemon-reload` does not reload any service. It only tells systemd to reread unit files. After editing a unit you usually need both: `daemon-reload`, then `restart` the service.

---

## 4. Listing and Filtering Units

During an incident you want to see everything that is broken at once.

```bash
systemctl --failed
systemctl list-units --type=service --state=running
systemctl list-unit-files --type=service --state=enabled
```

*`list-units` shows units loaded in memory right now. `list-unit-files` shows unit files on disk and whether each is enabled.*

On the same Ubuntu server, `systemctl --failed` printed this just after the reboot:

```plaintext
  UNIT                   LOAD   ACTIVE SUB    DESCRIPTION
● nginx-exporter.service loaded failed failed Prometheus nginx exporter

LOAD   = Reflects whether the unit definition was properly loaded.
ACTIVE = The high-level unit activation state, i.e. generalization of SUB.
SUB    = The low-level unit activation state, values depend on unit type.

1 loaded units listed.
```

Notice that `exam-api` is not in that list. It never failed; it was simply never started. `--failed` only catches crashes, which is why checking the enabled state matters too.

---

## 5. Checking State in Scripts

Reading `status` is for humans. Scripts should use the `is-` verbs, which return an exit code: 0 when the answer is yes and non zero when it is no. Add `--quiet` to suppress the printed word.

| Command | Prints | Exit code 0 when |
|---|---|---|
| systemctl is-active app | active, inactive, failed, activating | The unit is running now |
| systemctl is-enabled app | enabled, disabled, static, masked | The unit will start at boot |
| systemctl is-failed app | failed, active, inactive | The unit is in the failed state |
| systemctl show -p MainPID app | MainPID=1841 | Always 0; you parse the value |

This is the post deploy check Vanya added to the pipeline. It restarts the service, waits five seconds, refuses to continue if the service is down, and fixes the boot setting if someone forgot to enable it.

```bash
#!/usr/bin/env bash
set -euo pipefail

SERVICE="exam-api"

sudo systemctl restart "$SERVICE"
sleep 5

if ! systemctl is-active --quiet "$SERVICE"; then
  echo "$SERVICE failed to start" >&2
  sudo journalctl -u "$SERVICE" -n 20 --no-pager >&2
  exit 1
fi

if ! systemctl is-enabled --quiet "$SERVICE"; then
  echo "$SERVICE was not enabled at boot, enabling it now"
  sudo systemctl enable "$SERVICE"
fi

echo "$SERVICE is active and enabled"
```

*deploy-check.sh: passes shellcheck. On failure the pipeline shows the last 20 journal lines instead of a silent red cross.*

![Decision flow of the deploy check, top to bottom. The deploy script runs systemctl restart exam-api. Next, a yellow check: is-active --quiet, did it come up? If no, a grey box: print the last 20 log lines, exit 1 and stop the deploy. If yes, a second yellow check: is-enabled --quiet, will it start at boot? If no, a white box runs systemctl enable to fix boot behaviour and then leads to the end. If yes, it goes straight to the black final box: deploy done, survives the next reboot.](../images/linux-systemctl/1796021255243-710088879.png)

*Two exit codes answer the two questions that matter: is it running now, and will it run after a reboot.*

For a fast check across the fleet, a loop over SSH is enough:

```bash
for host in web-0{1..6}; do
  printf '%s ' "$host"
  ssh "$host" systemctl is-enabled exam-api
done
```

```plaintext
web-01 enabled
web-02 disabled
web-03 disabled
web-04 enabled
web-05 disabled
web-06 disabled
```

---

## 6. Looking Inside a Unit

When a service misbehaves, see how systemd runs it without hunting through folders.

```bash
systemctl cat exam-api
systemctl show -p MainPID,NRestarts,ActiveState,SubState exam-api
systemctl list-dependencies exam-api
sudo systemctl edit exam-api
```

*`cat` prints the unit file plus any drop in overrides. `edit` opens a drop in override file and runs daemon-reload for you when you save.*

```plaintext
MainPID=1841
NRestarts=0
ActiveState=active
SubState=running
```

`NRestarts` is a quiet hero. If it reads 37 on a service that has `Restart=on-failure`, the app is crash looping and systemd has been hiding it by restarting it every time.

---

## 7. Vanya's Results Day, Replayed Properly

After the incident review, Vanya rewrote the runbook. With it, the same morning takes about three minutes.

1. **See what is broken:** `systemctl --failed` shows nothing, so nothing crashed.
2. **Check the app itself:** `systemctl status exam-api` shows *inactive (dead)* and *disabled*.
3. **Check the fleet:** the SSH loop finds four servers with exam-api disabled.
4. **Fix it for now and for every future boot:** `sudo systemctl enable --now exam-api` on each of the four.
5. **Verify:** `systemctl is-active exam-api` prints *active* and the load balancer health checks turn green.
6. **Prevent a repeat:** add deploy-check.sh to the pipeline so no deploy finishes with a disabled service.

```bash
sudo systemctl enable --now exam-api
```

*Creates the boot symlink and starts the service in one step.*

```plaintext
Created symlink /etc/systemd/system/multi-user.target.wants/exam-api.service → /etc/systemd/system/exam-api.service.
```

> 💡 **What changed**
> 
> The servers, the app and the reboot were the same. What changed was asking systemd two separate questions every time: is it running now, and is it enabled for the next boot. start answers the first. Only enable answers the second.

The next monthly patch rebooted all six servers at 6 AM. All six came back with exam-api running, and nobody had to log in.

---

## 8. Common Myths

**✅ Pros**

- Reality: start only lasts until the next reboot; enable is what makes it start at boot.
- Reality: no output from systemctl restart means success; check status when unsure.
- Reality: reload keeps the process and its connections; restart replaces the process.
- Reality: daemon-reload rereads unit files only and does not touch running services.

**❌ Cons**

- Myth: once you start a service it will come back after a reboot.
- Myth: a command that prints nothing must have failed silently.
- Myth: reload and restart are two names for the same thing.
- Myth: daemon-reload restarts every service on the machine.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using start without enable | Service vanishes after the next reboot | Use enable --now for anything that must stay up |
| Restarting nginx for every config change | Open connections drop for no reason | Run nginx -t, then reload |
| Editing a unit file and only restarting | systemd keeps using the old cached unit | Run daemon-reload, then restart |
| Parsing status output in scripts | Breaks when the format or language changes | Use is-active and is-enabled exit codes |
| Starting apps with nohup | No restart on crash, no logs, no boot start | Write a unit and manage it with systemctl |
| Ignoring NRestarts | A crash loop looks healthy most of the time | Check systemctl show -p NRestarts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between start and enable? | start runs it now; enable creates a symlink in a target's wants folder so it starts at boot; enable --now does both |
| restart vs reload? | restart replaces the process and drops connections; reload runs ExecReload, often SIGHUP, with no downtime |
| A service failed. What do you check first? | systemctl status, then journalctl -u for the full logs, then systemctl cat for the config |
| When do you need daemon-reload? | After changing a unit file on disk, before restarting the service |
| How do you check a service from a script? | systemctl is-active --quiet and is-enabled --quiet, using exit codes |

#### A weak answer and a strong one

> systemctl is used to start and stop services on Linux.

> systemctl is the client for systemd, which runs as PID 1. It talks to systemd over D-Bus to start, stop, reload and enable units. In status I read two things first: the Active line for the current state and the enabled flag on the Loaded line for boot behaviour. We once had four servers miss a reboot because a service was started but never enabled, so our deploy script now checks is-active and is-enabled exit codes.

The strong answer separates runtime state from boot state and ends with a real failure and its fix.

---

## 11. Try This Today

Use any free Ubuntu environment: WSL on Windows (systemd is on by default in current Ubuntu WSL images), Multipass on a Mac, or a free tier EC2 instance. It takes about 15 minutes.

- **Install a service:** `sudo apt update && sudo apt install -y nginx`, then read every line of `systemctl status nginx`.
- **Break and fix it:** stop nginx, watch `curl -I localhost` fail, then start it again.
- **Use exit codes:** run `systemctl is-active nginx; echo $?` while it is running and again while it is stopped.
- **Boot behaviour:** `sudo systemctl disable nginx`, reboot, confirm it is down, then `sudo systemctl enable --now nginx`.
- **Look inside:** run `systemctl cat nginx` and `systemctl show -p MainPID,NRestarts nginx`.

---

## 12. Key Takeaways

- systemctl is the client; systemd, running as PID 1, does the actual work.
- status shows two separate facts: Active for right now and enabled or disabled for the next boot.
- start lasts one boot. enable --now makes a service start now and on every boot.
- Prefer reload over restart when the service supports it, and test config before reloading.
- Scripts should rely on is-active and is-enabled exit codes, not on parsing status text.
- Next up is **Unit Files**, which shows how to write the file that tells systemd how to run, restart and log your own service.
