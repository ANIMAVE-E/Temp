# ping

*Linux › Networking Basics on Linux*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-ping

Raghav was a DevOps engineer at a quick commerce startup in Pune that promised groceries in 15 minutes. The order service ran on AWS in the Mumbai region and checked stock with an inventory database at the company's warehouse, over a site to site VPN. One Saturday at 7:40 PM, the busiest slot of the week, order confirmations went from 300 milliseconds to 8 seconds, and about 2,000 orders got stuck.

Raghav pinged the warehouse server's public IP, saw *100% packet loss* and declared it down. The vendor logged in and found the server healthy; their firewall simply drops ping on the public side. That cost 35 minutes. The real problem was on the VPN link, and `ping` could have shown it in under a minute with the right flags.

![Map of this topic. A black header node named ping points to six parts arranged in two columns. What ping does, ICMP echo request and reply. Flags that matter, -c, -i, -W, -s and -M. Reading the output, seq, ttl, time and loss. When ping fails, what each error means. MTU and packet loss, Raghav's VPN incident. And interview questions, what they really ask.](../images/linux-ping/1796021883017-706985162.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ping Actually Does

> 💡 **In one line**
> 
> ping sends small ICMP echo request packets to a host and waits for ICMP echo replies, so it tells you whether the host is reachable at the network layer, how long a round trip takes and how many packets get lost on the way.

`ping` does not use TCP or UDP, and it has no port number. It uses **ICMP**, the Internet Control Message Protocol, which lives alongside IP. Your machine sends an *echo request* (ICMP type 8) and the target's kernel answers with an *echo reply* (ICMP type 0). The target's kernel replies by itself, so a server can answer ping while its web server or database is dead.

Ubuntu ships it in the `iputils-ping` package and RHEL, Rocky and Amazon Linux in `iputils`. One binary handles IPv4 and IPv6, so `ping -6` replaces the old `ping6`.

---

## 2. How a ping Travels

The time you see is the full journey there and back, not one way.

![Journey of one ping in two rows. First row: you run ping -c 4 10.20.0.15. Your kernel sends an echo request, ICMP type 8, highlighted in yellow. Routers on the path forward it and each lowers the TTL by 1. Second row: the target kernel answers with an echo reply, ICMP type 0, highlighted in yellow. Finally ping prints the time, which is the full round trip, shown in black.](../images/linux-ping/1796021883882-223919232.png)

*The target's kernel answers the ping, not your application.*

- **TTL:** time to live. Every router subtracts 1, and at 0 the packet is dropped with a *Time to live exceeded* message, so packets cannot loop forever.
- **Starting TTL:** Linux usually starts at 64 and Windows at 128. A reply showing `ttl=62` from a Linux host means it crossed about two routers.
- **Sequence number:** each request gets an `icmp_seq`. Gaps in the sequence are lost packets.
- **Round trip time:** measured from sending the request to receiving the reply, printed as `time=` in milliseconds.

---

## 3. Reading ping Output Line by Line

On Linux, `ping` runs forever until you press Ctrl+C. Always use `-c` in scripts and runbooks. The output below is from an Ubuntu 24.04 EC2 instance in Mumbai; your numbers will differ.

```bash
ping -c 4 8.8.8.8
```

*Send exactly four echo requests to Google's public DNS server and stop.*

```plaintext
PING 8.8.8.8 (8.8.8.8) 56(84) bytes of data.
64 bytes from 8.8.8.8: icmp_seq=1 ttl=116 time=1.92 ms
64 bytes from 8.8.8.8: icmp_seq=2 ttl=116 time=1.78 ms
64 bytes from 8.8.8.8: icmp_seq=3 ttl=116 time=1.85 ms
64 bytes from 8.8.8.8: icmp_seq=4 ttl=116 time=1.81 ms

--- 8.8.8.8 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3005ms
rtt min/avg/max/mdev = 1.780/1.840/1.920/0.052 ms
```

| Part of the output | What it means |
|---|---|
| 56(84) bytes of data | 56 bytes of payload; plus an 8 byte ICMP header and 20 byte IP header makes 84 |
| 64 bytes from | The ICMP part of the reply: 56 payload plus 8 header |
| icmp_seq=1 | Sequence number; a missing number is a lost packet |
| ttl=116 | TTL left in the reply when it reached you |
| time=1.92 ms | Round trip time for this one packet |
| 0% packet loss | Replies received compared with requests sent |
| min/avg/max/mdev | Fastest, average and slowest round trip, and mdev, how much they vary |

Watch **mdev**. An average of 20 ms with an mdev of 80 ms means a jumpy link, which hurts databases far more than a steady 40 ms.

---

## 4. The Flags You Will Actually Use

These are the iputils flags on Linux. macOS and Windows use different letters for some, so check the local man page.

| Flag | What it does | Typical use |
|---|---|---|
| -c 10 | Send 10 packets, then stop | Scripts, runbooks, quick checks |
| -i 0.2 | Wait 0.2 seconds between packets (default 1) | Collect 100 samples fast; very small values need root |
| -W 1 | Wait at most 1 second for each reply | Fail fast in health scripts |
| -w 5 | Stop the whole run after 5 seconds | A hard deadline for the command |
| -q | Quiet: print only the summary | Long loss tests and scripts |
| -s 1472 | Payload size in bytes (default 56) | Test large packets and MTU |
| -M do | Set Don't Fragment and never fragment | Find the real path MTU |
| -I eth1 | Send from a given interface or address | Servers with two network cards |
| -O | Report a missing reply before sending the next | See loss live instead of as gaps |

`ping` also sets a useful exit code. It returns 0 when replies came back, 1 when none did and 2 for other errors, which suits a wait loop while a server boots.

```bash
until ping -c 1 -W 1 10.0.2.31 > /dev/null; do
  echo "waiting for 10.0.2.31"
  sleep 2
done
echo "10.0.2.31 is answering"
```

*Loop until the new instance answers one ping, checking every two seconds.*

---

## 5. When ping Fails: What Each Error Means

A failed ping is a clue, not a verdict. The exact message tells you which layer is broken.

| Message | Where it comes from | What to check |
|---|---|---|
| Temporary failure in name resolution | Your resolver could not reach DNS | resolvectl status, /etc/resolv.conf |
| Name or service not known | DNS answered, but the name does not exist | Spelling, the right DNS zone |
| connect: Network is unreachable | Your machine has no route to that network | ip route, the default gateway |
| Destination Host Unreachable | No ARP answer on the local network, or a router says so | Is the host on, right subnet? |
| Time to live exceeded | A router dropped it after TTL hit 0 | Routing loop; run traceroute |
| 100% packet loss, no errors | Requests left, nothing came back | ICMP blocked, or host really down |

```bash
ping -c 4 10.0.1.55
```

*Pinging an IP on the same subnet that nobody is using.*

```plaintext
PING 10.0.1.55 (10.0.1.55) 56(84) bytes of data.
From 10.0.1.10 icmp_seq=1 Destination Host Unreachable
From 10.0.1.10 icmp_seq=2 Destination Host Unreachable
From 10.0.1.10 icmp_seq=3 Destination Host Unreachable

--- 10.0.1.55 ping statistics ---
4 packets transmitted, 0 received, +3 errors, 100% packet loss, time 3062ms
pipe 4
```

*From 10.0.1.10* is Raghav's own server reporting that nothing on the subnet answered its ARP request. When the From address is a router, that router cannot reach the host.

#### ping is not a health check

On AWS, a new security group allows no inbound traffic, so EC2 instances ignore ping until you add an inbound rule such as *Custom ICMP, IPv4, Echo Request*. Many firewalls drop ICMP on purpose, and a Kubernetes ClusterIP often does not answer ping because the IP is virtual. The host can still be perfectly healthy.

![Troubleshooting flow when ping to inventory-db fails, shown in black at the top. First question in yellow: does the name resolve, checked with getent hosts inventory-db. If no, it is a DNS problem, check resolvectl status. If yes, next question in yellow: does the gateway answer, ping the IP shown by ip route. If no, it is a local network problem, check the interface, subnet and route. If yes, test the real port with nc -zv inventory-db 5432, in yellow. If the port is open, the host is fine and ICMP is only blocked, shown in black. If the port is closed, a firewall or the service is down, check the rules and systemctl, shown in grey.](../images/linux-ping/1796021884480-730543042.png)

*When ping says nothing, test the port the application actually uses.*

```bash
nc -zv 10.20.0.15 5432
```

*Ask whether TCP port 5432 accepts a connection. This is what the order service really needs.*

```plaintext
Connection to 10.20.0.15 5432 port [tcp/postgresql] succeeded!
```

---

## 6. Finding Packet Loss and MTU Problems

To judge link health you need a bigger sample. This sends 100 packets five times a second and prints only the summary, from Raghav's order server over the VPN.

```bash
ping -c 100 -i 0.2 -q 10.20.0.15
```

```plaintext
PING 10.20.0.15 (10.20.0.15) 56(84) bytes of data.

--- 10.20.0.15 ping statistics ---
100 packets transmitted, 86 received, 14% packet loss, time 19842ms
rtt min/avg/max/mdev = 17.912/64.381/412.553/81.207 ms
```

Fourteen percent loss and a 412 ms maximum on an 18 ms link is a sick link. TCP retransmits every lost segment, so each query waits, and 300 ms turns into 8 seconds.

#### The MTU test

Ethernet MTU is 1500 bytes, but VPN tunnels add headers, so less fits inside. If big packets get dropped, small requests work and large responses hang. Test with Don't Fragment set: 1472 bytes of payload plus 8 bytes of ICMP and 20 bytes of IP header is exactly 1500.

```bash
ping -c 3 -M do -s 1472 10.20.0.15
ping -c 3 -M do -s 1372 10.20.0.15
```

*First a full 1500 byte packet, then a 1400 byte one.*

```plaintext
PING 10.20.0.15 (10.20.0.15) 1472(1500) bytes of data.
From 10.0.1.1 icmp_seq=1 Frag needed and DF set (mtu = 1400)
ping: local error: message too long, mtu=1400
ping: local error: message too long, mtu=1400

PING 10.20.0.15 (10.20.0.15) 1372(1400) bytes of data.
1380 bytes from 10.20.0.15: icmp_seq=1 ttl=62 time=18.4 ms
1380 bytes from 10.20.0.15: icmp_seq=2 ttl=62 time=18.1 ms
1380 bytes from 10.20.0.15: icmp_seq=3 ttl=62 time=18.3 ms
```

The VPN gateway reported a path MTU of 1400, and the kernel remembers it, so later attempts fail locally with *message too long*. If no router sends that message, you only see silence: an MTU black hole.

#### A small loss watcher

```bash
#!/usr/bin/env bash
set -uo pipefail

limit=5

for host in "$@"; do
  loss=$(ping -c 20 -i 0.2 -W 1 -q "$host" 2>/dev/null | grep -oE '[0-9.]+% packet loss' | cut -d% -f1)
  stamp=$(date '+%F %T')
  if [[ -z "$loss" ]]; then
    echo "$stamp $host ERROR no answer or bad name"
  elif (( ${loss%.*} > limit )); then
    echo "$stamp $host ALERT ${loss}% loss"
  else
    echo "$stamp $host ok ${loss}% loss"
  fi
done
```

*ping-watch.sh takes host names or IPs as arguments, sends 20 quick pings to each and flags anything above 5% loss.*

```plaintext
2026-11-28 19:52:10 10.20.0.15 ALERT 15% loss
2026-11-28 19:52:14 10.0.2.31 ok 0% loss
2026-11-28 19:52:18 8.8.8.8 ok 0% loss
```

---

## 7. Raghav's Incident, Replayed Properly

Here is the same Saturday once Raghav knows what ping can say. The diagnosis takes about four minutes.

1. **Ping the right IP:** the private `10.20.0.15` the app uses, not the vendor's firewall.
2. **Measure, do not guess:** `ping -c 100 -i 0.2 -q 10.20.0.15` shows 14% loss and a 412 ms worst case.
3. **Split the path:** the VPN gateway `10.0.1.1` shows 0% loss, so the AWS side is clean.
4. **Check large packets:** `-s 1372` works and 1472 does not, so the tunnel MTU is 1400.
5. **Prove the app port:** `nc -zv 10.20.0.15 5432` succeeds, so PostgreSQL is up and the network is the cause.
6. **Fix and watch:** the vendor moved the tunnel to its backup ISP link and clamped TCP MSS to 1360. Raghav put `ping-watch.sh` in cron every minute.

After the switch, a fresh 100 packet run showed 0% loss at 18 ms average. Confirmations dropped back to 300 ms and the stuck orders cleared.

> 💡 **What changed**
> 
> Raghav stopped treating ping as a yes or no light. The right target, a big sample, the MTU test and one port check told the whole story with no new tool.

---

## 8. Common Myths

**✅ Pros**

- Reality: no reply often means ICMP is blocked, so test the real port before calling a host down.
- Reality: a reply only proves the kernel and path are alive; the app can still be broken.
- Reality: loss and mdev over 100 packets say far more than four quick replies.
- Reality: ping has no port; ICMP sits beside IP, not on top of TCP or UDP.

**❌ Cons**

- Myth: 100% packet loss always means the server is down.
- Myth: if a server answers ping, the website on it is fine.
- Myth: four successful pings prove the link is healthy.
- Myth: ping uses port 7 or port 80.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running ping without -c in a script | It never stops and the script hangs | Always pass -c and -W |
| Pinging the public IP of a private service | You test the wrong path entirely | Ping the exact IP the app connects to |
| Trusting four packets | Intermittent loss stays hidden | Use -c 100 -i 0.2 -q |
| Expecting ping inside a slim container | ping: command not found | Install iputils-ping or use a debug image |
| Opening all ICMP to 0.0.0.0/0 | Anyone can probe your servers | Allow echo request only from trusted CIDRs |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Which protocol does ping use? | ICMP echo request type 8 and echo reply type 0, no port |
| Ping fails but the website loads. Why? | ICMP blocked by a firewall or security group; test the TCP port |
| What does TTL in the output tell you? | Hops left; Linux starts at 64, Windows at 128 |
| How do you measure packet loss properly? | Large sample with -c and -i, read loss and mdev |
| How do you find a path MTU? | -M do with -s, 1472 plus 28 bytes equals 1500 |

#### A weak answer and a strong one

> I use ping to check if a server is up. If it does not reply, the server is down.

> ping sends ICMP echo requests and the target kernel replies, so a reply proves the path and the kernel are alive but says nothing about the app. No reply can just mean ICMP is blocked, so I check the real port with nc or curl. For link quality I send 100 packets with -i 0.2 -q and read loss and mdev, and for VPN issues I test MTU with -M do and -s. That once showed me 14% loss on a tunnel that looked fine with four pings.

The second answer separates network reachability from application health and backs it with a real example and numbers.

---

## 11. Try This Today

Use WSL, a Multipass VM or a free tier Ubuntu instance. Plan 20 minutes.

- **Basic run:** `ping -c 4 8.8.8.8` and explain every field in the summary out loud.
- **Loss sample:** `ping -c 100 -i 0.2 -q 1.1.1.1` and note the loss and mdev.
- **MTU:** try `ping -c 2 -M do -s 1472 1.1.1.1`, then 1473, and read the error you get.
- **Security group:** on a free tier EC2 instance, ping it from your laptop, then add an ICMP echo request rule for only your IP and try again.

---

## 12. Key Takeaways

- ping uses ICMP echo request and reply, has no port, and is answered by the target's kernel.
- A reply proves reachability, not application health; silence often just means ICMP is blocked.
- Always use -c in scripts, -W to fail fast and -q with a large sample to measure loss.
- Loss, max and mdev reveal sick links that four pings hide.
- -M do with -s finds the path MTU, which matters on VPNs and tunnels.
- Next up is **netstat / ss**, which shows the listening ports and open connections on your server.
