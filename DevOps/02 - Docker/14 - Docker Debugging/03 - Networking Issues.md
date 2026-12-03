# Networking Issues

*Docker › Docker Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-networking-issues

Aarav was a backend engineer at a payroll SaaS company in Gurugram. On the 29th of November, the day before salaries were processed for 340 client companies, the team moved the payroll stack from an old VM to a new EC2 instance running Docker Compose: nginx in front, a FastAPI service called `api`, and PostgreSQL. Everything had worked on Aarav's laptop. On the new server, every request returned **502 Bad Gateway**.

Aarav restarted the stack twice. Then rebooted the server. Then added random `EXPOSE` lines to the Dockerfile. Meanwhile a separate payslip worker, started by a cron job with plain `docker run`, was failing with `could not translate host name "postgres"`. Two hours went by, and the evening payroll preview for 41,000 employees was delayed past midnight. Both bugs turned out to be one line each. The real problem was guessing instead of checking the path a packet takes, one hop at a time.

![Map of this topic. A black header node reads Networking Issues and points to six parts in two rows inside a dashed box. How traffic flows, host port to process, in yellow. Connection refused, 127.0.0.1 and wrong ports, in yellow. The debugging toolkit, getent, ss and netshoot. Works inside only, publishing and firewalls. Names that do not resolve, networks and DNS. Interview questions, what they really ask, in grey.](../images/docker-networking-issues/1796028471468-396803528.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Docker Networking Issues Really Are

> 💡 **In one line**
> 
> A Docker networking issue is any point where traffic between a client, the host and a container stops, and almost every one comes from five places: the name does not resolve, the containers are on different networks, nothing listens on the right address and port, the port is not published, or a firewall blocks it.

The error message tells you which of those five you are facing, if you read it carefully. *Could not resolve host* is a naming problem. *Connection refused* means the packet arrived but nothing was listening. *Connection timed out* means the packet never got an answer at all, which usually points at a firewall, a wrong IP or a routing problem.

> Do not change things until you know which hop is broken. Every fix you guess at adds a new variable.

---

## 2. How Traffic Reaches a Container

Before debugging, picture the path. Here is the path for Aarav's stack, from a browser to the FastAPI process.

![Request path in two rows. Top row, left to right: a client, a browser on the internet. The security group allows port 80. The published host port, highlighted in yellow, is a NAT rule that forwards to nginx. An arrow leads down to the second row: the nginx container proxies to api:8000. The embedded DNS server at 127.0.0.11, in yellow, finds api. Finally the api process, in black, listens on 0.0.0.0:8000.](../images/docker-networking-issues/1796028472276-944505527.png)

*Every arrow is a place where traffic can stop. Debugging means checking them in order.*

- **Published port:** `-p 80:80` or `ports:` in Compose makes Docker add NAT rules on the host so traffic to host port 80 is forwarded to the container's port 80.
- **User defined network:** Compose creates one per project, named like `payroll_default`. Containers on the same user defined network can reach each other by service or container name.
- **Embedded DNS:** on user defined networks, each container's `/etc/resolv.conf` points to Docker's DNS server at `127.0.0.11`, which answers for names on that network and forwards everything else upstream.
- **Listening address:** the process must listen on `0.0.0.0` (all interfaces) inside the container. `127.0.0.1` inside a container means only that same container can connect.

---

## 3. The Debugging Toolkit

Most application images are slim and have no `curl`, `ss` or `dig`. Instead of installing tools inside a production container, run the `nicolaka/netshoot` image inside the same network namespace. It sees exactly what the container sees.

```bash
docker network ls
docker network inspect payroll_default --format '{{range .Containers}}{{.Name}} {{.IPv4Address}}{{println}}{{end}}'
docker port payroll-nginx-1
docker run --rm --network container:payroll-api-1 nicolaka/netshoot ss -ltn
```

*List networks, see which containers are on the Compose network, see published ports, then check listening sockets from inside the api container's network namespace.*

On an Ubuntu 24.04 EC2 host with Docker Engine 27 the output looked like this; your IDs and addresses will differ.

```plaintext
NETWORK ID     NAME              DRIVER    SCOPE
3b9e0f7c21aa   bridge            bridge    local
8f02d6c1e4b7   host              host      local
5d71a9e0b3c2   none              null      local
c4e8a17f09d1   payroll_default   bridge    local
payroll-postgres-1 172.19.0.2/16
payroll-api-1 172.19.0.3/16
payroll-nginx-1 172.19.0.4/16
80/tcp -> 0.0.0.0:80
80/tcp -> [::]:80
State  Recv-Q Send-Q Local Address:Port  Peer Address:Port Process
LISTEN 0      2048       127.0.0.1:8000       0.0.0.0:*
```

That last line is the whole 502 mystery. The api process listens on `127.0.0.1:8000`, so nginx at 172.19.0.4 can never connect to it. The `Process` column is empty because netshoot shares the network namespace but not the process namespace.

| Tool | Run it as | Answers the question |
|---|---|---|
| getent hosts | docker exec api getent hosts postgres | Does the name resolve, and to which IP? |
| ss -ltn | netshoot with --network container:NAME | What is listening, on which address and port? |
| curl -v or nc -zv | netshoot on the same network | Can a neighbour actually connect? |
| docker port | on the host | Which host ports map to this container? |
| docker network inspect | on the host | Which containers share this network? |
| tcpdump | netshoot with --network container:NAME | Are packets arriving at all? |

---

## 4. Problem One: Names That Do Not Resolve

The payslip worker was started like this, outside Compose.

```bash
docker run -d --name payslip-worker -e DB_HOST=postgres payroll/worker:1.8.0
docker logs --tail 3 payslip-worker
```

*No --network flag, so the container joins the default bridge network.*

```plaintext
psycopg.OperationalError: connection failed: could not translate host name "postgres" to address: Name or service not known
```

Two things are wrong at once. The default `bridge` network has no name resolution between containers at all; it only offers IP addresses. And even with DNS, `postgres` lives on `payroll_default`, a different network. Containers can only reach names on networks they have joined.

```bash
docker rm -f payslip-worker
docker run -d --name payslip-worker --network payroll_default -e DB_HOST=postgres payroll/worker:1.8.0
docker exec payslip-worker getent hosts postgres
```

*Join the Compose network, then prove the name resolves from inside.*

```plaintext
172.19.0.2      postgres
```

> **Note**
> 
> For a running container you can also use `docker network connect payroll_default payslip-worker` without recreating it. Older guides suggest `--link`; it is a legacy feature, so use user defined networks instead.

---

## 5. Problem Two: Connection Refused

Connection refused means the packet reached the right IP, and the kernel replied that nothing listens on that port. nginx logged it clearly.

```plaintext
2026/11/29 13:42:07 [error] 29#29: *118 connect() failed (111: Connection refused) while connecting to upstream, client: 203.0.113.24, server: _, request: "GET /api/health HTTP/1.1", upstream: "http://172.19.0.3:8000/api/health", host: "payroll.example.in"
```

The upstream IP 172.19.0.3 is correct, so DNS worked. The cause was the uvicorn command copied from Aarav's laptop. uvicorn listens on `127.0.0.1` by default, which was fine on a laptop and useless in a container. The other usual causes are a wrong port number and confusing the host port with the container port.

```yaml
services:
  nginx:
    image: nginx:1.27-alpine
    ports:
      - "80:80"
    depends_on:
      - api
    networks:
      - frontend
  api:
    image: payroll/api:4.2.1
    command: ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
    networks:
      - frontend
      - backend
  postgres:
    image: postgres:16
    env_file: .env
    volumes:
      - pgdata:/var/lib/postgresql/data
    networks:
      - backend
networks:
  frontend: {}
  backend: {}
volumes:
  pgdata: {}
```

*The fixed compose.yaml: api listens on 0.0.0.0, only nginx publishes a port, and postgres sits on a backend network nginx cannot reach.*

Notice what is not here. The api and postgres services publish no ports, because other containers reach them over the network by name. Publishing a port is only for traffic coming from outside Docker. With this file, the payslip worker joins `payroll_backend`, the network that now holds postgres.

---

## 6. Problem Three: Works Inside, Fails From Outside

Sometimes `curl` works from a neighbour container but not from your laptop. Then the problem is between the internet and the host port.

| Symptom | Likely cause | Check or fix |
|---|---|---|
| Could not resolve host | Different network or default bridge | docker network inspect, join the same user defined network |
| Connection refused | Nothing listening, or listening on 127.0.0.1 | ss -ltn via netshoot, bind to 0.0.0.0 |
| Empty reply or connection reset on a published port | App inside listens on 127.0.0.1 only | Bind to 0.0.0.0 inside the container |
| Connection timed out from outside | Security group, NACL or firewall | Open the port in the cloud firewall |
| port is already allocated | Another process or container holds the host port | sudo ss -ltnp on the host, pick another port |
| Works on the host only | Published as 127.0.0.1:8080:80 | Publish on 0.0.0.0 or put a proxy in front |
| Containers cannot reach a VPN range | Docker subnet overlaps the VPN subnet | Set default-address-pools in daemon.json |

#### Reaching a service on the host

Inside a container, `localhost` is the container itself, not the host. Docker Desktop provides the name `host.docker.internal`. On Linux, add it yourself.

```bash
docker run --rm --add-host=host.docker.internal:host-gateway curlimages/curl:8.11.1 -s http://host.docker.internal:9100/metrics
```

*host-gateway is a special value Docker replaces with the host's IP on the bridge network.*

#### A warning about ufw

Docker writes its own iptables rules for published ports. Traffic to a container is forwarded through those rules and never passes through ufw's usual input rules. A port you published can be reachable from the internet even if `ufw` says it is denied. Use the cloud security group as the real gate, or publish internal ports only on `127.0.0.1`.

---

## 7. Aarav's Migration, Replayed Properly

Two weeks later the team moved a second client stack. This time Aarav walked the path in order and stopped at the first failing hop.

![Checklist in two rows. Top row, left to right: 1, does the name resolve, using getent hosts, in yellow. 2, is anything listening, using ss -ltn, in yellow. 3, does a neighbour connect, using curl via netshoot. An arrow leads down to the second row: 4, is the port published, using docker port. 5, is the firewall open, the security group. Finally, in black, works end to end, curl from outside.](../images/docker-networking-issues/1796028473017-321261855.png)

*Walk the hops in order and stop at the first one that fails.*

1. **Name:** `docker exec payroll-nginx-1 getent hosts api` returned 172.19.0.3.
2. **Listening:** netshoot with `ss -ltn` showed `0.0.0.0:8000`, thanks to the fixed command.
3. **Neighbour:** `docker run --rm --network payroll_frontend nicolaka/netshoot curl -s -o /dev/null -w '%{http_code}' http://api:8000/api/health` printed 200.
4. **Published:** `docker port payroll-nginx-1` showed `80/tcp -> 0.0.0.0:80`.
5. **Firewall:** the security group allowed port 80 only from the load balancer's security group.
6. **End to end:** `curl -I https://payroll.example.in/api/health` from a laptop returned 200.

> 💡 **What changed**
> 
> No new tools, no reboots, no random EXPOSE lines. Aarav checked five hops in order, and the whole migration check took 9 minutes. The payroll run for all 340 companies finished on time.

---

## 8. Common Myths

**✅ Pros**

- Reality: EXPOSE is documentation; only -p or ports publishes a port to the host.
- Reality: containers on the default bridge network cannot find each other by name.
- Reality: localhost inside a container is the container, not the host.
- Reality: Docker's iptables rules can make a published port reachable even when ufw denies it.

**❌ Cons**

- Myth: adding EXPOSE to the Dockerfile makes a port reachable.
- Myth: any two containers on one host can talk by name.
- Myth: localhost in a container reaches services on the server.
- Myth: ufw alone protects every published container port.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| App listens on 127.0.0.1 | Other containers and published ports get refused or reset | Bind to 0.0.0.0 inside the container |
| Using docker run without --network | Container lands on the default bridge with no name resolution | Join the Compose network explicitly |
| Publishing database ports | Postgres or Redis open to the internet | Keep internal services unpublished |
| Installing tools in production images | Bigger images and drift between hosts | Use netshoot with --network container:NAME |
| Rebooting to fix networking | The cause stays and evidence is lost | Walk the hops in order |

---

## 10. Interview Questions on This Topic

Networking is the area where interviewers separate people who have run containers from people who have debugged them.

| Question | What a strong answer includes |
|---|---|
| Two containers cannot talk by name. Why? | Default bridge has no DNS, or different networks; use a user defined network |
| Refused versus timed out? | Refused means nothing listening; timed out means firewall, routing or wrong IP |
| EXPOSE versus -p? | EXPOSE documents a port; -p creates NAT rules on the host |
| How do you debug a slim container with no tools? | netshoot sharing its network namespace with --network container:NAME |
| How does a container reach the host? | host.docker.internal with host-gateway on Linux, not localhost |

#### A weak answer and a strong one

> I would restart Docker and check if the ports are exposed in the Dockerfile.

> I read the error first: refused, timed out or name not resolved each point to a different hop. Then I check in order: getent for the name, ss through a netshoot container for the listening address, curl from a neighbour on the same network, docker port for publishing, then the security group. In one migration the API was listening on 127.0.0.1 inside the container, which ss showed in one line.

The strong answer is a method that anyone on the team can follow, plus a real example.

---

## 11. Try This Today

Break and fix container networking on your own laptop in about 20 minutes. Everything here is free.

- **Default bridge:** run `docker run -d --name web nginx:1.27-alpine`, then `docker run --rm busybox:1.36 wget -qO- http://web` and read the error.
- **User defined network:** run `docker network create lab`, start `web` again with `--network lab`, and repeat the wget with `--network lab`.
- **127.0.0.1 trap:** run `docker run -d --name py --network lab -p 8000:8000 python:3.12-slim python -m http.server 8000 --bind 127.0.0.1`, then try `curl localhost:8000` and check it with `ss -ltn` through netshoot.
- **Fix it:** recreate the container with `--bind 0.0.0.0` and confirm curl works.

---

## 12. Key Takeaways

- Read the error first: resolve, refused and timed out point to different hops.
- Containers find each other by name only on the same user defined network.
- Apps inside containers must listen on 0.0.0.0, not 127.0.0.1.
- EXPOSE documents a port; only publishing with -p or ports opens it on the host.
- netshoot with --network container:NAME lets you debug slim images without changing them.
- Next up is **Volume Issues**, which covers missing data, permission errors and mounts that hide files, and how to debug each one.
