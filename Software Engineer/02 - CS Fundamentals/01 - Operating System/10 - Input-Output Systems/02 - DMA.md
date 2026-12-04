# DMA

*Operating System › Input/Output Systems*

Source: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/dma

*DMA, direct memory access, takes the interrupt driven efficiency covered in the previous chapter one meaningful step further. Interrupts free the CPU from constantly polling a device, but without DMA, the CPU would still have to personally shepherd every single word of a large data transfer between a device and memory. DMA removes the CPU from that data path entirely.*

A DMA controller is a piece of hardware built specifically to move data directly between a device and system memory, with essentially no CPU involvement during the actual transfer itself, freeing the CPU to do genuinely useful work while a large transfer happens entirely in the background.

![dma](../images/dma/1785409609632-410441040.png)

---

## 1. The Problem Without DMA

Imagine a large file being read from disk with no DMA controller involved at all. The CPU itself would have to personally read each individual word of data from the device and write it into memory, one word at a time, for the entire length of the transfer, fully occupied the whole time and unable to do anything else at all.

For a large transfer, this is genuinely wasteful in exactly the same spirit interrupts solved for waiting, except now the waste is not idle polling, it is the CPU doing real, repetitive, low value work, moving bytes one at a time, that a much simpler piece of dedicated hardware could handle instead.

![The Problem Without DMA](../images/dma/1785409609633-56529814.png)

---

## 2. How DMA Fixes This

With a DMA controller in place, the CPU role shrinks dramatically. Rather than moving any data itself, the CPU issues one single request to the DMA controller, describing the transfer, and then is immediately free to move on to other work entirely. The DMA controller then independently performs the entire transfer, moving data directly between the device and memory with no further CPU involvement.

Only once the entire transfer has genuinely finished does the DMA controller raise a single interrupt, using exactly the mechanism covered in the previous chapter, to let the CPU know the data is now fully available. One interrupt for the whole transfer, not one CPU intervention per individual word.

![How DMA Fixes This](../images/dma/1785409609633-489892852.png)

> **The direct connection to the previous chapter**
> 
> DMA and interrupts are not competing mechanisms, they work together directly. DMA handles moving the actual bulk data with no CPU involvement, while the interrupt mechanism from the previous chapter is exactly what announces the transfer completion back to the CPU.

---

## 3. Setting Up a DMA Transfer

Initiating a DMA transfer requires the CPU to program the DMA controller with exactly three pieces of information: the source address the data should be read from, the destination address it should be written to, and the total length of the transfer. Once these are set, the DMA controller takes over entirely.

![Setting Up a DMA Transfer](../images/dma/1785409609634-941986621.png)

| Field | What it specifies |
|---|---|
| Source address | Where the transfer reads data from |
| Destination address | Where the transfer writes data to |
| Transfer length | How many bytes the entire transfer should move |

**c**

```c
dma_controller.source = disk_buffer_address;
dma_controller.destination = memory_target_address;
dma_controller.length = transfer_size_in_bytes;
dma_controller.start();      // CPU is now free, the transfer runs independently

// later, an interrupt fires once the transfer is fully complete
```

---

## 4. What the CPU Actually Gets to Do in the Meantime

The real payoff of DMA is concrete and measurable: while a DMA transfer is in progress, the CPU can execute a completely different process entirely, tying directly back to CPU scheduling, rather than sitting idle or busy moving bytes for the device. It is only interrupted once, at the very end, when the transfer has genuinely finished.

![What the CPU Actually Gets to Do in the Meantime](../images/dma/1785409609634-621428499.png)

---

## 5. The Real Cost: Bus Contention

DMA is not entirely free of tradeoffs, and it is worth being honest about the one real cost involved. A DMA controller shares the same physical memory bus the CPU itself uses to access RAM. During a very large or very intensive DMA transfer, this shared bus can genuinely become contended, meaning the CPU own memory accesses can be measurably slowed down by a large simultaneous DMA transfer competing for the same physical bus bandwidth.

![The Real Cost: Bus Contention](../images/dma/1785409609635-356685902.png)

| Property | Without DMA | With DMA |
|---|---|---|
| CPU involvement during transfer | Constant, one intervention per word | None, one setup call and one completion interrupt |
| CPU free to run other work during transfer | No | Yes |
| Real cost | CPU cycles spent moving data | Shared memory bus contention during large transfers |

---

## 6. DMA and Interrupts Working Together

This chapter and the previous one describe two genuinely complementary mechanisms, not competing alternatives. Interrupts solve the notification problem, letting the CPU know an event happened without constant polling. DMA solves the bulk data movement problem, moving large amounts of data with no per byte CPU involvement at all. Real I/O operations on virtually every modern system use both together.

![DMA and Interrupts Working Together](../images/dma/1785409609872-945344473.png)

---

## 7. Real World Usage

DMA is not a niche optimization, it is standard, essential hardware on virtually every real system handling meaningful I/O throughput. Disk controllers use DMA to read large files directly into memory without the CPU copying byte by byte. Network cards use DMA to move incoming packet data directly into memory buffers the operating system can then process.

![Real World Usage](../images/dma/1785409609873-838053286.png)

---

## 8. Common Mistakes and Interview Angle

- Assuming DMA eliminates the CPU involvement entirely and with zero cost of any kind, when shared memory bus contention during large transfers is a real, honest tradeoff worth naming.
- Treating DMA and interrupts as separate, unrelated mechanisms rather than recognizing they work together directly, DMA moves the data, interrupts announce when it is done.
- Forgetting that setting up a DMA transfer still requires the CPU to program the controller with source, destination, and length, DMA removes the CPU from the actual data movement, not from initiating the transfer.

> **Interview angle**
> 
> Be ready to explain precisely what the CPU does and does not do during a DMA transfer, and to connect DMA directly to interrupts as two complementary mechanisms rather than isolated, unrelated topics.

Interrupts and DMA together form the foundation of efficient I/O. The next chapter covers buffering, the mechanism that manages the actual memory these transfers move data into and out of.

