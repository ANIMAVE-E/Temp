# Bridge Network

*Docker › Docker Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-bridge-network

Vanya was the DevOps engineer at a logistics company in Gurugram that moved parcels for about 40 online sellers. The order sync service ran on one EC2 instance and pushed every new shipment into the warehouse management database, a Postgres server sitting in a peered VPC at `172.18.4.20`. For two years it ran as a plain Node.js process. Then Vanya containerised it with Docker Compose: the sync API, a Redis queue and a worker, all on the same instance.

The deploy went out at 6:40 PM, the busiest hour for evening pickups. Within a minute the worker logs filled with `connect ETIMEDOUT 172.18.4.20:5432`. The same instance could reach the database fine five minutes earlier. Over the next 50 minutes about 2,300 shipments failed to sync, warehouse staff could not print labels, and two sellers called the account manager. Rolling back to the old process fixed it instantly, which made it more confusing, not less.

The cause was one line in `docker network inspect`. Compose had created a bridge network with the subnet `172.18.0.0/16`, the same range as the warehouse VPC. The host now believed every 172.18 address lived on a local bridge, so traffic for the database never left the machine. To fix it properly, Vanya had to understand what a bridge network really is.

![Map of this topic. At the top is Bridge Network. Below it are six parts: a switch in the host, the docker0 and br- bridges, names not IPs with DNS at 127.0.0.11, default versus custom bridges and why it matters, Vanya's subnet clash and the fix, commands and Compose for create and inspect, and the interview questions people really ask.](../images/docker-bridge-network/1796028289942-901738232.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Bridge Network Is

> 💡 **In one line**
> 
> A Docker bridge network is a private virtual switch inside one Linux host: each container gets its own IP on a private subnet, containers on the same bridge talk to each other directly, and traffic to the outside world goes out through the host using NAT.

`bridge` is Docker's default network driver. When you run a container without `--network`, it joins the built in network called `bridge`, backed by a Linux interface named `docker0`. When you create your own network with `docker network create`, you also get a bridge by default, backed by an interface named `br-` followed by the first 12 characters of the network ID.

A bridge network lives on a single host. It cannot span two machines; that is the job of overlay networks in Swarm or the CNI plugins in Kubernetes. On one host, though, bridge is where almost every container lives.

> Think of each bridge as a small office switch that Docker plugs containers into, with the host acting as the router to the rest of the world.

---

## 2. How It Works Under the Hood

Three Linux features do all the work. Docker only sets them up for you.

- **Linux bridge:** a software switch in the kernel, such as `docker0` or `br-4f8a2c1d9e7b`, that holds the gateway IP for the subnet.
- **veth pairs:** a virtual cable with two ends. One end becomes `eth0` inside the container's network namespace, the other end plugs into the bridge on the host.
- **NAT rules:** Docker writes iptables rules on the host. MASQUERADE rewrites outgoing traffic so it appears to come from the host's IP, and DNAT forwards published ports such as `-p 8080:3000` to a container.

![Architecture from top to bottom. Two containers at the top, the api container with eth0 172.18.0.3 and the redis container with eth0 172.18.0.2, both connect to the Linux bridge br-4f8a2c1d9e7b, highlighted in yellow, which holds the gateway 172.18.0.1. The bridge connects to the NAT rules on the host, which masquerade outgoing traffic and DNAT incoming published ports. At the bottom is the host network card ens5 with IP 10.20.1.15, leading to the VPC and the internet.](../images/docker-bridge-network/1796028291225-894244391.png)

*Containers plug into the bridge like a switch, and the host routes everything else.*

You can see these pieces on any Linux host running Docker. On an Ubuntu 24.04 EC2 instance with one user defined network the output looks like this; your names and IDs will differ.

```bash
ip -4 -br addr show type bridge
ip -br link show master br-4f8a2c1d9e7b
```

```plaintext
docker0          DOWN           172.17.0.1/16
br-4f8a2c1d9e7b  UP             172.18.0.1/16
veth3a1f9c2@if2  UP             9a:6e:21:4c:b0:17 <BROADCAST,MULTICAST,UP,LOWER_UP>
veth8d02e7b@if2  UP             d2:15:7f:93:0a:4e <BROADCAST,MULTICAST,UP,LOWER_UP>
```

`docker0` shows DOWN simply because no container is attached to the default bridge right now. The user defined bridge is UP with two veth ends plugged in, one per container.

---

## 3. Default Bridge vs User Defined Bridge

This difference trips up almost everyone once. The built in `bridge` network exists for backward compatibility, and Docker's own documentation recommends user defined bridges for real work.

| Feature | Default bridge (bridge, docker0) | User defined bridge (docker network create) |
|---|---|---|
| Name resolution | No, containers find each other only by IP | Yes, by container name and aliases |
| Isolation | Every container without --network shares it | Only containers you attach |
| Leave the network | Only by recreating the container | docker network disconnect, live |
| Default subnet | 172.17.0.0/16 | Next free range from the address pool, such as 172.18.0.0/16 |
| Settings | Changed only in daemon.json with a daemon restart | Set per network with flags |
| Used by Compose | No | Yes, Compose creates PROJECT_default |

Try it yourself. On the default bridge a name simply does not resolve:

```bash
docker run -d --name redis redis:7-alpine
docker run --rm alpine:3.20 ping -c 1 redis
```

```plaintext
ping: bad address 'redis'
```

Now the same thing on a user defined network:

```bash
docker network create shipnet
docker run -d --name cache --network shipnet redis:7-alpine
docker run --rm --network shipnet alpine:3.20 ping -c 1 cache
```

```plaintext
PING cache (172.18.0.2): 56 data bytes
64 bytes from 172.18.0.2: seq=0 ttl=64 time=0.112 ms

--- cache ping statistics ---
1 packets transmitted, 1 packets received, 0% packet loss
round-trip min/avg/max = 0.112/0.112/0.112 ms
```

---

## 4. Names, Not IPs: The Embedded DNS

On user defined networks, each container's `/etc/resolv.conf` points to `127.0.0.11`, a DNS server built into the Docker daemon. It answers for container names, Compose service names and network aliases, and forwards everything else to the host's normal DNS servers.

![Name resolution and traffic in two rows. First row, left to right: the api container connects to redis on port 6379, asks the embedded DNS server at 127.0.0.11, highlighted in yellow, and gets the answer that redis is 172.18.0.2. Second row: the packet leaves eth0 through the veth pair, the bridge forwards it with no NAT inside the host, shown in yellow, and redis answers on port 6379, shown in black as the outcome.](../images/docker-bridge-network/1796028293351-370315475.png)

*Containers on one bridge find each other by name and talk directly through the bridge.*

This matters because container IPs change. Recreate a container and it may get a different address. Code that uses the name `redis` keeps working; code that hardcodes `172.18.0.2` breaks on the next deploy.

> **Note**
> 
> Traffic between two containers on the same bridge goes straight across the bridge. Published ports with -p are only needed for traffic coming from outside the host, not for container to container calls.

---

## 5. Everyday Commands

```bash
docker network create --driver bridge --subnet 10.30.1.0/24 --gateway 10.30.1.1 shipnet2
docker network ls
docker network inspect -f '{{range .IPAM.Config}}{{.Subnet}} {{.Gateway}}{{end}}' shipnet2
docker network connect shipnet2 cache
docker network inspect -f '{{range .Containers}}{{.Name}} {{.IPv4Address}}{{println}}{{end}}' shipnet2
```

*Create a bridge with an explicit subnet, list networks, read its subnet, attach a running container and see who is on it.*

```plaintext
NETWORK ID     NAME       DRIVER    SCOPE
3c5f0e8a9b21   bridge     bridge    local
8d2a7e41c0f3   host       host      local
f19b6c2d7a54   none       null      local
4f8a2c1d9e7b   shipnet    bridge    local
9b1e3d5f7a20   shipnet2   bridge    local
10.30.1.0/24 10.30.1.1
cache 10.30.1.2/24
```

- **--subnet and --gateway:** pin the range yourself so it never collides with your VPC, office VPN or peered networks.
- **--internal:** creates a bridge with no route to the outside world, useful for a database network.
- **docker network connect:** attaches a running container to a second network. A container can sit on several bridges at once, with one interface per network.
- **docker network rm:** deletes a network once no container is attached.

---

## 6. Bridge Networks in Docker Compose

Compose creates a user defined bridge called `PROJECT_default` for every project, so services already resolve each other by name. For anything beyond a demo, Vanya now declares networks explicitly.

```yaml
name: ordersync

services:
  api:
    image: ordersync-api:2.3
    ports:
      - "8080:3000"
    environment:
      REDIS_HOST: redis
    networks:
      - edge
      - backend
  worker:
    image: ordersync-worker:2.3
    environment:
      REDIS_HOST: redis
      WMS_DB_HOST: 172.18.4.20
    networks:
      - backend
  redis:
    image: redis:7-alpine
    networks:
      - backend

networks:
  edge:
    ipam:
      config:
        - subnet: 10.30.10.0/24
  backend:
    ipam:
      config:
        - subnet: 10.30.11.0/24
```

*Two bridges with pinned subnets. Only the api sits on edge and publishes a port; redis lives only on backend.*

The worker can still reach the warehouse database at `172.18.4.20` because the bridge uses NAT for outbound traffic, and no local bridge claims that range any more.

---

## 7. Vanya's Fix, Done Properly

1. **Confirm the clash:** `ip route | grep 172.18` showed `172.18.0.0/16 dev br-4f8a2c1d9e7b`, so the host sent database traffic into the bridge.
2. **Stop the stack:** `docker compose down` removed the clashing network.
3. **Change the default pools:** edit `/etc/docker/daemon.json` so new networks come from a range the company never uses, then `sudo systemctl restart docker` in a maintenance window.
4. **Pin subnets in Compose:** add explicit `ipam` subnets so a future Docker change cannot surprise anyone.
5. **Verify:** `docker compose up -d`, then `docker run --rm --network ordersync_backend alpine:3.20 nc -zv -w 3 172.18.4.20 5432` reports the port open.

```json
{
  "bip": "10.29.0.1/24",
  "default-address-pools": [
    { "base": "10.30.0.0/16", "size": 24 }
  ]
}
```

*`bip` moves docker0 off 172.17.0.0/16. `default-address-pools` makes every new network a /24 carved from 10.30.0.0/16.*

```plaintext
default via 10.20.1.1 dev ens5 proto dhcp src 10.20.1.15 metric 100
10.29.0.0/24 dev docker0 proto kernel scope link src 10.29.0.1 linkdown
10.30.10.0/24 dev br-71c0d4e9a2f6 proto kernel scope link src 10.30.10.1
10.30.11.0/24 dev br-c2e85b0f13d4 proto kernel scope link src 10.30.11.1
```

That is the output of `ip route` after the fix. No local route touches 172.18 any more, so traffic to the warehouse VPC goes out through the default route. The backlog of 2,300 shipments synced in four minutes, and the same Compose file now runs on three other instances without a single clash.

> 💡 **What changed**
> 
> Docker never did anything wrong. A bridge is a real Linux network with a real route on the host, so its subnet must be planned like any other network in the company. Pick ranges on purpose instead of letting Docker pick them.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: containers on the same bridge talk directly, no -p needed.
- Reality: user defined bridges give DNS by name, the default bridge does not.
- Reality: a bridge subnet adds a real route on the host and can clash.
- Reality: a bridge only works on one host; multi host needs overlay or Kubernetes.

**❌ Cons**

- Myth: you must publish a port for one container to call another.
- Myth: all bridge networks behave the same as the default one.
- Myth: Docker networks are virtual and cannot affect host routing.
- Myth: a bridge network can connect containers across servers.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the default bridge for an app | Names do not resolve, links feel needed | Create a user defined network |
| Hardcoding container IPs | The next recreate changes the IP | Use service or container names |
| Letting Docker pick subnets near the VPC | Routes clash and traffic never leaves the host | Set default-address-pools and pin subnets |
| Publishing the database port to the host | The DB becomes reachable from outside | Keep it on an internal backend network |
| Expecting a bridge to span two hosts | Containers on other servers are unreachable | Use overlay networks or Kubernetes |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a bridge network? | A Linux bridge on one host, veth pairs, private subnet, NAT out |
| Default vs user defined bridge? | DNS by name, isolation and live connect only on user defined |
| How do containers resolve names? | Embedded DNS at 127.0.0.11 on user defined networks |
| How does outbound traffic work? | MASQUERADE NAT rules rewrite the source to the host IP |
| Docker broke access to a VPC. Why? | A bridge subnet overlaps the VPC CIDR; fix pools and pin subnets |

#### A weak answer and a strong one

> Bridge is the default network in Docker and containers use it to talk to each other.

> A bridge network is a Linux bridge on one host. Each container gets a veth pair with eth0 on a private subnet, the host does NAT for outbound traffic, and published ports are forwarded in with DNAT. I always use user defined bridges because they give DNS by name through 127.0.0.11. I once debugged a Compose network that took 172.18.0.0/16 and blocked a peered VPC, so I now set default-address-pools on every host.

The strong answer explains the mechanism, picks the right kind of bridge with a reason, and ends with a real incident.

---

## 10. Try This Today

About 15 minutes on Docker Desktop, WSL or a free tier Linux VM.

- **See the gap:** run `docker run -d --name r1 redis:7-alpine`, then `docker run --rm alpine:3.20 ping -c 1 r1` and watch it fail.
- **Fix it:** run `docker network create lab`, `docker network connect lab r1`, then `docker run --rm --network lab alpine:3.20 ping -c 1 r1`.
- **Look inside:** run `docker run --rm --network lab alpine:3.20 cat /etc/resolv.conf` and find 127.0.0.11.
- **On a Linux host:** run `ip route` and match every `br-` line to a network from `docker network ls`.
- **Clean up:** `docker rm -f r1` and `docker network rm lab`.

---

## 11. Key Takeaways

- A bridge network is a software switch on one host, with veth pairs and NAT doing the work.
- The default bridge (docker0, 172.17.0.0/16) has no name resolution; user defined bridges do.
- Embedded DNS at 127.0.0.11 lets containers use names, so never hardcode container IPs.
- Every bridge adds a real host route, so plan subnets with default-address-pools and pinned ranges.
- Container to container traffic on one bridge needs no published ports.
- Next up is **Host Network**, which removes the bridge entirely and puts a container straight on the host's own network stack.
