# Custom Networks

*Docker › Docker Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-custom-networks

Aarav was a DevOps engineer at a logistics startup in Gurugram that tracked about 2,400 trucks across North India. The shipments API ran in Docker on three EC2 instances. Its main database lived in the company's own warehouse data centre in Manesar, reached over an AWS Site-to-Site VPN on the range `172.20.0.0/16`. For a year everything just worked.

Then on a Tuesday afternoon a developer added a reporting tool to one server with a new Compose file. Within seconds the shipments API on that server could not reach the database. Health checks failed, the load balancer pulled the instance, and the other two servers struggled with the extra traffic. For 52 minutes, about 3,100 delivery status updates sat in a retry queue while drivers called the support line. Aarav finally ran `ip route` and saw it: Docker had created the new network on `172.20.0.0/16`, the same range as the VPN, and the host was now sending database traffic into an empty bridge. Nothing was broken in the code. The network had simply been created with whatever Docker picked.

![Map of this topic. A black header node reads Custom Networks and points to six parts in a dashed box. docker network create with subnet, gateway and labels. Subnet collisions and daemon.json address pools. Internal networks with no way out to the internet. Aliases and static IPs, with connect and disconnect. Drivers beyond bridge: overlay, macvlan and ipvlan. And interview questions, what they really ask.](../images/docker-custom-networks/1796028279304-931827054.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Custom Network Is

> 💡 **In one line**
> 
> A custom network is a Docker network you create yourself with `docker network create`, choosing its driver, subnet, gateway, labels and isolation, so containers that should talk share it, containers that should not stay apart, and its addresses never clash with the rest of your infrastructure.

Docker gives you three networks out of the box: `bridge`, `host` and `none`. Everything else is a custom network, also called a user defined network. You already know the biggest reason to create one: containers on it can find each other by name through Docker's embedded DNS at `127.0.0.11`, which the default bridge does not offer.

This topic is about the next step. A network created with defaults works, but Docker decides its subnet, its bridge name and whether it can reach the internet. On a laptop that is fine. On a server connected to a VPC, a VPN and a corporate network, those defaults are exactly what hurt Aarav.

> Defaults are decisions someone else made without seeing your network diagram.

---

## 2. Creating a Network With Explicit Options

Here is the command Aarav now uses for the shipments stack. Every option is chosen on purpose.

```bash
docker network create \
  --driver bridge \
  --subnet 10.201.10.0/24 \
  --gateway 10.201.10.1 \
  --ip-range 10.201.10.128/25 \
  --label team=shipping \
  -o com.docker.network.bridge.name=br-shipping \
  shipping-net
```

*Creates a bridge network with a fixed subnet, a known gateway, a smaller range for automatic IPs and a readable Linux bridge name.*

- **--driver bridge:** a single host network backed by a Linux bridge. It is the default, but writing it makes the intent clear.
- **--subnet 10.201.10.0/24:** the address block for this network, 254 usable addresses. Pick it from a range nobody else in the company uses.
- **--gateway 10.201.10.1:** the address of the bridge on the host. Containers use it as their default route.
- **--ip-range 10.201.10.128/25:** Docker hands out automatic IPs only from .128 to .255, which leaves the lower half free for fixed addresses.
- **--label team=shipping:** metadata you can filter on later, for clean up scripts and audits.
- **-o com.docker.network.bridge.name:** names the Linux bridge `br-shipping` instead of `br-` plus random characters, so `ip route` is readable. Linux limits interface names to 15 characters.

Check what Docker actually created:

```bash
docker network inspect shipping-net --format '{{json .IPAM.Config}}'
ip route | grep br-shipping
```

On an Ubuntu 24.04 host with Docker Engine 27 the output looks like this:

```plaintext
[{"Subnet":"10.201.10.0/24","IPRange":"10.201.10.128/25","Gateway":"10.201.10.1"}]
10.201.10.0/24 dev br-shipping proto kernel scope link src 10.201.10.1
```

---

## 3. Why Subnets Collide and How to Stop It

When you create a network without `--subnet`, Docker takes the next free block from its default address pools: `172.17.0.0/16` through `172.31.0.0/16`, then `/20` blocks from `192.168.0.0/16`. The default bridge takes 172.17, the next network 172.18, then 172.19, then 172.20. Docker skips ranges that overlap routes on the host's own interfaces, but it cannot see networks that sit behind the default route, such as a VPN, a peered VPC or the office LAN.

![Diagram of the collision from top to bottom. A white node, the API container, calls 172.20.4.25 on port 5432. That goes to a yellow node, the host routing table, which now has 172.20.0.0/16 on dev br-3a9f. A solid arrow goes to a grey node, Docker bridge br-3a9f, where nobody is listening and packets are lost. A dashed arrow labelled never used goes to a white node, the VPN to the warehouse, where the real database lives.](../images/docker-custom-networks/1796028280211-795784042.png)

*The more specific Docker route beats the default route, so database traffic goes into an empty bridge.*

The real fix is to tell Docker which ranges it may use at all. That lives in `/etc/docker/daemon.json`.

```json
{
  "bip": "10.200.0.1/24",
  "default-address-pools": [
    { "base": "10.201.0.0/16", "size": 24 }
  ]
}
```

*/etc/docker/daemon.json: the default bridge moves to 10.200.0.0/24, and every new network gets a /24 from 10.201.0.0/16.*

- **bip:** the address and size of `docker0`, the default bridge.
- **default-address-pools:** where Docker picks subnets for new networks. A /16 base split into /24 blocks gives 256 networks.
- **Restart needed:** `sudo systemctl restart docker` applies it. Existing networks keep their old subnets until you remove and recreate them.

> **Note**
> 
> Agree on a Docker range with your network team and write it down. Aarav's company reserved 10.200.0.0/15 for Docker on every host, and the cloud team now checks that no VPC or VPN ever uses it.

---

## 4. Internal Networks and Containers on Two Networks

Add `--internal` and Docker creates the network without a route to the outside. Containers on it can talk to each other, but cannot reach the internet, and no port on it can be published to the host.

```bash
docker network create --internal --subnet 10.201.2.0/24 backend-net
docker network create --subnet 10.201.1.0/24 frontend-net
docker run -d --name db --network backend-net -e POSTGRES_PASSWORD=devpass postgres:16
docker run -d --name api --network frontend-net shipments-api:3.4.0
docker network connect backend-net api
docker run -d --name proxy --network frontend-net -p 443:443 nginx:1.27-alpine
```

*The database sits on an internal network. The API joins both. The proxy only sees the frontend.*

A container connected to two networks gets one interface on each. Here `api` has `eth0` on frontend-net and `eth1` on backend-net. The proxy can reach `api` but not `db`, and `db` cannot call out to the internet at all.

![Layout after the fix from top to bottom. A black node, the daemon.json pool 10.201.0.0/16 in /24 blocks, points to two networks: a white frontend-net on 10.201.1.0/24 and a yellow backend-net marked internal on 10.201.2.0/24. In the bottom row, frontend-net connects to proxy with port 443 published and to api. Backend-net connects to api, shown in yellow as on both networks, and to db, which is on the backend only.](../images/docker-custom-networks/1796028280924-677653018.png)

*Two networks, one shared container. Membership decides who can talk to whom.*

---

## 5. Aliases, Static IPs and Changing Membership

#### Network aliases

An alias is an extra DNS name on one network. Two containers can share an alias, and Docker's DNS returns both IPs, a simple round robin.

```bash
docker run -d --network shipping-net --network-alias tracker --name tracker-1 tracker:1.8
docker run -d --network shipping-net --network-alias tracker --name tracker-2 tracker:1.8
docker run --rm --network shipping-net alpine:3.20 nslookup tracker
```

```plaintext
Server:		127.0.0.11
Address:	127.0.0.11:53

Non-authoritative answer:
Name:	tracker
Address: 10.201.10.130
Name:	tracker
Address: 10.201.10.131
```

#### Static IPs

Use `--ip` only when something outside Docker needs a fixed address, such as a firewall rule. It works only on a network whose subnet you set yourself, and it should come from outside the `--ip-range` so Docker never hands it to another container.

```bash
docker run -d --name gps-ingest --network shipping-net --ip 10.201.10.20 gps-ingest:2.1
```

#### Joining, leaving and cleaning up

```bash
docker network connect --alias reports shipping-net report-builder
docker network disconnect shipping-net report-builder
docker network ls --filter label=team=shipping
docker network rm shipping-net
docker network prune --filter until=24h
```

*Connect and disconnect work on running containers. `rm` refuses while containers are still attached. `prune` removes unused networks older than a day.*

---

## 6. Drivers Beyond Bridge

Most custom networks use the bridge driver. The others solve specific problems.

| Driver | Scope | What it does | When to use it |
|---|---|---|---|
| bridge | One host | Private subnet behind a Linux bridge with NAT | Almost every single server setup |
| overlay | Many hosts | Joins containers across Swarm nodes over VXLAN | Docker Swarm services; add --attachable for plain containers |
| macvlan | One host, real LAN | Each container gets its own MAC and LAN address | Legacy apps that must look like physical machines |
| ipvlan | One host, real LAN | Containers share the host MAC with own IPs | Switches that limit MAC addresses per port |
| host and none | Built in only | Share the host stack, or no network | You cannot create extra networks with these |

Kubernetes does not use Docker networks at all; it uses CNI plugins such as Calico or Cilium. Custom Docker networks matter for single hosts, Compose, CI runners and Swarm.

---

## 7. Aarav's Fix, Done Properly

1. **Find the overlap:** `ip route` showed `172.20.0.0/16 dev br-3a9f` on the broken server, the same range as the VPN.
2. **Stop the bleeding:** `docker compose down` for the reporting tool removed its network and the route. The API recovered within a minute.
3. **Agree a range:** the network team reserved 10.200.0.0/15 for Docker on every host.
4. **Set daemon.json** with `bip` and `default-address-pools` on all three servers, then restarted Docker one server at a time behind the load balancer.
5. **Recreate networks:** removed and recreated the old 172.x networks so they picked addresses from the new pool.
6. **Split the stack:** frontend-net for proxy and API, an internal backend-net for the local Redis cache, with explicit subnets in the Compose file.
7. **Add a guard:** a CI check fails any Compose file whose subnet is not inside 10.200.0.0/15.

```yaml
networks:
  frontend-net:
    driver: bridge
    ipam:
      config:
        - subnet: 10.201.1.0/24
          gateway: 10.201.1.1
  backend-net:
    driver: bridge
    internal: true
    ipam:
      config:
        - subnet: 10.201.2.0/24
```

*The networks section of the new Compose file. Services list these networks by name.*

Two months later the same developer added another reporting tool. It got `10.201.3.0/24`, the VPN never noticed, and all 2,400 trucks kept reporting their positions without a single gap.

> 💡 **What changed**
> 
> Docker did not get smarter. Aarav stopped letting Docker guess and gave it a range that the whole company had agreed never to use anywhere else.

---

## 8. Common Myths

**✅ Pros**

- Reality: custom means you chose the options; most custom networks still use the bridge driver.
- Reality: Docker avoids host routes, but cannot see VPN or peered ranges behind the default route.
- Reality: --internal blocks the way out; membership still decides who can reach whom inside.
- Reality: daemon.json pools only affect new networks, so old ones must be recreated.

**❌ Cons**

- Myth: a custom network is a special fourth driver.
- Myth: Docker always picks a subnet that is safe for your company network.
- Myth: an internal network means every container on it is protected from the others.
- Myth: changing daemon.json moves existing networks to the new range.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving subnets to Docker on VPN hosts | A new network hijacks routes to real systems | Set default-address-pools and explicit subnets |
| Static IP from inside --ip-range | Docker may give the same IP to another container | Keep fixed IPs outside the automatic range |
| Putting every service on one network | A hacked proxy can reach the database | Split frontend and internal backend networks |
| Bridge name longer than 15 characters | Network creation fails | Use short names like br-shipping |
| Expecting -p to work on an internal network | Nothing is published to the host | Publish through a container on a normal network |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why create a custom network? | Name based DNS, chosen subnet, isolation, labels, control over egress |
| How do Docker subnets clash with VPNs? | Default pools 172.17 to 172.31, more specific route wins, fix with default-address-pools |
| What does --internal do? | No route out, no published ports, members still talk to each other |
| How does one container join two networks? | docker network connect, one interface per network |
| When would you set a static IP? | Only for outside rules, on a user set subnet, outside --ip-range |
| bridge vs overlay vs macvlan? | Single host, multi host over VXLAN, real LAN addresses |

#### A weak answer and a strong one

> A custom network is a network you create with docker network create so containers can talk to each other.

> It is a user defined network where I choose the driver, subnet, gateway and whether it is internal. Containers on it resolve each other by name through 127.0.0.11. On servers I always set default-address-pools in daemon.json, because Docker's 172.x pools can overlap a VPN and steal its routes. I split stacks into a frontend network and an internal backend network so only the API can reach the database.

The strong answer goes past the definition into the production problems custom networks solve, with one concrete failure the candidate knows how to prevent.

---

## 11. Try This Today

About 20 minutes on Docker Desktop, any Linux VM or the free Play with Docker site.

- **Create:** `docker network create --subnet 10.201.10.0/24 --ip-range 10.201.10.128/25 lab-net` and inspect its IPAM config.
- **Aliases:** start two Alpine containers with `--network-alias web` and run `nslookup web` from a third.
- **Internal:** create an internal network and try `wget -qO- https://example.com` from a container on it.
- **Collisions:** run `ip route` on a Linux host before and after creating three networks without `--subnet`, and note which 172.x ranges appear.

---

## 12. Key Takeaways

- A custom network is one you create with chosen driver, subnet, gateway, labels and isolation.
- Docker's default pools are 172.17 to 172.31 and parts of 192.168, which can overlap VPNs and peered VPCs.
- Set `default-address-pools` and `bip` in daemon.json on every server, then recreate old networks.
- `--internal` removes the way out; splitting frontend and backend networks limits who can reach the database.
- Use aliases for shared names and static IPs only outside the automatic range.
- Next up is **Container-to-Container Communication**, which follows a request from one container to another by name, through Docker's DNS and across the bridge, and shows how to debug it when it fails.
