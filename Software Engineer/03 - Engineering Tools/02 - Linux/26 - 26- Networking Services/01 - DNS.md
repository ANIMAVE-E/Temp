# DNS

*Linux › 26: Networking Services*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/dns

DNS turns names into addresses. Nothing on the internet works without it and it is the cause of a disproportionate number of outages.

---

## 1. How a Lookup Works

![A resolver working down from the root servers to the authoritative one](../images/dns/1785571018856-524008866.png)

Your machine asks a resolver. If it does not have the answer cached, it asks the root servers who handles `.com`, then asks those who handles `example.com`, then asks that server for the record.

Each step is cached, which is why the second lookup of the same name is instant.

---

## 2. Where Your Machine Looks

```bash
cat /etc/resolv.conf
resolvectl status              # on systemd systems
cat /etc/nsswitch.conf         # the order of lookup methods
```

`/etc/hosts` is normally checked before DNS. That is how a local override works and it is also how a stale entry can send you to the wrong place.

---

## 3. A Real-Life Analogy

A phone directory with several editions in circulation.

Everyone eventually gets the current number. Some copies are older than others, which is why a change takes time to be seen everywhere.

---

## 4. TTL Explains Most Confusion

```bash
dig example.com | grep -A1 "ANSWER SECTION"
example.com.  3600  IN  A  93.184.216.34
```

That 3600 means resolvers may cache this answer for an hour. Change the record and some people still get the old address for up to that long.

Lowering the TTL before a planned change, then raising it afterwards, is the standard practice for a migration.

---

## 5. Record Types Worth Knowing

| Type | Points to |
|---|---|
| A | An IPv4 address |
| AAAA | An IPv6 address |
| CNAME | Another name |
| MX | Mail servers |
| TXT | Text used for domain verification and SPF |
| NS | The authoritative name servers |

---

## 6. Diagnosing

```bash
ping -c1 8.8.8.8            # is the network up
dig +short example.com      # does resolution work
dig @8.8.8.8 example.com    # does another resolver agree
dig +trace example.com      # follow it from the root
```

If the address pings and the name does not resolve, it is DNS. If another resolver gives a different answer, yours has stale data.

---

## 7. Running Your Own

```bash
sudo apt install dnsmasq
sudo systemctl enable --now dnsmasq
```

A small local resolver caches answers for a whole office or lab, which speeds things up and lets you define internal names that do not exist publicly.

---

