# Shared Memory

*Operating System › Linux & Interview Preparation*

Source: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/shared-memory

*Shared memory is the fastest form of inter process communication available on any system, because it takes a fundamentally different approach from a pipe. Rather than copying bytes through the kernel one transfer at a time, it maps the exact same physical memory pages directly into more than one process own address space, letting them read and write that memory as if it were an ordinary local variable.*

This speed comes with a real responsibility the operating system does not hand out for free: shared memory provides absolutely no built in synchronization of its own, and coordinating safe access is entirely left to the processes using it, directly connecting this chapter back to the mutual exclusion ideas from the synchronization module.

![shared-memory](../images/shared-memory/1785409297838-333180535.png)

---

## 1. Why Shared Memory Is So Much Faster Than a Pipe

A pipe, covered in the previous chapter, moves data by copying it: a writer copies bytes from its own memory into a kernel buffer, and a reader later copies those same bytes back out of that kernel buffer into its own memory. Every single byte transferred crosses the kernel boundary twice.

Shared memory eliminates both of those copies entirely. Once a memory segment has been mapped into two processes address spaces, writing to it from one process and reading it from the other requires no system call at all for the actual data transfer, both processes are simply reading and writing the same underlying physical memory pages directly, exactly like accessing any ordinary variable.

![Why Shared Memory Is So Much Faster Than a Pipe](../images/shared-memory/1785409297838-149532806.png)

| Property | Pipe | Shared memory |
|---|---|---|
| Data path | Copied through a kernel buffer | Same physical pages mapped into both address spaces |
| System call per transfer | Yes, read and write on every exchange | No, only once at attach time |
| Built in synchronization | Yes, blocking on full or empty buffer | None, entirely left to the application |

---

## 2. Setting Up a Shared Memory Segment

Using shared memory follows a consistent two step pattern regardless of the specific API used. First, one process creates a shared memory segment of some requested size, which the kernel sets aside as a distinct block of physical memory not initially attached to any particular process address space. Second, each process that wants to use it, including the one that created it, explicitly attaches that segment, mapping it into its own address space at some address it can then use directly.

![Setting Up a Shared Memory Segment](../images/shared-memory/1785409298183-930113508.png)

**c**

```c
int shmid = shmget(key, 4096, IPC_CREAT | 0666); // create a 4KB segment
void *addr = shmat(shmid, NULL, 0);               // attach it into this process

strcpy(addr, "hello from process A");              // ordinary memory write, no system call

// in a completely separate process, attaching the same key
int shmid2 = shmget(key, 4096, 0666);
void *addr2 = shmat(shmid2, NULL, 0);
printf("%s\n", (char *)addr2);                    // reads "hello from process A" directly
```

---

## 3. No Built In Synchronization: The Real Cost

The speed shared memory offers comes with a genuine tradeoff that has to be understood clearly. The operating system provides absolutely no automatic coordination between processes accessing a shared segment. If one process writes to it while another reads or writes the same region at the same time, with no external coordination at all, the result is exactly the same kind of race condition covered in full in the synchronization module, just now happening between separate processes instead of separate threads.

This is the single most important caveat of this entire chapter: shared memory gives processes the ability to touch the same data directly and instantly, but it deliberately leaves making that access safe entirely up to the processes themselves.

![No Built In Synchronization: The Real Cost](../images/shared-memory/1785409298184-90535626.png)

> **The single most important caveat**
> 
> Shared memory is fast precisely because the kernel stays out of the way during actual data access. That same hands off design means the kernel also does not protect against concurrent, uncoordinated access, that responsibility belongs entirely to the application.

---

## 4. Fixing It: Pairing Shared Memory With a Semaphore

The standard, correct way to use shared memory safely is to pair it with an external synchronization primitive, most commonly a semaphore or mutex from the synchronization module, that is not itself part of the shared memory segment, but governs when processes are allowed to actually touch it.

A process acquires the semaphore before reading or writing the shared region, performs its access, and releases the semaphore afterward, exactly the same mutual exclusion pattern already covered in full for threads within a single process, just now applied across separate processes instead.

![Fixing It: Pairing Shared Memory With a Semaphore](../images/shared-memory/1785409298184-214118458.png)

---

## 5. When the Speed Actually Matters

For small, infrequent exchanges of data, the extra copying overhead a pipe imposes is genuinely negligible, and the operational simplicity of a pipe, no manual synchronization required, often makes it the better practical choice. Shared memory earns its complexity specifically when large amounts of data need to move frequently between processes.

![When the Speed Actually Matters](../images/shared-memory/1785409298184-887976499.png)

| Scenario | Better fit |
|---|---|
| Occasional small messages between a parent and child | Pipe, simpler, no manual synchronization needed |
| A large shared buffer accessed frequently by multiple processes | Shared memory, avoids repeated copying overhead |
| Unrelated processes with no common ancestor needing a stream | A named pipe, FIFO, from the previous chapter |

![When the Speed Actually Matters](../images/shared-memory/1785409298185-480292283.png)

---

## 6. Cleaning Up: Detaching and Removing a Segment

When a process is done using a shared segment, it detaches it, unmapping that memory from its own address space. Detaching, importantly, does not automatically free the underlying physical memory or destroy the segment itself, other processes may still be attached to it and actively using it.

The segment physical memory is only actually reclaimed once it has been explicitly marked for removal, typically by whichever process created it, and every process currently attached to it has detached. Forgetting this explicit removal step is a real, practical source of leaked shared memory segments lingering on a system long after the processes that used them have exited.

![Cleaning Up: Detaching and Removing a Segment](../images/shared-memory/1785409298185-840469635.png)

---

## 7. Common Mistakes and Interview Angle

- Assuming shared memory automatically synchronizes access the way a pipe naturally does through its blocking behavior, when it provides absolutely no coordination of its own and requires an external semaphore or mutex.
- Forgetting that detaching a shared memory segment does not remove it, the segment must be explicitly marked for removal, and can otherwise leak indefinitely.
- Reaching for shared memory for a simple, infrequent exchange where a pipe operational simplicity, blocking behavior included, would genuinely be the better and safer fit.

> **Interview angle**
> 
> Be ready to explain precisely why shared memory is faster than a pipe, no copying through the kernel, and precisely why that same design means it needs an external synchronization primitive to be used safely, connecting directly back to the mutual exclusion concepts from the synchronization module.

Pipes and shared memory sit at opposite ends of the same tradeoff: pipes are simple and self synchronizing but pay a real copying cost, shared memory is essentially free to access but demands the application handle synchronization entirely on its own.

