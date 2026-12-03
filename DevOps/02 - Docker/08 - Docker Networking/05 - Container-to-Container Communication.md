# Container-to-Container Communication

*Docker › Docker Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-container-to-container-communication

Ishaan was the only platform engineer at a cloud kitchen startup in Pune that took about 9,000 orders a day. Everything ran on one large Ubuntu VM on AWS: an orders API container, a PostgreSQL container and a Redis container, all started with plain `docker run` commands. Two years earlier someone had wired them together by IP. The API config said `DB_HOST=172.17.0.3` and `REDIS_HOST=172.17.0.2`, copied from `docker inspect` on the day it was set up.

One Sunday at 7:40 PM, right in the dinner rush, an AWS scheduled maintenance event rebooted the VM. Docker brought the containers back, but in a different order. Redis now had 172.17.0.3 and Postgres had 172.17.0.2. The API tried to speak the Postgres protocol to Redis, every order failed, and the dashboard filled with *connection reset* errors. It took Ishaan 35 minutes to spot the swapped IPs and hand edit the config. About 1,100 orders were lost or refunded, roughly ₹4.2 lakh of revenue. The real bug was not the reboot. It was how the containers found each other.

![Map of this topic. A black header node reads Container-to-Container Communication and points to six parts in a dashed box. The default bridge trap, where IPs work but names do not. Inside versus published ports, with no -p needed between containers. User defined networks, where you reach a container by name. Compose and isolation, with service names and two networks. Debugging the path with getent, nc and netshoot. And interview questions, what they really ask.](../images/docker-container-to-container-communication/1796022952845-936689217.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Container-to-Container Communication Means

> 💡 **In one line**
> 
> Container-to-container communication is how one container opens a network connection to another, normally by attaching both to the same user defined Docker network and using the other container's name as the hostname, so the address never has to be hard coded.

Every container gets its own network namespace: its own interfaces, its own IP address, its own routing table and its own `localhost`. Two containers on the same host are, from a networking point of view, two separate small machines. For them to talk, they must share a network that Docker has wired up, and the caller must know an address for the target.

Docker gives you three ways to provide that address. You can use a raw IP, which changes whenever containers restart in a different order. You can use the legacy `--link` flag, which Docker documents as a legacy feature that may be removed. Or you can use a name on a user defined network, which Docker resolves for you through its built in DNS server. Only the last one is what you should use in real work.

> If your config file contains a 172.x address for another container, you have a time bomb, not a setup.

---

## 2. The Default Bridge Trap

When you run a container without `--network`, it joins the default network called `bridge`, backed by the `docker0` interface on the host. Containers here can reach each other by IP, but Docker does not give them name resolution. Try it on any Linux host or Docker Desktop.

```bash
docker run -dit --name app1 alpine:3.20
docker run -dit --name app2 alpine:3.20
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' app2
docker exec app1 ping -c 1 172.17.0.3
docker exec app1 ping -c 1 app2
```

*Two containers on the default bridge. Ping by IP, then ping by name.*

On a fresh Docker Engine 27 host the output looks like this; your IPs may differ.

```plaintext
172.17.0.3
PING 172.17.0.3 (172.17.0.3): 56 data bytes
64 bytes from 172.17.0.3: seq=0 ttl=64 time=0.112 ms

--- 172.17.0.3 ping statistics ---
1 packets transmitted, 1 packets received, 0% packet loss
round-trip min/avg/max = 0.112/0.112/0.112 ms
ping: bad address 'app2'
```

The IP works and the name fails. That is exactly the situation Ishaan inherited. Container IPs on the default bridge are handed out in start order from `172.17.0.0/16`, so any reboot, upgrade or `docker compose up` in a new order can shuffle them.

---

## 3. User Defined Bridge Networks

The fix is one command. Create your own bridge network and attach the containers to it. On a user defined network, Docker runs an embedded DNS server that every container reaches at `127.0.0.11`, and it answers with the current IP of any container on the same network, by container name.

```bash
docker network create orders-net
docker run -d --name db --network orders-net -e POSTGRES_PASSWORD=devpass postgres:16
docker run -d --name redis --network orders-net redis:7.4
docker run -d --name api --network orders-net -e DB_HOST=db -e REDIS_HOST=redis -p 8080:8080 orders-api:2.3.1
```

*The API now finds Postgres as db and Redis as redis, whatever their IPs are.*

- **docker network create orders-net:** makes a new bridge network with its own Linux bridge (named like `br-7c2e...`) and its own subnet, often `172.18.0.0/16` or the next free range.
- **--network orders-net:** plugs the container into that bridge with a virtual ethernet pair, one end inside the container as `eth0`.
- **--name db:** is not just a label. On a user defined network the name becomes a DNS record other containers can look up.
- **-p 8080:8080 on api only:** publishes the API to the outside world. Postgres and Redis are not published at all, because only the API needs to reach them.

![Architecture of one user defined network. At the top is the Docker host, an Ubuntu 24.04 VM, shown in black. It holds a Linux bridge called br-7c2e for the network orders-net with subnet 172.20.0.0/16, shown in yellow. Three containers hang off the bridge: api at 172.20.0.4, db at 172.20.0.2 on port 5432, and redis at 172.20.0.3 on port 6379. All three point down to the embedded DNS server at 127.0.0.11, shown in yellow, which maps names to IPs.](../images/docker-container-to-container-communication/1796022953590-127915434.png)

*Every container on the network sees the same bridge and the same embedded DNS.*

When the API code opens a connection to `db:5432`, the steps below happen in well under a millisecond. The next topic, DNS Resolution, goes deep into the DNS part. Here you only need the shape of it.

![Request flow in two rows. First row, left to right: the api container connects to db on port 5432, it asks the resolver at 127.0.0.11 who db is, and the DNS server answers 172.20.0.2. Second row: the packet crosses the bridge br-7c2e, and Postgres accepts the connection on port 5432, shown in black as the outcome.](../images/docker-container-to-container-communication/1796022954334-255280084.png)

*A name lookup first, then a direct packet across the bridge. No host port is involved.*

---

## 4. Inside Ports vs Published Ports

This is the confusion that trips most people. Publishing with `-p 5433:5432` creates a door from the *host* into the container. It has nothing to do with traffic between containers. On a shared network, a container reaches another one on the port the process actually listens on inside, here 5432, even if nothing is published.

| How the caller reaches the target | Works? | Survives restarts? | Use it when |
|---|---|---|---|
| db:5432 on the same user defined network | Yes | Yes, name follows the container | Always, this is the default choice |
| 172.17.0.3:5432 on the default bridge | Yes | No, IPs get reshuffled | Never in config, only for a quick test |
| --link db:db on the default bridge | Yes | Mostly | Never in new work, it is a legacy flag |
| localhost:5432 from inside api | No | Not applicable | Only if both processes share one network namespace |
| host.docker.internal:5433 through a published port | Yes on Docker Desktop | Yes | Calling something that runs on the host itself |
| Network alias such as postgres | Yes | Yes | Several names for one container, or blue and green swaps |

`localhost` inside a container means that container and nothing else. On Linux, `host.docker.internal` only exists if you add `--add-host=host.docker.internal:host-gateway`, while Docker Desktop on Mac and Windows provides it by default.

> **Note**
> 
> You do not need EXPOSE or -p for two containers to talk. EXPOSE is documentation inside the image, and -p is for traffic coming from outside the Docker network. A database that only the API uses should usually not be published at all.

---

## 5. Doing It With Docker Compose

Compose does the network part for you. Every project gets a default network named `<project>_default`, and every service joins it with its service name as a hostname. Here is Ishaan's stack, split into two networks so the database is not even reachable from the public facing side.

```yaml
services:
  api:
    image: orders-api:2.3.1
    environment:
      DB_HOST: db
      REDIS_HOST: cache
    ports:
      - "8080:8080"
    networks:
      - public
      - backend
    depends_on:
      db:
        condition: service_healthy
  db:
    image: postgres:16
    environment:
      POSTGRES_PASSWORD: devpass
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 5s
      retries: 10
    networks:
      - backend
  redis:
    image: redis:7.4
    networks:
      backend:
        aliases:
          - cache
networks:
  public:
  backend:
    internal: true
```

*compose.yaml with a public network and an internal backend network.*

- **networks on api:** the API joins both networks, so it can receive traffic on `public` and call Postgres and Redis on `backend`.
- **internal: true:** Docker gives the backend network no route to the outside world, so db and redis cannot download anything or call out, which is what you want for data stores.
- **aliases: cache:** Redis answers to both `redis` and `cache` on the backend network. Handy when old config uses a different name.
- **condition: service_healthy:** the API starts only after `pg_isready` succeeds. Plain `depends_on` only waits for the container to start, not for Postgres to accept connections.

You can do the same with plain commands: `docker network connect backend api` attaches a running container to a second network, and `docker network disconnect` removes it. Containers that share no network cannot reach each other at all, which is the simplest isolation you get for free.

---

## 6. Debugging When Containers Cannot Talk

When a connection fails, walk the path in order: are they on the same network, does the name resolve, is the port open, is the process listening on the right interface.

```bash
docker network inspect orders-net --format '{{range .Containers}}{{.Name}} {{.IPv4Address}}{{println}}{{end}}'
docker exec api getent hosts db
docker run --rm --network orders-net nicolaka/netshoot nc -zv db 5432
```

*Who is on the network, does the name resolve, and is the port reachable.*

On Ishaan's fixed setup the output looks like this; your IPs will differ.

```plaintext
db 172.20.0.2/16
redis 172.20.0.3/16
api 172.20.0.4/16

172.20.0.2      db
Connection to db (172.20.0.2) 5432 port [tcp/postgresql] succeeded!
```

- **Name does not resolve:** the containers are on different networks, or one is on the default bridge. Check with `docker inspect` and attach it with `docker network connect`.
- **Name resolves but the port is refused:** the process is not running, is still starting, or listens only on `127.0.0.1` inside its own container. It must listen on `0.0.0.0`.
- **Port times out:** a firewall rule or an `internal` network boundary is in the way, or the caller is using a published host port instead of the inner port.

The `nicolaka/netshoot` image is a popular troubleshooting toolbox with dig, nc, curl and tcpdump. Running it on the same network lets you test without installing tools into slim production images.

---

## 7. Ishaan's Incident, Replayed Properly

After the Sunday outage, Ishaan spent one quiet Tuesday morning moving the stack to names. Here is what changed.

1. **Create networks:** `public` for the API and an `internal` `backend` network for data stores.
2. **Write a compose.yaml:** the file above, with every container referred to by service name, never by IP.
3. **Change config:** `DB_HOST=db` and `REDIS_HOST=cache` instead of the old 172.17 addresses.
4. **Stop publishing data stores:** remove the old `-p 5432:5432` on Postgres, which had been open to the VPC for no reason.
5. **Add a health check:** the API waits for Postgres with `condition: service_healthy`.
6. **Prove it:** run `sudo reboot` in a maintenance window, then hit the health endpoint. It came back green in 48 seconds, with no config edits.

> 💡 **What changed**
> 
> The containers, images and VM stayed the same. What changed was the contract: services find each other by stable names on a network Docker manages, so a reboot that shuffles IPs is now a non event instead of a ₹4 lakh dinner rush outage.

---

## 8. Common Myths

**✅ Pros**

- Reality: containers on the same user defined network talk on inner ports with no -p at all.
- Reality: localhost inside a container points to that container only.
- Reality: name resolution needs a user defined network; the default bridge does not provide it.
- Reality: --link is a legacy flag, and user defined networks replaced it years ago.

**❌ Cons**

- Myth: you must publish a port before another container can use it.
- Myth: localhost inside a container reaches other containers or the host.
- Myth: container names resolve on every Docker network, including the default bridge.
- Myth: --link is the recommended way to connect containers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding container IPs in config | A reboot reshuffles IPs and traffic goes to the wrong service | Use names on a user defined network |
| Calling the published host port from another container | Extra hops and breakage when the host mapping changes | Call service:innerport on the shared network |
| Publishing databases with -p 5432:5432 | The database is open to anyone who can reach the host | Keep data stores unpublished on an internal network |
| Using plain depends_on | The API starts before Postgres accepts connections and crashes | Add a healthcheck and condition: service_healthy |
| App listens on 127.0.0.1 inside the container | Other containers get connection refused | Bind the process to 0.0.0.0 |

---

## 10. Interview Questions on This Topic

This topic comes up in almost every Docker round, often as a debugging scenario rather than a definition.

| Question | What a strong answer includes |
|---|---|
| How do two containers talk to each other? | Same user defined network, name as hostname, inner port, embedded DNS at 127.0.0.11 |
| Why does ping by name fail on the default bridge? | No automatic DNS there; only legacy --link or IPs |
| Do you need -p for container to container traffic? | No, -p is for traffic from outside; containers use the inner port |
| What does localhost mean inside a container? | The container's own network namespace, not the host or neighbours |
| How do you isolate a database in Compose? | Separate backend network, internal: true, no published port |

#### A weak answer and a strong one

> I use the container IP from docker inspect and put it in the environment variables, or I publish the port and call it through localhost.

> I put both containers on a user defined network and use the container or service name as the hostname, on the port the process listens on inside. Docker's embedded DNS at 127.0.0.11 resolves the name, so it survives restarts. I do not publish the database at all. In my last project a reboot reshuffled IPs and broke an IP based setup; moving to names on an internal backend network fixed it for good.

The strong answer names the mechanism, explains why it is stable, adds a security point and ends with a real story. That combination is what interviewers listen for.

---

## 11. Try This Today

You need only Docker Desktop on your laptop or Docker Engine on a free tier Ubuntu instance. It takes about 15 minutes.

- **See the trap:** start two `alpine:3.20` containers on the default bridge and show that ping by IP works and ping by name fails.
- **Fix it:** run `docker network create lab-net`, start `postgres:16` as `db` on it, and run `docker run --rm --network lab-net postgres:16 pg_isready -h db`. You should see *accepting connections*.
- **Prove no -p is needed:** notice that you never published port 5432, yet the second container reached it.
- **Break it on purpose:** start a third container on a different network and watch the name fail. Then fix it with `docker network connect`.
- **Clean up:** remove the containers and run `docker network rm lab-net`.

---

## 12. Key Takeaways

- Every container has its own IP and its own localhost, so it needs a shared Docker network to reach another container.
- The default bridge gives you IPs but no names, and those IPs can change on every restart.
- User defined networks add an embedded DNS server at 127.0.0.11, so container and service names work as hostnames.
- Containers talk on inner ports; -p is only for traffic from outside, so keep databases unpublished.
- Compose creates a network per project, and extra networks with internal: true keep data stores isolated.
- Next up is **DNS Resolution**, which opens up the embedded DNS server and shows how names, aliases and external lookups are resolved inside containers.
