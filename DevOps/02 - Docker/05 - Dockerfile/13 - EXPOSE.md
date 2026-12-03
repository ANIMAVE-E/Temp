# EXPOSE

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-expose

Pihu was a backend engineer at an edtech startup in Pune that ran live quiz nights for school students. The quiz API was a small Node.js service, and that week Pihu had moved it from a bare EC2 instance into a Docker container. The Dockerfile ended with `EXPOSE 3000`, the image built cleanly, and `docker ps` showed the container as Up. At 6:15 PM, 45 minutes before 3,000 students were due to join, every request through nginx returned **502 Bad Gateway**.

Pihu kept staring at that EXPOSE line. The port was exposed, so why could nginx on the same machine not reach it? It took 35 tense minutes to find two separate mistakes, and while digging Pihu found a third one that was worse: the Redis container had been started with `-p 6379:6379` and was open to the whole internet, even though the server firewall said port 6379 was blocked. This topic explains exactly what EXPOSE does, what it does not do, and how Pihu fixed all three problems properly.

![Map of this topic. A black header node labelled EXPOSE points to six parts. What it records, a port label in the image. Syntax and protocols, tcp, udp and ARG values. Expose vs publish, the -p and -P flags and docker port. Container to container, where no publishing is needed. Pihu's quiz night, a 502 before 3,000 students. Interview questions, what they really ask.](../images/docker-expose/1796022441956-455360262.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What EXPOSE Actually Does

> 💡 **In one line**
> 
> EXPOSE is a Dockerfile instruction that records, as image metadata, which ports and protocols the application inside the container is expected to listen on; it does not open, publish or forward any port by itself.

When Docker builds an image, every `EXPOSE` line is saved in the image configuration under `ExposedPorts`. Nothing else happens. No firewall rule is created, no listener is started, and no traffic from the host can reach the container because of it.

So why does it exist? It is a contract between the person who built the image and the person who runs it. It says "the app in here listens on 3000/tcp". Humans read it, `docker run -P` reads it, and tools like Traefik use it to pick a port when a container exposes exactly one. The app still has to actually listen on that port, and the person running the container still has to publish it if anything outside Docker needs it.

> EXPOSE is the label on the box. Publishing with -p is cutting a hole in the box.

---

## 2. The Syntax: Ports, Protocols and Variables

The form is `EXPOSE <port>[/<protocol>] ...`. The protocol is `tcp` by default, and you can list several ports on one line or across several lines.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
ARG APP_PORT=3000
ENV PORT=${APP_PORT}
EXPOSE ${APP_PORT}
EXPOSE 9464/tcp
CMD ["node", "server.js"]
```

*Pihu's quiz API. The ARG lets the port be changed at build time, and the same value feeds both the ENV the app reads and the EXPOSE line. 9464 is the metrics port.*

- **EXPOSE 3000:** means 3000/tcp. Most web apps need nothing more.
- **EXPOSE 53/tcp 53/udp:** declares both protocols. A DNS server needs both, and they are two separate entries.
- **EXPOSE ${APP_PORT}:** works because EXPOSE supports ARG and ENV substitution.
- **Inherited ports:** come from the base image. The official `nginx` image already exposes 80, and there is no instruction to remove an exposed port in a child image.

You can read the result straight from the image. The output below is from Docker Engine 27 on Ubuntu 24.04.

```bash
docker build -t quiz-api:1.4 .
docker image inspect quiz-api:1.4 --format '{{json .Config.ExposedPorts}}'
docker image inspect nginx:1.27 --format '{{json .Config.ExposedPorts}}'
```

```plaintext
{"3000/tcp":{},"9464/tcp":{}}
{"80/tcp":{}}
```

You can also add exposed ports at run time with `docker run --expose 9229`, which is handy for a temporary Node debugger port. It is still only metadata.

---

## 3. Expose vs Publish: -p and -P

Publishing is what makes a port reachable from the host and beyond. Docker sets up NAT rules on the host so traffic arriving on a host port is forwarded to the container's port.

| What you do | Where it lives | Who can reach the port | Typical use |
|---|---|---|---|
| EXPOSE 3000 in Dockerfile | Image metadata | Nobody new; it changes nothing | Documentation, defaults for -P |
| docker run (no flags) | Container on a Docker network | Other containers on the same network | Databases, internal services |
| -p 8080:3000 | NAT rule on all host interfaces | Anyone who can reach the host on 8080 | Quick tests, public services |
| -p 127.0.0.1:3000:3000 | NAT rule on loopback only | Only processes on the host itself | App behind a host nginx |
| -P (publish all) | Random high host ports | Anyone who can reach those ports | Throwaway test containers |

The format of `-p` is `[host_ip:]host_port:container_port[/protocol]`. The host port comes first, which is the opposite of what many beginners guess. Here is `-P` in action, which publishes every exposed port to a random high port.

```bash
docker run -d -P --name quiz-test quiz-api:1.4
docker port quiz-test
```

*`docker port` lists the real mappings, which is the fastest way to answer "which host port did Docker pick?"*

```plaintext
3000/tcp -> 0.0.0.0:32768
3000/tcp -> [::]:32768
9464/tcp -> 0.0.0.0:32769
9464/tcp -> [::]:32769
```

The `PORTS` column of `docker ps` tells the same story. A port that is only exposed shows as `3000/tcp`. A published one shows an arrow, such as `127.0.0.1:3000->3000/tcp`. If you see no arrow, nothing on the host can reach it.

---

## 4. How a Request Really Reaches the App

After the fix, this is the path every student request took on Pihu's server. Notice that EXPOSE appears nowhere in it.

![Request path from top to bottom. A student's browser opens https://quiz.example.in. nginx on the host listens on port 443. The published port rule, -p 127.0.0.1:3000:3000, highlighted in yellow, forwards the traffic. The container network address 172.18.0.2 port 3000 receives it. At the bottom, in black, the Node app is listening on 0.0.0.0:3000.](../images/docker-expose/1796022442779-594620308.png)

*The published port and the app's listen address do the work. EXPOSE is just a label.*

Two things must both be true for this to work. The port must be published, and the app must listen on `0.0.0.0` (all interfaces inside the container), not on `127.0.0.1`. Inside a container, 127.0.0.1 means the container itself, so traffic forwarded from the host to the container's network interface never reaches an app bound only to loopback.

```bash
docker exec quiz-api netstat -tln
```

*The node:22-alpine image ships BusyBox netstat, so you can check the listen address from inside.*

```plaintext
Active Internet connections (only servers)
Proto Recv-Q Send-Q Local Address           Foreign Address         State
tcp        0      0 127.0.0.1:3000          0.0.0.0:*               LISTEN
```

That one line was Pihu's second mistake. The Express code said `app.listen(3000, '127.0.0.1')`. On the old EC2 instance it worked because nginx and Node shared a machine. Inside a container it made the app unreachable even after publishing.

---

## 5. Container to Container Traffic Ignores EXPOSE

Containers attached to the same user defined network can reach each other on **any** port the app listens on, whether it is exposed or not, and without any `-p`. Docker's embedded DNS also lets them use container names.

```bash
docker network create quiz-net
docker run -d --name redis --network quiz-net redis:7.4
docker run -d --name quiz-api --network quiz-net \
  -e REDIS_URL=redis://redis:6379 \
  -p 127.0.0.1:3000:3000 quiz-api:1.4
docker run --rm --network quiz-net curlimages/curl:8.11.1 -s http://quiz-api:9464/metrics
```

*Redis gets no -p at all. The last command reaches the metrics port by container name from a throwaway container.*

```plaintext
# HELP process_cpu_seconds_total Total user and system CPU time spent in seconds.
# TYPE process_cpu_seconds_total counter
process_cpu_seconds_total 1.84
```

This is why the Redis container never needed `-p 6379:6379`. Only the API talks to Redis, and the API is on the same network. Publishing it gained nothing and opened a door to the internet.

> **Note**
> 
> Docker writes its own iptables rules for published ports, and on Ubuntu those rules are evaluated before ufw's. A port published on 0.0.0.0 can be reachable from outside even when `ufw status` says it is denied. Bind to 127.0.0.1 or do not publish at all, and always keep the cloud security group tight.

---

## 6. Choosing How to Expose a Port

Pihu now asks one question before writing any `-p` flag: who actually needs to reach this port?

![Decision diagram. A black header asks: who must reach this port? Three white options sit in one row: another container on the same Docker network, only this host such as nginx, cron or your shell, and the internet with real users. Each leads down to a yellow answer. Another container leads to no -p at all, use the container name. Only this host leads to bind to loopback with -p 127.0.0.1:3000:3000. The internet leads to publish 80 and 443 on the proxy only.](../images/docker-expose/1796022443626-663084062.png)

*Publish as little as possible, and as narrowly as possible.*

The same idea shows up in other tools. In Docker Compose, the `expose:` key is metadata like EXPOSE, while `ports:` publishes. In Kubernetes, `containerPort` in a pod spec is mostly informational too; a Service is what actually routes traffic.

```yaml
services:
  api:
    image: quiz-api:1.4
    ports:
      - "127.0.0.1:3000:3000"
    expose:
      - "9464"
  redis:
    image: redis:7.4
```

*In Compose, services share a default network, so redis needs neither ports nor expose for the api to reach it.*

---

## 7. Pihu's Quiz Night, Fixed Properly

Here is how the incident went once Pihu understood the difference. The fix took under ten minutes and the quiz started at 7:02 PM.

1. **Check the mapping:** `docker port quiz-api` printed nothing, so no port was published. EXPOSE alone had done nothing for nginx.
2. **Check the listen address:** `docker exec quiz-api netstat -tln` showed 127.0.0.1:3000, so the code was changed to listen on 0.0.0.0 using the HOST and PORT env values.
3. **Publish narrowly:** the container was recreated with `-p 127.0.0.1:3000:3000`, so only the host nginx could reach it.
4. **Verify from the host:** `curl -s localhost:3000/health` returned `{"status":"ok"}` and nginx stopped returning 502.
5. **Close the Redis hole:** Redis was recreated on `quiz-net` with no `-p`, and the API reached it as `redis:6379`.
6. **Prove it from outside:** a port scan from a laptop showed only 22 and 443 open on the server.

```plaintext
$ curl -s localhost:3000/health
curl: (7) Failed to connect to localhost port 3000 after 0 ms: Couldn't connect to server

$ curl -s localhost:3000/health
curl: (56) Recv failure: Connection reset by peer

$ curl -s localhost:3000/health
{"status":"ok"}
```

*The three stages on Pihu's server: nothing published, published but the app bound to loopback, and finally working.*

> 💡 **What changed**
> 
> Pihu stopped treating EXPOSE as a switch. Reachability comes from two things the runtime controls: what the app listens on inside the container, and which ports are published on which host address.

---

## 8. Common Myths

**✅ Pros**

- Reality: EXPOSE only records metadata; publishing with -p or -P makes a port reachable from the host.
- Reality: containers on the same user defined network reach any listening port, exposed or not.
- Reality: -p 8080:3000 works even if the image has no EXPOSE line at all.
- Reality: a port published on 0.0.0.0 can bypass ufw because Docker manages its own iptables rules.

**❌ Cons**

- Myth: EXPOSE opens the port so the host can reach it.
- Myth: a container cannot talk to a port that was never exposed.
- Myth: you must EXPOSE a port before you can publish it.
- Myth: the host firewall always protects published container ports.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on EXPOSE alone | The host and nginx cannot connect at all | Publish with -p when something outside Docker needs the port |
| App bound to 127.0.0.1 inside the container | Connection reset even with -p set | Listen on 0.0.0.0 inside the container |
| Swapping the -p order | -p 3000:8080 forwards to the wrong container port | Remember host port first, container port second |
| Publishing databases with -p 5432:5432 | Database open to the internet | Use a shared network and no -p, or bind to 127.0.0.1 |
| Exposing a port the app does not use | Tools and teammates trust a wrong label | Keep EXPOSE in sync with the real listen port |

---

## 10. Interview Questions on This Topic

EXPOSE is a favourite warm up question because so many candidates get it half wrong.

| Question | What a strong answer includes |
|---|---|
| What does EXPOSE do? | Image metadata only; no port is opened or published |
| EXPOSE vs -p? | -p creates host NAT rules; host port first, optional host IP |
| What does -P do? | Publishes every exposed port to random high host ports |
| Container returns connection reset with -p set. Why? | App bound to 127.0.0.1 inside the container; bind to 0.0.0.0 |
| How should two containers talk? | Same user defined network, container name as host, no -p |

#### A weak answer and a strong one

> EXPOSE opens the port of the container so that we can access the application from outside.

> EXPOSE only writes the port into the image config, for example 3000/tcp. Nothing becomes reachable until you publish with -p, which adds NAT rules on the host, and I usually bind it to 127.0.0.1 when nginx sits in front. Containers on the same user defined network do not need EXPOSE or -p at all. I once debugged a 502 where the port was published but the app was listening on 127.0.0.1 inside the container.

The strong answer separates metadata from publishing, shows a safe habit and ends with a real debugging story the interviewer can dig into.

---

## 11. Try This Today

This takes about 15 minutes on Docker Desktop, Docker in WSL, or a free tier Ubuntu instance.

- **Inspect a label:** run `docker image inspect nginx:1.27 --format '{{json .Config.ExposedPorts}}'` and note the 80/tcp entry.
- **Prove EXPOSE does nothing:** run `docker run -d --name web1 nginx:1.27`, then `curl localhost:80` from the host and watch it fail (on Linux, stop any local web server first).
- **Publish it:** run `docker run -d --name web2 -p 127.0.0.1:8080:80 nginx:1.27` and `curl -I localhost:8080` to see HTTP 200.
- **Try -P:** run `docker run -d -P --name web3 nginx:1.27` and find the random port with `docker port web3`.
- **Talk by name:** create a network, run nginx on it with no -p, and curl it by name from a `curlimages/curl` container on the same network.
- **Clean up:** `docker rm -f web1 web2 web3` and remove the network.

---

## 12. Key Takeaways

- EXPOSE writes ports into the image config as metadata; it never opens or publishes anything.
- Publishing with -p host_port:container_port is what makes a port reachable, and -P publishes all exposed ports to random high ports.
- The app must listen on 0.0.0.0 inside the container, or forwarded traffic is reset.
- Containers on the same user defined network reach each other by name on any port without -p.
- Publish as narrowly as possible, ideally on 127.0.0.1, because published ports can bypass ufw.
- Next up is **USER**, which shows how to stop your containers running as root and why that one line matters for security.
