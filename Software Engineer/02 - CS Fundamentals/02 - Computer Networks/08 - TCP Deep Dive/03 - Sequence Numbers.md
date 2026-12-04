# Sequence Numbers

*Computer Networks › TCP Deep Dive*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/sequence-numbers

*The reliability in TCP topic introduced sequence numbers at a conceptual, big picture level, just enough to know they exist and roughly why. This topic delivers the exact mechanics: precisely what gets numbered, how the numbering actually works, and what happens at the edges, gaps and wraparound included.*

Get this one detail right and a huge amount of TCP behavior suddenly makes sense. Get it wrong, and reordering, loss detection, and acknowledgment all stay confusing. So start here, with the single most important fact about TCP sequence numbers.

![sequence-numbers](../images/sequence-numbers/1785437215979-327901102.png)

---

## 1. The Crucial Detail: Sequence Numbers Count Bytes, Not Segments

This is genuinely the single most common point of confusion worth stating plainly up front. TCP does not number the segments themselves, it numbers every single individual byte of data in the stream. If a segment carries 500 bytes of data starting at sequence number 1000, that segment covers bytes numbered 1000 through 1499, and the very next segment sent will start at sequence number 1500.

> **Say it once more, clearly**
> 
> A sequence number identifies a specific byte position in the stream, not a specific segment. This one fact underlies almost everything else in this topic.

---

## 2. A Worked Example, Byte by Byte

Starting sequence number 1000. The first segment carries 500 bytes, covering bytes 1000 through 1499. The second segment carries 300 bytes, covering 1500 through 1799. The third segment carries 200 bytes, covering 1800 through 1999. Notice each segment can be a genuinely different size, and the numbering still lines up perfectly, since every byte, not every segment, gets its own number.

![A Worked Example, Byte by Byte](../images/sequence-numbers/1785437215979-2032008.png)

| Segment | Size | Byte range covered |
|---|---|---|
| 1 | 500 bytes | 1000 to 1499 |
| 2 | 300 bytes | 1500 to 1799 |
| 3 | 200 bytes | 1800 to 1999 |

---

## 3. Why Counting Bytes Instead of Segments Genuinely Matters

If a segment gets lost and needs to be resent, TCP does not need to guess where it fell in some segment counting scheme, it knows exactly, by byte number, precisely what data is missing and needs to be resent. This also means segments of completely different sizes are handled completely naturally, with no special casing needed anywhere.

![Why Counting Bytes Instead of Segments Genuinely Matters](../images/sequence-numbers/1785437216342-818547787.png)

---

## 4. Connecting Back to the Handshake

Recall from the three way handshake topic that each side picks its own random starting sequence number during connection setup. Every subsequent sequence number for that direction of the connection is simply an offset counted forward from that random starting point, not counted from zero.

![Connecting Back to the Handshake](../images/sequence-numbers/1785437216343-361905283.png)

---

## 5. Sequence Number Wraparound

Sequence numbers are stored in a fixed size field and cannot grow forever. Once a connection has transferred enough data that the count would exceed the maximum representable value, it wraps back around to zero and continues counting from there. This is a real thing that happens on any sufficiently long lived, high volume connection, not a hypothetical edge case invented for a textbook.

![Sequence Number Wraparound](../images/sequence-numbers/1785437216343-597043048.png)

> **Not a rare edge case**
> 
> Wraparound sounds exotic but it genuinely happens on real, long lived, high throughput connections. TCP implementations handle it correctly by design, it is not something applications need to worry about themselves.

---

## 6. How the Receiver Detects Gaps and Duplicates

The receiver tracks exactly which byte number it expects next. If a segment arrives with a HIGHER sequence number than expected, the receiver knows something in between is missing and has not arrived yet. If a segment arrives with a sequence number the receiver has already seen, it recognizes this as a duplicate and simply discards it.

![How the Receiver Detects Gaps and Duplicates](../images/sequence-numbers/1785437216343-117786748.png)

---

## 7. A Worked Example of Out of Order Arrival

Segments covering bytes 1000 to 1499 and 2000 to 2499 arrive, but the segment covering 1500 to 1999 has not arrived yet. The receiver correctly holds onto the out of order data it already has and waits specifically for the missing byte range, reassembling everything in the correct order once that gap finally arrives.

![A Worked Example of Out of Order Arrival](../images/sequence-numbers/1785437216344-678501030.png)

---

## 8. Bytes Versus a Naive Segment Counting Scheme

| Approach | What happens with variable sized segments | Precision when identifying missing data |
|---|---|---|
| Naive segment counting | Needs special handling since segments vary in size | Vague, points at a segment, not an exact position |
| TCP actual byte counting | Handles any segment size naturally, no special casing | Exact, points at the precise missing byte range |

Think of numbered pages in a very long book rather than numbered chapters. If chapters could be any length, referring to a specific missing PAGE number is far more precise and useful than trying to say which fraction of a chapter is missing.

![Bytes Versus a Naive Segment Counting Scheme](../images/sequence-numbers/1785437216344-233572547.png)

---

## 9. Common Mistakes and Key Takeaways

- Assuming sequence numbers count individual segments or packets, when they actually count individual bytes.
- Forgetting that each direction of a connection has its own completely independent sequence numbering, starting from its own separately chosen initial value.
- A sequence number identifies a byte position, not a segment.
- Segments can be any size, byte counting handles this naturally.
- Sequence numbers wrap back to zero on long lived, high volume connections.
- Gaps and duplicates are both detected by comparing arriving sequence numbers against what is expected next.

