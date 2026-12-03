# DNS Resolution

*Linux › Networking Basics on Linux*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-dns-resolution

Vihaan was the only DevOps engineer at a food delivery startup in Bengaluru with about 80,000 daily orders. On a Friday evening Vihaan moved the public API from an old server at 13.235.10.24 to a new, bigger one at 13.200.55.81. The plan looked simple: change the A record for the API, watch traffic move across, and switch off the old server so the company stopped paying ₹38,000 a month for it.

The record changed at 7:00 PM. At 7:30 Vihaan switched the old server off. By 8:15 support tickets were flooding in: the app could not load restaurants for a large group of users, mostly on one mobile network. Orders dropped 18% during the dinner rush. Vihaan checked from a laptop and everything worked. The problem was a number nobody had looked at in two years: the record's TTL was 86,400 seconds, one full day. Resolvers around the country were still handing out the old IP, exactly as DNS was designed to do.

![Map of this topic. A black header node labelled DNS Resolution points to six parts in a dashed box. What resolution is, name to IP step by step. TTL and caching, why changes take time. The path on Linux, resolv.conf and systemd resolved. Kubernetes DNS, search domains and ndots. Reading dig output, status, TTL and server. And Vihaan's cutover plus interview questions.](../images/linux-dns-resolution/1796022567407-841964317.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What DNS Resolution Is

> 💡 **In one line**
> 
> DNS resolution is the chain of lookups that turns a name like api.example.com into an IP address, passing through local files, caches and a recursive resolver that asks the root, TLD and authoritative servers when it does not already know the answer.

In the previous topic you saw that Linux checks `/etc/hosts` first. When the name is not there, the machine asks DNS. DNS is a huge distributed database. No single server knows every name. Instead, each level knows who to ask next, and every resolver along the way remembers answers for a while to save time.

Two kinds of servers matter. A **recursive resolver** does the legwork for clients and caches results; examples are the AWS VPC resolver, your ISP's resolver, 1.1.1.1 and 8.8.8.8. An **authoritative server** holds the real records for a domain, such as Route 53, Cloudflare DNS or Azure DNS for your company's zone.

| Record | What it holds | Example |
|---|---|---|
| A | IPv4 address | api.example.com to 13.200.55.81 |
| AAAA | IPv6 address | api.example.com to 2406:da1a::10 |
| CNAME | An alias to another name | www.example.com to example.com |
| MX | Mail servers for the domain | 10 mail.example.com |
| TXT | Free text, often verification or SPF | v=spf1 include:_spf.google.com ~all |
| NS | Authoritative servers for a zone | ns-1021.awsdns-63.net |
| PTR | Reverse lookup, IP to name | 81.55.200.13.in-addr.arpa |

---

## 2. The Path a Lookup Takes on a Linux Server

On an Ubuntu 24.04 server in AWS, a single lookup can pass through four places before an answer comes back.

![Path of one DNS lookup on an Ubuntu server, in two rows. Top row from left to right: the app asks for api.example.com. NSS checks /etc/hosts first. systemd resolved at 127.0.0.53 checks its local cache, highlighted in yellow. Bottom row: the VPC resolver at 10.0.0.2 checks its shared cache, also yellow. It walks the internet only on a cache miss. The IP is returned and cached for the TTL, shown as the black outcome node.](../images/linux-dns-resolution/1796022568070-676146451.png)

*Each layer caches. That is why lookups are fast, and why changes are slow.*

Look at the files that wire this together.

```bash
cat /etc/resolv.conf | grep -v '^#'
resolvectl status ens5
```

```plaintext
nameserver 127.0.0.53
options edns0 trust-ad
search ap-south-1.compute.internal

Link 2 (ens5)
    Current Scopes: DNS
         Protocols: +DefaultRoute -LLMNR -mDNS -DNSOverTLS DNSSEC=no/unsupported
Current DNS Server: 10.0.0.2
       DNS Servers: 10.0.0.2
        DNS Domain: ap-south-1.compute.internal
```

- **nameserver 127.0.0.53:** the local stub of systemd resolved. Programs send queries here.
- **search:** domains added to short names. `ip-10-0-3-21` becomes `ip-10-0-3-21.ap-south-1.compute.internal`.
- **10.0.0.2:** the Amazon provided resolver, always at the VPC base address plus two. It is also reachable at 169.254.169.253.

> **Note**
> 
> On Ubuntu, /etc/resolv.conf is a symlink managed by systemd resolved. Edits made by hand get overwritten. Set DNS servers in netplan or /etc/systemd/resolved.conf instead.

```yaml
network:
  version: 2
  ethernets:
    ens5:
      dhcp4: true
      dhcp4-overrides:
        use-dns: false
      nameservers:
        addresses: [10.0.0.2, 1.1.1.1]
        search: [corp.internal]
```

*A netplan file in /etc/netplan/ that sets DNS servers explicitly. Apply it with `sudo netplan try`, which rolls back if you lose access.*

---

## 3. How a Resolver Walks the Internet

When the recursive resolver has nothing cached, it starts at the top of the DNS tree and follows referrals down.

![How a recursive resolver finds an answer, in two rows. Top row from left to right: the recursive resolver has a cache miss, highlighted in yellow. It asks a root server, which says ask the .com servers. It asks a .com TLD server, which says ask the awsdns servers. Bottom row: the authoritative server answers with A 13.200.55.81 and TTL 300, highlighted in yellow. The resolver caches it and answers for 300 seconds, shown as the black outcome node.](../images/linux-dns-resolution/1796022568718-198254380.png)

*Root, TLD, authoritative. After the first lookup, the answer comes from cache until the TTL runs out.*

You can watch this walk yourself with `dig +trace`, which follows every referral itself instead of trusting a cached answer. The output below is trimmed and the domain is shown as example.com; your servers and timings will differ.

```bash
dig +trace api.example.com
```

```plaintext
.                       518400  IN  NS  a.root-servers.net.
;; Received 525 bytes from 127.0.0.53#53(127.0.0.53) in 0 ms

com.                    172800  IN  NS  a.gtld-servers.net.
;; Received 1170 bytes from 198.41.0.4#53(a.root-servers.net) in 24 ms

example.com.            172800  IN  NS  ns-1021.awsdns-63.net.
;; Received 761 bytes from 192.5.6.30#53(a.gtld-servers.net) in 36 ms

api.example.com.        300     IN  A   13.200.55.81
;; Received 61 bytes from 205.251.195.253#53(ns-1021.awsdns-63.net) in 12 ms
```

---

## 4. Reading dig Output

`dig` comes from the `dnsutils` package on Ubuntu and `bind-utils` on RHEL. It is the main DNS debugging tool. This output is from an Ubuntu 24.04 server.

```bash
dig api.example.com
```

```plaintext
; <<>> DiG 9.18.28-0ubuntu0.24.04.1-Ubuntu <<>> api.example.com
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 41872
;; flags: qr rd ra; QUERY: 1, ANSWER: 1, AUTHORITY: 0, ADDITIONAL: 1

;; QUESTION SECTION:
;api.example.com.               IN      A

;; ANSWER SECTION:
api.example.com.        81798   IN      A       13.235.10.24

;; Query time: 1 msec
;; SERVER: 127.0.0.53#53(127.0.0.53) (UDP)
;; WHEN: Fri Nov 27 20:15:42 IST 2026
;; MSG SIZE  rcvd: 60
```

- **status:** `NOERROR` means the query worked. `NXDOMAIN` means the name does not exist. `SERVFAIL` means the resolver could not get an answer, often a broken zone or DNSSEC failure.
- **81798:** the remaining TTL in seconds. This resolver fetched the record just before the change and will keep giving the old IP for almost another 23 hours. This one number explained Vihaan's whole evening.
- **SERVER:** which resolver answered. Here it is the local stub.
- **Query time:** 1 ms means a cache hit. A few hundred ms usually means a fresh walk.

#### The commands you will use most

| Command | What it does |
|---|---|
| dig +short name | Only the answer, good for scripts |
| dig @1.1.1.1 name | Ask one specific resolver |
| dig name AAAA, MX or TXT | Ask for a different record type |
| dig -x 13.200.55.81 | Reverse lookup, IP to name |
| dig +trace name | Walk from the root, ignoring caches |
| getent hosts name | What applications get, including /etc/hosts |
| resolvectl query name | Ask systemd resolved and see its source |
| resolvectl flush-caches | Clear the local systemd resolved cache |

---

## 5. TTL and Caching: Why Changes Take Time

Every record carries a TTL, the number of seconds a resolver may cache it. A resolver that fetched Vihaan's record at 6:59 PM was allowed to serve the old IP until 6:59 PM the next day. Nothing Vihaan did at the authoritative server could reach into those caches.

Failures are cached too. If someone looks up a name before it exists, resolvers cache the `NXDOMAIN` for a time set by the zone's SOA record. Creating the record a minute later does not help those resolvers until that negative cache expires.

> 💡 **The TTL rule**
> 
> Lower the TTL first, wait for the old TTL to expire, then make the change, and keep the old target running until at least one new TTL has passed and its traffic has stopped. DNS changes are fast only when you prepared for them a day earlier.

---

## 6. DNS Inside Kubernetes

Pods use the cluster DNS service, CoreDNS, and get a `resolv.conf` like this one from an EKS pod:

```plaintext
search default.svc.cluster.local svc.cluster.local cluster.local ap-south-1.compute.internal
nameserver 10.100.0.10
options ndots:5
```

`ndots:5` means any name with fewer than five dots is first tried with each search domain. A call to `api.razorpay.com` (two dots) can trigger four failed lookups before the real one. On busy services that multiplies DNS traffic and adds latency. Two fixes: write external names with a trailing dot, like `api.razorpay.com.`, or lower `ndots` for that pod.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: payments-worker
spec:
  dnsConfig:
    options:
      - name: ndots
        value: "2"
  containers:
    - name: payments-worker
      image: python:3.12-slim
      command: ["sleep", "infinity"]
```

*dnsConfig merges these options into the pod's resolv.conf.*

---

## 7. Vihaan's Cutover, Done Properly

The next migration, to a new server pair a month later, went very differently.

1. **Two days before:** lower the A record TTL from 86,400 to 300 seconds.
2. **Wait one old TTL:** after 24 hours, every resolver has the 300 second version.
3. **Change the record** at 3 PM on a Tuesday, not during the dinner rush.
4. **Check many resolvers:** a small script asks 1.1.1.1, 8.8.8.8, 9.9.9.9 and OpenDNS what they see.
5. **Keep the old server running** until its traffic falls to zero in the access logs.
6. **Raise the TTL back** to 3,600 once everything is stable.

```bash
#!/usr/bin/env bash
set -euo pipefail

NAME="${1:?usage: check-dns.sh name}"

for r in 1.1.1.1 8.8.8.8 9.9.9.9 208.67.222.222; do
  printf '%-16s %s\n' "$r" "$(dig +short "@$r" "$NAME" A | tr '\n' ' ')"
done
```

*check-dns.sh asks four public resolvers for the same name.*

```plaintext
1.1.1.1          13.200.55.81
8.8.8.8          13.200.55.81
9.9.9.9          13.235.10.24
208.67.222.222   13.200.55.81
```

One resolver still had the old answer, so the old server stayed on for ten more minutes. Zero failed orders, and the old server was switched off that evening.

---

## 8. Myths and Beginner Mistakes

**✅ Pros**

- Reality: a DNS change spreads as caches expire, and the TTL controls how long that takes.
- Reality: your laptop shows one resolver's cache; users on other networks may see another answer.
- Reality: SERVFAIL and NXDOMAIN mean different things and point to different fixes.
- Reality: inside Kubernetes, search domains and ndots shape every external lookup.

**❌ Cons**

- Myth: DNS propagation is a mysterious wait of 24 to 48 hours.
- Myth: if it works on my machine, DNS is fine everywhere.
- Myth: any DNS error just means the name is wrong.
- Myth: pods resolve names exactly like a normal server.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Changing a record with a long TTL | Users hit the old IP for hours | Lower the TTL a day ahead |
| Switching off the old target at once | Cached clients fail | Wait until its traffic reaches zero |
| Editing /etc/resolv.conf on Ubuntu | systemd resolved overwrites it | Use netplan or resolved.conf |
| Testing only from your own laptop | You see one cache, not the world | Query several public resolvers |
| Querying a name before creating it | NXDOMAIN gets cached | Create first, then test |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens when you type a URL? | hosts file, stub resolver, recursive resolver, root, TLD, authoritative, caching with TTL |
| Recursive vs authoritative server? | One finds answers for clients and caches, the other holds the real records |
| Why did a DNS change not take effect? | TTL and caching, negative caching, client side caches |
| NXDOMAIN vs SERVFAIL? | Name does not exist vs the resolver could not get an answer |
| Why is DNS slow in Kubernetes pods? | ndots:5 and search domains cause extra lookups; trailing dot or dnsConfig |

#### A weak answer and a strong one

> DNS converts domain names into IP addresses. When you change a record it takes time to propagate.

> A lookup goes from the app through the hosts file to a local stub like systemd resolved, then to a recursive resolver. On a cache miss the resolver asks a root server, then the TLD, then the authoritative server, and caches the answer for the TTL. That TTL is why changes feel slow, so before a cutover I lower it a day ahead, check several public resolvers with dig, and keep the old target alive until its traffic stops.

The strong answer replaces the vague word propagation with the real mechanism: caches and TTLs.

---

## 10. Try This Today

Free, about 15 minutes, on any Linux machine, WSL or a free tier instance. Install dig with `sudo apt install dnsutils` if needed.

- **Trace:** run `dig +trace google.com` and name the root, TLD and authoritative steps.
- **Watch a TTL fall:** run `dig google.com @1.1.1.1` twice, a minute apart, and compare the TTL numbers.
- **Compare views:** run `cat /etc/resolv.conf` and `resolvectl status` and find your upstream resolver.
- **See failures:** run `dig doesnotexist.example.com` and read the NXDOMAIN status and SOA in the authority section.

---

## 11. Key Takeaways

- Resolution goes hosts file, local stub, recursive resolver, then root, TLD and authoritative servers on a cache miss.
- On Ubuntu, 127.0.0.53 is systemd resolved; on AWS the upstream VPC resolver is at the base address plus two.
- dig shows status, TTL and which server answered; dig +trace shows the full walk.
- TTL controls how fast changes spread, so lower it a day before any cutover.
- In Kubernetes, ndots and search domains can multiply lookups for external names.
- Next up is **SSH Basics**, which shows how you securely log in to the servers whose names you can now resolve, with keys instead of passwords.
