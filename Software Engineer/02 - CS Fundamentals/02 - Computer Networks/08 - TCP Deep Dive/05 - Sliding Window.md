# Sliding Window

*Computer Networks › TCP Deep Dive*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/sliding-window

*Imagine sending one segment, then waiting for its acknowledgment to fully arrive before sending the next one, and repeating this forever. On a connection with any real round trip delay at all, this would leave the sender sitting idle most of the time, wasting the vast majority of available bandwidth. Sliding window exists to fix exactly this.*

This topic builds directly on both sequence numbers and acknowledgments, the previous two topics in this module, and puts the receive window from the flow control topic into actual mechanical motion.

![sliding-window](../images/sliding-window/1785437216824-902161742.png)

---

## 1. The Core Idea: Multiple Segments Outstanding at Once

Rather than sending one segment and waiting, the sender is allowed to have MULTIPLE segments outstanding, sent but not yet acknowledged, at the same time, up to a certain limit called the window size. This window size is exactly the receive window from the flow control topic, being put into actual mechanical action here.

> **One mechanism, two names**
> 
> Flow control introduced the receive window as a number the receiver advertises. Sliding window is the sender side mechanism that actually uses that number to decide how much can be safely in flight at once. Same underlying concept, seen from two angles.

---

## 2. The Window as a Moving Frame Over the Data Stream

Picture the byte stream as a long line. The window is a frame covering some contiguous range of it. Everything to the left of the window has already been sent and acknowledged. Everything inside the window can be sent right now. Everything to the right of the window cannot be sent yet at all.

![The Window as a Moving Frame Over the Data Stream](../images/sliding-window/1785437216825-221722375.png)

As acknowledgments arrive confirming bytes at the left edge, the window slides forward, allowing new bytes at the right edge to now be sent.

![The Window as a Moving Frame Over the Data Stream](../images/sliding-window/1785437216825-22525413.png)

---

## 3. A Full Worked Example

A window size of 3000 bytes starting at byte 1000, so bytes 1000 through 3999 can be sent immediately. Once an acknowledgment arrives confirming bytes up through 1999, tying back to the cumulative confirmation from the acknowledgments topic, the window slides forward, now covering bytes 2000 through 4999, newly allowing bytes 4000 through 4999 to be sent that could not be sent before.

![A Full Worked Example](../images/sliding-window/1785437216825-224257233.png)

| Moment | Window covers | Newly sendable bytes |
|---|---|---|
| Start | 1000 to 3999 | 1000 to 3999 |
| After ack confirms up through 1999 | 2000 to 4999 | 4000 to 4999 |

---

## 4. A Bigger Window Is Not Unlimited

A larger window lets more data be in flight at once, better using available bandwidth especially on high latency connections. But the window size is fundamentally capped by whatever the receiver has said it can actually handle, tying back precisely to the flow control topic receive window advertisement. Sending more than the receiver can hold would just overwhelm it.

![A Bigger Window Is Not Unlimited](../images/sliding-window/1785437216825-79973240.png)

---

## 5. The Bandwidth Delay Product

The ideal window size for fully using a connection available bandwidth is related to the round trip time and the available bandwidth together. A connection with high bandwidth AND high latency, a satellite link is the classic example, actually needs a LARGER window to avoid leaving the pipe underused, since there is more round trip time during which multiple segments worth of data could otherwise be sitting in flight.

![The Bandwidth Delay Product](../images/sliding-window/1785437216825-506971797.png)

> **Why this matters in practice**
> 
> A window sized for a fast local network can badly underuse a long distance, high latency link, even if that link technically has plenty of bandwidth. Matching window size to the actual round trip time genuinely matters.

---

## 6. Stop and Wait Versus Sliding Window, With Real Numbers

With a 100 millisecond round trip time, stop and wait can only send one segment per round trip. Sliding window, with a large enough window, can keep multiple segments continuously in flight, achieving dramatically higher effective throughput on the exact same physical link.

![Stop and Wait Versus Sliding Window, With Real Numbers](../images/sliding-window/1785437538587-646532996.png)

| Approach | Segments in flight | Typical throughput |
|---|---|---|
| Stop and wait | One at a time | Limited by round trip time, often quite low |
| Sliding window | Many at once, up to the window size | Much closer to the link true available bandwidth |

---

## 7. An Assembly Line Analogy

An assembly line does not wait for one finished item to be fully inspected before starting the next one, several items are in progress at various stages simultaneously. The window is exactly how many items can be in progress at once before you have to pause and wait for confirmation on the earliest ones.

![An Assembly Line Analogy](../images/sliding-window/1785437538589-245193141.png)

---

## 8. Common Mistakes and Key Takeaways

- Assuming sliding window means sending unlimited data all at once with no limit at all, when it is specifically bounded by the receiver advertised window size.
- Confusing the window sliding forward with the window simply growing bigger, sliding means the SAME size frame moves forward as old data gets acknowledged, not that it necessarily expands.
- Sliding window lets multiple segments be outstanding at once, dramatically improving throughput over stop and wait.
- The window slides forward exactly as much as gets acknowledged, no more.
- Window size is capped by the receiver, straight from the flow control topic.
- High latency, high bandwidth links need a larger window to stay fully utilized.

