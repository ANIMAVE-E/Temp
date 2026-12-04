# Sessions

*Computer Networks › HTTP & HTTPS*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/sessions

*The cookies topic covered how a small piece of data can travel automatically with every request to a site. Sessions are one of the single most common, important uses of that exact mechanism, letting a website maintain real, meaningful state about a specific user, like being logged in, without ever storing the sensitive data itself directly inside the cookie.*

This distinction, a cookie holding just an identifier versus the actual real data living safely on the server, is genuinely important, both for security and for understanding how login systems actually work under the hood.

![sessions](../images/sessions/1785437776309-712799785.png)

---

## 1. The Problem With Putting Everything Directly in a Cookie

It would technically be possible to store all of a user actual data, their identity, their cart, their preferences, directly inside a cookie itself. But this is genuinely risky and impractical: cookies have real size limits, they get sent back and forth on every single request adding overhead, and critically, their contents are visible to, and potentially tamperable by, the client itself.

![The Problem With Putting Everything Directly in a Cookie](../images/sessions/1785437776309-948614886.png)

---

## 2. How a Session Actually Gets Created

When a user successfully logs in, the server creates a session record, storing the actual meaningful data, who this user is, and whatever else needs remembering, safely on the server itself. It assigns this record a unique session ID, and sends just that ID back to the browser inside a cookie, exactly the mechanism covered in the cookies topic.

![How a Session Actually Gets Created](../images/sessions/1785437776309-620820505.png)

---

## 3. How Later Requests Actually Use It

On every later request, the browser automatically includes that session ID cookie, exactly as covered in the cookies topic. The server takes that ID, looks up the matching session record it created earlier, and instantly knows exactly who this request is actually coming from and what state they are currently in.

![How Later Requests Actually Use It](../images/sessions/1785437776309-982428860.png)

| What travels in the cookie | What lives on the server |
|---|---|
| Just a session ID, a small, opaque value | The actual meaningful data, identity, cart, preferences |

---

## 4. What Actually Gets Stored in a Session

A typical session record holds exactly the kind of state a stateless protocol otherwise could not remember on its own: who is currently logged in, the contents of an in progress shopping cart, data from a partially completed multi step form, or any other temporary, per user state that needs to persist across several separate requests.

![What Actually Gets Stored in a Session](../images/sessions/1785437776972-235587162.png)

> **This directly solves the statelessness problem**
> 
> Recall from http-basics that HTTP treats every request as completely independent, with no built in memory. Sessions, built on top of cookies, are precisely the mechanism that gives a website a working, coherent memory of a specific user across many separate requests despite that.

---

## 5. Sessions Eventually Expire

A session does not last forever. After a set period of inactivity, it automatically expires, and the user needs to log in again to get a genuinely fresh session. This is a deliberate security measure, an abandoned, never expiring session would otherwise remain usable indefinitely, a real risk if that session ID were ever somehow exposed.

![Sessions Eventually Expire](../images/sessions/1785437776974-186650146.png)

| Property | Value |
|---|---|
| What expires | The server side session record itself |
| What triggers expiry | A set period with no further activity from that session |
| What happens after expiry | The user must log in again to get a fresh session |

---

## 6. A Real World Analogy

A hotel room key card captures this well. The key card itself does not contain your actual belongings, your clothes, your luggage, sitting safely inside the room. It simply proves which specific room is actually yours, letting the hotel staff and the door lock recognize you without needing to physically carry your entire luggage around with you everywhere you go.

![A Real World Analogy](../images/sessions/1785437776974-366712368.png)

> **The key card can be safely reissued**
> 
> If a hotel key card is lost, the hotel reissues a new one and deactivates the old, your belongings in the room were never at risk. This is exactly why an exposed session ID can simply be invalidated on the server, without the underlying user data ever being directly exposed.

---

## 7. Cookies and Sessions, Tied Together Precisely

Cookies are the general delivery mechanism, any small piece of data that travels automatically with requests to a site. Sessions are one specific, extremely common USE of that mechanism, tying a small ID traveling in a cookie to real, meaningful data kept safely on the server. Understanding this distinction is exactly what makes both topics click together properly.

![Cookies and Sessions, Tied Together Precisely](../images/sessions/1785437776975-656584007.png)

---

## 8. Common Mistakes and Key Takeaways

- Assuming a cookie itself holds all of a user actual data, when in a proper session based design, the cookie only ever holds a small, opaque identifier.
- Confusing cookies and sessions as the exact same thing, when a cookie is the general delivery mechanism, and a session is one specific, common use of it.
- A session lets a website maintain real, meaningful state about a user without exposing that data directly to the client.
- The real session data lives safely on the server; only a small ID travels back and forth in a cookie.
- Sessions automatically expire after inactivity, a deliberate, important security measure.

