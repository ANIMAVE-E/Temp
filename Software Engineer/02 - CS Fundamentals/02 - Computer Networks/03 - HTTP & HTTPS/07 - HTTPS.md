# HTTPS

*Computer Networks › HTTP & HTTPS*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/https

*Every HTTP topic so far in this module has quietly glossed over a real problem, plain HTTP sends everything as readable, unprotected text, visible to anyone positioned on the network path between you and the server. HTTPS is exactly HTTP with encryption wrapped around it, and this topic covers precisely why that matters, and what it actually protects.*

You almost certainly already trust HTTPS every day, that small padlock icon in your browser address bar, without necessarily knowing exactly what problem it is solving underneath.

![https](../images/https/1785437776975-837366359.png)

---

## 1. The Real Problem: Plain HTTP Is Readable by Anyone Watching

Plain HTTP sends its content as readable plaintext across the network. Anyone genuinely positioned on the path between your device and the server, a compromised WiFi network, an intermediary router, could potentially read, or even silently tamper with, that content in transit. A password typed into a plain HTTP login form is genuinely exposed to exactly this risk.

![The Real Problem: Plain HTTP Is Readable by Anyone Watching](../images/https/1785437776976-223127279.png)

---

## 2. HTTPS: HTTP Wrapped in TLS

HTTPS is not a genuinely different protocol from HTTP at its core, it is the exact same HTTP conversation, methods, status codes, headers, everything covered elsewhere in this module, wrapped inside TLS, Transport Layer Security, before being sent over the underlying TCP connection.

![HTTPS: HTTP Wrapped in TLS](../images/https/1785437776976-604267652.png)

---

## 3. What This Encryption Actually Provides

HTTPS provides three genuinely distinct guarantees at once. Confidentiality, the actual content cannot be read by anyone eavesdropping on the connection. Integrity, the content cannot be silently modified in transit without that tampering being detected. Authenticity, you can actually verify you are genuinely talking to the real, legitimate server, not an imposter pretending to be it.

![What This Encryption Actually Provides](../images/https/1785437776977-590384031.png)

| Guarantee | What it actually protects against |
|---|---|
| Confidentiality | Someone reading the content while it is in transit |
| Integrity | Someone silently modifying the content in transit |
| Authenticity | Accidentally talking to an imposter pretending to be the real server |

---

## 4. Establishing the Encrypted Channel First

Before any actual HTTP data can flow over an HTTPS connection, a TLS handshake has to happen first, establishing the actual encrypted channel itself. This full process, exactly how two sides that have never talked before can agree on encryption keys securely, is covered in complete mechanical depth in its own dedicated topic immediately following this one.

![Establishing the Encrypted Channel First](../images/https/1785437776977-252757704.png)

> **Tying directly to the request-response-lifecycle topic**
> 
> Recall this handshake was already mentioned briefly as a real step in the full page load sequence, this is exactly the same handshake, now getting its own complete, dedicated treatment.

---

## 5. The Padlock: A Visible, Trustworthy Signal

The padlock icon shown in a browser address bar is a direct, visible signal that the current connection is genuinely using HTTPS, its content actually protected by the guarantees covered above. This is precisely why security conscious users, and increasingly browsers themselves, treat its presence or absence as a genuinely meaningful signal, not just decoration.

![The Padlock: A Visible, Trustworthy Signal](../images/https/1785437776977-478028736.png)

> **The padlock confirms encryption, not trustworthiness**
> 
> The padlock only confirms the connection itself is genuinely encrypted and talking to the domain it claims to be. It says nothing about whether the actual website content or operator is trustworthy, those are two genuinely separate questions.

---

## 6. From Optional to the Effective Default

HTTPS was once considered optional, reserved mainly for genuinely sensitive pages like a checkout or login form. Today, it is effectively the default across nearly the entire web, with browsers actively warning users when a site is still plain, unencrypted HTTP, and search engines factoring HTTPS into how they rank sites.

![From Optional to the Effective Default](../images/https/1785437777445-976759762.png)

| Era | Typical HTTPS usage |
|---|---|
| Earlier web | Reserved mainly for login and checkout pages |
| Today | The effective default across nearly the entire web |

---

## 7. A Real World Analogy

Plain HTTP is like writing a message on an open postcard, anyone who actually handles it along its journey, a postal worker, anyone with access at any point, can freely read exactly what it says. HTTPS is like sealing that same message inside a genuinely tamper evident envelope, only the intended recipient can actually open and read what is inside.

![A Real World Analogy](../images/https/1785437777446-760953934.png)

---

## 8. Common Mistakes and Key Takeaways

- Assuming HTTPS is a genuinely separate protocol from HTTP, when it is the exact same HTTP conversation, just wrapped in TLS encryption before being sent.
- Assuming HTTPS only protects a password field specifically, when it protects the ENTIRE conversation, every request and every response, not just specific sensitive fields.
- Plain HTTP exposes its content as readable, unprotected plaintext to anyone on the network path.
- HTTPS provides confidentiality, integrity, and authenticity together, not just one of the three.
- A TLS handshake establishes the actual encrypted channel before any HTTP data is ever sent.
- HTTPS has shifted from an optional protection to the effective default across the modern web.

