# Host Network

*Docker › Docker Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-host-network

Kartik ran infrastructure for a payments company in Hyderabad that processed UPI callbacks for about 300 merchants. There were 40 EC2 instances, and each one ran a monitoring agent in Docker: Prometheus node_exporter, started with a neat `docker run -d -p 9100:9100 prom/node-exporter`. Grafana dashboards showed CPU, memory and network for every server. They looked calm every single day.

Then came a festive sale. At 8:05 PM the callback error rate jumped, and for 35 minutes about 18,000 merchant callbacks failed or timed out. The on call team stared at Grafana. CPU was at 40%. Memory was fine. Network traffic showed a flat line of a few kilobytes per second on every server. Only when a senior engineer ran `sar -n DEV 1` directly on one box did the truth appear: the network card was pushing 900 Mbps, close to what that instance type could sustain, and packets were being dropped.

The dashboards had never been measuring the servers at all. They had been measuring the tiny private network of the node_exporter container itself. The fix was one setting called host networking, and this topic explains what it does, when it is the right tool and why it is dangerous as a default.

![Map of this topic. At the top is Host Network. Below it are six parts: no network walls because the container shares the host stack, when to use it for agents and many ports, bridge versus host and the request path, Kartik's blind graphs and the proper fix, how to run it and check it with --network host and Compose, and the interview questions people really ask.](../images/docker-host-network/1796028463907-924647587.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Host Networking Means

> 💡 **In one line**
> 
> With the host network driver, a container skips its own network namespace and uses the host's network stack directly: the same interfaces, the same IP addresses and the same ports, with no bridge, no NAT and no port mapping in between.

Normally every container gets a private network namespace with its own `eth0`, its own IP like `172.17.0.2` and its own set of ports. With `--network host`, Docker does not create that namespace. A process inside the container that listens on port 80 is listening on port 80 of the server itself, exactly as if it had been started outside Docker.

Everything else stays isolated as usual. The container still has its own file system, its own process namespace and its own cgroup limits. Only the network wall is removed.

> Bridge mode gives a container its own little network. Host mode lets it sit directly on the server's network.

---

## 2. Bridge vs Host: The Request Path

The difference is easiest to see by following one request.

![Two rows comparing request paths. Top row, bridge mode: a client calls host port 8080, a DNAT rule forwards 8080 to 172.17.0.2 port 80, and the request reaches a bridge container, shown in yellow, with its own eth0 and its own ports. Bottom row, host mode: a client calls host port 80, the request goes through the shared host network stack with no NAT, shown in yellow, and reaches the host mode container, shown in black, where nginx is bound directly to port 80.](../images/docker-host-network/1796028464910-495313744.png)

*Bridge mode translates addresses. Host mode has nothing to translate.*

|  | Bridge network | Host network |
|---|---|---|
| Container IP | Private, such as 172.17.0.2 | The host's own IPs |
| Port mapping | -p 8080:80 needed for outside access | None, -p is ignored |
| NAT | DNAT in, MASQUERADE out | No NAT at all |
| Port conflicts | Two containers can both use 80 inside | Only one process can bind each host port |
| Sees host interfaces | No, only its own eth0 | Yes, every interface |
| Reaches host 127.0.0.1 services | No | Yes |
| DNS by container name | Yes on user defined networks | No, uses the host's DNS settings |
| Works on Docker Desktop | Yes | Limited, opt in on newer releases |

On Docker Desktop for Mac and Windows, the host is really a small Linux VM, not your laptop. Newer releases offer host networking as an opt in setting with limits, so treat host mode as a Linux server feature first and check the docs for your Desktop version.

---

## 3. Running a Container on the Host Network

Try it with nginx on any Linux server. The outputs below are from an Ubuntu 24.04 EC2 instance; your process IDs and addresses will differ.

```bash
docker run -d --name web --network host nginx:alpine
curl -sI http://localhost:80 | head -1
sudo ss -ltnp 'sport = :80'
```

*No -p flag. nginx binds port 80 of the server directly, and `ss` on the host shows the nginx processes themselves.*

```plaintext
HTTP/1.1 200 OK
State  Recv-Q Send-Q Local Address:Port Peer Address:Port Process
LISTEN 0      511          0.0.0.0:80        0.0.0.0:*     users:(("nginx",pid=4821,fd=6),("nginx",pid=4790,fd=6))
LISTEN 0      511             [::]:80           [::]:*     users:(("nginx",pid=4821,fd=7),("nginx",pid=4790,fd=7))
```

In bridge mode, a published port shows up in `ss` as `docker-proxy` or not at all, because NAT rules do the forwarding. Here the real nginx process owns the socket.

#### What the container can see

```bash
docker run --rm --network host alpine:3.20 ls /sys/class/net
docker run --rm alpine:3.20 ls /sys/class/net
```

```plaintext
docker0  ens5  lo
eth0  lo
```

The first container sees the server's real interfaces, including `ens5`, the EC2 network card. The second, on the default bridge, sees only its own `eth0` and loopback.

#### Flags that do nothing in host mode

```bash
docker run -d --name web2 --network host -p 8080:80 nginx:alpine
docker logs web2 2>&1 | grep -m1 'Address in use'
```

```plaintext
WARNING: Published ports are discarded when using host network mode
2026/11/30 09:12:44 [emerg] 1#1: bind() to 0.0.0.0:80 failed (98: Address in use)
```

Two lessons in one. Docker warns that `-p` is thrown away, and the second nginx dies because the first one already owns port 80 on the host. In host mode, port conflicts are your problem, just like with normal processes.

---

## 4. Host Mode in Compose and Kubernetes

In Compose you use `network_mode: host` instead of a `networks:` list. This is the setup Kartik rolled out to all 40 servers.

```yaml
services:
  node-exporter:
    image: prom/node-exporter:v1.8.2
    network_mode: host
    pid: host
    restart: unless-stopped
    volumes:
      - /:/host:ro,rslave
    command:
      - --path.rootfs=/host
```

*Host network for real interface stats, host PID namespace for real process counts, and the root file system mounted read only for disk stats.*

- **network_mode: host:** node_exporter now reads the host's network counters and listens on port 9100 of the server itself.
- **pid: host:** a separate setting that shares the host's process list. Host networking does not imply it.
- **No ports: section:** it would be ignored anyway. Access to 9100 is controlled by the security group and host firewall.

Kubernetes has the same idea as a pod field. Monitoring agents and some CNI components run this way, usually as a DaemonSet.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: node-exporter
  namespace: monitoring
spec:
  hostNetwork: true
  dnsPolicy: ClusterFirstWithHostNet
  containers:
    - name: node-exporter
      image: prom/node-exporter:v1.8.2
      ports:
        - containerPort: 9100
          hostPort: 9100
```

*`dnsPolicy: ClusterFirstWithHostNet` keeps cluster DNS working for a pod that uses the node's network.*

---

## 5. When Host Networking Is the Right Tool

- **Host monitoring agents:** node_exporter, log shippers and network probes that must see the real interfaces and traffic counters.
- **Huge port ranges:** voice and video servers such as SIP and RTP media gateways that use thousands of UDP ports. Publishing a range like `-p 16384-32768:16384-32768/udp` makes Docker set up forwarding for every port, which is slow and heavy.
- **Protocols that dislike NAT:** SIP puts IP addresses inside its messages, so a private 172.17 address leaking out breaks calls.
- **Very latency sensitive paths:** skipping NAT removes a small amount of per packet work. Measure before assuming it matters for a normal web app.

> **Note**
> 
> For an ordinary web API, host mode rarely buys anything worth its risks. Bridge networking with published ports is the sensible default.

---

## 6. The Security Side

Removing the network wall removes protection too. A container on the host network can bind any free port on the server, listen on every interface and reach services the host exposes only on `127.0.0.1`, such as a local Redis without a password or an admin endpoint you thought was private.

There is also a firewall twist on Linux. Ports published with `-p` are forwarded by Docker's own iptables rules, which can bypass host firewalls like ufw. A host mode container is just another local listener, so normal INPUT rules on the host and the cloud security group decide who can reach it. That is predictable, but it also means you must actually write those rules.

| Risk | Why host mode makes it worse | Guard rail |
|---|---|---|
| Exposed internal ports | Any port the app opens is on the real host | Security group allows only the needed ports |
| Access to localhost services | 127.0.0.1 is shared with the host | Bind local services with auth, or isolate them |
| Port clashes between apps | Only one listener per host port | Document ports, run one such container per port |
| Wider blast radius | A compromised app sees all host traffic paths | Use host mode only for trusted, minimal images |

---

## 7. Kartik's Fix, Done Properly

Here is what Kartik changed after the sale, step by step.

1. **Prove the gap:** on one server, compare the old exporter with the host counters using `curl -s localhost:9100/metrics | grep node_network_receive_bytes_total`. Only `device="eth0"` and `lo` appeared.
2. **Switch the mode:** deploy the Compose file above with `network_mode: host` and `pid: host`.
3. **Lock the port:** allow TCP 9100 in the security group only from the Prometheus server's private IP.
4. **Verify:** the same curl now shows `ens5`, and Grafana matches what `sar -n DEV 1` reports.
5. **Alert on it:** add a Prometheus alert when receive or transmit traffic stays above 80% of the instance's baseline bandwidth for 5 minutes.

![Two rows comparing node_exporter setups. Top row: node_exporter on a bridge network, shown in grey, reads /proc/net/dev of its own namespace and sees only eth0, a few kilobytes of scrape traffic. Bottom row: node_exporter with network_mode host, shown in yellow, reads /proc/net/dev of the host and sees ens5 with the real 900 Mbps, shown in black as the outcome.](../images/docker-host-network/1796028465753-266680221.png)

*Same exporter, same server. Only the network namespace changed.*

```plaintext
node_network_receive_bytes_total{device="docker0"} 0
node_network_receive_bytes_total{device="ens5"} 4.83612847123e+11
node_network_receive_bytes_total{device="lo"} 2.31984566e+08
```

*Output after the fix on one server; your counters will differ.*

Two weeks later a smaller sale hit 870 Mbps on six servers. The alert fired after five minutes, the team added instances before customers noticed, and not a single callback failed.

> 💡 **What changed**
> 
> The exporter was never broken. It was honestly reporting the network it lived in. Host networking put it in the right network, and a tight security group kept that decision safe.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: host mode removes only the network namespace; files, processes and cgroups stay isolated.
- Reality: for normal web apps the speed gain is small; measure first.
- Reality: -p is ignored in host mode, the app's own listen port is what counts.
- Reality: host mode is a Linux server feature; Docker Desktop support is limited.

**❌ Cons**

- Myth: host mode means the container has full root access to the host.
- Myth: host mode is always faster, so use it everywhere.
- Myth: you still map ports with -p in host mode.
- Myth: it behaves the same on a Mac laptop as on a Linux server.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using host mode for every app | Port clashes and services exposed on the host | Default to bridge, use host mode for a reason |
| Adding -p with --network host | Ports are silently discarded | Set the listen port in the app config |
| Running two replicas on one host | The second fails with address in use | One host mode replica per server |
| Forgetting the firewall | Admin or metrics ports open to the internet | Restrict ports in the security group |
| Expecting container name DNS | Names of other containers do not resolve | Use host IPs or keep those apps on a bridge |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does --network host do? | Shares the host network namespace, no NAT, no port mapping |
| When would you use it? | Host agents, huge UDP port ranges, NAT unfriendly protocols |
| What happens to -p? | Docker discards it with a warning |
| Risks of host networking? | Port clashes, localhost services exposed, wider blast radius |
| Kubernetes equivalent? | hostNetwork: true with dnsPolicy ClusterFirstWithHostNet |

#### A weak answer and a strong one

> Host network makes the container faster because it uses the host network.

> Host networking skips the container's own network namespace, so the app binds the server's real ports with no NAT and -p is ignored. I use it for things that must see the host, like node_exporter, or for SIP media servers with thousands of UDP ports. It removes isolation, so I keep those images minimal and lock the ports in the security group. I once fixed dashboards that showed only container traffic by moving node_exporter to host mode.

The strong answer explains the mechanism, gives real use cases, names the trade off and backs it with an incident.

---

## 10. Try This Today

About 15 minutes on a free tier Linux VM, WSL or any Linux machine with Docker.

- **Compare views:** run `ls /sys/class/net` inside `alpine:3.20` with and without `--network host`.
- **Bind directly:** start `nginx:alpine` with `--network host` and open `http://SERVER_IP` after allowing port 80 in your firewall.
- **See the warning:** add `-p 8080:80` to a host mode container and read the warning.
- **Cause a clash:** start a second host mode nginx and read `docker logs`.
- **Clean up:** `docker rm -f web web2`.

---

## 11. Key Takeaways

- Host networking removes the container's network namespace; it shares the host's interfaces, IPs and ports.
- There is no NAT and no port mapping, and -p is discarded with a warning.
- Use it for host monitoring agents, huge port ranges and NAT unfriendly protocols, not as a default.
- Only one process can own each host port, so replicas and other apps can clash.
- Protect host mode containers with tight security groups and minimal images.
- Next up is **None Network**, which goes to the other extreme and gives a container no network access at all.
