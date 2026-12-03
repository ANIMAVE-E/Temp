# docker logs

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-logs

Tvisha was the only DevOps engineer at an edtech company in Hyderabad that ran online mock exams for engineering entrance aspirants. On a Sunday at 10:05 AM, five minutes into an exam with 12,000 students, the answer submit button started failing for about one student in five. The exam API ran as a Docker container called `exam-api` on a single 4 vCPU EC2 instance with a 40 GB disk.

Tvisha typed `docker logs exam-api` and pressed Enter. Eleven days of logs started pouring down the terminal, line after line of successful requests, and nothing useful appeared for nine minutes. Then a monitoring alert arrived on top of everything: the disk was 97% full. The container's own log file had quietly grown to 31 GB because nobody had ever set a size limit. Two problems, one command, and both of them came from not knowing how `docker logs` really works.

![Map of this topic. A black header node reads docker logs and points to six parts in two rows. Where logs come from, stdout and stderr. Log drivers, json-file, local and awslogs. The flags that matter, -f, --tail and --since. Rotation, stop logs filling disks. Searching logs, 2>&1 and grep. Interview questions, what they really ask.](../images/docker-docker-logs/1796022663653-781581352.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker logs Actually Shows

> 💡 **In one line**
> 
> `docker logs` prints what a container's main process wrote to standard output and standard error, as captured and stored by Docker's logging driver, so you can read it even after the container has stopped.

This is the part that surprises people. Docker does not look inside the container for log files. If your app writes only to `/app/logs/app.log` inside the container, `docker logs` shows nothing. It sees only the two standard streams that every program already has, stdout and stderr.

That is why well built images send their logs to those streams. The official nginx image, for example, links `/var/log/nginx/access.log` to `/dev/stdout` and `error.log` to `/dev/stderr`, so nginx keeps writing to its usual paths and Docker still captures everything.

Logs live as long as the container exists. A stopped container still has its logs. `docker rm` deletes the container and its log files together, so read or ship the logs before you remove a crashed container.

---

## 2. How Logs Travel From Your App to Your Screen

![Log flow in two rows. Top row, left to right: your app prints to stdout and stderr. The containerd shim holds the pipes. dockerd runs the logging driver, highlighted in yellow. An arrow leads down to the second row: the json-file on disk under /var/lib/docker/containers, also yellow. docker logs reads the file back. Your terminal, shown in black, receives the lines with stdout and stderr kept as separate streams.](../images/docker-docker-logs/1796022664915-454661205.png)

*With the default json-file driver, docker logs is reading a file on the host, not talking to your app.*

When a container starts, its main process gets pipes for stdout and stderr. A small helper process, the containerd shim, holds those pipes and passes the bytes to `dockerd`. The daemon hands each line to the container's **logging driver**. With the default driver, `json-file`, every line becomes one JSON object in a file on the host.

```bash
docker inspect --format '{{.LogPath}}' exam-api
sudo tail -n 2 "$(docker inspect --format '{{.LogPath}}' exam-api)"
```

*Find the log file for a container, then read its last two raw lines. You need sudo because the folder belongs to root.*

```plaintext
/var/lib/docker/containers/9e1c4b7a20d3.../9e1c4b7a20d3...-json.log
{"log":"POST /api/submit 200 41ms\n","stream":"stdout","time":"2026-11-30T04:36:02.114820391Z"}
{"log":"FATAL: sorry, too many clients already\n","stream":"stderr","time":"2026-11-30T04:36:02.391007215Z"}
```

The IDs are shortened here; on a real host they are 64 characters. Each record keeps the text, which stream it came from and a timestamp in UTC. `docker logs` reads these records and writes stdout lines to your stdout and stderr lines to your stderr.

> **Note**
> 
> If the container was started with `-t` (a TTY), stdout and stderr are merged into one stream before Docker sees them. Long running services usually do not need a TTY, so leave it off and keep the two streams separate.

---

## 3. The Flags You Will Use Every Day

These outputs come from Tvisha's `exam-api` container on Ubuntu 24.04 with a recent Docker Engine. Your lines will differ.

#### Only the last few lines

```bash
docker logs --tail 3 exam-api
```

*`--tail` (or `-n`) limits output to the last N lines. Without it the default is all, which is what flooded Tvisha's terminal.*

```plaintext
POST /api/submit 200 38ms
FATAL: sorry, too many clients already
POST /api/submit 500 2ms
```

#### Only a window of time

```bash
docker logs --since 15m exam-api
docker logs --since 2026-11-30T04:30:00Z --until 2026-11-30T04:40:00Z exam-api
```

*`--since` and `--until` accept relative times like 15m or 2h, or full timestamps.*

#### Follow live, with timestamps

```bash
docker logs -f -t --tail 20 exam-api
```

*`-f` keeps the stream open like `tail -f`. `-t` adds Docker's own timestamp to every line. Press Ctrl+C to stop following; the container keeps running.*

```plaintext
2026-11-30T04:41:10.552019731Z POST /api/submit 200 44ms
2026-11-30T04:41:10.871300472Z POST /api/submit 200 39ms
```

| Flag | What it does | When to reach for it |
|---|---|---|
| -f, --follow | Keeps streaming new lines | Watching a deploy or a live incident |
| -n, --tail N | Shows only the last N lines | Always, on any container that has run for a while |
| --since | Starts from a time or duration | When you know roughly when trouble began |
| --until | Stops at a time or duration | Reading one window after an incident |
| -t, --timestamps | Adds Docker's receive time per line | When the app prints no timestamps of its own |
| --details | Adds extra attributes set through log options | When labels or env are attached to logs |

---

## 4. Searching Logs Without Losing Half of Them

This trips up almost everyone once. Because `docker logs` writes the container's stderr to your stderr, a plain pipe into grep only searches stdout.

```bash
docker logs --since 15m exam-api | grep -c FATAL
docker logs --since 15m exam-api 2>&1 | grep -c FATAL
```

*The first count misses every error written to stderr. Adding 2>&1 sends both streams into the pipe.*

```plaintext
0
1874
```

Same container, same 15 minutes, two very different answers. The FATAL lines from the database driver went to stderr, so the first command reported zero errors. With `2>&1` Tvisha saw 1,874 of them in a few seconds.

```bash
docker logs --since 15m exam-api 2>/dev/null | wc -l
docker logs --since 15m exam-api 2>&1 >/dev/null | head -3
```

*The first line counts stdout only. The second shows stderr only: it points stderr at the pipe first, then throws stdout away.*

---

## 5. Logging Drivers and Where Logs Really Go

The logging driver decides where the lines end up. You set a default for the whole host and can override it per container.

| Driver | Where logs go | Rotation | Good for |
|---|---|---|---|
| json-file | JSON file per container on the host | Off unless you set max-size | The default; fine with rotation set |
| local | Compact files on the host | On by default, compressed | Single hosts where you read logs locally |
| journald | The systemd journal | Handled by journald settings | Hosts already managed with journalctl |
| syslog | A syslog server | Handled by the syslog server | Older central logging setups |
| awslogs | Amazon CloudWatch Logs | Handled by CloudWatch retention | Containers on AWS EC2 |
| fluentd | A Fluentd or Fluent Bit collector | Handled downstream | Shipping to Elasticsearch, Loki and others |
| none | Nowhere | Not applicable | Noisy containers whose output you never need |

Older Docker releases could not read logs back when a remote driver like awslogs was in use. Since Docker Engine 20.10, **dual logging** keeps a local cache for remote drivers, so `docker logs` still works while the lines also go to CloudWatch or your collector. The `none` driver is the exception: nothing is stored, so there is nothing to read.

```bash
docker info --format '{{.LoggingDriver}}'
docker inspect --format '{{.HostConfig.LogConfig.Type}}' exam-api
```

*The first line shows the host default. The second shows the driver one container actually uses.*

```plaintext
json-file
json-file
```

---

## 6. Rotation: The Fix for the 31 GB File

The default `json-file` driver keeps everything forever unless you set `max-size`. On a busy API that logs every request, that is a full disk waiting to happen.

![Log rotation in two rows. Top row, left to right: the app keeps writing to the current file. The file hits max-size, 10m in this example, highlighted in yellow. Docker rotates, and the current file becomes .1. An arrow leads down to the second row: older files shift, .1 becomes .2. Beyond max-file the oldest file is deleted, also yellow. The result, in black: disk use capped at about 30 MB per container.](../images/docker-docker-logs/1796022666461-524668720.png)

*With max-size 10m and max-file 3, a container can never use more than about 30 MB of log space.*

#### Set a host wide default

```json
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  }
}
```

*/etc/docker/daemon.json. Option values must be strings, so "3" is quoted. Merge with any keys already in the file.*

Two rules matter here. First, the daemon reads this file only at start, so you need `sudo systemctl restart docker`. Restarting the daemon stops running containers unless `live-restore` is enabled, so plan it for a quiet window. Second, the new defaults apply only to containers **created** after the change. Existing containers keep their old settings until you recreate them.

#### Or set it per service in Compose

```yaml
services:
  exam-api:
    image: exam-api:3.2.0
    restart: unless-stopped
    logging:
      driver: json-file
      options:
        max-size: "10m"
        max-file: "3"
```

*compose.yaml. The same options per container with docker run are --log-opt max-size=10m --log-opt max-file=3.*

---

## 7. Tvisha's Sunday, Replayed Properly

Here is the same incident handled with the right commands. It takes about six minutes from the first alert to a fix.

1. **Confirm the state:** `docker ps --filter name=^exam-api$` shows the container up, so this is an app problem, not a crash.
2. **Read only what matters:** `docker logs --since 10m exam-api 2>&1 | grep -i -m 5 fatal` shows *sorry, too many clients already* from PostgreSQL.
3. **Fix the cause:** four workers each opened a pool of 100 connections against a database limit of 300. Tvisha lowers the pool to 60 per worker and redeploys.
4. **Watch the result:** `docker logs -f --tail 20 exam-api` shows a steady stream of *200* responses.
5. **Free the disk now:** as an emergency step only, empty the oversized json log file in place.
6. **Stop it happening again:** add rotation to daemon.json and the Compose file, then recreate the container in the evening.

```bash
sudo du -h "$(docker inspect --format '{{.LogPath}}' exam-api)"
sudo truncate -s 0 "$(docker inspect --format '{{.LogPath}}' exam-api)"
df -h /
```

*Check the file size, empty it in place without deleting it, then check the disk. Deleting the file instead would not free space while dockerd holds it open.*

```plaintext
31G	/var/lib/docker/containers/9e1c4b7a20d3.../9e1c4b7a20d3...-json.log
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        39G  7.6G   31G  20% /
```

> 💡 **What changed**
> 
> The tool was the same. Tvisha asked a narrow question, the last ten minutes, both streams, only fatal lines, instead of asking for eleven days of everything. And rotation means the disk can never fill from logs again.

---

## 8. Common Myths

**✅ Pros**

- Reality: docker logs shows only stdout and stderr of the main process, not files inside the container.
- Reality: json-file keeps logs forever unless you set max-size and max-file.
- Reality: logs survive a stop and are deleted only with docker rm.
- Reality: daemon.json log settings apply only to containers created after the change.

**❌ Cons**

- Myth: docker logs reads every log file the app writes inside the container.
- Myth: Docker rotates container logs automatically by default.
- Myth: once a container stops, its logs are gone.
- Myth: changing daemon.json fixes log size for every existing container.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running docker logs with no limits | Days of output flood the terminal | Always add --tail or --since |
| Piping into grep without 2>&1 | Errors on stderr are silently skipped | Use docker logs name 2>&1 \| grep |
| Leaving json-file without max-size | One container fills the whole disk | Set max-size and max-file, or use the local driver |
| Deleting the json log file with rm | Space is not freed while dockerd holds it | Fix rotation; truncate only as an emergency |
| Logging to a file inside the container | docker logs shows nothing at all | Log to stdout and stderr |
| Removing a crashed container first | The evidence is gone with it | Read or save the logs, then docker rm |

---

## 10. Interview Questions on This Topic

Logging questions often come as a small scenario: a container is misbehaving, what do you run?

| Question | What a strong answer includes |
|---|---|
| Where does docker logs get its data? | stdout and stderr of the main process, stored by the logging driver |
| Why is docker logs empty for my app? | The app writes to a file inside the container, or the driver is none |
| How do you see the last 10 minutes of logs? | docker logs --since 10m, often with --tail and -f |
| Why does grep miss errors? | stderr is not piped by default; add 2>&1 |
| A host disk filled with container logs. Fix? | Rotation with max-size and max-file, or the local driver, then recreate containers |
| How would you centralise logs? | A driver like awslogs or fluentd, or a collector such as Fluent Bit reading the files |

#### A weak answer and a strong one

> I run docker logs with the container name and look for the error.

> docker logs shows the main process's stdout and stderr, stored by the logging driver, json-file by default. In an incident I narrow it with --since 10m and --tail, and I pipe with 2>&1 so stderr reaches grep. For production I set max-size and max-file in daemon.json, because json-file never rotates on its own, and I ship logs centrally with awslogs or Fluent Bit. I learnt that after a 31 GB log file nearly filled a 40 GB disk during a live exam.

The strong answer shows how the command works, how to use it under pressure and how to stop logs becoming an outage of their own.

---

## 11. Try This Today

All you need is Docker Desktop or Docker Engine on a free tier Linux VM. Give it 15 minutes.

1. Start a chatty container: `docker run -d --name chatty busybox:1.37 sh -c 'i=0; while true; do i=$((i+1)); echo "ok $i"; echo "warn $i" >&2; sleep 1; done'`.
2. Compare `docker logs --tail 4 chatty | grep -c warn` with `docker logs --tail 4 chatty 2>&1 | grep -c warn`.
3. Follow it with `docker logs -f -t --since 30s chatty`, then press Ctrl+C.
4. Find its file with `docker inspect --format '{{.LogPath}}' chatty` and check the size with `sudo du -h`.
5. Start a second one with `--log-opt max-size=1k --log-opt max-file=2`, wait a minute and list its folder to see the rotated file.
6. Clean up with `docker rm -f chatty` and the second container.

---

## 12. Key Takeaways

- docker logs shows only stdout and stderr of the main process, stored by the logging driver.
- Always narrow the output with --tail, --since or --until, and use -f to watch live.
- Pipe with 2>&1, or grep will never see errors written to stderr.
- json-file never rotates by default; set max-size and max-file or use the local driver, then recreate containers.
- Tvisha's outage became a six minute fix once the question was narrow and the logs were rotated.
- Next up is **docker inspect**, which shows everything Docker knows about a container, from its exit code and OOM status to its log path and IP address.
