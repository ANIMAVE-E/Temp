# Port Mapping

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-port-mapping

Rohan was the only DevOps person at a travel booking startup in Jaipur. The whole product ran on one ₹1,800 a month VPS: a Node.js booking API and a MongoDB container. On launch day Rohan started the API with `-p 3000:3000`, opened the browser and got nothing. `curl` said the connection was reset. For 90 minutes Rohan rebuilt images and restarted Docker while 600 early users saw an error page.

The second problem was worse and nobody noticed it for three days. To use a desktop database tool, Rohan had started MongoDB with `-p 27017:27017`. The server firewall, UFW, only allowed ports 22, 80 and 443, so it felt safe. It was not. On the fourth morning the `bookings` collection was empty, 48,000 records were gone and a single document asked for Bitcoin. Both problems came from not understanding one small flag, and by the end of this lesson you will see exactly how Rohan fixed them.

![Map of this topic. At the top is Port Mapping. Below it are six parts: the -p syntax, host side and container side. Binding to an IP, 0.0.0.0 versus 127.0.0.1. How traffic gets in, NAT rules and docker-proxy. Rohan's exposed database, 48,000 bookings wiped. Debugging a dead port with docker port, ss and curl. And interview questions, what they really ask.](../images/docker-port-mapping/1796022738745-23794617.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Port Mapping Is

> 💡 **In one line**
> 
> Port mapping, also called publishing a port, tells Docker to forward traffic that arrives on a port of the host machine to a port inside a container, using `-p host_port:container_port`.

Containers on the default bridge network get a private IP like 172.17.0.2. Nothing outside the host can reach that address. When you publish a port, Docker opens a door on the host and connects it to the container. Without `-p`, a web server inside a container is running perfectly and still unreachable.

```bash
docker run -d --name web -p 8080:80 nginx:1.27
```

*Traffic to port 8080 on the host goes to port 80 inside the container. Host first, container second.*

Read it as *outside:inside*. The left number is what users type in the browser. The right number is where the app listens inside the container. Getting the order backwards is the most common port mapping mistake of all.

---

## 2. Every Form of the -p Flag

| You write | What it means | Typical use |
|---|---|---|
| -p 8080:80 | Host 8080 on all interfaces to container 80, TCP | Most web apps |
| -p 127.0.0.1:8080:80 | Host 8080 on loopback only | Admin tools, databases, local testing |
| -p 80 | A random free host port to container 80 | Test runs that must not clash |
| -p 5353:53/udp | UDP instead of TCP | DNS, syslog, game servers |
| -p 8000-8002:8000-8002 | A range, port for port | Apps with several listeners |
| -P | Every EXPOSE port of the image to random host ports | Quick experiments |

`EXPOSE 80` in a Dockerfile does not publish anything. It is documentation, and the list that `-P` reads. Only `-p` or `-P` at run time opens a port on the host.

```bash
docker run -d --name test-web -P nginx:1.27
docker port test-web
```

*-P picked a random host port from the ephemeral range. docker port shows which one.*

```plaintext
80/tcp -> 0.0.0.0:32768
80/tcp -> [::]:32768
```

Recent Docker versions publish on both IPv4 and IPv6, which is why you see two lines.

A few more rules are worth knowing early. Two containers cannot publish the same host port on the same IP, but any number of containers can use port 80 inside, because each container has its own network namespace. That is why ten nginx containers can all listen on 80 internally while the host maps them to 8081, 8082 and so on. Ports below 1024 on the host work with normal rootful Docker because the daemon runs as root, but rootless Docker cannot bind them without extra setup.

Publishing a port on the host is also only half the path on a cloud server. On AWS the instance's security group must allow the port, on Azure the network security group, and on GCP a VPC firewall rule. A port can be perfectly mapped in Docker and still be unreachable because the cloud firewall drops the traffic first.

---

## 3. How Traffic Actually Gets In

![Path of one request. Top row from left to right: the browser opens http://server:8080, the request lands on host port 8080 on every interface, then a NAT rule, highlighted in yellow, rewrites the destination to 172.17.0.2:80. Second row: the packet reaches container port 80 on the bridge network, and finally nginx inside the container, in black, which is listening on 0.0.0.0:80.](../images/docker-port-mapping/1796022739608-292356304.png)

*Docker does not move the app. It rewrites where the packet is going.*

When you publish a port on Linux with the default iptables backend, Docker adds a DNAT rule in the `nat` table. Packets for host port 8080 get their destination rewritten to the container's IP and port. For some local traffic Docker also runs a small helper process called `docker-proxy`. The output below is from an Ubuntu 24.04 VPS with Docker 27; your IPs and process IDs will differ.

```bash
sudo iptables -t nat -L DOCKER -n
sudo ss -tlnp | grep 8080
```

```plaintext
Chain DOCKER (2 references)
target     prot opt source               destination
RETURN     all  --  0.0.0.0/0            0.0.0.0/0
DNAT       tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:8080 to:172.17.0.2:80
LISTEN 0      4096         0.0.0.0:8080      0.0.0.0:*    users:(("docker-proxy",pid=2314,fd=4))
LISTEN 0      4096            [::]:8080         [::]:*    users:(("docker-proxy",pid=2321,fd=4))
```

> **Note**
> 
> These NAT rules are processed before the rules UFW manages. That is why a port published on 0.0.0.0 can be reachable from the internet even when UFW says it is blocked. Docker's documentation warns about this directly.

---

## 4. Binding to the Right Interface

This is the part that cost Rohan 48,000 bookings. `-p 27017:27017` means listen on *every* interface of the host, including the public one. UFW was never consulted. Internet scanners check port 27017 constantly, and a MongoDB with no password is found within days.

```bash
docker run -d --name mongo -v mongo-data:/data/db -p 127.0.0.1:27017:27017 mongo:7
```

*Bound to loopback, so only programs on the server itself can connect. Rohan's desktop tool now connects through an SSH tunnel.*

```bash
ssh -L 27017:127.0.0.1:27017 rohan@203.0.113.25
```

*From the laptop: forward local port 27017 over SSH to the server's loopback port.*

Even better, the API does not need a published Mongo port at all. Containers on the same user defined network reach each other by name on the container port. Publishing is only for traffic that starts outside Docker.

---

## 5. The Other Side: The App Must Listen on 0.0.0.0

Rohan's launch day problem was inside the container. The `.env` file copied from the laptop had `HOST=127.0.0.1`, so Node listened only on the container's own loopback. Docker forwarded traffic to the container's bridge IP, where nothing was listening.

```bash
curl -i http://localhost:3000/health
```

```plaintext
curl: (56) Recv failure: Connection reset by peer
```

*Sometimes you see Empty reply from server instead. Both mean the mapping exists but nothing answers inside.*

```bash
docker exec booking-api sh -c 'netstat -tln 2>/dev/null || ss -tln'
```

*Look at what the app listens on from inside the container. The API image is based on node:20-alpine, where BusyBox provides netstat. Other slim images may have neither tool, so the app's own startup log is the fallback.*

```plaintext
Active Internet connections (only servers)
Proto Recv-Q Send-Q Local Address           Foreign Address         State
tcp        0      0 127.0.0.1:3000          0.0.0.0:*               LISTEN
```

The fix was one line: `HOST=0.0.0.0`. The same trap exists in Flask (`flask run --host=0.0.0.0`), Vite (`--host`) and many dev servers that default to localhost.

---

## 6. Choosing What to Publish

![Decision flow for publishing a port. A yellow decision asks who needs to reach this port. If internet users, publish 80 and 443 only on the reverse proxy. If only people on this server, use -p 127.0.0.1:port:port for loopback only. If only other containers, use no -p at all, just a shared network and the service name. The internet path leads to a black box: smallest possible exposure, where the firewall and cloud rules agree.](../images/docker-port-mapping/1796022740383-234799199.png)

*Publish as little as possible, and as narrowly as possible.*

#### Rohan's setup in Docker Compose

```yaml
services:
  proxy:
    image: nginx:1.27
    ports:
      - "80:80"
      - "443:443"
    depends_on:
      - api
  api:
    image: booking-api:2.3.0
    environment:
      HOST: "0.0.0.0"
      MONGO_URL: "mongodb://mongo:27017/bookings"
    ports:
      - "127.0.0.1:3000:3000"
  mongo:
    image: mongo:7
    volumes:
      - mongo-data:/data/db
volumes:
  mongo-data:
```

*Only nginx is public. The API is on loopback for health checks. Mongo has no ports entry and is reached as mongo:27017 on the Compose network.*

Always quote port strings in Compose YAML. Older YAML parsers read unquoted values like `22:22` as base 60 numbers, which turns a port mapping into a strange integer.

---

## 7. Debugging a Port That Does Not Respond

1. **Is it published?** `docker ps` shows a PORTS column like `0.0.0.0:8080->80/tcp`. Empty means you forgot `-p`.
2. **Right direction?** `docker port name` confirms which host port maps to which container port.
3. **Is the host listening?** `sudo ss -tlnp | grep 8080` on the host.
4. **Is the app listening on 0.0.0.0?** check inside the container; 127.0.0.1 there is the classic bug.
5. **Does it work locally?** `curl -i http://127.0.0.1:8080` on the server separates app problems from network ones.
6. **Is the outside path open?** the cloud security group or provider firewall must allow the port too.

If the port is already taken, Docker refuses to start the second container:

```plaintext
docker: Error response from daemon: driver failed programming external connectivity on endpoint web2 (3c1f8e2a9b7d): Bind for 0.0.0.0:8080 failed: port is already allocated.
```

> 💡 **What changed for Rohan**
> 
> Nothing about the app. Rohan restored the bookings from a six hour old backup, removed the public Mongo port, set HOST to 0.0.0.0 and put nginx in front. A port scan from outside now shows only 22, 80 and 443, and the API answered every one of the next week's 4,000 bookings.

---

## 8. Common Myths

**✅ Pros**

- Reality: EXPOSE only documents a port; -p or -P is what publishes it.
- Reality: Docker's NAT rules run before UFW, so published ports can bypass it.
- Reality: containers on the same network talk on container ports without any -p.
- Reality: -p 8080:80 means host 8080 to container 80, outside first.

**❌ Cons**

- Myth: EXPOSE in the Dockerfile makes the port reachable.
- Myth: if UFW blocks a port, a Docker container on it is safe.
- Myth: every container needs -p so others can reach it.
- Myth: the container port comes first in -p.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Publishing databases on 0.0.0.0 | Scanners find them within days | No -p, or bind to 127.0.0.1 |
| App listening on 127.0.0.1 in the container | Connection reset or empty reply | Listen on 0.0.0.0 inside containers |
| Swapping the two port numbers | Traffic goes to a port nobody listens on | Read it as outside:inside |
| Trusting UFW alone with Docker | Published ports stay open | Bind narrowly or use the DOCKER-USER chain |
| Unquoted ports in Compose YAML | Values parsed as odd numbers | Always quote, like "80:80" |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does -p 8080:80 do? | Host 8080 forwards to container 80; outside first, inside second |
| EXPOSE versus -p? | EXPOSE documents and feeds -P; only -p or -P publishes |
| How does Docker forward the traffic? | DNAT rules in the nat table, plus docker-proxy for some local traffic |
| Why can UFW fail to block a published port? | Docker's rules apply before UFW's; bind to 127.0.0.1 or use DOCKER-USER |
| Port is mapped but you get connection reset. Why? | App bound to 127.0.0.1 inside the container instead of 0.0.0.0 |

#### A weak answer and a strong one

> -p maps a port from the container to the host so you can access it.

> -p 8080:80 publishes host port 8080 and forwards it to port 80 in the container, using DNAT rules Docker adds to the nat table. By default it binds every interface, and because those rules run before UFW, I bind internal services like databases to 127.0.0.1 or do not publish them at all, since containers on a shared network talk by name. If a mapped port resets connections, I check that the app listens on 0.0.0.0 inside the container. That exact bug cost us 90 minutes on a launch day.

---

## 11. Try This Today

Use Docker on your laptop or a free tier Ubuntu instance on AWS. About 15 minutes.

- **Publish and check:** run `docker run -d --name lab -p 8080:80 nginx:1.27`, then `docker port lab` and `curl -I http://localhost:8080`.
- **Break the direction:** run `docker run -d --name lab2 -p 80:8081 nginx:1.27` and see why curl on port 80 fails.
- **Try loopback only:** publish with `-p 127.0.0.1:8082:80` and compare the PORTS column in `docker ps`.
- **Talk without -p:** run `docker network create labnet` and `docker run -d --name inner --network labnet nginx:1.27` with no ports, then `docker run --rm --network labnet curlimages/curl -sI http://inner`. It answers even though nothing is published.

---

## 12. Key Takeaways

- -p host:container publishes a container port; outside first, inside second.
- EXPOSE only documents; -P publishes every exposed port to random host ports.
- Plain -p binds every interface and can bypass UFW; use 127.0.0.1 for private services.
- The app inside must listen on 0.0.0.0, or the mapping leads nowhere.
- Containers on a shared network need no published ports to talk to each other.
- Next up is **What is Dockerfile?**, which shows how to build your own images instead of only running other people's.
