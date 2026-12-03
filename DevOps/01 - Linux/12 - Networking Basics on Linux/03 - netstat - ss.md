# netstat / ss

*Linux › Networking Basics on Linux*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-netstat-ss

Ayesha was a DevOps engineer at an edtech company in Hyderabad. On board exam results day, 1.2 lakh students were expected to check scores through the company's Node.js API, which ran on three EC2 instances behind a load balancer. At 9:50 AM Ayesha deployed version 2.4 with a small fix. Two servers came up fine. On the third, the service went into a restart loop with one line in the journal: `Error: listen EADDRINUSE: address already in use :::3000`.

Something was already sitting on port 3000, but Ayesha could not tell what. Five restarts and a fresh redeploy changed nothing. For 22 minutes the third server stayed out of the pool, and the other two carried 50% more traffic during the busiest morning of the year. The answer was one `ss` command away, and the same command later explained why that server had been slow all week.

![Map of this topic. A black header node named netstat / ss points to six parts. What they show, ports and connections. TCP states, which ones mean trouble. Your first ss command, ss -tulpn explained. Filters and counts, by port, state and process. netstat to ss, old habits translated. And interview questions, what they really ask.](../images/linux-netstat-ss/1796022051881-417140293.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What netstat and ss Are

> 💡 **In one line**
> 
> netstat and ss list the network sockets on your own Linux machine: which ports are listening, which connections are open, their TCP state and which process owns each one.

Every listening port and every open connection is a **socket** held by the kernel. `netstat` comes from the old **net-tools** package and reads text files like `/proc/net/tcp`. `ss`, short for socket statistics, comes from **iproute2**, the same package as `ip`, and asks the kernel directly. On a busy server with 50,000 connections, `ss` answers in a fraction of a second while `netstat` can take several seconds.

net-tools is deprecated and is missing from many minimal images, including Ubuntu Server cloud images and RHEL 9. `ss` is installed almost everywhere, so learn it first and keep netstat for reading old runbooks.

---

## 2. How ss Gets Its Answer

![How ss works, in two rows. First row: you run sudo ss -ltnp. ss sends a netlink request, sock_diag asks the kernel, in yellow. The kernel socket table holds every TCP and UDP socket, in yellow. Second row: with -p, ss matches socket inodes found in /proc/PID/fd to each socket. Finally it prints one line per socket with state, ports and process, in black.](../images/linux-netstat-ss/1796022052565-339114636.png)

*ss talks to the kernel over netlink; -p adds the owning process from /proc.*

The `-p` part explains a common surprise. To name the process, `ss` must read `/proc/PID/fd` of every process, and a normal user can only read their own. Without `sudo`, the Process column stays empty for anything owned by root or another user.

---

## 3. Your First ss Command

The one command most engineers type first on a new server is `sudo ss -tulpn`. The output below is from an Ubuntu 24.04 EC2 instance running nginx and a Node.js API; your list will differ.

```bash
sudo ss -tulpn
```

*TCP and UDP, listening sockets only, with process names and numeric ports.*

```plaintext
Netid State  Recv-Q Send-Q      Local Address:Port  Peer Address:Port Process
udp   UNCONN 0      0           127.0.0.53%lo:53         0.0.0.0:*     users:(("systemd-resolve",pid=512,fd=14))
udp   UNCONN 0      0     172.31.20.14%ens5:68         0.0.0.0:*     users:(("systemd-network",pid=488,fd=23))
tcp   LISTEN 0      4096        127.0.0.53%lo:53         0.0.0.0:*     users:(("systemd-resolve",pid=512,fd=15))
tcp   LISTEN 0      4096              0.0.0.0:22         0.0.0.0:*     users:(("sshd",pid=901,fd=3))
tcp   LISTEN 0      511               0.0.0.0:80         0.0.0.0:*     users:(("nginx",pid=1204,fd=6),("nginx",pid=1203,fd=6))
tcp   LISTEN 0      511                     *:3000             *:*     users:(("node",pid=23877,fd=21))
```

| Flag | Meaning | Why you want it |
|---|---|---|
| -t / -u | TCP / UDP sockets | Skip the hundreds of Unix sockets |
| -l | Listening sockets only | Answers: what is open on this box? |
| -a | All sockets, listening and connected | See live connections too |
| -n | Numeric ports and IPs | Faster, and shows 5432 instead of postgresql |
| -p | Owning process and PID | Needs sudo for other users' processes |
| -s | Summary counts | Quick health view in one screen |
| -o / -i | Timers / TCP internals like rtt | Deeper debugging of one connection |
| -H | No header line | Clean input for scripts |

#### Reading the columns

- **Local Address:Port:** `0.0.0.0:80` means every IPv4 address, `127.0.0.1` means only this machine, and `*:3000` means every IPv4 and IPv6 address.
- **Recv-Q and Send-Q:** on a LISTEN line, Recv-Q is connections waiting to be accepted and Send-Q is the backlog limit. On a connected line they are bytes not yet read by the app or not yet acknowledged by the peer.
- **Process:** the program name, PID and file descriptor number that holds the socket.

> **Note**
> 
> A service bound to 127.0.0.1 cannot be reached from another machine, no matter what the security group says. This is the first thing to check when "the port is open but I cannot connect".

---

## 4. TCP States You Must Recognise

Connected TCP sockets move through states. Two of them cause most production puzzles.

![How a TCP connection closes, starting from ESTAB on both sides with data flowing normally, in black. Left path, the side that closes first: it sends FIN and enters FIN-WAIT-1, then FIN-WAIT-2 while it waits for the other FIN, then TIME-WAIT for 60 seconds before the socket is gone, in yellow. Right path, the other side: it receives the FIN and moves to CLOSE-WAIT, in yellow. When the app calls close() it sends its own FIN and enters LAST-ACK, then the socket is CLOSED and freed, in black.](../images/linux-netstat-ss/1796022053141-729224267.png)

*TIME-WAIT belongs to the side that closed first. CLOSE-WAIT waits for your own app to call close().*

| State | What it means | When it is a problem |
|---|---|---|
| LISTEN | Waiting for new connections | Missing when the service should be up |
| ESTAB | Connection open, data can flow | Thousands to one peer may mean no pooling |
| SYN-SENT | We sent SYN, no answer yet | Many of these: firewall or dead target |
| TIME-WAIT | Closed by us, waiting 60 seconds | Usually harmless, even in thousands |
| CLOSE-WAIT | Peer closed, our app has not | Growing count means a bug in your app |

Remember the rule: **TIME-WAIT is normal, CLOSE-WAIT is a leak**. CLOSE-WAIT sockets stay until the process closes them or dies, and each one uses a file descriptor.

---

## 5. Filters, Counts and Summaries

`ss` has its own filter language, so you rarely need grep. Quote the filter so the shell leaves the brackets alone.

```bash
sudo ss -ltnp 'sport = :3000'
sudo ss -tnp state established '( dport = :5432 )'
ss -tn state close-wait
ss -tn dst 172.31.40.7
```

*Who listens on 3000, connections to PostgreSQL, all CLOSE-WAIT sockets, and everything to one peer.*

When you filter with `state`, the State column disappears from the output because every line has the same one. To see how connections are spread across states, count them.

```bash
ss -tan | awk 'NR>1 {print $1}' | sort | uniq -c | sort -rn
```

*Skip the header, take the State column and count each value.*

```plaintext
   6214 CLOSE-WAIT
    412 ESTAB
     96 TIME-WAIT
      6 LISTEN
      2 SYN-SENT
```

```bash
ss -s
```

*A one screen summary straight from the kernel.*

```plaintext
Total: 7012
TCP:   6735 (estab 412, closed 96, orphaned 0, timewait 96)

Transport Total     IP        IPv6
RAW       1         0         1
UDP       4         3         1
TCP       6639      221       6418
INET      6644      224       6420
FRAG      0         0         0
```

#### A port check before starting a service

```bash
#!/usr/bin/env bash
set -euo pipefail

port="${1:-3000}"

if ss -Hltn "sport = :$port" | grep -q .; then
  echo "port $port is busy:"
  sudo ss -Hltnp "sport = :$port"
  exit 1
fi
echo "port $port is free"
```

*port-check.sh exits with 1 and names the owner if the port is taken. Ayesha now runs it in the deploy script.*

#### Inside containers

A container has its own network namespace, so `ss` on the host does not show ports the container listens on internally. Enter the namespace with `sudo nsenter -t PID -n ss -ltn`, using the PID of the container's main process from `docker inspect -f '{{.State.Pid}}' api`.

---

## 6. From netstat to ss

You will still meet netstat in older runbooks. Install it with `sudo apt install net-tools` or `sudo dnf install net-tools` if you need it, and use this table to translate.

| Old netstat habit | ss or iproute2 today | What it shows |
|---|---|---|
| netstat -tulpn | ss -tulpn | Listening TCP and UDP ports with processes |
| netstat -antp | ss -antp | All TCP sockets with owners |
| netstat -an \| grep ESTABLISHED | ss -tn state established | Open connections only |
| netstat -r | ip route | Routing table |
| netstat -i | ip -s link | Interface counters |
| netstat -s | nstat -az | Protocol counters like retransmits |

```bash
sudo netstat -tulpn | grep ':3000'
```

```plaintext
tcp6       0      0 :::3000                 :::*                    LISTEN      18342/node
```

Notice netstat spells states as ESTABLISHED and TIME_WAIT, while ss uses ESTAB and TIME-WAIT. Scripts that grep for one spelling break on the other.

---

## 7. Ayesha's Incident, Replayed Properly

Here is results day again, done with `ss`. The fix takes about three minutes.

1. **Find the owner:** `sudo ss -ltnp 'sport = :3000'` shows `users:(("node",pid=18342,fd=19))`.
2. **Identify it:** `ps -o pid,user,lstart,cmd -p 18342` shows `node dist/server.js` started by hand on Thursday night during a hotfix, not by systemd.
3. **Spot the side effect:** the state count shows 6,214 CLOSE-WAIT sockets to Redis on port 6379, all owned by PID 18342. That stray process had leaked connections all week.
4. **Stop only that process:** `kill 18342`, wait, and check the port is free with `port-check.sh 3000`.
5. **Restart and verify:** `sudo systemctl restart api`, then `ss -ltnp 'sport = :3000'` shows the systemd managed PID, and the load balancer marks the server healthy.
6. **Prevent it:** the deploy script runs the port check first, and the team agrees never to start the API outside systemd.

The third server rejoined the pool, CLOSE-WAIT dropped to zero, and its average response time fell from 480 ms to 140 ms, the same as the other two.

> 💡 **What changed**
> 
> Ayesha stopped guessing with pkill and asked the kernel directly. One filter named the exact PID on the port, and one count of states exposed a leak that had been hiding for days.

---

## 8. Common Myths

**✅ Pros**

- Reality: thousands of TIME-WAIT sockets are normal on a busy client and expire in 60 seconds.
- Reality: ss can show remote peers, but it only lists sockets on this machine.
- Reality: a LISTEN line proves the process bound the port, not that the firewall allows it.
- Reality: ss reads the kernel directly and is much faster on busy servers.

**❌ Cons**

- Myth: lots of TIME-WAIT means the server is broken.
- Myth: ss can scan which ports are open on another server.
- Myth: if ss shows LISTEN, clients can definitely connect.
- Myth: ss is just netstat with a shorter name.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running ss -p without sudo | Process column is empty for root services | Use sudo ss -ltnp |
| Using pkill node to free a port | Kills unrelated processes too | Find the PID with ss, kill only that |
| Forgetting -n | Slow DNS lookups, port names instead of numbers | Always add -n |
| Ignoring a growing CLOSE-WAIT count | File descriptors run out, app slows or crashes | Fix connection closing in the app code |
| Binding to 127.0.0.1 by mistake | Works locally, refused from outside | Check Local Address in ss -ltn |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you find which process uses port 8080? | sudo ss -ltnp 'sport = :8080', then ps on the PID |
| netstat vs ss? | net-tools deprecated; ss from iproute2 uses netlink and is faster |
| What is CLOSE-WAIT? | Peer closed, our app has not called close(); a growing count is a leak |
| Is a lot of TIME-WAIT bad? | Usually not; side that closed first waits 60 seconds |
| Service listens but clients cannot connect. Why? | Bound to 127.0.0.1, host firewall or security group |

#### A weak answer and a strong one

> I would run netstat and grep for the port, and if something is there I would kill it.

> I would run sudo ss -ltnp with a sport filter to get the exact PID, then check it with ps before touching it. If the process should be there, the real fix is in the deploy. I also count states with ss -tan, because a growing CLOSE-WAIT count means our code is not closing connections. I once found 6,000 of them to Redis from a stray process.

The strong answer uses the modern tool, checks before killing and knows what the states mean in practice.

---

## 11. Try This Today

Use WSL, a Multipass VM or a free tier Ubuntu instance. Plan 20 minutes.

- **Listeners:** run `sudo ss -tulpn` and name the program behind every port.
- **Your own port:** start `python3 -m http.server 8000` in one terminal and find it with `ss -ltnp 'sport = :8000'`.
- **Clash:** start a second `python3 -m http.server 8000` and read the *Address already in use* error.
- **States:** run `curl -sI https://example.com` and quickly check `ss -tn state time-wait`.
- **Translate:** if net-tools is installed, compare `netstat -tulpn` with `ss -tulpn` line by line.

---

## 12. Key Takeaways

- ss lists sockets on your own machine: listening ports, connections, states and owners.
- sudo ss -tulpn is the first command on a new server; add a sport filter to find one port's owner.
- TIME-WAIT is normal and expires in 60 seconds; a growing CLOSE-WAIT count is a leak in your app.
- netstat is deprecated net-tools; ss from iproute2 is faster and installed almost everywhere.
- A LISTEN line on 127.0.0.1 is unreachable from other machines.
- Next up is **curl**, which talks to those ports over HTTP and shows exactly what a server sends back.
