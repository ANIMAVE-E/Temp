# docker inspect

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-inspect

Yash was a backend engineer at a food delivery company in Chennai, recently moved onto the platform team. The `rider-tracking` service, a Spring Boot app in a Docker container on an EC2 host, had started dying every 40 minutes or so during the evening rush from 7 to 10 PM. Each time, around 3,000 riders stopped sending locations, customers saw a frozen map, and someone on the team ran `docker start rider-tracking` from a phone.

For two days the team blamed the code. Developers combed through recent commits, added log lines and rolled back a harmless library upgrade. `docker ps -a` showed only `Exited (137) 4 minutes ago`, and the logs simply stopped mid line, with no stack trace. On the third evening Yash ran one command nobody on the team had tried, and the answer was sitting there in a single field.

![Map of this topic. A black header node reads docker inspect and points to six parts in two rows. What it returns, the full JSON record. Pulling one value, --format and jq. Fields that matter, State, HostConfig and Mounts. Beyond containers, images, networks and volumes. Debugging crashes, exit 137 and OOMKilled. Interview questions, what they really ask.](../images/docker-docker-inspect/1796022823161-174748400.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker inspect Actually Returns

> 💡 **In one line**
> 
> `docker inspect` prints the complete record Docker keeps about an object, such as a container, image, network or volume, as JSON, and with `--format` it pulls out exactly the one value you need.

`docker ps` gives a one line summary and `docker logs` gives what the app printed. `docker inspect` gives everything the daemon knows: the exact state and exit code, whether the kernel killed the process for memory, the limits it runs with, its environment variables, mounts, networks, IP addresses, restart policy, labels and the path to its log file.

```bash
docker inspect rider-tracking | head -12
```

*The output is always a JSON array, even for one container, because you can inspect several objects in one call.*

```plaintext
[
    {
        "Id": "5be7d1f0a3c9...",
        "Created": "2026-11-26T09:12:44.183520410Z",
        "Path": "java",
        "Args": [
            "-Xmx512m",
            "-jar",
            "/app/rider-tracking.jar"
        ],
        "State": {
            "Status": "exited",
```

The ID is shortened here. A full inspect of one container usually runs to a few hundred lines, which is why nobody reads it top to bottom. The skill is knowing which field answers your question and asking for just that field.

---

## 2. How the Command Works

![Request flow in two rows. Top row, left to right: you run docker inspect -f. The Docker CLI finds the object type. The Engine API receives GET /containers/ID/json, highlighted in yellow. An arrow leads down to the second row: dockerd returns the full record, also yellow. The CLI applies your Go template. The result, in black, is one clean value such as exited 137 true.](../images/docker-docker-inspect/1796022823892-817793288.png)

*The daemon always returns the full record. --format only trims it on your side.*

Like every Docker command, `inspect` is a client call to the Engine API. Plain `docker inspect name` searches containers, images, volumes and networks for a matching name or ID. If two objects share a name, add `--type container` or use the specific form such as `docker container inspect` or `docker image inspect`.

The `--format` (or `-f`) flag takes a Go template. Field names follow the JSON exactly and are case sensitive, so `.State.ExitCode` works and `.state.exitcode` fails with a template error.

---

## 3. The Fields You Will Use Most

| Field | What it tells you | Example value |
|---|---|---|
| .State.Status | Current state | running, exited, restarting |
| .State.ExitCode | Exit code of the last run | 0, 1, 137, 143 |
| .State.OOMKilled | Whether the kernel killed it for memory | true or false |
| .State.StartedAt / .FinishedAt | When the last run began and ended, in UTC | 2026-11-28T14:33:41Z |
| .State.Health.Status | HEALTHCHECK result, if the image has one | healthy, unhealthy, starting |
| .RestartCount | Restarts done by the restart policy | 9 |
| .HostConfig.Memory | Memory limit in bytes, 0 means no limit | 268435456 |
| .HostConfig.RestartPolicy.Name | Restart policy | no, always, unless-stopped, on-failure |
| .Config.Image / .Image | Image name used, and the exact image ID | rider-tracking:4.2.1, sha256:... |
| .Config.Env | Environment variables, in plain text | SPRING_PROFILES_ACTIVE=prod |
| .Mounts | Volumes and bind mounts | volume rider-data at /data |
| .NetworkSettings.Networks | Each network with its IP and gateway | 172.18.0.5 on tracking_default |
| .LogPath | Where json-file logs live on the host | /var/lib/docker/containers/.../...-json.log |

> **Note**
> 
> `.Config.Image` is the name you asked for, like `rider-tracking:latest`. `.Image` is the exact image ID the container was created from. If someone pushed a new latest since then, only the ID tells you what is really running.

---

## 4. Pulling Out Exactly One Value

These outputs are from Yash's host, Ubuntu 24.04 with a recent Docker Engine, right after the 8:40 PM crash. Your values will differ.

#### Several fields on one line

```bash
docker inspect -f '{{.State.Status}} {{.State.ExitCode}} {{.State.OOMKilled}}' rider-tracking
```

```plaintext
exited 137 true
```

#### A whole section as JSON

```bash
docker inspect -f '{{json .State}}' rider-tracking | jq
```

*The `json` function prints a nested section as JSON, and jq pretty prints it.*

```plaintext
{
  "Status": "exited",
  "Running": false,
  "Paused": false,
  "Restarting": false,
  "OOMKilled": true,
  "Dead": false,
  "Pid": 0,
  "ExitCode": 137,
  "Error": "",
  "StartedAt": "2026-11-28T14:01:07.402118755Z",
  "FinishedAt": "2026-11-28T15:10:41.880215064Z"
}
```

#### Looping over lists and maps

```bash
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' rider-tracking
docker inspect -f '{{range .Mounts}}{{.Type}} {{.Source}} -> {{.Destination}}{{println}}{{end}}' rider-tracking
docker inspect -f '{{index .Config.Labels "com.docker.compose.service"}}' rider-tracking
```

*`range` loops, `println` adds a newline, and `index` reads a map key that contains dots.*

```plaintext
172.18.0.5
volume /var/lib/docker/volumes/rider-data/_data -> /data
rider-tracking
```

These three were run earlier that evening while the container was up. A stopped container has no IP, so the first command prints an empty line for it. Use the per network map as above; the old top level `.NetworkSettings.IPAddress` field is legacy and is empty for containers on user defined networks.

#### jq instead of templates

```bash
docker inspect rider-tracking | jq '.[0].HostConfig | {Memory, NanoCpus, RestartPolicy}'
```

*If Go templates feel awkward, pipe the raw JSON to jq. Remember the outer array, hence .[0].*

```plaintext
{
  "Memory": 268435456,
  "NanoCpus": 1000000000,
  "RestartPolicy": {
    "Name": "no",
    "MaximumRetryCount": 0
  }
}
```

---

## 5. Yash's Crash, Read From the Record

![Debugging flow. Top row, left to right: the container keeps dying with Exited (137). Inspect .State before restarting it. Read OOMKilled, true or false, highlighted in yellow. Two branches lead down. One branch: OOMKilled true, the memory limit was hit, in yellow, leading to a black box: compare the limit, HostConfig.Memory against the heap. The other branch: OOMKilled false, a signal from outside, leading to a black box: find the sender, such as docker kill or a stop timeout.](../images/docker-docker-inspect/1796022824669-50016873.png)

*Exit code 137 only says SIGKILL. OOMKilled says who sent it.*

Exit code 137 means the process received SIGKILL (128 plus signal 9). Many things send that signal, so the code alone does not explain the crash. `OOMKilled: true` does: the kernel killed the process because the container reached its memory limit.

Then Yash read the limit. `268435456` bytes is exactly 256 MiB, set months ago in a Compose file copied from a small demo service. But the JVM was started with `-Xmx512m`, a heap allowed to grow to twice the whole container's limit, before even counting metaspace, threads and native memory. During the evening rush the heap grew, crossed 256 MiB and the kernel stepped in. That also explained the logs that stopped mid line: SIGKILL cannot be caught, so the app never got a chance to print anything.

> 💡 **The lesson Yash took away**
> 
> When a container dies without a word, the logs are the wrong place to start. The process cannot log its own SIGKILL. The daemon's record, read with docker inspect, is the witness that saw it happen.

The fix had two parts. Yash raised the limit to 768 MiB and replaced the fixed `-Xmx512m` with `-XX:MaxRAMPercentage=75.0`, so the heap size follows whatever limit the container has.

```yaml
services:
  rider-tracking:
    image: rider-tracking:4.2.2
    restart: unless-stopped
    mem_limit: 768m
    environment:
      JAVA_TOOL_OPTIONS: "-XX:MaxRAMPercentage=75.0"
    volumes:
      - rider-data:/data
volumes:
  rider-data:
```

*compose.yaml after the fix. The JVM reads JAVA_TOOL_OPTIONS automatically, and modern JVMs size the heap from the container limit.*

```bash
docker inspect -f '{{.HostConfig.Memory}} {{.HostConfig.RestartPolicy.Name}} {{.State.Status}}' rider-tracking
```

*Verify that what is running matches what you meant.*

```plaintext
805306368 unless-stopped running
```

805306368 bytes is 768 MiB. Over the next week of evening peaks the service did not restart once, and `RestartCount` stayed at 0.

---

## 6. Inspecting Images, Networks and Volumes

The same command reads other Docker objects. The specific subcommands avoid any name clash.

```bash
docker image inspect -f '{{.Config.User}} {{json .Config.Cmd}} {{.Os}}/{{.Architecture}}' rider-tracking:4.2.2
docker network inspect -f '{{range .Containers}}{{.Name}} {{.IPv4Address}}{{println}}{{end}}' tracking_default
docker volume inspect -f '{{.Mountpoint}}' rider-data
```

```plaintext
app ["java","-jar","/app/rider-tracking.jar"] linux/amd64
rider-tracking 172.18.0.5/16
redis 172.18.0.3/16

/var/lib/docker/volumes/rider-data/_data
```

- **Image inspect:** shows the default user, command, entrypoint, exposed ports, environment and platform baked into an image, before you run it.
- **Network inspect:** lists the subnet, gateway and every container attached, with its address.
- **Volume inspect:** shows the driver and where the data actually lives on the host.

The blank line in the output comes from the trailing `println` in the network template.

---

## 7. inspect Compared With Its Neighbours

| Command | Answers | Best for |
|---|---|---|
| docker ps | What is running, from which image, on which ports | A quick look across all containers |
| docker logs | What the app printed | Errors the app knew about and reported |
| docker inspect | Everything the daemon recorded | Exact config, exit reasons, limits, IPs, mounts |
| docker stats | Live CPU, memory and network use | Watching memory climb towards a limit |
| docker events | A stream of what happened and when | Seeing oom, die and start events as they occur |

---

## 8. Common Myths

**✅ Pros**

- Reality: exit 137 only means SIGKILL; OOMKilled tells you whether memory was the reason.
- Reality: inspect shows environment variables in plain text to anyone with Docker access.
- Reality: --format trims the output on your side; it does not make the daemon do less work.
- Reality: inspect works on stopped containers, which is exactly when you need it most.

**❌ Cons**

- Myth: exit 137 always means the container ran out of memory.
- Myth: secrets passed with -e are hidden once the container starts.
- Myth: a long --format template makes inspect faster.
- Myth: you can only inspect containers that are running.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting a crashed container first | The exit code and timestamps of the crash are overwritten | Inspect .State, then restart |
| Scrolling the full JSON by eye | You miss the one field that matters | Use -f with the exact field, or jq |
| Wrong case in field names | Template errors like can't evaluate field | Copy names exactly as the JSON shows them |
| Reading .NetworkSettings.IPAddress | Empty on user defined networks | Range over .NetworkSettings.Networks |
| Passing passwords with -e | Anyone who can run docker inspect sees them | Use Docker or Compose secrets mounted as files |
| Forgetting the array in jq | jq returns null for .State | Use .[0].State |

---

## 10. Interview Questions on This Topic

inspect questions are almost always debugging scenarios dressed up as a command question.

| Question | What a strong answer includes |
|---|---|
| A container exits with 137. How do you find out why? | docker inspect .State.OOMKilled, then .HostConfig.Memory and app memory settings |
| How do you get a container's IP address? | Range over .NetworkSettings.Networks with -f, or docker network inspect |
| Why is inspect output an array? | It accepts several objects in one call and returns one element per object |
| How do you check which image a container really runs? | .Image gives the exact ID; .Config.Image is only the name used |
| Is it safe to pass secrets with -e? | No, inspect shows env in plain text; use secrets mounted as files |
| Where are a container's logs on disk? | .LogPath, under /var/lib/docker/containers with json-file |

#### A weak answer and a strong one

> Exit code 137 means the container ran out of memory, so I would give it more RAM.

> 137 means SIGKILL, which can come from docker kill, a stop that timed out or the OOM killer. I check docker inspect -f '{{.State.OOMKilled}}' before restarting anything. If it is true, I compare .HostConfig.Memory with the app's real needs; in one case the JVM had -Xmx512m inside a 256 MiB limit, so we raised the limit and switched to MaxRAMPercentage. If it is false, I look for whatever sent the kill, using docker events.

The strong answer separates the exit code from its cause, names exact fields and shows a real fix rather than a guess.

---

## 11. Try This Today

Reproduce Yash's crash safely on Docker Desktop or a free tier Linux VM in about 15 minutes.

1. Start a container with a tiny limit that tries to use too much memory: `docker run --name hungry --memory 64m --memory-swap 64m python:3.13-slim python -c "x = b'a' * (200 * 1024 * 1024)"`.
2. Run `docker ps -a --filter name=^hungry$` and note the exit code.
3. Run `docker inspect -f '{{.State.ExitCode}} {{.State.OOMKilled}} {{.HostConfig.Memory}}' hungry` and explain each value.
4. Try `docker inspect hungry | jq '.[0].State'` and `docker image inspect -f '{{json .Config.Cmd}}' python:3.13-slim`.
5. Run a container with `-e DB_PASSWORD=test123` and find the password with `-f '{{json .Config.Env}}'` to see why env is no place for secrets.
6. Clean up with `docker rm hungry` and any other test containers.

---

## 12. Key Takeaways

- docker inspect returns the daemon's full JSON record for a container, image, network or volume, always as an array.
- Use -f with Go templates, or jq with .[0], to pull exactly the field you need.
- Exit 137 means SIGKILL; .State.OOMKilled and .HostConfig.Memory tell you whether the memory limit caused it.
- Inspect crashed containers before restarting them, and never put secrets in environment variables.
- Yash's mystery crash ended once the record showed a 512 MiB heap inside a 256 MiB limit.
- Next up is **docker stop**, which explains how Docker asks a container to shut down with SIGTERM, waits, and then sends SIGKILL, the same signal behind exit code 137.
