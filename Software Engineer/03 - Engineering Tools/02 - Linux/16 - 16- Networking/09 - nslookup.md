# nslookup

*Linux › 16: Networking*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/nslookup

`nslookup` is the older DNS query tool. It is simpler than `dig`, less precise, and present on Windows as well as Linux.

---

## 1. Basic Use

```bash
nslookup example.com
nslookup example.com 8.8.8.8      # ask a specific server
nslookup -type=MX example.com
```

The output is shorter than `dig` and easier to read at a glance.

---

## 2. The Non-Authoritative Note

```bash
Server:     127.0.0.53
Address:    127.0.0.53#53

Non-authoritative answer:
Name:    example.com
Address: 93.184.216.34
```

Non-authoritative simply means the answer came from a cache rather than from the domain's own name server. It is normal and not a warning.

`127.0.0.53` as the server is the local systemd resolver, which is the default on modern Ubuntu.

---

## 3. A Real-Life Analogy

Asking a colleague for a phone number against checking the official directory.

The colleague is quicker and usually right. For anything where being current matters, you check the source.

---

## 4. Why dig Is Preferred

- `dig` output is closer to the actual DNS protocol, so it shows TTLs and record details exactly.
- `dig +short` is trivially parseable in a script, while `nslookup` output is not.
- `dig +trace` has no equivalent.
- `nslookup` has been declared deprecated more than once, though it keeps surviving.

Use `dig` where you can. Use `nslookup` when you are on Windows or on a minimal system that has it and not `dig`.

---

## 5. Interactive Mode

```bash
nslookup
> server 8.8.8.8
> set type=MX
> example.com
> exit
```

Running it with no argument opens a prompt where you can change settings and make several queries. Convenient for exploring one domain thoroughly.

---

## 6. Checking Which Resolver Is Used

![A query passing through the local resolver and its cache](../images/nslookup/1785570108432-754274429.png)

```bash
nslookup example.com | head -2
cat /etc/resolv.conf
resolvectl status        # on systemd systems
```

The server line tells you who answered. If it is not the resolver you expected, that alone explains a stale or wrong answer.

---

## 7. When DNS Is the Problem

```bash
ping -c1 8.8.8.8           # network works
nslookup google.com        # does name resolution
cat /etc/resolv.conf       # is a resolver configured at all
```

An empty or wrong `/etc/resolv.conf` gives exactly the symptom of a machine that pings addresses fine and cannot open any website.

---

