# syslog

*Linux › Logging & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-syslog

Atharv was the only DevOps engineer at a food ordering startup in Chennai. The payment callback service ran on eight EC2 instances in an Auto Scaling group behind a load balancer. On a Friday at 8:30 PM, right in the dinner rush, the payment gateway started sending callbacks that the service rejected. Orders were paid but never confirmed, and support tickets climbed past 600.

By the time Atharv logged in at 9:05 PM, the Auto Scaling group had marked three instances unhealthy and terminated them. Their disks, and every log line on them, were gone. The remaining five instances had only joined after 8:50 PM, so they had never seen the first errors. It took two days and a call with the gateway's support team to learn that a rotated signing key had caused the failures. The evidence had existed for 35 minutes and then disappeared with the servers. Atharv decided that logs would never again live only on the machine that wrote them.

![Map of this topic. A black header node reads syslog and points to a dashed box with six parts. Top row: what syslog is, the protocol, daemon and files, in yellow. Facility and severity, who sent it and how bad. Inside one server, from /dev/log to rsyslog. Bottom row: rules and testing with selectors and logger, in yellow. Central log server, forward over TCP. Interview questions, what they really ask, in grey.](../images/linux-syslog/1796023121091-522967195.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What syslog Actually Is

> 💡 **In one line**
> 
> syslog is the standard way Unix and Linux systems label, route and store log messages: a message format with a facility and a severity, a daemon such as rsyslog that applies routing rules, and a network protocol for sending those messages to another server.

The word gets used for three related things, and it helps to keep them apart.

- **The protocol:** a message format and transport, defined in RFC 5424, with the older BSD style described in RFC 3164. Routers, firewalls, storage boxes and Linux servers all speak it.
- **The daemon:** the program that receives messages and decides where they go. On almost every modern distribution that is **rsyslog**. syslog-ng is another option you may meet.
- **The file:** `/var/log/syslog` on Ubuntu, one of the files rsyslog writes. On RHEL the same kind of file is `/var/log/messages`.

In the last topic you saw what lands in `/var/log`. This topic is about the machinery that decides what goes where, and how to send it off the server.

---

## 2. Facility and Severity

Every syslog message carries two labels. The **facility** says what kind of program sent it. The **severity** says how serious it is.

| Facility | Code | Used by |
|---|---|---|
| kern | 0 | The Linux kernel |
| user | 1 | Ordinary programs, the default for logger |
| mail | 2 | Mail servers such as Postfix |
| daemon | 3 | System services without their own facility |
| auth, authpriv | 4, 10 | Logins, sudo, SSH |
| cron | 9 | cron and scheduled jobs |
| local0 to local7 | 16 to 23 | Free for your own apps and devices |

| Severity | Code | Meaning |
|---|---|---|
| emerg | 0 | System is unusable |
| alert | 1 | Act immediately |
| crit | 2 | Critical condition |
| err | 3 | Error |
| warning | 4 | Warning |
| notice | 5 | Normal but significant |
| info | 6 | Informational |
| debug | 7 | Debug detail |

On the wire the two are combined into one number called the priority: facility times 8 plus severity. Atharv's app logs with facility `local3` (code 19), so an error is 19 × 8 + 3 = 155. Here is a full RFC 5424 message as it travels between servers:

```plaintext
<155>1 2026-11-30T20:31:07.412+05:30 pay-api-3 payment-callback 4121 - - Signature check failed for order 88123
```

*Priority 155, protocol version 1, timestamp, host, app name, process ID, then two dashes for the empty message ID and structured data, and finally the message.*

---

## 3. How a Message Travels Inside One Server

On a systemd based server, a program never writes to `/var/log/syslog` itself. It hands the message to the system, and rsyslog decides where it ends up.

![Path of a syslog message inside one server, top to bottom. An app calls syslog() or runs logger. The message goes to the /dev/log socket, where journald listens. rsyslog, highlighted in yellow, gets the message from journald. Its rules, also yellow, match on facility.severity. From the rules the message goes to two black outcomes: a local file such as syslog, auth.log or messages, and a remote server over TCP 514 or TLS 6514.](../images/linux-syslog/1796023121976-600947705.png)

*journald owns the socket, and rsyslog applies the rules that write files or forward messages.*

- **/dev/log:** the local socket that the C library's `syslog()` call writes to. On systemd systems journald listens on it.
- **Input modules:** rsyslog gets those messages from journald. RHEL uses the `imjournal` module; Ubuntu uses `imuxsock`, which receives a copy that journald forwards to rsyslog's socket. Network input uses `imudp` or `imtcp`.
- **Rules and actions:** rsyslog checks each message against its rules and runs the matching actions: write a file with `omfile`, forward with `omfwd` and more.

---

## 4. Reading the rsyslog Rules

The main file is `/etc/rsyslog.conf`, and it includes every `*.conf` file in `/etc/rsyslog.d/`. Files there load in name order, which is why they start with numbers. This is the routing part of Ubuntu 24.04's `/etc/rsyslog.d/50-default.conf`:

```plaintext
auth,authpriv.*                 /var/log/auth.log
*.*;auth,authpriv.none          -/var/log/syslog
kern.*                          -/var/log/kern.log
mail.*                          -/var/log/mail.log
mail.err                        /var/log/mail.err
*.emerg                         :omusrmsg:*
```

*Each line is a selector on the left and an action on the right.*

And the matching part of `/etc/rsyslog.conf` on RHEL 9 and Rocky Linux 9:

```plaintext
*.info;mail.none;authpriv.none;cron.none                /var/log/messages
authpriv.*                                              /var/log/secure
mail.*                                                  -/var/log/maillog
cron.*                                                  /var/log/cron
*.emerg                                                 :omusrmsg:*
local7.*                                                /var/log/boot.log
```

| Selector | Matches |
|---|---|
| authpriv.* | Every authpriv message, any severity |
| *.info | Every facility at info or more severe |
| mail.err | mail at err, crit, alert or emerg |
| local3.=err | local3 at exactly err, nothing else |
| *.*;auth,authpriv.none | Everything except auth and authpriv |
| *.emerg with :omusrmsg:* | Emergencies are shown on every logged in terminal |

A severity in a selector means "this level and everything more severe". A dash before a file name is old syntax that asked rsyslog not to sync after every line. Current rsyslog does not sync by default, so the dash changes nothing today.

---

## 5. Testing Rules With logger

`logger` sends a message into syslog from the shell. It is the fastest way to check a rule, and it is handy inside scripts and cron jobs.

```bash
logger -p local3.err -t payment-callback "Signature check failed for order 88123"
sudo tail -n 1 /var/log/syslog
```

*`-p` sets facility.severity and `-t` sets the tag shown as the program name.*

```plaintext
2026-11-30T20:31:07.412904+05:30 pay-api-3 payment-callback: Signature check failed for order 88123
```

*From an Ubuntu 24.04 instance, which uses precise timestamps. RHEL shows the classic Nov 30 20:31:07 style.*

To give the app its own file, add a small rule and restart rsyslog. Always validate first, because a typo can stop rsyslog from logging anything.

```plaintext
local3.*    /var/log/payment-callback.log
& stop
```

*/etc/rsyslog.d/30-payment.conf: write local3 messages to their own file. `& stop` applies to the same selector and keeps them out of the main syslog file.*

```bash
sudo rsyslogd -N1
sudo systemctl restart rsyslog
```

*`-N1` checks the whole configuration without starting the daemon.*

```plaintext
rsyslogd: version 8.2312.0, config validation run (level 1), master config /etc/rsyslog.conf
rsyslogd: End of config validation run. Bye.
```

---

## 6. Sending Logs to a Central Server

This is the part that would have saved Atharv's Friday night. Every server forwards a copy of its logs to one log server, so nothing is lost when an instance dies.

![Central logging. Three app servers in a row, pay-api-1, pay-api-2 and pay-api-3, each forward with a queue. All three send to a central rsyslog server, highlighted in yellow, listening with imtcp on port 514. It writes one folder per host under /var/log/remote/host/. The final black node says logs survive even after scale in.](../images/linux-syslog/1796023123134-256730004.png)

*Every server ships its logs as they are written, so terminated instances leave their history behind.*

#### On each app server

```plaintext
*.* action(type="omfwd"
    target="logs.internal.example"
    port="514"
    protocol="tcp"
    action.resumeRetryCount="-1"
    queue.type="LinkedList"
    queue.filename="fwd_central"
    queue.maxDiskSpace="1g"
    queue.saveOnShutdown="on")
```

*/etc/rsyslog.d/60-forward.conf: forward everything over TCP. The disk assisted queue holds up to 1 GB if the log server is down and retries forever.*

You will also see the short legacy form `*.* @@logs.internal.example:514`. Two @ signs mean TCP and one means UDP. It works, but it has no queue, so messages can be dropped while the log server is unreachable.

#### On the central log server

```plaintext
module(load="imtcp")
input(type="imtcp" port="514" ruleset="remote")

template(name="PerHost" type="string"
         string="/var/log/remote/%HOSTNAME%/%PROGRAMNAME%.log")

ruleset(name="remote") {
    action(type="omfile" dynaFile="PerHost")
    stop
}
```

*/etc/rsyslog.d/10-remote.conf: listen on TCP 514 and write each host's messages to its own folder, one file per program. stop keeps remote lines out of the server's own syslog.*

```bash
sudo install -d -o syslog -g adm /var/log/remote
sudo rsyslogd -N1 && sudo systemctl restart rsyslog
sudo ss -tlnp | grep ':514'
```

*On Ubuntu rsyslog drops to the syslog user, so that user must own the folder. ss confirms rsyslogd is listening.*

Open TCP 514 in the log server's security group only from the VPC's CIDR range, never from the internet. Plain syslog is not encrypted, so for traffic that leaves a private network use TLS on port 6514 with the `rsyslog-gnutls` package.

| Transport | Port | Delivery | Use it for |
|---|---|---|---|
| UDP | 514 | Fire and forget, can drop silently | Old network devices that support nothing else |
| TCP | 514 by convention | Reliable while connected, add a queue for outages | Servers inside one private network |
| TLS | 6514 | Reliable and encrypted | Anything crossing an untrusted network |

> **Note**
> 
> Many teams send syslog onwards to Grafana Loki, Elasticsearch or a cloud service, often through agents like Fluent Bit or Vector. The idea is the same: logs leave the machine as they are written.

---

## 7. Atharv's Night, Replayed Properly

Atharv built the central server the following week and ran a drill: break callback signatures on one instance, then terminate it.

1. **Log with meaning:** the callback service logs through syslog with facility `local3`, so its lines are easy to route and filter.
2. **Build one log server:** a t3.small with a 100 GB volume runs the imtcp and per host template config.
3. **Forward from every instance:** the launch template installs `60-forward.conf`, so new instances forward from first boot.
4. **Test before trusting:** `logger -p local3.err` on an app server, then the line appears under `/var/log/remote/pay-api-3/` within a second.
5. **Terminate and check:** after the instance is gone, its folder still holds every line up to its last second.
6. **Keep it tidy:** logrotate on the log server keeps 30 days, and older logs go to S3.

```bash
sudo grep -h 'Signature check failed' /var/log/remote/pay-api-*/payment-callback.log | wc -l
```

*On the log server during the drill: one command counts failures across every app server, including terminated ones.*

```plaintext
214
```

> 💡 **What changed**
> 
> The app still logged the same lines. The difference was where those lines lived. Once every instance forwarded to a central server with a disk queue, an Auto Scaling group could replace servers as often as it liked without taking the evidence with it.

Two months later a gateway certificate change broke callbacks again. This time Atharv found the cause in 6 minutes from the log server and confirmed the delayed orders before most customers noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: syslog is a protocol and rsyslog is the daemon; /var/log/syslog is just one output file.
- Reality: UDP syslog can lose messages silently; use TCP with a queue for servers.
- Reality: plain syslog over TCP is not encrypted; use TLS on 6514 across untrusted networks.
- Reality: syslog is still how firewalls, routers and many appliances export logs.

**❌ Cons**

- Myth: syslog and /var/log/syslog mean the same thing.
- Myth: syslog over UDP is reliable enough for production servers.
- Myth: TCP syslog is secure because it is a proper connection.
- Myth: syslog is obsolete now that cloud logging exists.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting rsyslog without validating | A typo stops logging on that server | Run rsyslogd -N1 first |
| Forwarding without a queue | Logs are lost while the log server is down | Use omfwd with a disk assisted queue |
| Opening port 514 to the internet | Anyone can flood or fake your logs | Allow only the VPC range, use TLS outside it |
| Logging apps as user.info | App lines are mixed with everything else | Use a local0 to local7 facility and a rule |
| Forgetting & stop after a custom rule | Every line is written twice | Stop processing once the message is handled |

---

## 10. Interview Questions on This Topic

syslog questions test whether you understand logging as a system, not just as files.

| Question | What a strong answer includes |
|---|---|
| What is the difference between syslog and rsyslog? | Protocol and format versus the daemon that routes and stores messages |
| Explain facility and severity. | Source category and level 0 to 7; priority = facility × 8 + severity |
| How do you centralise logs from 50 servers? | omfwd over TCP with a disk queue, imtcp server, per host templates, TLS if needed |
| UDP or TCP for syslog? | UDP can drop silently, TCP is reliable, TLS on 6514 adds encryption |
| How do you test a logging rule? | logger with -p and -t, then check the destination file |

#### A weak answer and a strong one

> syslog is the log file in /var/log where Linux writes its errors.

> syslog is a protocol for log messages. Each message has a facility, like auth or local3, and a severity from emerg to debug, and rsyslog routes them using selectors like authpriv.* to files or other servers. In production I forward over TCP with a disk assisted queue to a central server, because I once lost all the logs of three instances an Auto Scaling group terminated during an incident.

The strong answer separates protocol, daemon and file, uses the right vocabulary and explains a design choice with a real failure.

---

## 11. Try This Today

You need two Linux machines: two free tier EC2 instances in the same VPC, or two Multipass VMs. It takes about 30 minutes.

- **Send a test line:** run `logger -p local3.warning -t lab "hello from syslog"` and find it in syslog or messages.
- **Add a rule:** route `local3.*` to `/var/log/lab.log`, validate with `sudo rsyslogd -N1` and restart.
- **Build a log server:** apply the imtcp and template config from section 6 on the second machine, opening TCP 514 only to the first machine's private IP.
- **Forward and verify:** add the omfwd rule on the first machine, send a logger line and find it under `/var/log/remote/` on the second.

---

## 12. Key Takeaways

- syslog is a message format and protocol, rsyslog is the daemon, and /var/log/syslog is one of its output files.
- Each message has a facility and a severity, and priority = facility × 8 + severity.
- rsyslog rules pair a selector like authpriv.* with an action like a file or a remote server.
- Test rules with logger and validate config with rsyslogd -N1 before restarting.
- Forward logs over TCP with a disk assisted queue, or TLS on 6514, so they survive the server that wrote them.
- Next up is **journalctl**, which shows how to query the systemd journal that sits underneath rsyslog on every modern server.
