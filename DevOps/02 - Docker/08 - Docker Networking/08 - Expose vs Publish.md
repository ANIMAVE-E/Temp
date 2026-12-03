# Expose vs Publish

*Docker › Docker Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-expose-vs-publish

Sara worked on the platform team of a logistics company in Hyderabad. Their rider tracking service, used by 2,300 delivery riders, ran as a small Docker Compose stack on one cloud VM: a Go API and a Redis cache, with nginx installed directly on the VM in front of them. One Thursday evening a teammate cleaned up `compose.yaml` and replaced `ports` with `expose` for the API, because the word sounded right. The deploy went green. Then nginx started returning 502 Bad Gateway, and for 35 minutes riders could not scan parcels.

The next morning came a second surprise. A client bank ran a routine security scan and flagged port 6379 as open to the internet on the same VM. Someone had published Redis with `6379:6379` months earlier to debug it from a laptop, and the cloud firewall rule for that port had been left open. Two incidents, one root cause: the team did not know the difference between exposing a port and publishing it. Sara spent the weekend learning it properly, and this lesson follows that path.

![Map of this topic. At the top is Expose vs Publish. Below it are six parts: EXPOSE is a label, metadata inside the image. Publish opens a door, using -p, -P and Compose ports. Reading the evidence with docker image inspect, docker ps and ss. Sara's 502s and open Redis, one root cause. Container to container traffic, where no publish is needed. And interview questions, what they really ask.](../images/docker-expose-vs-publish/1796022977523-586337486.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Words That Sound Alike

> 💡 **In one line**
> 
> Exposing a port only records, as metadata, that a container listens on it, while publishing a port actually creates a rule on the host that forwards outside traffic into the container.

Both ideas talk about the same container port, which is why people mix them up. The difference is who acts on them. **EXPOSE** is information. Docker writes it into the image config, tools can read it, and nothing on the network changes. **Publishing** is an action. When you pass `-p` or `-P` to `docker run`, or list `ports` in Compose, Docker opens a port on the host and wires it to the container.

> Expose tells people which door the app uses. Publish actually cuts that door into the outer wall.

Keep one more fact in mind for the rest of this lesson: containers on the same Docker network can reach each other on any port the app listens on, whether it is exposed or not. EXPOSE is never a permission.

---

## 2. EXPOSE: What It Records and Who Reads It

Here is the Dockerfile for Sara's tracking API. The `EXPOSE` line is the only part that matters for this lesson.

```dockerfile
FROM golang:1.23-alpine AS build
WORKDIR /src
COPY . .
RUN go build -o /out/tracking ./cmd/tracking

FROM alpine:3.20
RUN adduser -D -u 10001 app
COPY --from=build /out/tracking /usr/local/bin/tracking
USER 10001
EXPOSE 8080/tcp
CMD ["tracking"]
```

*EXPOSE takes a port and an optional protocol. It defaults to tcp, and you can write 53/udp for UDP.*

After the build, the exposed port lives in the image config. You can read it back with `docker image inspect`. On Docker Engine 27 or newer the output looks like this.

```bash
docker image inspect --format '{{json .Config.ExposedPorts}}' tracking-api:1.4
```

```plaintext
{"8080/tcp":{}}
```

Three things read this metadata. People read it to learn which port the app uses without opening the source. The `-P` flag reads it to decide what to publish. And some tools read it to guess a default port, for example certain PaaS platforms and older reverse proxy setups. The Docker engine itself does not open anything because of it.

> **Note**
> 
> You can also expose a port at run time with `docker run --expose 9090`, and in Compose with the `expose` key. Both add metadata to that one container. Neither publishes anything to the host.

---

## 3. Publishing: -p, -P and Compose ports

Publishing is what actually makes a container reachable from outside its Docker network. You have three ways to do it.

| What you write | What Docker does | When to use it |
|---|---|---|
| `EXPOSE 8080` in a Dockerfile | Stores 8080/tcp in image metadata, opens nothing | Always, as documentation for the image |
| `--expose 8080` or Compose `expose` | Adds metadata to one container, opens nothing | Rarely; mostly for tools that read exposed ports |
| `-p 8080:8080` | Host port 8080 on all interfaces forwards to container 8080 | A service real users must reach |
| `-p 127.0.0.1:8080:8080` | Same, but only from the host itself | A host level proxy or a local admin tool |
| `-P` (`--publish-all`) | Every exposed port gets a random high host port | Quick tests and CI jobs, not production |
| Compose `ports` | Same as -p for that service | Services the outside world needs |

#### What -P does with EXPOSE

`-P` is the one place where EXPOSE changes real behaviour. Docker takes every exposed port and maps each one to a free port from the host's ephemeral range, usually starting at 32768.

```bash
docker run -d --name web -P nginx:1.27
docker port web
```

*`docker port` lists the real mappings for a container.*

```plaintext
80/tcp -> 0.0.0.0:32768
80/tcp -> [::]:32768
```

If an image has no EXPOSE line, `-P` publishes nothing at all. That is why good images always declare their ports.

---

## 4. Reading the Evidence on a Running Host

When something is unreachable, do not guess. Check what is exposed and what is published. The outputs below come from Sara's VM running Ubuntu 24.04 with Docker Engine 27; your IDs and times will differ.

```bash
docker ps --format 'table {{.Names}}\t{{.Ports}}'
```

```plaintext
NAMES              PORTS
tracking-api-1     8080/tcp
tracking-redis-1   0.0.0.0:6379->6379/tcp, [::]:6379->6379/tcp
```

This one output explained both incidents. The API shows `8080/tcp` with no arrow, which means exposed but not published, so nginx on the host had nothing to connect to. Redis shows an arrow from `0.0.0.0:6379`, which means published on every interface of the VM, including the public one.

You can confirm from the host side with `ss`. Published ports show up as listening sockets, often owned by `docker-proxy`.

```bash
sudo ss -ltnp | grep -E ':(8080|6379)'
```

```plaintext
LISTEN 0      4096         0.0.0.0:6379       0.0.0.0:*    users:(("docker-proxy",pid=2311,fd=7))
LISTEN 0      4096            [::]:6379          [::]:*    users:(("docker-proxy",pid=2318,fd=7))
```

Nothing is listening on 8080 on the host. Any curl to it fails immediately.

```bash
curl -sS http://127.0.0.1:8080/healthz
```

```plaintext
curl: (7) Failed to connect to 127.0.0.1 port 8080 after 0 ms: Couldn't connect to server
```

---

## 5. What Publishing Actually Does on the Host

When you publish a port, Docker does two jobs. It adds NAT rules to the host firewall (iptables by default) that rewrite traffic for host port 8080 to the container's IP and port. And, unless you disabled it, it starts a small `docker-proxy` process that handles cases the NAT rules miss, such as traffic from the host's own loopback address.

![Flow of a published port in three rows. Top row: image metadata saying EXPOSE 8080/tcp, shown in grey because it is only a label. Then docker run -p 8080:8080, highlighted in yellow as the real decision. Middle row: host port 8080, served by a NAT rule and docker-proxy, then the bridge network, where the container has IP 172.18.0.3. Bottom: the app inside, listening on 0.0.0.0:8080.](../images/docker-expose-vs-publish/1796022978418-450614514.png)

*EXPOSE sits on the side as a label. Only the publish step creates a path from the host into the container.*

Two consequences matter for production. First, the app inside must listen on `0.0.0.0`, not `127.0.0.1`, or the forwarded traffic finds nobody home. Second, Docker inserts its rules before many host firewall tools see the packet. On Ubuntu, a port published on `0.0.0.0` can be reachable even when UFW says it is blocked. Your real protection is binding to the right address and keeping cloud firewall rules, such as AWS security groups, tight.

> 💡 **Why Redis was open**
> 
> UFW on Sara's VM did not allow 6379, so everyone assumed Redis was private. But Redis was published on 0.0.0.0, Docker's NAT rules handled the traffic first, and the cloud firewall still had an old rule allowing 6379. The scan saw an open port because, from the outside, it really was open.

---

## 6. Container to Container: Neither Is Needed

The API talks to Redis using the service name `redis` on port 6379. That traffic stays inside the Compose network. It does not need EXPOSE and it does not need a published port. Docker's internal DNS resolves `redis` to the container's IP, and the connection goes straight across the bridge.

![Traffic in Sara's fixed stack. On the left, nginx on the host, highlighted in yellow, uses proxy_pass to 127.0.0.1:8080 and reaches the api container because the api is published on loopback. Inside a dashed box for the user defined network tracking_default, the api container on port 8080 reaches the redis container by name on redis:6379, and redis listens on 6379 without being published. On the right, an internet scanner in grey tries port 6379, finds nothing listening and ends in connection refused, shown in black: Redis stays private.](../images/docker-expose-vs-publish/1796022979791-937781105.png)

*Containers talk by name inside the network. Only the one port a host process needs is published, and only on loopback.*

So the right question for every port is not "should I expose it?" but "who outside this Docker network needs to reach it?". If the answer is nobody, publish nothing.

---

## 7. Sara's Stack, Fixed Properly

Here is the `compose.yaml` Sara shipped on Monday. The API is published only on loopback for nginx, Redis is not published at all, and both still declare their ports for documentation.

```yaml
name: tracking
services:
  api:
    image: registry.example.com/tracking-api:1.4
    ports:
      - "127.0.0.1:8080:8080"
    environment:
      REDIS_ADDR: "redis:6379"
    depends_on:
      - redis
    restart: unless-stopped
  redis:
    image: redis:7.4-alpine
    expose:
      - "6379"
    restart: unless-stopped
```

*Validated with yamllint. `expose` on Redis is only a note for readers; leaving it out would change nothing.*

1. **List who needs each port:** riders reach nginx on 443, nginx reaches the API, the API reaches Redis.
2. **Publish only the API:** on `127.0.0.1:8080`, because only nginx on the same VM calls it.
3. **Remove the Redis publish:** the API uses `redis:6379` over the Compose network.
4. **Recreate the stack:** `docker compose up -d` rebuilds the changed containers.
5. **Verify from the host:** `docker ps` shows `127.0.0.1:8080->8080/tcp` for the API and `6379/tcp` for Redis.
6. **Close the cloud rule:** delete the old security group rule for 6379 so two layers agree.

```bash
docker compose up -d
docker ps --format 'table {{.Names}}\t{{.Ports}}'
curl -sS http://127.0.0.1:8080/healthz
```

```plaintext
NAMES              PORTS
tracking-api-1     127.0.0.1:8080->8080/tcp
tracking-redis-1   6379/tcp
{"status":"ok","redis":"connected"}
```

The bank's rescan on Tuesday found only ports 22 and 443. The 502s never came back, because the one port nginx needed was now really published.

---

## 8. Common Myths

**✅ Pros**

- Reality: EXPOSE only writes metadata; publishing with -p or ports opens the host port.
- Reality: containers on one network reach each other on any listening port, exposed or not.
- Reality: -P maps exposed ports to random high ports, which change on every new container.
- Reality: a port published on 0.0.0.0 can bypass UFW, so bind to an address and use cloud firewalls.

**❌ Cons**

- Myth: EXPOSE 8080 makes the app reachable on port 8080.
- Myth: if a port is not exposed, other containers cannot connect to it.
- Myth: -P is a neat way to publish ports in production.
- Myth: the host firewall always protects published ports.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using Compose `expose` for a public service | Nothing listens on the host, proxies return 502 | Use `ports` for anything outside the network must reach |
| Publishing databases on 0.0.0.0 | Redis or Postgres becomes reachable from the internet | Publish nothing, or bind to 127.0.0.1 |
| Trusting UFW alone | Docker's NAT rules handle the packet first | Bind carefully and restrict cloud firewall rules |
| Leaving EXPOSE out of images | -P publishes nothing and readers must guess the port | Declare every port the app listens on |
| Using -P and hardcoding the port | The random port changes when the container is recreated | Use `docker port` or a fixed -p mapping |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because a short answer shows whether you have really run containers in production.

| Question | What a strong answer includes |
|---|---|
| What is the difference between EXPOSE and -p? | EXPOSE is image metadata; -p creates a host to container forwarding rule |
| What does -P do? | Publishes every exposed port to a random high host port |
| Do two containers need EXPOSE to talk? | No, same network plus the app listening is enough |
| Compose expose vs ports? | expose is metadata for that service; ports publishes to the host |
| Why might a published port ignore UFW? | Docker adds NAT and forward rules that run before UFW's rules |

#### A weak answer and a strong one

> EXPOSE opens the port in the Dockerfile and -p opens it when you run the container.

> EXPOSE only records the port in the image config, so docker ps shows it as 8080/tcp with no arrow. Publishing with -p makes Docker add NAT rules and a docker-proxy listener on the host. Containers on the same network do not need either. At work a teammate swapped ports for expose in Compose and nginx got 502s; docker ps showed the API was not published, and we fixed it by publishing only on 127.0.0.1.

The strong answer explains the mechanism, mentions how to check it and ties it to a real debugging story.

---

## 11. Try This Today

On any machine with Docker installed, this takes about 15 minutes and costs nothing.

- **Read the metadata:** run `docker image inspect --format '{{json .Config.ExposedPorts}}' nginx:1.27`.
- **Expose only:** run `docker run -d --name a nginx:1.27`, then `docker ps` and `curl localhost:80`. Note the missing arrow.
- **Publish all:** run `docker run -d --name b -P nginx:1.27`, then `docker port b` and curl the random port.
- **Talk inside a network:** run `docker network create lab` and `docker run -d --name web --network lab nginx:1.27` with no -p, then `docker run --rm --network lab curlimages/curl:8.10.1 -s http://web` to get the nginx page by name.
- **Clean up:** remove the containers and the network with `docker rm -f a b web` and `docker network rm lab`.

---

## 12. Key Takeaways

- EXPOSE writes port metadata into the image; it never opens anything on the host.
- Publishing with -p, -P or Compose ports creates NAT rules and a listener on the host.
- -P publishes every exposed port to a random high port, which is fine for tests only.
- Containers on the same network talk by name on any listening port, with no publish needed.
- Bind published ports to 127.0.0.1 when only the host needs them, and keep cloud firewall rules tight.
- Next up is **Runtime Variables**, which shows how one image gets different settings in each environment through -e and --env at run time.
