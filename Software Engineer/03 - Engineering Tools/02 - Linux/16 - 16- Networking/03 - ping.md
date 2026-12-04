# ping

*Linux › 16: Networking*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/ping

`ping` sends a small packet to a host and reports whether it came back. It is the first command anyone runs when something is unreachable.

---

## 1. Sending and Receiving

![A ping travelling to a host and returning](../images/ping/1785569602343-947398977.png)

```bash
ping google.com          # runs until you press Ctrl-C
ping -c 4 google.com     # four packets then stop
ping -i 5 server         # one every five seconds
```

Always use `-c` in a script. Without it the command never ends.

---

## 2. Reading the Result

```bash
64 bytes from 142.250.192.14: icmp_seq=1 ttl=117 time=12.4 ms

4 packets transmitted, 4 received, 0% packet loss
rtt min/avg/max = 12.1/12.6/13.2 ms
```

The time is the round trip. Packet loss is the number to watch, because anything above zero on a local network means a real problem.

`ttl` roughly indicates how many routers the packet passed through, which is a rough hint about how far away the host is.

---

## 3. The Diagnosis It Gives You

![What different ping failures point at](../images/ping/1785569602343-838748947.png)

```bash
ping -c1 8.8.8.8          # does the network work at all
ping -c1 google.com       # does name resolution work
```

If the address works and the name does not, the network is fine and DNS is broken. That single pair of commands splits the problem in half.

---

## 4. A Real-Life Analogy

Knocking on a door and listening.

An answer means someone is in. Silence could mean nobody is home, or that they heard and chose not to answer. Both are possible and the knock cannot tell them apart.

---

## 5. No Reply Does Not Mean Down

Many servers and most cloud firewalls block ICMP entirely. A host that does not answer `ping` may be serving traffic perfectly.

```bash
curl -I https://example.com     # test the actual service
nc -zv example.com 443          # test the actual port
```

Test the service you care about rather than concluding from `ping` alone.

---

## 6. Testing Your Own Machine

```bash
ping -c1 127.0.0.1          # is the network stack alive
ping -c1 192.168.1.1        # can you reach the router
ping -c1 8.8.8.8            # can you reach the internet
ping -c1 google.com         # does DNS work
```

Work outward in that order. The first failure tells you which layer is broken and there is no point testing anything beyond it.

---

## 7. Checking Packet Size

```bash
ping -s 1472 -M do -c1 google.com
```

This sends a large packet with fragmentation forbidden. If it fails while small pings work, you have an MTU problem, which shows up as connections that establish and then hang on large transfers.

---

