# Three Way Handshake

*Computer Networks › TCP Deep Dive*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/three-way-handshake

*The TCP overview topic mentioned the three way handshake briefly, just enough to know it exists before any real data can flow. This topic gives you the full mechanics: exactly what each of the three steps does, why it takes exactly three and not two or four, and what happens when something goes wrong along the way.*

Before two devices can reliably exchange data over TCP, they need to agree on a few things first: that both sides are actually reachable and listening, and critically, what starting sequence number each side will use for its own data. The sequence numbering itself is covered in full in its own dedicated topic later in this module. Here, you will see exactly how that starting agreement gets made.

![three-way-handshake](../images/three-way-handshake/1785437214904-293148807.png)

---

## 1. Step One: SYN

The client that wants to open a connection sends a segment with the SYN flag set, along with a randomly chosen initial sequence number it will use for its own data going forward. This single segment says two things at once: I want to connect, and here is exactly where my sequence numbering will start.

![Step One: SYN](../images/three-way-handshake/1785437214904-9299679.png)

> **Why the number matters right away**
> 
> Every byte the client sends after this point will be numbered starting from this exact value. Getting this number agreed on up front is what makes the sequence number tracking covered later in this module actually work correctly from the very first byte.

---

## 2. Step Two: SYN ACK

The server responds with its own SYN, containing its own independently chosen random initial sequence number, combined with an ACK acknowledging the client sequence number. This single segment genuinely does two separate jobs at once: agreeing to the connection and proposing its own starting point, AND confirming it received the client opening message.

![Step Two: SYN ACK](../images/three-way-handshake/1785437214905-520391083.png)

---

## 3. Step Three: ACK

The client sends a final acknowledgment, confirming the server sequence number. At this exact point, both sides have independently confirmed they can hear each other, and the connection is now officially established. Real application data can start flowing immediately after this.

![Step Three: ACK](../images/three-way-handshake/1785437214905-908312611.png)

---

## 4. A Full Worked Example With Real Numbers

Tracing through concrete numbers makes this click. Say the client picks initial sequence number 1000, and the server independently picks initial sequence number 5000. The client sends SYN with sequence 1000. The server responds with SYN ACK, its own sequence 5000, and acknowledgment 1001, meaning it correctly received the client starting point and is now expecting the next byte after it. The client then sends ACK with acknowledgment 5001, confirming the server starting point the same way.

| Step | Segment | What it carries |
|---|---|---|
| 1 | SYN | Client proposes sequence 1000 |
| 2 | SYN ACK | Server proposes sequence 5000, acknowledges 1001 |
| 3 | ACK | Client acknowledges 5001 |

---

## 5. Why Exactly Three Steps, Not Two, Not Four

Two steps genuinely is not enough. If the client sent SYN and the server just started sending data with no ACK back at all, the client could never be sure the server actually received its SYN correctly in the first place. Only one direction would have been confirmed.

![Why Exactly Three Steps, Not Two, Not Four](../images/three-way-handshake/1785437214905-737118342.png)

Three steps is the genuine minimum needed for BOTH sides to independently prove, to themselves and to each other, that they can both send and receive successfully. A fourth step would be redundant, since by the end of step three, both sides already have everything they need to know the connection works in both directions.

---

## 6. Why the Initial Numbers Are Randomized

If initial sequence numbers always started at some predictable, fixed value, an attacker watching or guessing at a connection could more easily predict what numbers are coming next, and potentially inject or hijack traffic into an ongoing connection. Starting from a genuinely random number for every single new connection makes this meaningfully harder to pull off.

> **A real security consideration, not just theory**
> 
> This randomization is a genuine, deliberate security measure, not an arbitrary implementation detail. Predictable sequence numbers were a real, exploited weakness in early networking history, which is exactly why modern systems randomize them carefully.

---

## 7. The Connection States Along the Way

A TCP socket genuinely moves through a sequence of named states during this process, and this state tracking is real, not just a conceptual convenience, it is part of why establishing a TCP connection carries genuine overhead on both ends.

![The Connection States Along the Way](../images/three-way-handshake/1785437214905-308707131.png)

| State | When it applies |
|---|---|
| CLOSED | Before anything starts |
| SYN SENT | Client, right after sending its own SYN |
| SYN RECEIVED | Server, right after responding with SYN ACK |
| ESTABLISHED | Both sides, once the final ACK arrives |

---

## 8. What Happens If a SYN Gets Lost

If the initial SYN, or the SYN ACK response, gets lost somewhere along the way, the sending side simply times out waiting for the expected response and automatically resends it. This is exactly why establishing a new TCP connection can occasionally feel slightly slow on a flaky or congested network, the handshake itself is being retried under the hood.

![What Happens If a SYN Gets Lost](../images/three-way-handshake/1785437214906-231114362.png)

---

## 9. The Real Cost of This Setup

Picking up a phone and calling someone captures this well. You dial, hello is echoed back, can you hear me, and you confirm yes I can hear you, only after this brief exchange does the actual conversation begin. That brief back and forth is the three way handshake in miniature.

This entire exchange has to complete before a single byte of real application data is sent, and this is exactly the setup cost UDP deliberately skips entirely. If the round trip time between two points is 100 milliseconds, the handshake alone costs roughly one and a half round trips, about 150 milliseconds, spent purely on setup before the very first real byte has moved at all.

![The Real Cost of This Setup](../images/three-way-handshake/1785437215555-906857325.png)

---

## 10. Common Mistakes and Key Takeaways

- Assuming the handshake is only about the client asking permission to connect, when it is genuinely mutual, both sides prove they can send and receive.
- Forgetting that the SYN ACK segment does two separate jobs at once, acknowledging the client and proposing the server own sequence number, all in a single segment.
- A TCP connection cannot exchange real data until all three steps complete.
- Each side independently chooses its own random initial sequence number.
- Three steps is the minimum needed for both sides to confirm both directions work.
- The handshake has a real, measurable time cost, roughly one and a half round trips.
- A lost SYN or SYN ACK is handled automatically through timeout and resend.

