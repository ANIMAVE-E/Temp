# dig

*Linux › 16: Networking*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/dig

`dig` queries DNS. When something is unreachable by name but fine by address, this is the tool that tells you why.

---

## 1. A Basic Lookup

![A name being resolved to an address](../images/dig/1785569602344-959369943.png)

```bash
dig example.com
dig +short example.com        # just the answer
dig example.com MX            # mail servers
dig example.com NS            # name servers
```

`+short` is the form you want most of the time. The full output is detailed and mostly noise when you only need the address.

---

## 2. Reading the Full Output

```bash
;; QUESTION SECTION:
;example.com.            IN  A

;; ANSWER SECTION:
example.com.     3600   IN  A   93.184.216.34

;; Query time: 24 msec
;; SERVER: 8.8.8.8#53
```

The `3600` is the TTL in seconds, meaning how long this answer may be cached. That number explains why a DNS change you made an hour ago is still not visible everywhere.

The `SERVER` line tells you which resolver answered, which matters when you suspect the wrong one is being used.

---

## 3. A Real-Life Analogy

A phone directory lookup.

You know the name and need the number. The directory has an edition date, so a recently changed number may not be in the copy you are holding.

---

## 4. Asking a Specific Server

```bash
dig @8.8.8.8 example.com          # ask Google's resolver
dig @1.1.1.1 example.com          # ask Cloudflare's
dig @ns1.example.com example.com  # ask the authoritative server
```

This is how you tell a caching problem from a real one. If the authoritative server has the new record and your resolver does not, you are waiting for a cache to expire.

---

## 5. Common Record Types

| Type | Holds |
|---|---|
| A | An IPv4 address |
| AAAA | An IPv6 address |
| CNAME | An alias to another name |
| MX | Mail servers |
| TXT | Arbitrary text used for verification and SPF |
| NS | The authoritative name servers |

```bash
dig +short example.com TXT
dig +short mail.example.com CNAME
```

---

## 6. Reverse Lookups

```bash
dig -x 93.184.216.34
dig +short -x 8.8.8.8
```

This goes from address to name. Mail servers check it, so a missing reverse record is a common reason mail from a new server gets rejected.

---

## 7. Tracing the Whole Path

```bash
dig +trace example.com
```

This follows the resolution from the root servers down, showing each step. It is the tool for a delegation problem, where a domain works from some places and not others.

---

