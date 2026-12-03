# Log Levels

*Monitoring & Logging › Logging Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-log-levels

Jiya was a platform engineer at a logistics startup in Gurugram that tracked parcels for about 9,000 delivery drivers. In the same week, two things went wrong. On Tuesday a developer turned on DEBUG logging for the tracking service to chase a bug, fixed the bug, and forgot to turn it off. Daily log volume in Amazon CloudWatch Logs jumped from 18 GB to 640 GB, and by Monday the extra ingestion had added about ₹1.9 lakh to the AWS bill.

On Thursday the opposite happened. The SMS provider started failing, and 2,300 drivers did not get their delivery OTPs for 50 minutes. The service did log every failure, but as `INFO: could not send SMS`. The alert watched for ERROR lines, so it stayed quiet while customers waited at their doors. Too much logging on one day, the wrong level on another. This lesson is about getting levels right, and it follows how Jiya fixed both problems.

![Map of this topic. In the centre is Log Levels. Around it are six parts: the levels, from debug to fatal. The threshold, what gets dropped. Picking a level, a simple decision. Per environment, LOG_LEVEL and runtime changes. Alerts and cost, errors, GB and rupees. And interview questions, what they really ask.](../images/monitoring-logging-log-levels/1796025981793-810233290.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Levels Are

> 💡 **In one line**
> 
> A log level is a severity label on every log line, such as DEBUG, INFO, WARN or ERROR, that lets the application drop unimportant lines before writing them and lets people and alerts find the important ones fast.

Every logging library lets you attach a level to a message, and every library has a configured **threshold**. Messages at or above the threshold are written. Messages below it are thrown away inside the process, before they cost CPU, disk or money.

So a level does two jobs. It controls *volume*, through the threshold, and it carries *meaning*, because dashboards, alerts and humans filter on it. Jiya's Tuesday problem was a volume problem. Thursday was a meaning problem.

---

## 2. The Standard Levels and When to Use Each

| Level | Meaning | Example | On in production? |
|---|---|---|---|
| TRACE | Step by step internals | entering calculateRoute() with 14 stops | No |
| DEBUG | Detail for developers while diagnosing | cache lookup for SHP-4411 took 3 ms | No, only briefly while debugging |
| INFO | Normal, expected business events | shipment SHP-4411 marked out for delivery | Yes |
| WARN | Unexpected but handled, may need attention | SMS provider slow, retry 1 of 3 | Yes |
| ERROR | An operation failed and a user or job was affected | SMS for SHP-4411 failed after 3 retries | Yes, alert on the rate |
| FATAL or CRITICAL | The app cannot continue | database pool exhausted, rejecting requests | Yes, page someone |

A good test for INFO: if you read only the INFO lines for one order, you should be able to tell its story. A good test for ERROR: someone should care that this happened, even if they do not need to act this minute.

---

## 3. How the Threshold Works

![How a log level threshold works. The configured threshold, LOG_LEVEL=info, in black, feeds a level check that asks whether the call is at or above info, in yellow. The code calls the logger with debug, info, warn or error, which also goes to the level check. If yes, the line is formatted and written to stdout, then shipped, and finally stored and billed, where you pay per GB, in yellow. If no, it is dropped early at almost no cost, in grey.](../images/monitoring-logging-log-levels/1796025982636-738777455.png)

*Lines below the threshold never leave the process. That is why the threshold controls cost.*

This small Python program logs one line at each level and reads its threshold from the `LOG_LEVEL` environment variable, which is how most containerised apps are configured.

```python
import logging
import os

logging.basicConfig(
    level=os.environ.get("LOG_LEVEL", "INFO").upper(),
    format="%(asctime)s %(levelname)-8s %(name)s %(message)s",
)
log = logging.getLogger("tracking")

log.debug("cache lookup for shipment SHP-4411 took 3 ms")
log.info("shipment SHP-4411 marked out for delivery")
log.warning("SMS provider slow, retry 1 of 3 for SHP-4411")
log.error("SMS for SHP-4411 failed after 3 retries")
log.critical("database connection pool exhausted, rejecting requests")
```

*levels.py*

```bash
LOG_LEVEL=warning python3 levels.py
```

With Python 3.12 the output is below. DEBUG and INFO were dropped; your timestamps will differ.

```plaintext
2026-11-30 13:34:26,279 WARNING  tracking SMS provider slow, retry 1 of 3 for SHP-4411
2026-11-30 13:34:26,279 ERROR    tracking SMS for SHP-4411 failed after 3 retries
2026-11-30 13:34:26,279 CRITICAL tracking database connection pool exhausted, rejecting requests
```

Run it with `LOG_LEVEL=debug` and all five lines appear. Run it with no variable and you get four, starting at INFO.

> **Note**
> 
> Levels are ordered numbers under the hood. In Python, DEBUG is 10, INFO 20, WARNING 30, ERROR 40 and CRITICAL 50. Setting the threshold to 30 means "write 30 and above".

---

## 4. Same Levels, Different Names

Each ecosystem spells the levels slightly differently. When logs from many services meet in one store, map them to one set of names.

| Meaning | Python | Java (SLF4J, Logback) | Go log/slog | syslog (RFC 5424) | OpenTelemetry SeverityNumber |
|---|---|---|---|---|---|
| Trace | none built in | TRACE | none built in | none | 1 to 4 |
| Debug | DEBUG (10) | DEBUG | Debug (-4) | 7 debug | 5 to 8 |
| Info | INFO (20) | INFO | Info (0) | 6 info, 5 notice | 9 to 12 |
| Warning | WARNING (30) | WARN | Warn (4) | 4 warning | 13 to 16 |
| Error | ERROR (40) | ERROR | Error (8) | 3 err | 17 to 20 |
| Fatal | CRITICAL (50) | none in SLF4J; FATAL in Log4j 2 | none built in | 2 crit, 1 alert, 0 emerg | 21 to 24 |

#### Levels on a Linux server: journalctl

systemd's journal stores a syslog priority with every entry, so you can filter by it. `-p err` means err and everything more severe.

```bash
journalctl -p err -b --no-pager | tail -1
journalctl -u tracking -p warning --since "1 hour ago"
```

*First: the latest error or worse since boot. Second: warnings and worse for one service in the last hour.*

On an Ubuntu 24.04 server where the kernel killed a Java process for using too much memory, the first command shows a line like this; your details will differ:

```plaintext
Nov 30 02:14:51 ip-10-0-3-21 kernel: Out of memory: Killed process 2213 (java) total-vm:6123456kB, anon-rss:3912044kB, file-rss:0kB, shmem-rss:0kB, UID:1001 pgtables:8544kB oom_score_adj:0
```

> **Note**
> 
> A service that prints the word ERROR to stdout under systemd is still stored at priority info by default, because the journal does not read your text. Either log in JSON with a level field and filter on that, or prefix each line with the priority number in angle brackets, for example 3 for err, which systemd reads by default.

---

## 5. Picking the Right Level

Most level mistakes come from not having a rule. Jiya wrote this decision on the team wiki.

![Decision flow for picking a log level, top to bottom. Something happened, in black. First question: can the app keep running? If no, use FATAL or CRITICAL and page a human, in black. If yes, ask did an operation fail? If yes, use ERROR, count it and alert on the rate. If no, ask was it unexpected but handled? If yes, use WARN for retries, fallbacks and slowness. If no, ask is it a business milestone? If yes, use INFO, for example order placed or job done. If no, use DEBUG, which is off in production, in grey. The question nodes are yellow.](../images/monitoring-logging-log-levels/1796025983288-444877387.png)

*Answer two or three questions and the level picks itself.*

- **A retry that succeeds:** WARN on the retry, nothing more. If all retries fail, one ERROR.
- **Bad input from a user:** usually INFO or WARN, not ERROR. The system did its job by rejecting it; an alert would just be noise.
- **Log once, at the edge:** if a function returns an error to its caller, let the caller decide. Logging the same failure at every layer turns one failure into five ERROR lines.

---

## 6. Setting Levels per Environment and at Runtime

Levels should come from configuration, never from code changes. A common split is DEBUG on laptops, INFO in staging and production, and WARN for noisy third party libraries.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: tracking-config
  namespace: logistics
data:
  LOG_LEVEL: "info"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking
  namespace: logistics
spec:
  replicas: 3
  selector:
    matchLabels:
      app: tracking
  template:
    metadata:
      labels:
        app: tracking
    spec:
      containers:
        - name: tracking
          image: registry.example.com/tracking:2.4.1
          envFrom:
            - configMapRef:
                name: tracking-config
```

*The level lives in a ConfigMap. Changing it needs a rollout restart, because environment variables are read at start up.*

Java services built with Spring Boot set levels per package, which keeps noisy libraries quiet while your own code stays at INFO:

```yaml
logging:
  level:
    root: WARN
    com.example.tracking: INFO
    org.hibernate.SQL: WARN
management:
  endpoints:
    web:
      exposure:
        include: health,loggers
```

*application.yaml. Exposing the loggers endpoint allows level changes at runtime.*

#### Changing a level without a restart

```bash
curl -s http://localhost:8080/actuator/loggers/com.example.tracking
curl -s -X POST http://localhost:8080/actuator/loggers/com.example.tracking \
  -H 'Content-Type: application/json' \
  -d '{"configuredLevel":"DEBUG"}'
curl -s -X POST http://localhost:8080/actuator/loggers/com.example.tracking \
  -H 'Content-Type: application/json' \
  -d '{"configuredLevel":null}'
```

*Read the current level, switch one package to DEBUG, then reset it so it falls back to application.yaml.*

```plaintext
{"configuredLevel":"INFO","effectiveLevel":"INFO"}
```

The first command prints the JSON above. The POST calls return HTTP 204 with an empty body. The change applies only to the pod you called and is lost on restart, which is exactly what you want for a short debugging session. Keep the actuator port private, because anyone who can reach it can flood your logs.

---

## 7. Levels, Alerts and Cost

Once every service uses levels consistently, the level field becomes one of the most useful things to query. In Grafana Loki, with JSON logs:

```plaintext
sum by (level) (count_over_time({app="tracking"} | json [5m]))

sum(rate({app="tracking"} | json | level="error" [5m])) > 0.5
```

*First: lines per level over 5 minutes, good for a dashboard panel. Second: an alert condition for more than one error every two seconds.*

- **Alert on rates, not single lines:** one ERROR is a data point. A jump from 0.1 to 5 per second is an incident.
- **Watch the level mix:** if DEBUG suddenly appears in production, or INFO volume doubles after a release, something changed. A panel by level shows it in seconds.
- **Cost scales with the threshold:** CloudWatch Logs, Datadog and most SaaS tools bill per GB ingested. Jiya's DEBUG mistake was 35 times the normal volume.
- **Sample noisy lines:** for very high volume INFO lines, such as health checks, log 1 in 100 or skip them entirely.

---

## 8. Jiya's Fix

1. **Write the rule:** the decision flow above went on the wiki, with three examples per level from the team's own code.
2. **Fix the SMS bug:** a final failure after all retries now logs at ERROR with a shipment_id field; each retry logs at WARN.
3. **Move levels to config:** every service reads `LOG_LEVEL` from a ConfigMap; production is info everywhere.
4. **Make debugging temporary:** developers use the actuator endpoint on one pod instead of redeploying with DEBUG.
5. **Guard the budget:** a Grafana panel shows lines per level per service, and an alert fires if DEBUG lines appear in production for more than 15 minutes.
6. **Alert on meaning:** an error rate alert per service replaced the old alert that matched the word ERROR in text.

> 💡 **What changed**
> 
> Three weeks later the SMS provider failed again. This time the ERROR rate for the notification service went from zero to 4 per second, the alert fired within two minutes, and traffic moved to the backup provider before most drivers noticed. Log volume stayed at about 18 GB a day, because nobody needed DEBUG in production to understand the problem.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: good INFO and ERROR lines with fields solve most incidents without DEBUG.
- Reality: a handled, expected failure is WARN or INFO; ERROR should mean someone cares.
- Reality: lines below the threshold are cheap, so DEBUG calls can stay in the code.
- Reality: levels only work if every team follows the same rules.

**❌ Cons**

- Myth: keep DEBUG on in production just in case.
- Myth: every exception should be logged as ERROR.
- Myth: DEBUG statements slow the app down even when they are turned off.
- Myth: each team can choose levels however they like.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving DEBUG on after a fix | Log volume and bills explode | Change levels at runtime and reset them |
| Logging real failures as INFO | Alerts never fire | Final failures are ERROR |
| Logging the same error at every layer | One failure looks like five | Log once where it is handled |
| User mistakes logged as ERROR | Error alerts become noise and get ignored | Use INFO or WARN for rejected input |
| Hard coding the level in code | A redeploy just to see more detail | Read it from LOG_LEVEL or config |
| Building expensive strings for DEBUG | CPU wasted even when DEBUG is off | Use lazy formatting, log.debug("x %s", value) |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are log levels for? | Volume control through a threshold and meaning for alerts and search |
| WARN vs ERROR? | WARN is handled and unexpected; ERROR means an operation failed |
| Should production run at DEBUG? | No; INFO by default, DEBUG briefly and per component |
| How do you change a level without a redeploy? | Runtime endpoints such as Spring Boot Actuator, or config reload |
| How do levels connect to alerting? | Alert on error rate per service, not on single lines or text matches |

#### A weak answer and a strong one

> There are levels like info, warning and error. We use error for errors and info for everything else.

> Levels do two jobs: the threshold drops lines before they cost anything, and the label tells alerts and people what matters. I keep production at INFO, use WARN for handled surprises like retries and ERROR only when an operation finally fails. Levels come from config, and for debugging I raise one package to DEBUG on one pod through the actuator, then reset it. At my last company that stopped a ₹1.9 lakh logging bill and fixed an alert that missed failed OTP messages.

---

## 11. Try This Today

About 15 minutes, free, on any machine with Python 3.

- **Run the threshold:** save levels.py and run it with `LOG_LEVEL` set to debug, info, warning and error. Count the lines each time.
- **Check a server:** on any Linux machine or WSL, run `journalctl -p err -b` and `journalctl -p warning --since today` and see what is logged at each priority.
- **Audit your code:** search a project for `log.error` or `logger.error` and decide whether each one really means an operation failed.
- **Go further:** in Grafana Cloud's free tier, build a panel with the lines per level query from this lesson.

---

## 12. Key Takeaways

- A level is a severity label plus a threshold; lines below the threshold are dropped before they cost anything.
- INFO tells the normal story, WARN marks handled surprises, ERROR means an operation failed, FATAL means the app cannot continue.
- Production runs at INFO; turn on DEBUG briefly, for one component, and reset it.
- Read levels from config such as LOG_LEVEL, and alert on error rates rather than single lines.
- Map Python, Java, Go, syslog and OpenTelemetry names to one level field when logs meet in one store.
- Next up is **Log Rotation**, which shows how to keep log files on servers from filling the disk, even when the levels are set right.
