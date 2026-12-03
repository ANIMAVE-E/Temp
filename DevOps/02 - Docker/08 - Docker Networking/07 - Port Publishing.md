# Port Publishing

*Docker › Docker Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-port-publishing

Rudra ran infrastructure for a small logistics startup in Ahmedabad that tracked about 2,500 delivery bikes. To save money, the team had moved off managed services onto three Ubuntu droplets in a Bengaluru data centre. Each droplet ran Docker Compose with an API, a worker and a Redis container. To debug queues from a laptop, someone had added `ports: ["6379:6379"]` to Redis. Rudra was not worried. UFW was active on every droplet, and `ufw status` clearly said *6379 DENY Anywhere*.

On a Monday morning the API's p95 latency jumped from 80 ms to 4 seconds. `htop` showed a process called `kdevtmpfsi` eating 390% CPU, and Redis had a strange new key pointing at a cron job. A bot scanning the internet had found an open Redis with no password and used it to drop a crypto miner. Cleaning three servers took Rudra 9 hours, the ops team missed 600 delivery updates, and the founders asked how a port blocked by the firewall was open at all. The answer is how Docker publishes ports.

![Map of this topic. A black header node reads Port Publishing and points to six parts in a dashed box. What publishing does, mapping a host port to a container. Every way to publish: -p, -P, ranges and UDP. Compose long syntax with host_ip and protocol. The firewall surprise, where UFW does not apply. Checking what is open with docker port, ss and iptables. And interview questions, what they really ask.](../images/docker-port-publishing/1796023292432-731404326.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Port Publishing Is

> 💡 **In one line**
> 
> Port publishing tells Docker to accept traffic on a port of the host and forward it to a port inside a container, so clients outside the Docker network can reach a service that would otherwise be visible only to other containers.

In the last two topics, containers talked to each other on inner ports with no publishing at all. Publishing is only about the outside world: your browser, a load balancer, a monitoring server, an attacker's scanner. Docker sets this up with packet rewriting rules in the Linux kernel, and on Linux it also starts a small helper called `docker-proxy` for cases the rules cannot cover, such as traffic to localhost.

An earlier topic on port mapping covered the `-p host:container` form and binding to interfaces. This topic goes further: every publishing option you will meet, how to see what is really open, and why your host firewall may not be doing what you think.

> A published port is a door in the host's wall. Every door you open should have a reason and a lock.

---

## 2. Every Way to Publish

| Flag | What it does | Typical use |
|---|---|---|
| -p 8080:80 | Host 8080 on all interfaces to container 80 | A web app behind a cloud firewall |
| -p 127.0.0.1:6379:6379 | Only reachable from the host itself | Debugging over an SSH tunnel |
| -p 80 | Container 80 to a random free host port | Quick tests with no conflicts |
| -P | Every EXPOSEd port to random host ports | Test runners starting many copies |
| -p 5353:53/udp | UDP instead of the default TCP | DNS, syslog, game servers |
| -p 9000-9002:9000-9002 | A range of ports, mapped one to one | Apps that listen on several ports |

Random ports come from the host's ephemeral range in `/proc/sys/net/ipv4/ip_local_port_range`, which is 32768 to 60999 on most distributions. Use `docker port` to find out what you got.

```bash
docker run -d --name web -P nginx:1.27-alpine
docker port web
```

*-P publishes the port the nginx image EXPOSEs, which is 80.*

On an Ubuntu 24.04 host with Docker Engine 27 the output looks like this; the port number will differ.

```plaintext
80/tcp -> 0.0.0.0:32768
80/tcp -> [::]:32768
```

Two lines appear because Docker publishes on IPv4 and IPv6 by default. If you try to publish a host port that is already taken, the container is created but fails to start with `Bind for 0.0.0.0:8080 failed: port is already allocated`. Find the owner with `docker ps --filter publish=8080` or `sudo ss -ltnp 'sport = :8080'`.

---

## 3. Publishing in Docker Compose

The short syntax `"8080:80"` is fine for most services. The long syntax spells out every field, which makes reviews easier and mistakes like Rudra's harder to miss.

```yaml
services:
  api:
    image: fleet-api:3.4.0
    ports:
      - target: 8000
        published: "443"
        host_ip: 0.0.0.0
        protocol: tcp
  redis:
    image: redis:7.4
    ports:
      - target: 6379
        published: "6379"
        host_ip: 127.0.0.1
        protocol: tcp
  metrics:
    image: prom/statsd-exporter:v0.28.0
    ports:
      - "127.0.0.1:9125:9125/udp"
```

*compose.yaml with the long syntax for TCP services and a short string for a UDP port.*

- **target:** the port the process listens on inside the container.
- **published:** the host port. Quote it, since Compose accepts ranges like `"9000-9002"` here.
- **host_ip:** which host interface to bind. `127.0.0.1` keeps Redis off every public interface.
- **protocol:** `tcp` or `udp`. A port published as TCP does not carry UDP, and the other way round.

> **Note**
> 
> Quote short port strings in Compose YAML. An unquoted value like 22:22 can be read by some YAML 1.1 parsers as a base 60 number, which is a confusing bug to chase.

---

## 4. How a Published Port Really Works

With the default iptables backend, publishing adds a DNAT rule in the `nat` table that rewrites the destination from `host:6379` to `172.17.0.2:6379`. The packet is then routed to the container through the `FORWARD` chain, not delivered to the host through `INPUT`.

![Path of a packet to a published port from top to bottom. A client on the internet connects to host port 6379. In nat PREROUTING, the DOCKER chain rewrites the address, shown in yellow. The packet then goes through the FORWARD chain, first DOCKER-USER and then Docker's own rules, also in yellow. It reaches the container at 172.17.0.2 port 6379, shown in black. A dotted side branch from PREROUTING points to a grey node saying UFW INPUT rules never see this packet.](../images/docker-port-publishing/1796023293416-263919104.png)

*The address is rewritten before the host's INPUT rules run, so UFW never gets a say.*

That is the whole surprise. UFW mostly writes rules for `INPUT`, traffic addressed to the host itself. After DNAT, a packet for a published port is addressed to a container, so it goes through `FORWARD`, where Docker's rules accept it. Docker's own documentation warns that publishing ports bypasses UFW for exactly this reason. Firewalld behaves differently because Docker adds its bridges to a `docker` zone, but the safe habit is the same everywhere: do not rely on the host firewall to hide a published port.

---

## 5. Checking What Is Actually Open

Never trust a config file or a firewall summary alone. Ask the host and test from outside.

```bash
sudo ss -ltnp | grep docker-proxy
sudo iptables -t nat -L DOCKER -n
sudo ufw status
```

*Who is listening, what Docker rewrites, and what UFW claims.*

On Rudra's droplet before the fix, the output looked like this (trimmed, Docker Engine 27 with the iptables backend).

```plaintext
LISTEN 0      4096         0.0.0.0:6379       0.0.0.0:*    users:(("docker-proxy",pid=2214,fd=7))
LISTEN 0      4096         0.0.0.0:443        0.0.0.0:*    users:(("docker-proxy",pid=2198,fd=7))

Chain DOCKER (2 references)
target     prot opt source               destination
DNAT       tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:443 to:172.18.0.3:8000
DNAT       tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:6379 to:172.18.0.2:6379

Status: active
To                         Action      From
22/tcp                     ALLOW       Anywhere
443/tcp                    ALLOW       Anywhere
6379                       DENY        Anywhere
```

UFW says DENY, yet the DNAT rule for 6379 is live on `0.0.0.0`. The only test that settles it is from a machine outside, such as your laptop: `nc -zv 203.0.113.10 6379`. If it says *succeeded*, the port is open to the world whatever the firewall summary claims.

---

## 6. Choosing How to Publish

Most of these decisions come down to one question: who actually needs to reach this port?

![Decision tree. A black node asks who must reach this port. Three branches. Only other containers: do not publish at all, shown in yellow as the default. Only this host: publish on 127.0.0.1, for example -p 127.0.0.1:6379:6379. Real users: publish, for example -p 443:8443, plus a cloud firewall such as a security group.](../images/docker-port-publishing/1796023294227-532210164.png)

*Start from the least exposure and add only what a real client needs.*

- **Only other containers:** the API reaches Redis on the shared network as `redis:6379`. No publishing needed.
- **Only this host:** bind to `127.0.0.1`. To debug from a laptop, use `ssh -L 6379:127.0.0.1:6379 rudra@droplet` instead of opening the port.
- **Real users:** publish only the front door, usually 80 and 443 or a port behind a load balancer, and filter it with a cloud firewall or security group outside the host.

If you must filter published ports on the host, put rules in the `DOCKER-USER` chain, which Docker evaluates before its own rules and never overwrites. Because the address is already rewritten there, match the original port with conntrack.

```bash
sudo iptables -I DOCKER-USER -i eth0 -p tcp -m conntrack --ctorigdstport 6379 --ctdir ORIGINAL -j DROP
```

*Drop outside traffic to published port 6379 on eth0. Save it with netfilter-persistent so it survives reboots.*

---

## 7. Rudra's Fix, Step by Step

1. **Contain:** stop the Redis containers, kill the miner, and rotate every secret Redis could see.
2. **Rebuild:** recreate the droplets from clean images rather than trusting a cleaned server.
3. **Stop publishing Redis:** remove the Redis `ports` entry; the API already used `redis:6379` on the Compose network.
4. **Require a password:** start Redis with `--requirepass` from a secret, so a future mistake is not instantly fatal.
5. **Add an outer firewall:** a cloud firewall on the droplets that allows only 22 from the office VPN and 443 from anywhere.
6. **Prove it:** `nc -zv` from a laptop to 6379 now times out, and a weekly `nmap` scan of all three hosts shows only 22 and 443.

> 💡 **What changed**
> 
> UFW was never broken; it simply does not see packets for published ports. Rudra stopped treating publishing as harmless and started treating each published port as a public door, with the firewall living outside the host where Docker cannot route around it.

---

## 8. Common Myths

**✅ Pros**

- Reality: published ports are DNATed before UFW's INPUT rules, so UFW does not block them.
- Reality: containers on a shared network need no published ports to talk.
- Reality: -p 6379:6379 binds every interface, including public ones.
- Reality: only a test from outside the host proves a port is closed.

**❌ Cons**

- Myth: if ufw status says DENY, a published port is blocked.
- Myth: every service in a Compose file needs a ports entry.
- Myth: -p 6379:6379 is safe because the server is new and unknown.
- Myth: the config file shows exactly which ports are open.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Publishing databases and caches on all interfaces | Bots find them within hours and abuse them | Do not publish, or bind to 127.0.0.1 |
| Trusting UFW for published ports | Traffic bypasses UFW through DNAT and FORWARD | Use a cloud firewall or DOCKER-USER rules |
| Publishing TCP for a UDP service | Clients time out with no clear error | Add /udp to the mapping |
| Hard coding host ports in parallel test runs | Second run fails with port is already allocated | Use -P or -p with only the container port |
| Opening a port just to debug from a laptop | Temporary ports stay open for months | Use an SSH tunnel to a 127.0.0.1 binding |

---

## 10. Interview Questions on This Topic

Security minded interviewers love this topic, because the UFW trap is a real production incident pattern.

| Question | What a strong answer includes |
|---|---|
| What does -p 8080:80 do? | Host 8080 on all interfaces forwarded to container 80 through DNAT |
| Difference between -p and -P? | -p is explicit; -P maps every EXPOSEd port to random ephemeral host ports |
| Why can UFW fail to block a published port? | DNAT in PREROUTING sends it to FORWARD, not INPUT, where Docker accepts it |
| How would you restrict a published port? | Bind 127.0.0.1, do not publish, cloud firewall, or DOCKER-USER rules |
| How do you check what a container publishes? | docker port, docker ps, ss -ltnp, and a test from outside |

#### A weak answer and a strong one

> Publishing makes the container port available on the host, and then I open it or close it with the firewall.

> Publishing creates a DNAT rule so host traffic on that port is forwarded to the container, plus docker-proxy for localhost. Because the packet goes through FORWARD instead of INPUT, UFW does not filter it. So I publish only what real clients need, bind internal tools to 127.0.0.1, keep databases unpublished on the container network, and put the real firewall outside the host. I learned this cleaning a crypto miner off an exposed Redis.

The strong answer explains the mechanism, names the trap and gives a clear policy, which is what interviewers want to hear before trusting someone with production servers.

---

## 11. Try This Today

Use a free tier Ubuntu instance on AWS or any spare Linux VM. Docker Desktop on a laptop will not show the UFW behaviour. About 25 minutes.

- **Publish and inspect:** run `docker run -d --name web -P nginx:1.27-alpine`, then `docker port web` and `sudo ss -ltnp`.
- **See the trap:** enable UFW with only SSH allowed, publish nginx with `-p 8080:80`, and open `http://your-ip:8080` from your laptop. It loads. Make sure the security group allows 8080 for this test, then remove it.
- **Lock it down:** recreate it with `-p 127.0.0.1:8080:80` and confirm the browser now fails while `curl localhost:8080` on the host works.
- **Clean up:** remove the container, close the security group rule and disable anything you opened.

---

## 12. Key Takeaways

- Publishing exposes a container port on the host; containers on a shared network never need it to talk to each other.
- -p maps explicitly, -P maps every EXPOSEd port to random ports, and /udp and ranges are supported.
- Published ports are DNATed and routed through FORWARD, so UFW's INPUT rules do not block them.
- Bind internal tools to 127.0.0.1, leave databases unpublished, and put the real firewall outside the host or in DOCKER-USER.
- Verify with docker port, ss and a test from outside, never with the config file alone.
- Next up is **Expose vs Publish**, which separates the EXPOSE instruction in a Dockerfile from actually publishing a port, and shows when each one matters.
