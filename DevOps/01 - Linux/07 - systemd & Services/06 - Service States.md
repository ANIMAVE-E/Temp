# Service States

*Linux › systemd & Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-service-states

Ishita was the only SRE at an edtech company in Pune. Every few minutes, a cron job on each server ran a tiny health check that the team had written two years earlier: `systemctl status refund-worker | grep -qi active`. If grep found the word, the check passed. For two years nobody thought about it.

One night the database password was rotated at 3:00 AM. At 3:12 AM `refund-worker` failed to connect, crashed five times in quick succession and then stopped for good. The health check stayed green. By 9:30 AM, 3,400 refunds were stuck, the support team had 600 angry tickets, and a parent had posted screenshots on social media. When Ishita finally ran the check by hand, the problem was obvious. The status line said `Active: failed`, and the case insensitive grep had happily matched the label *Active:* at the start of that line, a label systemctl prints for every unit in every state.

The fix was not a bigger monitoring tool. It was understanding what systemd means by a service state.

![Map of this topic. A black header node reads Service States and points into a dashed box of six parts. Four kinds of state: load, active, sub and file. Reading systemctl status, every line explained. The life cycle, inactive to active to failed. Restart loops, auto-restart and start limit. Checks for scripts, is-active and show. Interview questions, what they really ask.](../images/linux-service-states/1796021413148-312073991.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Service State Is

> 💡 **In one line**
> 
> A service state is systemd's answer to "what is this unit doing right now", reported as a high level active state such as active, inactive or failed, plus a more detailed sub state such as running, exited, dead or auto-restart.

systemd tracks every unit it knows about. For each one it records whether the unit file loaded, whether the unit is running, how exactly it is running, and whether it starts at boot. These are four separate things, and most confusion comes from mixing them up.

---

## 2. The Four Kinds of State

| State | Question it answers | Common values |
|---|---|---|
| Load state | Did systemd read the unit file? | loaded, not-found, bad-setting, masked |
| Active state | Is it running, at a high level? | active, inactive, failed, activating, deactivating, reloading |
| Sub state | How exactly, for this unit type? | running, exited, dead, failed, auto-restart, waiting |
| Unit file state | Will it start at boot? | enabled, disabled, static, masked, indirect |

The active state is the same for every unit type. The sub state depends on the type: a service can be *running* or *exited*, while a timer shows *waiting* and a mount shows *mounted*. The unit file state is about boot, not about now. A service can be **enabled but failed**, or **disabled but active**, and both happen in real life.

---

## 3. Reading systemctl status Line by Line

This is the output Ishita should have been reading. It is from an Ubuntu 24.04 server with systemd 255; your paths and times will differ.

```bash
systemctl status refund-worker --no-pager
```

```plaintext
× refund-worker.service - Refund Worker
     Loaded: loaded (/etc/systemd/system/refund-worker.service; enabled; preset: enabled)
     Active: failed (Result: start-limit-hit) since Mon 2026-11-30 03:12:48 IST; 6h ago
    Process: 18422 ExecStart=/usr/bin/python3 /opt/refund-worker/worker.py (code=exited, status=1/FAILURE)
   Main PID: 18422 (code=exited, status=1/FAILURE)
        CPU: 1.204s

Nov 30 03:12:48 app-2 systemd[1]: refund-worker.service: Start request repeated too quickly.
Nov 30 03:12:48 app-2 systemd[1]: refund-worker.service: Failed with result 'start-limit-hit'.
Nov 30 03:12:48 app-2 systemd[1]: Failed to start refund-worker.service - Refund Worker.
```

- **The symbol:** `●` for active, `○` for inactive, `×` for failed. Colour terminals add green or red.
- **Loaded:** the load state, the unit file path, the unit file state (enabled) and the vendor preset.
- **Active:** the active state, then the sub state or result in brackets, and since when.
- **Process and Main PID:** how the main process ended. `status=1/FAILURE` is the exit code; `status=9/KILL` means a signal killed it.
- **Log lines:** the last 10 journal lines for the unit, the same ones journalctl shows.

Here is how the Active line looks in other common situations.

```plaintext
Active: active (running) since Mon 2026-11-30 09:41:10 IST; 3min ago
Active: active (exited) since Mon 2026-11-30 06:00:02 IST; 3h 44min ago
Active: inactive (dead)
Active: activating (auto-restart) (Result: exit-code) since Mon 2026-11-30 09:44:51 IST; 4s ago
Active: failed (Result: exit-code) since Mon 2026-11-30 03:12:48 IST; 6h ago
```

*Five Active lines from different services on the same kind of server.*

> **Note**
> 
> active (exited) is not a problem. It is normal for a Type=oneshot unit with RemainAfterExit=yes, such as a script that applies firewall rules at boot and then finishes.

---

## 4. The Life Cycle of a Service

![State diagram from top to bottom. inactive, not running with no error, goes to activating, where the start command is running. activating goes either to active, highlighted in yellow, which covers running, exited or waiting, or to failed, in black, when the start or the process crashed. active goes to deactivating, where the stop command is running, and deactivating returns to inactive. active can also go straight to failed if the process crashes. A dotted arrow labelled reset-failed leads from failed back to inactive.](../images/linux-service-states/1796021413854-741882944.png)

*Every service moves between these states. failed is sticky until something starts it or clears it.*

- **inactive (dead):** the clean resting state. It was stopped or never started.
- **activating (start):** systemd has launched it but it is not ready yet. A `Type=notify` service stays here until it reports ready.
- **active (running):** the main process is alive. This is what you want for long running daemons.
- **deactivating (stop):** a stop is in progress, waiting for the process to exit.
- **failed:** the start failed, the process exited with an error, it was killed by a signal, or it timed out. The Result field says which: `exit-code`, `signal`, `timeout`, `oom-kill`, `core-dump` or `start-limit-hit`.

A failed unit stays failed. It does not quietly go back to inactive, which is good for monitoring. `systemctl reset-failed refund-worker` clears it, and a new start also moves it on.

---

## 5. Restart Loops and the Start Limit

Most production services restart themselves. That is controlled in the unit file.

```plaintext
[Unit]
Description=Refund Worker
StartLimitIntervalSec=300
StartLimitBurst=5

[Service]
Type=simple
User=refunds
ExecStart=/usr/bin/python3 /opt/refund-worker/worker.py
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
```

*/etc/systemd/system/refund-worker.service. The start limit lives in [Unit], the restart policy in [Service].*

![Restart loop in two rows. First row, left to right: the main process exits with status=1/FAILURE. Restart= allows it, for example on-failure or always, highlighted in yellow. The unit goes to activating (auto-restart) and waits RestartSec. Second row: too many starts, meaning StartLimitBurst was reached within the interval, highlighted in yellow, leading to failed with Result: start-limit-hit, in black.](../images/linux-service-states/1796021414483-189629406.png)

*How a crash becomes a restart, and how too many restarts become a permanent failure.*

Between attempts the unit shows `activating (auto-restart)`. With the settings above, five starts inside 300 seconds trip the limit and the unit becomes `failed` with `start-limit-hit`. Ishita's old unit file had no start limit lines and no RestartSec, so the defaults applied: 5 starts in 10 seconds with only 100 ms between tries. That is exactly what happened that night: five crashes inside a second after the password change, then a hard stop. The file above is the fixed version.

A unit that hit the start limit refuses a manual start too, until you clear it.

```bash
sudo systemctl reset-failed refund-worker
sudo systemctl start refund-worker
systemctl show refund-worker -p NRestarts --value
```

*`NRestarts` counts automatic restarts since the unit was last started by hand.*

```plaintext
0
```

---

## 6. Checking States from Scripts

Never grep the human output. Use the commands built for scripts.

| Command | Prints | Exit code |
|---|---|---|
| systemctl is-active nginx | active, inactive, failed, activating | 0 only when the unit is active |
| systemctl is-failed nginx | failed or the current state | 0 only when the unit is failed |
| systemctl is-enabled nginx | enabled, disabled, static, masked | 0 for enabled, static and a few similar states |
| systemctl show nginx -p ActiveState --value | One raw property value | 0 if the command ran |
| systemctl --failed | A table of every failed unit | 0 if the command ran |

```bash
systemctl is-active --quiet refund-worker || echo "refund-worker is down"
systemctl show refund-worker -p ActiveState -p SubState -p Result -p NRestarts
```

*`--quiet` prints nothing and lets the exit code speak. `show` prints key=value pairs, in systemd's own order.*

```plaintext
refund-worker is down
Result=start-limit-hit
NRestarts=4
ActiveState=failed
SubState=failed
```

```bash
systemctl --failed --no-pager --no-legend
```

```plaintext
● refund-worker.service loaded failed failed Refund Worker
```

---

## 7. Ishita's Fix, Done Properly

Ishita replaced the grep with a check that asks systemd directly and also catches services that are up but flapping.

```bash
#!/usr/bin/env bash
set -uo pipefail

units=(refund-worker.service email-sender.service nginx.service)
bad=0

for unit in "${units[@]}"; do
  state="$(systemctl show -p ActiveState --value "$unit")"
  sub="$(systemctl show -p SubState --value "$unit")"
  restarts="$(systemctl show -p NRestarts --value "$unit")"
  if [[ "$state" != "active" ]]; then
    echo "CRITICAL ${unit} is ${state} (${sub})"
    bad=1
  elif (( restarts > 3 )); then
    echo "WARNING ${unit} is active but restarted ${restarts} times"
  else
    echo "OK ${unit} is ${state} (${sub})"
  fi
done

exit "$bad"
```

*check-units.sh. It passes shellcheck and exits 1 when any unit is not active.*

```plaintext
CRITICAL refund-worker.service is failed (failed)
OK email-sender.service is active (running)
OK nginx.service is active (running)
```

1. **Ask the right question:** compare ActiveState to the exact word `active`, never a substring.
2. **Catch flapping:** alert when NRestarts climbs, even if the unit is active right now.
3. **Slow the loop:** set RestartSec and a start limit that fits the service, so a short outage does not burn all retries in seconds.
4. **Read the reason:** the Result field and `journalctl -u` say why it failed.
5. **Fix, then clear:** correct the cause, run `reset-failed` and `start`, and watch it reach active (running).

> 💡 **What changed**
> 
> The worker could still fail. The difference was that the next failure, during a planned password rotation a month later, raised a CRITICAL alert in under a minute, and Ishita updated the secret and restarted the worker before a single refund was delayed.

---

## 8. Common Myths

**✅ Pros**

- Reality: enabled only means it starts at boot; check is-active for now.
- Reality: active (exited) is the healthy end state of a oneshot unit.
- Reality: systemd gives up after the start limit and leaves the unit failed.
- Reality: reset-failed only clears the record; it fixes nothing.

**❌ Cons**

- Myth: an enabled service is always running.
- Myth: exited always means the service crashed.
- Myth: Restart=always means the service can never stay down.
- Myth: reset-failed repairs a broken service.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Grepping status output for active | inactive and the Active label also match | Use is-active --quiet or show ActiveState --value |
| Treating enabled as running | A failed but enabled service looks fine | Check the active state, not the unit file state |
| Running reset-failed in a cron job | Real failures vanish from systemctl --failed | Alert on failed, then clear it by hand after a fix |
| No RestartSec on a flaky dependency | Five retries in one second, then start-limit-hit | Set RestartSec and a sensible start limit |
| Ignoring the Result field | You guess at the cause | Read Result and journalctl -u before restarting |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between active and enabled? | Active is now, enabled is boot; they are independent |
| What does active (exited) mean? | A oneshot unit finished and RemainAfterExit keeps it active |
| A service shows start-limit-hit. What happened? | Too many starts in StartLimitIntervalSec; reset-failed after fixing the cause |
| How do you check a service in a script? | is-active --quiet exit code or show -p ActiveState --value |
| How do you list everything that failed? | systemctl --failed, then journalctl -u per unit |

#### A weak answer and a strong one

> A service can be running or stopped, and I check it with systemctl status.

> systemd tracks a load state, an active state, a sub state and a unit file state. Active can be active, inactive, failed, activating or deactivating, and the sub state adds detail like running, exited or auto-restart. Enabled is only about boot. In scripts I use is-active --quiet or show ActiveState, never grep. We once missed a failed worker for six hours because a grep for active matched the failed line, so now we alert on ActiveState and on rising NRestarts.

The strong answer separates the kinds of state, names real values and ends with a lesson from production.

---

## 11. Try This Today

On any Ubuntu VM, WSL or free tier EC2 instance, watch a service move through every state in about 15 minutes.

- **Make a service that fails:** run `sudo systemd-run --unit=flaky -p Restart=on-failure -p RestartSec=1 bash -c 'exit 1'`.
- **Watch it loop:** straight away run `watch -n 0.5 systemctl is-active flaky` and see it flip between activating and failed within about five seconds. Press Ctrl+C to leave watch.
- **See it give up:** `systemctl status flaky` now shows failed with start-limit-hit. Confirm with `systemctl --failed`.
- **Read the numbers:** `systemctl show flaky -p ActiveState -p SubState -p Result -p NRestarts`.
- **Clean up:** `sudo systemctl reset-failed flaky`, then `systemctl status flaky` says the unit could not be found, because it was transient.

---

## 12. Key Takeaways

- systemd tracks four separate things: load state, active state, sub state and unit file state.
- Active states are active, inactive, failed, activating, deactivating and reloading; sub states add the detail.
- Enabled means it starts at boot. It says nothing about whether the service is running now.
- Restart loops show activating (auto-restart) and end in failed with start-limit-hit when the limit is reached.
- In scripts use is-active --quiet or show --value, never grep on status output.
- Next up is **Targets (Runlevels)**, which explains how systemd groups units into boot goals like multi-user.target and graphical.target.
