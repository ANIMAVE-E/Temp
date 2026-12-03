# Design Concurrent Bloom Filter

*Master Concurrent Interview › Concurrent Data Structures*

Source: https://algorithmxlr8.io/concurrency/design-concurrent-bloom-filter

*A bloom filter answers one narrow question extremely efficiently. Is this item definitely absent from a set or possibly present. It uses a small fixed size bit array rather than storing every actual item. Making that bit array safe for concurrent inserts and lookups from many threads at once requires exactly the atomic bit level operations covered earlier in this course since the underlying bits are typically packed together into shared words.*

---

## 1. How A Bloom Filter Works

Inserting an item runs it through several independent hash functions each producing a bit position to set in a shared bit array. Checking whether an item might be present runs the exact same hash functions and checks whether every one of those bit positions is already turned on.

![Inserting an item setting several bits chosen by several hash functions and looking up an item checking whether all of those same bits are set to answer either possibly present or definitely not present](../images/design-concurrent-bloom-filter/1788728745678-300916991.png)

> 💡 **Definition**
> 
> This design problem asks for a probabilistic set membership structure that supports safe concurrent inserts and lookups. The core challenge is safely setting individual bits packed into shared words without corrupting neighboring bits set by other threads.

---

## 2. The Packed Bit Race Condition

Bits in the underlying array are typically packed several to a word for memory efficiency. Two threads setting two different bits that happen to live in the exact same word can race if each reads the whole word sets its own bit in a local copy and writes that entire word back. Whichever write happens second silently overwrites the other thread's bit.

![Thread one reading a word containing several bits and setting its own bit in a local copy before writing the whole word back while thread two does the exact same thing for a different bit in that same word. Whichever write happens second overwrites the other threads bit entirely](../images/design-concurrent-bloom-filter/1788728746584-192799494.png)

**java**

```java
// broken, read modify write on the whole word races across bits
long word = words[wordIndex];
word |= (1L << bitOffset); // set locally
words[wordIndex] = word; // another thread's bit set here gets lost
```

*A plain read modify write on an entire packed word loses another thread's concurrently set bit whenever both bits happen to live in the same word*

---

## 3. Fixing This With Atomic Bitwise Compare And Swap

Wrapping the bit set operation in a compare and swap loop follows the exact same atomic operations technique covered earlier in this course. It guarantees the read modify write on the shared word happens atomically so two threads setting different bits in the same word both succeed correctly.

![An atomic compare and swap loop setting one specific bit without disturbing any other bit in the same word. This guarantees two threads setting different bits in that same word both succeed correctly](../images/design-concurrent-bloom-filter/1788728747237-666813235.png)

**java**

```java
class ConcurrentBitSet {
    private final AtomicLongArray words;

    void setBit(int bitIndex) {
        int wordIndex = bitIndex / 64;
        long mask = 1L << (bitIndex % 64);
        long current;
        do {
            current = words.get(wordIndex);
        } while (!words.compareAndSet(wordIndex, current, current | mask));
    }

    boolean getBit(int bitIndex) {
        int wordIndex = bitIndex / 64;
        long mask = 1L << (bitIndex % 64);
        return (words.get(wordIndex) & mask) != 0;
    }
}
```

*AtomicLongArray providing a compare and swap loop per word that correctly sets one bit without ever losing a different bit set concurrently by another thread in that same word*

---

## 4. Why Lookups Do Not Need The Same Atomic Care

A read of a single word to check a bit's current value does not risk corrupting anything since reads never modify shared state. Only the read modify write sequence involved in setting a bit actually needs the atomic compare and swap protection.

---

## 5. Insert And Lookup Never Actually Conflict With Each Other

Since an insert only ever sets bits from zero to one and never clears a bit back to zero a lookup racing with a concurrent insert can only ever see a bit slightly later than it was actually turned on. It can never see an incorrect false positive turn into an incorrect false negative or vice versa.

> **Interview Tip**
> 
> Explicitly pointing out that bits only ever transition from zero to one and never back while explaining why that one directional property simplifies the concurrency story significantly demonstrates a deeper understanding of this specific structure.

---

## 6. Why A Bloom Filter Can Never Support Concurrent Removal Safely

A standard bloom filter has no way to clear a specific item's bits without potentially clearing bits that another item also happens to rely on since multiple items can hash into overlapping bit positions. This is a fundamental limitation of the base structure rather than a concurrency specific problem.

---

## 7. Common Mistakes Engineers Make On This Problem

- Performing a plain read modify write on a packed word instead of an atomic compare and swap loop
- Adding unnecessary locking around read only lookup operations that do not modify any shared state
- Assuming a bloom filter supports safe removal without addressing its fundamental shared bit limitation
- Using a lock per bit instead of a lock free compare and swap approach which adds unnecessary overhead

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can recognize a subtle bit packing race condition and apply the correct atomic fix and whether they understand why a bloom filter's one directional bit transitions simplify its concurrency requirements.

---

## 9. How To Explain Your Design Cleanly In An Interview

1. Describe how a bloom filter sets and checks several hash derived bit positions
2. Explain the packed word race condition and why a plain read modify write is unsafe
3. Propose an atomic compare and swap loop per word as the fix
4. Mention why lookups need no special atomic protection while inserts genuinely do

---

## 10. Common Misconceptions

- A bloom filter lookup does not need the same atomic protection as an insert since reads never modify shared state
- This structure is not safe for concurrent use by default just because individual reads and writes are fast
- A bloom filter cannot support safe item removal in general due to overlapping bit positions across different items
- Using a lock per bit is not necessary here since a lock free compare and swap approach handles this correctly with less overhead

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why can setting two different bits in the same packed word race under concurrency
2. How does a compare and swap loop per word fix that exact race
3. Why do lookups not need the same atomic protection that inserts require
4. Why can a standard bloom filter not safely support removing a specific item's bits

> 💡 **Self Check**
> 
> If you can explain exactly why bits only transitioning from zero to one simplifies this structure's concurrency story you have genuinely internalized this design problem.

---

## 12. Key Takeaway

1. Setting a bit in a packed shared word requires an atomic compare and swap loop to avoid losing a neighboring bit
2. Lookups need no special atomic protection since they only read shared state without modifying it
3. Bits only ever transitioning from zero to one significantly simplifies the concurrency reasoning for this structure
4. The next topic covers a lock free queue which applies compare and swap directly to enqueue and dequeue operations
