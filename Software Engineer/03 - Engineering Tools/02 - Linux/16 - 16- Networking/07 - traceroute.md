# traceroute

*Linux › 16: Networking*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/traceroute

`ping` tells you whether a host answers. `traceroute` shows you the path packets take and where along it things go wrong.

---

## 1. The Path

![A packet passing through several routers to reach its destination](../images/traceroute/1785569602344-874484410.png)

```bash
traceroute google.com
sudo apt install traceroute    # often not installed
```

Each line is one router along the way, with three timing measurements for that hop.

---

## 2. Reading It

```bash
 1  192.168.1.1      0.8 ms   0.7 ms   0.9 ms
 2  10.20.0.1        8.2 ms   8.1 ms   8.4 ms
 3  * * *
 4  72.14.204.1     14.1 ms  13.9 ms  14.2 ms
 5  142.250.192.14  15.0 ms  14.8 ms  15.1 ms
```

Hop 1 is your router. The last line is the destination. The rest are routers in between.

Timings that jump sharply at one hop and stay high afterwards point at congestion starting there.

---

## 3. Stars Are Usually Fine

A line of asterisks means that router did not reply. It does not mean the packet stopped.

Many routers are configured not to answer these probes. If later hops respond, traffic passed through the silent one perfectly well.

Only trailing stars all the way to the end suggest the path is genuinely broken.

---

## 4. A Real-Life Analogy

Tracking a parcel through sorting centres.

You see each place it passed and when. If it sat somewhere for two days, you know which centre to ask about rather than blaming the whole courier.

---

## 5. How It Works

It sends packets with a deliberately small time to live. The first has a TTL of one, so the first router discards it and sends back an error naming itself.

Then TTL two, then three, and so on. Each error reveals one more router along the path. It is a clever use of a mechanism designed to stop packets looping forever.

---

## 6. Better Variants

```bash
sudo apt install mtr
mtr google.com
```

`mtr` runs traceroute continuously and shows a live table with packet loss per hop. It is much better for spotting an intermittent problem, which a single traceroute run can easily miss.

```bash
traceroute -T -p 443 example.com    # use TCP instead of UDP
```

The TCP form gets through firewalls that block the default probes, so it often works where plain `traceroute` shows nothing.

---

## 7. What It Cannot Tell You

The return path may be completely different from the outward one. High latency at a hop might be caused by the route back rather than the route there.

Routers also give their own replies low priority, so a hop showing high times while later hops are fast is usually that router being busy rather than a real delay.

---

