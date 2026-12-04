# DNS Hierarchy

*Computer Networks › DNS*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/dns-hierarchy

*The dns-resolution-flow topic walked through root servers, TLD servers, and authoritative servers in action, but treated the overall structure they belong to somewhat briefly. This topic zooms out and looks directly at that structure itself, the hierarchical tree that organizes every single domain name on the entire internet.*

Understanding this tree shape makes the resolution flow from the previous topic feel obvious in hindsight, since the resolution process is really just walking down this exact tree, one level at a time.

![dns-hierarchy](../images/dns-hierarchy/1785437575586-733680473.png)

---

## 1. DNS Is Organized as a Tree

Every domain name on the internet fits into one single, enormous tree structure. At the very top sits the root. Below the root sit the top level domains, .com, .org, .io, and many others. Below each top level domain sit the actual registered domains, like example.com. And below a registered domain, an organization is free to create as many subdomains as it wants, like www.example.com or api.example.com.

![DNS Is Organized as a Tree](../images/dns-hierarchy/1785437575586-332516987.png)

---

## 2. Reading a Domain Name Right to Left

This is a genuinely useful trick for understanding domain structure: a full domain name is actually read from RIGHT to LEFT to walk down the tree. Taking www.example.com apart this way: the implicit root, then com, the top level domain, then example, the specific registered domain, then www, a subdomain of that specific domain.

![Reading a Domain Name Right to Left](../images/dns-hierarchy/1785437575586-503525666.png)

---

## 3. Root Servers: The Foundation

The root servers introduced in the resolution flow topic sit at the very top of this entire tree. There is a small, well known set of them, but each one is actually run across many physical machines distributed globally, using a technique that routes a request to the nearest available copy. This deliberate distribution makes them extremely reliable, with no single physical failure able to take the whole system down.

![Root Servers: The Foundation](../images/dns-hierarchy/1785437575587-896443270.png)

> **A genuinely critical piece of infrastructure**
> 
> If the root servers were ever all unreachable at once, essentially no new DNS lookup starting from scratch could complete anywhere on the internet. Their reliability and distribution is treated with enormous seriousness for exactly this reason.

---

## 4. Types of Top Level Domains

Not all top level domains serve the same purpose. Generic top level domains, .com, .org, .net, are broadly available for general use. Country code top level domains, .uk, .in, .jp, are tied to specific countries. Sponsored top level domains, .edu, .gov, are restricted to specific kinds of organizations, universities and government bodies respectively.

![Types of Top Level Domains](../images/dns-hierarchy/1785437575587-526960479.png)

| Type | Example | Restriction |
|---|---|---|
| Generic | .com, .org, .net | Broadly available for general use |
| Country code | .uk, .in, .jp | Tied to a specific country |
| Sponsored | .edu, .gov | Restricted to specific kinds of organizations |

---

## 5. Subdomains: Genuine Flexibility Within One Domain

Once an organization registers a domain, it has complete freedom to create as many subdomains underneath it as it wants, with no need to register anything new or ask any outside authority for permission. www.example.com for the main website, api.example.com for a separate API service, mail.example.com for email, all live freely under the one single registered example.com domain.

![Subdomains: Genuine Flexibility Within One Domain](../images/dns-hierarchy/1785437575587-458514940.png)

> **Subdomains cost nothing extra to create**
> 
> Unlike registering a brand new domain, creating a new subdomain under a domain you already own requires no separate registration or fee at all, it is entirely under your own control.

---

## 6. A Postal System Analogy

A country postal system delegates responsibility in layers, exactly like DNS does. The country level delegates regional sorting down to states or provinces, which delegate local delivery down to individual cities, which finally delegate down to individual streets and addresses. Each layer only needs to understand its own local piece, trusting the layer above and below to handle the rest.

![A Postal System Analogy](../images/dns-hierarchy/1785437575587-435626937.png)

---

## 7. Decentralized Ownership Within a Centralized Structure

The root and top level domain servers are managed by dedicated global authorities, following carefully coordinated rules. But once an organization actually registers a specific domain, it has genuine, complete autonomy to manage everything underneath that domain however it wants, entirely on its own. This balance, tight coordination at the top, real freedom underneath, is what lets DNS scale to the entire planet while still letting individual organizations manage their own piece freely.

![Decentralized Ownership Within a Centralized Structure](../images/dns-hierarchy/1785437575587-876313207.png)

| Tree level | Who controls it |
|---|---|
| Root | A small set of globally coordinated authorities |
| Top level domain | A designated registry for each specific TLD |
| Registered domain and subdomains | The individual organization that registered it |

---

## 8. Common Mistakes and Key Takeaways

- Assuming a subdomain needs to be separately registered or approved by an outside authority, when a domain owner can freely create as many subdomains as they want under their own domain.
- Forgetting that a domain name is naturally read right to left to walk down the tree, top level domain first, then the specific domain, then any subdomain.
- DNS is organized as one single, enormous global tree, root at the top, top level domains next, then registered domains, then subdomains.
- Root servers are deliberately distributed globally for extreme reliability.
- Top level domains come in generic, country specific, and sponsored varieties.
- Individual domain owners have full, free control over their own subdomains.

