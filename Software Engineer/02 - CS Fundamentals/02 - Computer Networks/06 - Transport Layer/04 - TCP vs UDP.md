# TCP vs UDP

*Computer Networks › Transport Layer*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/tcp-vs-udp

If there is one question in this entire transport layer module that actually earns its keep at your job, it is this one. Not what is a socket, not what is a port number, but this: when you sit down to design something that talks over a network, do you reach for TCP or do you reach for UDP?

You have already met each of these protocols on its own terms. The TCP Overview topic walked through TCP's handshake, acknowledgments, and retransmission machinery in full, and the UDP Overview topic covered UDP's stripped down, connectionless design from the ground up. This topic does not repeat any of that groundwork. It puts the two protocols side by side and asks the only question that actually matters once you already know how each one works: given a real system in front of you, which one genuinely fits?

![tcp-vs-udp](../images/tcp-vs-udp/1785437068735-440110464.png)

---

## 1. Side by Side, Every Dimension That Matters

Start with the full picture in one place. Every dimension where TCP and UDP genuinely diverge, laid out side by side, so you can see at a glance exactly what you are trading away no matter which one you pick for a given job.

| Dimension | TCP | UDP |
|---|---|---|
| Connection setup | Requires a three way handshake before any data moves | No handshake at all, the first packet already carries data |
| Reliability | Guarantees delivery, lost data is detected and resent automatically | Makes no guarantee whatsoever, a lost datagram is simply gone |
| Ordering | Guarantees data arrives in the exact order it was sent | No ordering guarantee, datagrams can arrive in any order or not at all |
| Speed and overhead | Slower, the handshake and constant acknowledgments add real overhead | Faster, minimal overhead since there is nothing to acknowledge |
| Header size | Larger, at least 20 bytes per segment | Minimal, just 8 bytes per datagram |
| Use case fit | Correctness critical data, where being wrong is worse than being slow | Speed critical data, where being late is worse than being imperfect |

None of these differences are minor. A handshake means TCP cannot send a single byte of actual data until three messages have crossed the network first, while UDP's very first packet already carries real content. That gap alone is why UDP feels almost instant for small, quick exchanges, and why TCP feels comparatively heavy for the exact same size of message.

![Side by Side, Every Dimension That Matters](../images/tcp-vs-udp/1785437068736-525771092.png)

Picture it as two very different price tags. Every TCP segment carries a bigger header and rides on the back of a connection that had to be set up first and is kept alive with constant acknowledgment traffic. Every UDP datagram carries a tiny header and nothing else, no setup cost, no ongoing conversation to maintain.

> **The one line version**
> 
> TCP starts with a handshake, then guarantees ordered, complete delivery, at the cost of more overhead. UDP skips the handshake, makes no guarantee at all, and stays as light as possible. Everything else in this topic is really just this one sentence explored from different angles.

---

## 2. Two Very Different Conversations

Numbers on a page are one thing, but watching the two protocols actually talk is where the difference really lands. A TCP conversation looks like two people carefully confirming every sentence before moving on. A UDP conversation looks like one person reading a list out loud without ever checking if anyone is still listening.

![Two Very Different Conversations](../images/tcp-vs-udp/1785437068736-676057620.png)

TCP opens with the three way handshake, SYN, SYN ACK, ACK, before a single byte of your actual data moves. After that, every segment you send gets acknowledged individually, and if an acknowledgment never comes back, TCP resends the data automatically. The sender always knows exactly what the other side has received.

![Two Very Different Conversations](../images/tcp-vs-udp/1785437069024-715784980.png)

UDP skips all of that. The sender just sends, datagram after datagram, and moves on immediately without waiting for any confirmation. If a datagram is lost along the way, UDP itself will never notice, never resend it, and never tell the application it happened.

> **An old analogy that still works**
> 
> TCP behaves like a registered letter: the sender gets confirmation it arrived, and if it does not, another copy goes out. UDP behaves like a postcard: you drop it in the box and move on, with no confirmation and no resend if it never shows up.

---

## 3. The Fundamental Tradeoff

Strip away every technical detail and the choice between TCP and UDP comes down to one plain sentence: TCP trades speed for guaranteed correctness, and UDP trades guaranteed correctness for speed. Everything in the previous two sections is just this sentence expressed as a header size, a handshake, and an acknowledgment.

Neither protocol is simply better than the other, no matter how often TCP gets treated as the safe, correct default. They were built for genuinely different priorities, and a good engineer picks between them based on what a specific application actually needs, not out of habit or a vague sense that reliable sounds like it must be the right answer.

![The Fundamental Tradeoff](../images/tcp-vs-udp/1785437069025-795424678.png)

- Choose TCP and you give up raw speed in exchange for a guarantee
- Choose UDP and you give up the guarantee in exchange for raw speed
- There is no third option that hands you both of those for free
- The right choice depends entirely on what the specific application actually needs

---

## 4. A Decision Framework: The Questions to Actually Ask

Theory is easy to agree with and hard to apply under deadline pressure. What actually helps is a short, honest set of questions you can run through the moment you are deciding how a new piece of a system should talk over the network.

1. Does losing a small piece of data actually break the application? If losing one update would confuse or corrupt what the user sees, lean TCP. If a late or missing piece is genuinely fine, or even better than a stale resend, lean UDP.
2. Does the data need to arrive in the exact original order to make sense? A file, a page, or a financial record read out of order is often meaningless or dangerous, and that points straight at TCP.
3. Is this a continuous, real time stream where the newest data matters far more than an old one arriving late and perfectly ordered? Live positions, live prices, and live video all fit this shape, and that points at UDP.

![A Decision Framework: The Questions to Actually Ask](../images/tcp-vs-udp/1785437069026-866180495.png)

| Question to ask | What the answer suggests |
|---|---|
| Does losing a small piece of data actually break the application? | Yes points toward TCP, no points toward UDP |
| Does the data need to arrive in the exact original order to make sense? | Yes points toward TCP |
| Is this a continuous real time stream where the newest data matters far more than an old one? | Yes points toward UDP |

Run those three questions in order and the answer is usually obvious well before the third one. Most everyday systems, anything involving money, accounts, files, or content a user reads, land on TCP almost immediately. It is the smaller, more specific category of continuous, loss tolerant, freshness first data where UDP earns its place.

---

## 5. Real Applications, Real Choices

The best way to make this concrete is to look at what real, everyday applications actually chose, and why. None of these choices are accidental, each one is the direct result of running through the same questions above.

| Application | Protocol it actually uses | Why |
|---|---|---|
| Web browsing over HTTPS | TCP | A webpage missing content is broken and unacceptable |
| File transfer | TCP | A corrupted download is completely unusable |
| Video calls | UDP | A smooth ongoing stream matters more than one perfect but late frame |
| Online gaming | UDP | The newest position matters more than an old delayed one |
| DNS lookups | UDP by default | A lookup is small and fast, and simply retried if it fails |
| Email | TCP | A corrupted or incomplete email is unacceptable |

![Real Applications, Real Choices](../images/tcp-vs-udp/1785437069026-620595996.png)

DNS deserves a quick side note. A lookup uses UDP by default because it is small, fast, and cheap enough to simply retry if it fails, though the full story of how DNS actually works, including the cases where it falls back to TCP, belongs to its own dedicated topic later in this course.

---

## 6. When Engineers Try to Get Both

It is worth being honest that the TCP versus UDP choice is not always as clean as pick one and move on. Some modern protocols deliberately try to get the best of both worlds, and it is worth knowing that this hybrid approach exists, even without covering it in depth here.

The general idea is to build custom reliability logic on top of UDP itself, rather than using TCP's built in version. That gives an application UDP's raw speed and low setup cost, while still letting it detect and recover from real data loss in the specific spots where losing data would actually matter.

![When Engineers Try to Get Both](../images/tcp-vs-udp/1785437069027-609777912.png)

> **Worth knowing, not required reading here**
> 
> Some newer protocols build custom reliability on top of UDP specifically to get UDP's speed while still recovering from real loss when it matters. This is genuinely useful to know exists, even though it is a topic of its own and is not covered in full in this comparison.

---

## 7. Worked Scenario: Streaming Live Stock Prices

Here is a genuinely practical scenario to walk through. You are designing a system that streams live stock price updates to thousands of users at once, and their screens need to update as fast as possible. Should that stream run over TCP or UDP?

1. The core question: is a stale price arriving late actually worse than no update at all? Yes, a stale price could mislead a trading decision the user is about to make.
2. That points squarely at UDP, or a UDP based approach, since the newest value matters far more than guaranteeing every single older value eventually arrives.
3. Now look at the same system's login and account balance updates: an incorrect or missing balance is unacceptable, so those absolutely need TCP's guarantees.
4. The lesson: a single system is allowed, and often expected, to use both protocols at once, each one for the piece of itself it actually fits.

![Worked Scenario: Streaming Live Stock Prices](../images/tcp-vs-udp/1785437069027-543549483.png)

Notice what did not change in that reasoning: it was never TCP is good or UDP is good in the abstract, it was always which one actually serves the newest price the fastest, and which one actually protects money the user owns. The same system uses both, because the two features have completely different priorities.

---

## 8. Common Mistakes

Two mistakes show up constantly once engineers actually start applying this choice to real systems, and both come from treating the comparison as simpler than it really is.

- Treating one protocol as simply, objectively superior to the other, instead of recognizing they were built for different priorities entirely
- Defaulting to TCP for everything out of habit, without ever asking whether a specific piece of the system would genuinely benefit from UDP's speed
- Assuming UDP means unreliable and therefore unsafe to use anywhere, when in reality plenty of production systems use it deliberately and successfully

> **Neither protocol is the default correct answer**
> 
> It is tempting to treat TCP as the safe, grown up choice and UDP as the risky one, but that framing misses the point entirely. Reaching for TCP purely out of habit, even when an application would clearly benefit from UDP's speed, is its own kind of mistake.

---

## 9. Key Takeaways

- TCP trades speed for guaranteed, ordered, correct delivery; UDP trades that guarantee for speed and minimal overhead
- TCP opens with a three way handshake and acknowledges every segment; UDP has no handshake and no acknowledgments at all
- Neither protocol is objectively better, they are built for genuinely different priorities
- Ask three questions: does losing data break the application, does order matter, is freshness more important than completeness
- Correctness critical applications like web pages, file transfer, and email use TCP; speed critical, loss tolerant applications like video calls and gaming use UDP
- Some modern protocols build custom reliability on top of UDP to get speed and recovery together, a hybrid worth knowing exists
- A single real system can, and often should, use both protocols at once, one for each piece of itself

