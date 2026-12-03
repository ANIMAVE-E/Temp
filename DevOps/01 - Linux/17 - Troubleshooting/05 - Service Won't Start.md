# Service Won't Start

*Linux › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-service-won-t-start

Dhruv was the on call SRE at a travel booking company in Gurugram. The fare search API, a Java service, ran on six Ubuntu servers behind a load balancer and handled about 40,000 searches a minute on a holiday weekend. The monthly patch window ran at 2:00 AM on Sunday, and every server rebooted after its updates. At 2:14 AM the alerts started: on three of the six servers, the `fare-search` service had not come back.

With half the fleet gone, search latency climbed from 300 ms to 2.4 seconds, and the team knew morning traffic would start by 6 AM. A teammate tried to help by starting the jar by hand with `nohup` on one server. That only made the next fix fail in a new way. Dhruv had about three hours to bring three services back, and every restart attempt gave the same one word answer: *failed*.

![Map of this topic. A black header node reads Service Won't Start and points to six parts. Read the status, Result and exit code. Run it by hand, same user and same environment. Read the journal, journalctl -u and -b. Usual suspects, paths, ports and users. Check the unit, systemctl cat and verify. Interview questions, what they really ask.](../images/linux-service-won-t-start/1796022885984-558755434.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Won't Start Really Means

> 💡 **In one line**
> 
> A service that will not start has failed at one specific step between systemctl start and active (running), and systemd almost always records which step and why in the status output and the journal.

"Won't start" sounds like one problem, but it covers very different failures. systemd may not find the unit at all. It may fail to switch to the service user or open the working folder. The program in `ExecStart` may not exist. Or the program may start fine and then exit by itself a second later because of a bad config or a busy port.

Each of these fails at a different step, and the fix depends entirely on which step it was. So the first job is never to restart again. It is to find the step.

![The steps between systemctl start and a running service, in two rows read left to right. First row: a black node, systemctl start, you ask systemd. Then unit file loaded, which fails when the unit is not found or has bad syntax. Then dependencies, Requires and After. Second row: set up the process, user, folder and environment file. Then ExecStart runs, which gives 203/EXEC if the program is missing, in yellow. Then the app starts up, and may exit or time out, in yellow. At the bottom a black node, active (running), every step passed.](../images/linux-service-won-t-start/1796022887317-57997236.png)

*Every step can fail. The exit code and the journal tell you which one did.*

---

## 2. Read systemctl status Properly

Start with the status output and read three things: the **Result** in the Active line, the **status** in the Process line, and the last few log lines. This is from server fs-03 at 2:20 AM, an Ubuntu 24.04 machine; yours will look similar.

```bash
systemctl status fare-search --no-pager
```

```plaintext
× fare-search.service - Fare search API
     Loaded: loaded (/etc/systemd/system/fare-search.service; enabled; preset: enabled)
     Active: failed (Result: exit-code) since Sun 2026-11-29 02:14:07 IST; 6min ago
   Duration: 4ms
    Process: 1123 ExecStart=/opt/jdk-17.0.9/bin/java -Xms1g -Xmx2g -jar /opt/fare-search/app.jar (code=exited, status=203/EXEC)
   Main PID: 1123 (code=exited, status=203/EXEC)
        CPU: 3ms

Nov 29 02:14:07 fs-03 systemd[1]: fare-search.service: Main process exited, code=exited, status=203/EXEC
Nov 29 02:14:07 fs-03 systemd[1]: fare-search.service: Failed with result 'exit-code'.
```

`Duration: 4ms` and `status=203/EXEC` say the program never ran at all. systemd could not execute the file named in `ExecStart`. Codes from 200 upwards are systemd's own: they mean a setup step failed before your code got control. Codes like `1/FAILURE` come from the program itself.

| What status shows | Which step failed | Usual cause |
|---|---|---|
| status=200/CHDIR | Changing to WorkingDirectory | The folder does not exist |
| status=203/EXEC | Executing ExecStart | Wrong path, missing file, no x bit, bad shebang |
| status=216/GROUP or 217/USER | Switching to the service user | User or group does not exist on this server |
| Result: resources | Preparing the process | EnvironmentFile or another needed file missing |
| status=1/FAILURE | The app ran and exited | Bad config, busy port, failed connection |
| Result: timeout | Waiting for the app to be ready | Startup slower than TimeoutStartSec |
| Result: start-limit-hit | systemd stopped retrying | Too many restarts in a short window |

---

## 3. Get the Full Story From the Journal

The status view shows only the last ten lines. The journal holds everything the service and systemd said, including the messages printed before the failure, which is usually where the real reason is.

```bash
journalctl -u fare-search -b --no-pager -n 20
```

*`-u` picks the unit, `-b` limits to the current boot, `-n 20` shows the last 20 lines. `journalctl -xeu fare-search` adds explanations.*

```plaintext
Nov 29 02:14:07 fs-03 systemd[1]: Started fare-search.service - Fare search API.
Nov 29 02:14:07 fs-03 (java)[1123]: fare-search.service: Failed to locate executable /opt/jdk-17.0.9/bin/java: No such file or directory
Nov 29 02:14:07 fs-03 (java)[1123]: fare-search.service: Failed at step EXEC spawning /opt/jdk-17.0.9/bin/java: No such file or directory
Nov 29 02:14:07 fs-03 systemd[1]: fare-search.service: Main process exited, code=exited, status=203/EXEC
Nov 29 02:14:07 fs-03 systemd[1]: fare-search.service: Failed with result 'exit-code'.
```

Now the cause is plain. The unit points at a hand installed JDK in `/opt/jdk-17.0.9`. A cleanup script that ran during patching deleted old JDK folders, because the servers now use the packaged OpenJDK. Three servers had the old path in their unit files; the other three had already been updated.

> **Note**
> 
> For a service that crashed earlier and has been restarted since, add `-b -1` to read the previous boot, or `--since "02:00"` to pick a time window.

---

## 4. Check the Unit File Itself

Before editing anything, look at the unit exactly as systemd sees it, including any drop-in overrides that might change `ExecStart`.

```bash
systemctl cat fare-search
systemd-analyze verify /etc/systemd/system/fare-search.service
```

*`systemctl cat` prints the unit plus every drop-in. `systemd-analyze verify` reports unknown keys, typos and missing executables.*

After any change to a unit file you must run `sudo systemctl daemon-reload`. Without it, systemd keeps using the old copy in memory and prints a reminder:

```plaintext
Warning: The unit file, source configuration file or drop-ins of fare-search.service changed on disk. Run 'systemctl daemon-reload' to reload units.
```

Here is the corrected unit. The Java path now comes from the package, and a few lines make the next failure easier to survive and to read.

```plaintext
[Unit]
Description=Fare search API
After=network-online.target
Wants=network-online.target

[Service]
User=app
Group=app
WorkingDirectory=/opt/fare-search
EnvironmentFile=/etc/fare-search/env
ExecStart=/usr/lib/jvm/java-17-openjdk-amd64/bin/java -Xms1g -Xmx2g -jar /opt/fare-search/app.jar
SuccessExitStatus=143
Restart=on-failure
RestartSec=5
TimeoutStartSec=90

[Install]
WantedBy=multi-user.target
```

*/etc/systemd/system/fare-search.service after the fix.*

- **ExecStart:** an absolute path that a package owns, so cleanups and upgrades do not break it.
- **SuccessExitStatus=143:** a Java process stopped with SIGTERM exits with 143; this tells systemd that is a clean stop.
- **Restart=on-failure:** brings the service back after a crash, with a five second gap between tries.
- **TimeoutStartSec=90:** gives a slow starting app time to come up before systemd gives up.

---

## 5. Run It by Hand, the Way systemd Does

When the app itself exits with `1/FAILURE`, run the same command as the same user with the same environment. The error usually appears on screen in seconds. On fs-05, after the unit was fixed, the service still failed, and the journal showed why:

```plaintext
Nov 29 02:31:39 fs-05 java[1188]: ***************************
Nov 29 02:31:39 fs-05 java[1188]: APPLICATION FAILED TO START
Nov 29 02:31:39 fs-05 java[1188]: ***************************
Nov 29 02:31:39 fs-05 java[1188]: Description:
Nov 29 02:31:39 fs-05 java[1188]: Web server failed to start. Port 8080 was already in use.
Nov 29 02:31:39 fs-05 systemd[1]: fare-search.service: Main process exited, code=exited, status=1/FAILURE
```

```bash
sudo ss -ltnp 'sport = :8080'
ps -o pid,user,lstart,cmd -p 1342
```

*Find which process holds the port, then who started it and when.*

```plaintext
State  Recv-Q Send-Q Local Address:Port Peer Address:Port Process
LISTEN 0      100                *:8080            *:*    users:(("java",pid=1342,fd=27))
    PID USER                      STARTED CMD
   1342 kabirs   Sun Nov 29 02:22:51 2026 java -jar /opt/fare-search/app.jar
```

The teammate's `nohup` copy was still running under a personal account, outside systemd, holding port 8080. Stopping it and starting the real service fixed fs-05. To reproduce a failure by hand in general, use the service user and its environment file:

```bash
sudo -u app bash -c 'set -a; . /etc/fare-search/env; set +a; cd /opt/fare-search && exec /usr/lib/jvm/java-17-openjdk-amd64/bin/java -jar app.jar'
```

*`set -a` exports every variable read from the env file, just as EnvironmentFile does.*

---

## 6. The Usual Suspects and Their Fixes

![Triage flow for a service that will not start, from top to bottom. A black node, service won't start, status shows failed. Then systemctl status, Result and exit code. Then journalctl -u -b, the lines before failure, in yellow. From there two branches side by side. Systemd step failed, a 2xx code, fix the unit. App exited itself, run it by hand, in yellow. Both lead to a black node: daemon-reload, restart, then check health.](../images/linux-service-won-t-start/1796022888575-15036285.png)

*systemd's own codes point at the unit. A plain exit code points at the app.*

| Symptom in status or journal | Cause | Fix |
|---|---|---|
| Unit fare-search.service not found | Typo in name, or file not in /etc/systemd/system | Check the name, then daemon-reload |
| 203/EXEC, No such file or directory | ExecStart path wrong or deleted | Use the real absolute path, check with ls -l |
| 217/USER | Service user missing on this server | Create the user, or fix User= |
| Result: resources | EnvironmentFile missing | Create the file, or prefix the path with a dash if optional |
| Port already in use | Another process holds the port | ss -ltnp, stop the stray process |
| Start request repeated too quickly | Start limit hit after many crashes | Fix the cause, then systemctl reset-failed |
| Dependency failed | A Requires= unit failed first | Fix that unit, then start this one |

After every fix, prove the service is really serving, not just running. This small script restarts a unit and waits for its health URL:

```bash
#!/usr/bin/env bash
set -euo pipefail

unit="${1:?usage: start-check.sh UNIT URL}"
url="${2:?usage: start-check.sh UNIT URL}"

sudo systemctl restart "$unit"

for _ in $(seq 1 30); do
  if curl -fsS -o /dev/null "$url"; then
    echo "$unit is up and $url answers"
    exit 0
  fi
  if ! systemctl is-active --quiet "$unit"; then
    echo "$unit is not active, last log lines:"
    journalctl -u "$unit" -n 20 --no-pager
    exit 1
  fi
  sleep 2
done

echo "$unit is active but $url did not answer in 60 seconds"
exit 1
```

*start-check.sh. Run it as `./start-check.sh fare-search http://localhost:8080/actuator/health`.*

> 💡 **Active is not the same as healthy**
> 
> systemd marks a simple service active the moment the process starts. The app can still be loading, stuck or failing every request. Always finish with a real health check.

---

## 7. Dhruv's Night, Replayed Properly

1. **Read the status:** `status=203/EXEC` with a 4 ms duration on three servers, so the program never ran.
2. **Read the journal:** `Failed to locate executable /opt/jdk-17.0.9/bin/java`.
3. **Fix the unit:** point `ExecStart` at the packaged OpenJDK, add `Restart=on-failure`, run `daemon-reload`.
4. **Second failure on fs-05:** the journal shows port 8080 in use, and `ss -ltnp` finds the stray `nohup` copy.
5. **Clean up:** stop the stray process, then start the service under systemd.
6. **Prove it:** `start-check.sh` gets a 200 from the health URL on all six servers.
7. **Prevent it:** the unit file moves into the Ansible role, so every server gets the same path.

All six servers were serving by 2:58 AM, three hours before the morning rush. Latency fell back to 300 ms, and the next patch window passed without a single page.

---

## 8. Common Myths

**✅ Pros**

- Reality: restarting again gives the same failure; read the status and journal first.
- Reality: active (running) only means the process exists, not that it serves requests.
- Reality: systemd codes from 200 up mean setup failed before your app ever ran.
- Reality: running a service by hand with nohup hides it from systemd and causes port clashes.

**❌ Cons**

- Myth: if a service fails, just keep restarting it until it works.
- Myth: once systemctl shows active, the service is fine.
- Myth: every failed service means a bug in the application.
- Myth: starting the jar with nohup is a safe quick fix.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing a unit without daemon-reload | systemd keeps running the old version | Run systemctl daemon-reload after every edit |
| Reading only systemctl status | The real error is above the last ten lines | Use journalctl -u with -b and -n |
| Testing the command as yourself | Your PATH, env and permissions hide the bug | Run it with sudo -u and the env file |
| Relative paths in ExecStart | systemd cannot find the program | Use absolute paths everywhere |
| Ignoring start-limit-hit | systemd refuses to start even after the fix | Run systemctl reset-failed, then start |

---

## 10. Interview Questions on This Topic

This is one of the most common scenario questions in Linux and SRE interviews, often asked as "walk me through it".

| Question | What a strong answer includes |
|---|---|
| A service won't start. What do you do? | status, then journalctl -u -b, then unit file, then run by hand |
| What does status=203/EXEC mean? | systemd could not execute ExecStart: missing file, wrong path, no x bit |
| Why did my unit change have no effect? | Missing daemon-reload, or a drop-in overriding the line |
| What is start-limit-hit? | Too many starts in the interval; reset-failed after fixing the cause |
| The service is active but users get errors. Why? | Active only means the process exists; check health and app logs |

#### A weak answer and a strong one

> I would restart the service a few times and if it still fails I would reboot the server.

> I read systemctl status for the Result and exit code. Codes like 203/EXEC or 217/USER mean systemd failed at setup, so I check the unit with systemctl cat. A plain 1/FAILURE means the app exited, so I read journalctl -u with -b and run the command as the service user with its environment file. After a fix I run daemon-reload, restart and hit a health URL. On a patch night that found a deleted JDK path and a stray nohup process holding the port.

The strong answer separates systemd failures from app failures, which is exactly what an interviewer is listening for.

---

## 11. Try This Today

Break and fix a service on purpose on a free VM, such as WSL, Multipass or a free tier Ubuntu instance. Allow about 25 minutes.

- **Create a unit:** write `/etc/systemd/system/demo.service` with `ExecStart=/usr/bin/python3 -m http.server 8099`, run `daemon-reload` and start it.
- **Break the path:** change it to `/usr/bin/python9`, reload, start, and find `203/EXEC` in the status.
- **Break the port:** fix the path, start `python3 -m http.server 8099` in another terminal, then start the service and read the journal.
- **Break the user:** add `User=nobody2` and look for `217/USER`.
- **Clean up:** fix everything, run `start-check.sh demo http://localhost:8099`, then disable and remove the unit.

---

## 12. Key Takeaways

- A failed start always stops at one step; find the step before you restart anything.
- In systemctl status, read the Result, the exit status and the duration.
- Codes from 200 up such as 203/EXEC mean systemd setup failed; 1/FAILURE means the app exited.
- journalctl -u with -b shows the lines before the failure, where the real cause usually is.
- Run daemon-reload after every unit edit, and test by hand as the service user.
- Active is not healthy; finish every fix with a real health check.
- Next up is **Log Analysis for Debugging**, which shows how to search, filter and line up logs from several sources to find the cause of an incident fast.
