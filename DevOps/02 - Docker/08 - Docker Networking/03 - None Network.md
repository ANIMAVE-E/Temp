# None Network

*Docker › Docker Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-none-network

Charvi was a platform engineer at a competitive programming startup in Pune. Every weekend the company ran a rated contest, and on a busy Sunday about 4,200 coders sent in close to 18,000 submissions over three hours. Each submission ran inside a Docker container on a pool of six judge servers. The containers were started with a plain `docker run`, which meant they sat on the default bridge network with full outbound internet access.

Then a contest with a ₹1,00,000 prize pool went wrong. Twenty minutes in, the hidden test cases for the hardest problem showed up on a public paste site. The VPC flow logs told the story: in three hours the judge servers had made about 2,300 outbound HTTPS connections, all from inside submission containers. One participant had written a solution that read the test input file and posted it to an external server before printing a fake answer. The contest was declared unrated, support got 600 angry emails, and Charvi was asked a simple question by the CTO: why could a stranger's code talk to the internet at all?

![Map of this topic. A black header node reads None Network and points to six parts in a dashed box. Only loopback left, with no eth0 and no routes. Sandboxing code, Charvi's judge fix. None versus no -p, because outbound is the risk. Data in and out, with volumes, stdin and stdout. Compose and builds, with network_mode and RUN. And interview questions, what they really ask.](../images/docker-none-network/1796028130479-978359236.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the None Network Is

> 💡 **In one line**
> 
> The none network is Docker's built in option that gives a container its own network namespace with only the loopback interface, so the container has no external interface, no routes and no DNS, and cannot reach or be reached by anything outside itself.

Docker ships with three built in networks on every host: `bridge`, `host` and `none`. Bridge gives a container a private IP behind NAT. Host shares the host's own network stack. None is the opposite end of the scale. The container still gets a fresh network namespace, but Docker never plugs a virtual cable into it.

You choose it explicitly with `--network none`. It is never the default. You can see it listed on any Docker host.

```bash
docker network ls
```

*Lists the networks Docker knows about on this host.*

On a fresh Docker Engine 27 install on Ubuntu 24.04 the output looks like this; your IDs will differ.

```plaintext
NETWORK ID     NAME      DRIVER    SCOPE
3f1c2a9b8d7e   bridge    bridge    local
8a6e5d4c3b2a   host      host      local
c9d8e7f6a5b4   none      null      local
```

Notice the driver column. The none network uses the `null` driver, which literally does nothing. That is the whole feature.

---

## 2. What Is Left Inside the Container

Start two Alpine containers, one on the default bridge and one on none, and ask each for its interfaces and routes.

```bash
docker run --rm alpine:3.20 ip addr
docker run --rm --network none alpine:3.20 ip addr
docker run --rm --network none alpine:3.20 ip route
```

*The first runs on the default bridge. The second and third run with no network.*

The none container shows only loopback, and `ip route` prints nothing at all. Output from a Docker Engine 27 host, trimmed to the second command:

```plaintext
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
```

The bridge container would also show an `eth0` with an address like `172.17.0.2/16` and a default route via `172.17.0.1`. In the none container both are missing. Try to reach anything and it fails instantly.

```bash
docker run --rm --network none alpine:3.20 ping -c 1 8.8.8.8
docker run --rm --network none alpine:3.20 wget -qO- https://example.com
```

```plaintext
PING 8.8.8.8 (8.8.8.8): 56 data bytes
ping: sendto: Network unreachable
wget: bad address 'example.com'
```

![Diagram of a none network container from top to bottom. A white node, the process in the container running python3 main.py, points to a yellow node, its own network namespace with only lo at 127.0.0.1. A dashed crossed out arrow labelled no eth0, no route goes from the namespace to a grey node, the outside world: internet, host and other containers. A solid arrow goes from the namespace to a black node, still allowed: volumes, stdin, stdout and logs.](../images/docker-none-network/1796028131235-356782949.png)

*The network is gone, but files, standard streams and logs still work.*

Two processes inside the same container can still talk over `127.0.0.1`. And `localhost` here means the container's own loopback, not the host's. A database running on the host at `127.0.0.1:5432` is just as unreachable as the internet.

#### You cannot add a network later

A container on a user defined network can join a second network with `docker network connect`. A container on none cannot. Docker refuses because none is a private mode that does not mix with other networks.

```bash
docker run -d --name worker --network none alpine:3.20 sleep 3600
docker inspect -f '{{.HostConfig.NetworkMode}}' worker
docker network connect bridge worker
```

```plaintext
none
Error response from daemon: container cannot be connected to multiple networks with one of the networks in private (none) mode
```

The clean path is to remove the container and create it again with the network it needs. That is a feature: a running sandbox cannot be quietly handed a network later.

---

## 3. None Is Not the Same as Skipping -p

A common thought is: my container has no `-p` flag, so it is already isolated. That only covers half of the story. A bridge container without published ports cannot be reached from outside the host, but it can still open connections to the whole internet, to your VPC and to every other container on its network. In Charvi's incident, nothing came in. The data went out.

| Setup | Reachable from outside | Can call out | Interfaces | Typical use |
|---|---|---|---|---|
| Default bridge, no -p | No | Yes, through NAT | lo and eth0 | Quick tests, legacy setups |
| Default bridge with -p 8080:80 | Yes, on the host port | Yes | lo and eth0 | A single web app |
| User defined bridge | Only published ports | Yes | lo and eth0 | Apps that talk by name |
| --network host | Yes, on any port it binds | Yes | All host interfaces | Low latency agents |
| --network none | No | No | lo only | Sandboxes, offline batch jobs |

Publishing a port on a none container makes no sense, because there is no interface for traffic to arrive on. If you need even one connection, none is the wrong choice and a user defined network with tight rules is the right one.

---

## 4. Getting Data In and Out Without a Network

A none container is not cut off from everything. It just cannot use sockets that leave the container. Data can still move through three doors that Docker controls.

- **Bind mounts and volumes:** mount input read only with `:ro` and give the job one writable folder for results.
- **Standard streams:** pipe input in with `docker run -i` and capture stdout on the host. Docker carries these streams itself, no network involved.
- **Logs and exit code:** `docker logs` and the exit status from `docker run` or `docker wait` tell you what happened.

Here is an offline report job in Compose. The service has no network and reads and writes only through mounted folders.

```yaml
services:
  report-builder:
    image: ghcr.io/example/report-builder:2.4
    network_mode: none
    read_only: true
    volumes:
      - ./data/in:/in:ro
      - ./data/out:/out
    command: ["python", "build_report.py", "--in", "/in", "--out", "/out"]
```

*In Compose the key is `network_mode: none`. It cannot be combined with a `networks` list on the same service.*

> **Note**
> 
> Be careful what you mount. If you mount `/var/run/docker.sock` into a none container, the code inside can ask the Docker daemon to start a brand new container with full network access. A Unix socket is a door the null driver does not close.

---

## 5. Sandboxing Untrusted Code

Online judges, code playgrounds and AI agents that execute generated code all run code nobody has reviewed. Network isolation is the first layer, and because none is a kernel namespace boundary, it holds even if the code becomes root inside the container. But it is only one layer. Charvi's new runner script stacks several flags.

```bash
#!/usr/bin/env bash
set -euo pipefail

submission_dir="$1"
result_dir="$2"

docker run --rm -i \
  --network none \
  --read-only \
  --tmpfs /tmp:rw,size=64m \
  --memory 256m \
  --cpus 0.5 \
  --pids-limit 64 \
  --cap-drop ALL \
  --security-opt no-new-privileges \
  --user 10001:10001 \
  -v "${submission_dir}:/code:ro" \
  judge-python:3.12 \
  timeout 10 python3 /code/main.py \
  < "${submission_dir}/input.txt" \
  > "${result_dir}/output.txt"
```

*run-submission.sh: the test input goes in on stdin and the answer comes out on stdout, so the sandbox never needs a socket.*

- **--network none:** no route out, so no data leaks and no downloads of extra tools.
- **--read-only and --tmpfs /tmp:** the image filesystem cannot be changed; scratch space lives in a small RAM disk.
- **--memory, --cpus, --pids-limit:** a fork bomb or memory hog hurts only its own container.
- **--cap-drop ALL, no-new-privileges, --user:** the process runs as an unprivileged user with no Linux capabilities.
- **timeout 10:** an infinite loop is killed after 10 seconds and exits with code 124.

![Flow of Charvi's judge in two rows. Top row from left to right: the submission queue holding code and input, then the runner script using network none, highlighted in yellow, then the sandbox, read only with 256 MB of memory. Bottom row: stdout is written to a file with no socket used, then the judge compares the output and gives a verdict in about 2 seconds, shown in black.](../images/docker-none-network/1796028131885-286609281.png)

*Input and output travel through the standard streams that Docker carries, never through a network.*

---

## 6. No Network at Build Time Too

The same idea works inside a Dockerfile. BuildKit supports `RUN --network=none` on a single step. It is useful for tests that must not quietly depend on the internet, and for proving that a step uses only what earlier steps downloaded.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN --network=none python -m pytest -q tests
USER 10001
CMD ["python", "app.py"]
```

*Dependencies download in one step with network. The test step runs with none, so a test that calls a real API fails the build.*

You can also run a whole build offline with `docker build --network none .`, which only works if every base image and package is already available locally.

---

## 7. Charvi's Fix, Done Properly

Charvi rolled out the change over one week, without touching the judging logic.

1. **Measure first:** pulled VPC flow logs for the judge subnet and confirmed 2,300 outbound connections during the contest.
2. **Change how code gets input:** the judge already wrote `input.txt`; now the runner pipes it in on stdin with `docker run -i` and captures stdout to a file.
3. **Add --network none** and the other sandbox flags from Section 5 to `run-submission.sh`.
4. **Test with nasty submissions:** a script calling `urllib`, a fork bomb and a 4 GB allocation. All three failed safely with clear verdicts.
5. **Remove the docker.sock mount** that an old debug setup had left on two judge servers.
6. **Alert on drift:** a weekly check runs `docker inspect` on a sample of judge containers and fails if NetworkMode is anything but none.

At the next Sunday contest, 4,600 coders sent 19,400 submissions. The flow logs showed zero outbound connections from judge containers, and the median verdict time stayed at 2 seconds. A participant who tried the same trick got a runtime error with *Network is unreachable* in the logs, and the hidden tests stayed hidden.

> 💡 **What changed**
> 
> Charvi did not add a firewall, a proxy or a new service. One flag removed the network from the place where it was never needed, and the other flags made sure the code could not find another way out.

---

## 8. Common Myths

**✅ Pros**

- Reality: none blocks outbound traffic too, which is often the real risk.
- Reality: volumes, stdin, stdout and logs still work, so batch jobs run fine.
- Reality: none is one layer; combine it with limits, a read only filesystem and dropped capabilities.
- Reality: loopback stays, so processes inside one container can still talk on 127.0.0.1.

**❌ Cons**

- Myth: a container without -p is already as isolated as none.
- Myth: a container with no network cannot do any useful work.
- Myth: --network none alone makes running untrusted code safe.
- Myth: none removes every interface, including localhost.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mounting docker.sock into a sandbox | Code asks the daemon for a new container with network | Never mount the Docker socket into untrusted containers |
| Installing packages at container start | pip or apt fails with bad address | Bake dependencies into the image at build time |
| Adding -p to a none container | Nothing can arrive, the port is useless | Use a user defined network if traffic must come in |
| Trying docker network connect later | Daemon refuses the private mode container | Recreate the container with the right network |
| Calling host services on 127.0.0.1 | Connection refused, loopback is the container's own | Pass data through volumes or stdin instead |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does --network none do? | New namespace, only loopback, null driver, no routes or DNS |
| How is it different from bridge without -p? | No -p blocks inbound only; none also blocks outbound |
| When would you use it? | Untrusted code, offline batch jobs, tests that must not hit the internet |
| How does a none container get data in and out? | Volumes, stdin and stdout, logs and exit codes |
| Is none enough to sandbox code? | No; add read only, memory, cpu and pids limits, cap-drop, non root user |
| Can you attach a network later? | No; recreate the container with the network it needs |

#### A weak answer and a strong one

> None network means the container has no network, so it is secure.

> With --network none, Docker creates a network namespace but attaches only loopback through the null driver, so there is no eth0, no route and no DNS. Unlike a bridge container without -p, it cannot call out either. I would use it for an online judge, piping input on stdin and reading stdout, and I would add --read-only, --pids-limit, --memory, --cap-drop ALL and a non root user, and never mount docker.sock.

The strong answer explains the mechanism, compares it with the obvious alternative and shows it is one layer of a real sandbox, not a magic switch.

---

## 11. Try This Today

This takes about 15 minutes on Docker Desktop, on any Linux VM, or free in the browser at Play with Docker.

- **Compare interfaces:** run `ip addr` and `ip route` in an Alpine container with and without `--network none`.
- **Prove outbound is blocked:** run `wget -qO- https://example.com` in both and read the error.
- **Move data without a network:** run `echo 41 | docker run --rm -i --network none alpine:3.20 awk '{print $1+1}'` and see 42 come back on stdout.
- **Hit the wall:** start a none container with `sleep 3600` and try `docker network connect bridge` on it.

---

## 12. Key Takeaways

- `--network none` gives a container only loopback: no eth0, no routes, no DNS, using the null driver.
- Skipping `-p` blocks inbound traffic only; none blocks outbound too.
- Volumes, stdin, stdout, logs and exit codes still work, which is enough for batch jobs and judges.
- None is one layer of a sandbox; add limits, a read only filesystem, dropped capabilities and a non root user.
- A none container cannot join another network later, and must never get the Docker socket.
- Next up is **Custom Networks**, which shows how to create your own networks with chosen subnets, names and isolation so containers that should talk can, and the rest cannot.
