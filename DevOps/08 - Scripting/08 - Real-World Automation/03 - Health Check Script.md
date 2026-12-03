# Health Check Script

*Scripting › Real-World Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-health-check-script

A health check script genuinely verifies a service is actually alive checking multiple signals together with its exit code genuinely driving an automated alert.

This topic covers health check scripts specifically a genuinely distinct real automation task verifying a service's current actual live status.

It directly reuses exit codes covered in dedicated depth in an earlier module since a health check's real final result actually drives a further automated decision.

The next topic deployment script covers a genuinely distinct real automation task actually rolling out a new version rather than just checking one.

---

## 1. What is It?

A health check script genuinely verifies a service is actually alive checking multiple signals together.

- A genuine real script that actually verifies whether a service is currently really alive and functioning correctly
- Checks several real distinct signals together an HTTP status a running process and an actual available disk space

![A health check script genuinely actually verifies whether a real service is currently actually alive and functioning](../images/scripting-health-check-script/1785688804291-441914148.png)

*The core defining purpose this entire topic is actually built around*

---

## 2. Why Do We Need It?

A genuine real system needs an automated actual way to detect a failed or a degraded service before a real human user actually notices.

- Enables a genuine automated real way to detect a failed or degraded service before a real human user notices
- Directly reuses exit codes covered in dedicated depth in an earlier module driving a further automated decision

---

## 3. Real-World Use Case

A monitoring system genuinely runs a health check script every minute alerting the team the moment it actually reports a real unhealthy state.

```bash
#!/bin/bash
set -euo pipefail
STATUS=$(curl -s -o /dev/null -w "%{http_code}" https://example.com/health)
if [ "$STATUS" -ne 200 ]; then
  echo "Unhealthy: HTTP $STATUS" >&2
  exit 1
fi
echo "Healthy"
```

---

## 4. How It Works

![An HTTP status a running process and disk space genuinely actually combine into one single unified real verdict](../images/scripting-health-check-script/1785688805797-731589611.png)

*The essential comprehensive approach this specific script actually relies on*

1. A script genuinely actually checks several distinct real signals an HTTP endpoint a process or an available resource
2. It genuinely actually combines these real individual results into one single overall actual health verdict
3. It genuinely actually exits with a real meaningful code directly reusing exit codes covered in an earlier module

---

## 5. Syntax

![A health check's exit code genuinely actually drives a real automated alert closing the loop from a check to real action](../images/scripting-health-check-script/1785688807242-12723301.png)

*The essential practical valuable outcome this specific script actually enables directly*

```bash
#!/bin/bash
set -euo pipefail
check_http() { curl -sf https://example.com/health > /dev/null; }
check_process() { pgrep -f "myapp" > /dev/null; }
check_disk() { [ "$(df / | tail -1 | awk '{print $5}' | tr -d '%')" -lt 90 ]; }

if check_http && check_process && check_disk; then
  echo "Healthy"
else
  echo "Unhealthy" >&2
  exit 1
fi
```

- This genuine script directly reuses functions awk and logical operators each covered in an earlier module
- This directly reuses security alerts covered in dedicated depth in the Security category earlier in this course

---

## 6. Hands-On Example

- Write a genuine simple health check script testing one real meaningful signal relevant to your own work
- Add a genuine second check combining both results using a logical AND following the pattern shown here
- Test this genuine script against both a healthy and a deliberately real unhealthy scenario confirming each result

```bash
$ curl -sf https://example.com/health && echo "Healthy" || echo "Unhealthy"
```

---

## 7. Output and its Explanation

```text
Healthy
```

- This genuine output confirms curl -sf actually successfully reached the endpoint returning a real successful status
- A genuinely real failed connection here would instead actually print "Unhealthy" through the second or branch

---

## 8. Production Example

Production organizations commonly run a genuine health check every few seconds directly feeding a real automated load balancer's routing decision.

```text
# load balancer health check: runs every 5 seconds,
# genuinely, actually removing an unhealthy instance from real, active rotation
```

This directly reuses health checks covered in dedicated depth in the SRE category earlier in this course.

---

## 9. Best Practices

- Check a genuine real meaningful signal not merely whether a process exists but whether it actually responds correctly
- Combine several genuine distinct signals avoiding a false real healthy verdict from a single shallow check
- Keep a genuine health check fast avoiding a slow real check that could itself actually delay a critical decision

---

## 10. Common Mistakes

- Checking only whether a genuine process exists missing a real hung or an unresponsive but still running instance
- Writing a genuinely slow health check itself actually delaying a critical real automated routing decision

| Mistake | Consequence |
|---|---|
| Only process existence checked not real responsiveness | A genuine hung unresponsive instance is falsely reported as healthy |
| Health check itself runs too slowly | Delays a genuine real critical automated decision unnecessarily |

---

## 11. Security Performance & Cost Optimization

A genuine fast accurate health check directly enables a real automated system to react quickly to an actual real failure.

---

## 12. Limitations

A health check genuinely actually verifies a moment in time it cannot by itself predict a genuine future imminent but not-yet-occurred failure.

Running a genuinely very frequent health check against a slow endpoint can itself add real noticeable load over time.

---

## 13. Debugging & Troubleshooting

![A down service being reported healthy reveals the health check tested the wrong signal too shallow a check](../images/scripting-health-check-script/1785688808693-442814086.png)

*The correct direct diagnosis for this serious entirely preventable real false positive*

| Symptom | Fix |
|---|---|
| An actually real down service was genuinely reported healthy | the check was too shallow test a real meaningful signal instead |
| A health check genuinely actually itself times out or hangs | add an explicit timeout directly reusing curl flags covered later |

---

## 14. Key Takeaways

- A health check script genuinely actually verifies whether a service is currently really alive
- It checks several distinct real signals together forming one combined overall verdict
- Its genuine final exit code directly reuses exit codes driving a further automated decision
- A down service reported healthy reveals the check tested the wrong too shallow real signal
