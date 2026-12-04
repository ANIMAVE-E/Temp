# CIDR

*Computer Networks › IP Addressing & Routing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/cidr

*You have probably already seen an address written like 192.168.1.0/24 somewhere, in a router settings page, a cloud provider dashboard, or a networking diagram. That trailing slash and number is CIDR notation, and once you understand what it actually means, a whole category of networking configuration suddenly makes sense.*

CIDR, Classless Inter Domain Routing, is the standard way modern networks describe a whole range of IP addresses using one compact piece of notation, rather than listing every single address out individually.

![cidr](../images/cidr/1785437541162-808408124.png)

---

## 1. The Problem CIDR Actually Solves

Long before CIDR, IP addresses were divided into a small number of rigid, fixed size classes, Class A, Class B, Class C, each one a fixed, predetermined block size. This was genuinely wasteful: an organization needing a bit more than a small Class C block was often handed an enormous Class B block instead, wasting a huge number of addresses that organization would never actually use.

![The Problem CIDR Actually Solves](../images/cidr/1785437541163-279656382.png)

CIDR fixed this by letting a network be described as exactly the size it actually needs, not forced into one of a few rigid, predetermined sizes. This is directly why it is called classless, it does away with the old rigid class system entirely.

---

## 2. Reading CIDR Notation: The Prefix Length

An IPv4 address has 32 total bits. The number after the slash in CIDR notation, called the prefix length, says exactly how many of those 32 bits are fixed and shared across the whole network, the network part. The remaining bits are free to vary from one device to the next within that network, the host part.

![Reading CIDR Notation: The Prefix Length](../images/cidr/1785437541163-391530744.png)

---

## 3. A Worked Example: /24

Take 192.168.1.0/24. The /24 says the first 24 bits are fixed, which corresponds exactly to the first three of the four numbers, 192.168.1. The remaining 8 bits are free to vary, giving 256 possible addresses in total, from 192.168.1.0 all the way through 192.168.1.255.

![A Worked Example: /24](../images/cidr/1785437541163-258847401.png)

---

## 4. A Worked Example: /16

Take 10.0.0.0/16. The /16 says only the first 16 bits are fixed, corresponding to the first two numbers, 10.0. The remaining 16 bits are free to vary, giving a much larger 65536 possible addresses.

![A Worked Example: /16](../images/cidr/1785437541687-670265145.png)

| Notation | Fixed bits | Free bits | Total addresses |
|---|---|---|---|
| 192.168.1.0/24 | 24 | 8 | 256 |
| 10.0.0.0/16 | 16 | 16 | 65536 |

---

## 5. The Core Rule: Smaller Number Means Bigger Block

This trips people up at first, but it makes sense once you see the mechanism. A SMALLER number after the slash means fewer bits are fixed, leaving MORE bits free to vary, which means a BIGGER block of addresses. A LARGER number after the slash means more bits are fixed, leaving fewer free, which means a SMALLER, more precise block.

![The Core Rule: Smaller Number Means Bigger Block](../images/cidr/1785437541688-676889571.png)

> **The rule stated once more, clearly**
> 
> Prefix length and block size move in opposite directions. Fewer fixed bits, /16 for instance, means a larger block. More fixed bits, /24 for instance, means a smaller block.

---

## 6. Why This Matters for Real Routers

CIDR is not just a convenient shorthand for humans, it is genuinely central to how real routers work efficiently at internet scale. One single CIDR entry in a router routing table can represent an entire block of thousands, even millions, of individual addresses, dramatically smaller and more efficient than a table that had to list every single address one by one, tying directly forward to the routing fundamentals topic later in this module.

![Why This Matters for Real Routers](../images/cidr/1785437541688-756956193.png)

---

## 7. Real World Examples You Will Actually See

A typical home network is commonly a /24, giving 256 addresses, more than enough for any home. A cloud provider handing your team a large private network block might use something like a /16, giving tens of thousands of addresses for a big, growing set of servers. A single, specific address, like the well known public DNS server 8.8.8.8, is sometimes written as /32, meaning every single bit is fixed, a block of exactly one address.

![Real World Examples You Will Actually See](../images/cidr/1785437541688-689828021.png)

| Common prefix | Typical use |
|---|---|
| /32 | A single specific address, no range at all |
| /24 | A small network, like a typical home, 256 addresses |
| /16 | A large network, like a cloud provider block, 65536 addresses |

> **This is exactly what the sibling subnetting-basics topic builds on**
> 
> CIDR gives you the notation for describing an address range. The subnetting-basics topic covers how to actually take one larger block and deliberately divide it into several smaller ones using this exact same notation.

---

## 8. Common Mistakes and Key Takeaways

- Assuming a bigger number after the slash means a bigger block of addresses, when it is actually the opposite, a bigger number means fewer free bits and a smaller block.
- Treating the number after the slash as just decoration, when it is precisely what defines how many addresses the network actually contains.
- CIDR notation pairs an address with a prefix length describing an entire address range at once.
- Fewer fixed bits means a bigger block; more fixed bits means a smaller block.
- CIDR replaced the old rigid, wasteful class based system entirely.
- CIDR keeps real router routing tables compact and efficient at internet scale.

