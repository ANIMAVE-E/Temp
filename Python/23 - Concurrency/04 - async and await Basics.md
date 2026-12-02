# async and await Basics

*Python › Concurrency*

Source: https://algorithmxlr8.io/languages/python/module-23-concurrency/python-async-and-await-basics

The previous three topics covered threading and multiprocessing, both genuinely creating real, separate threads or processes. A single Coimbatore courier office receptionist genuinely handles several ongoing customer conversations by herself, without hiring extra real staff, she simply moves to whichever customer is actually ready to talk right now, while the others are genuinely still thinking or filling out a form. async and await genuinely let one single thread do the exact same thing, switching between several waiting tasks without creating a single extra real thread or process at all.

This topic introduces async and await, a genuinely third, distinct approach to concurrency, lighter weight than both of the previous two topics' threading and multiprocessing.

![async def and await, one thread genuinely switching between waiting tasks, lighter than the previous two topics threads or processes](images/python-async-and-await-basics/1786107171537-265413938.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A single Coimbatore courier office receptionist genuinely handles several ongoing customer conversations entirely by herself, moving to whichever customer is genuinely ready to talk right now, while others are still thinking or filling out a real form, without ever hiring extra real staff, exactly one real person managing many waiting conversations. async def check_status(): await fetch_data() genuinely does the same thing, one single thread switching between several waiting real tasks, without the previous two topics' overhead of extra threads or processes.

### 1.2 The business problem

> **The business problem**
>
> The previous two topics' threading and multiprocessing both genuinely carry real overhead, creating a new thread or process for every single waiting task feels genuinely heavy for something as light as one network request.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> async and await genuinely let one single thread manage many waiting tasks efficiently, exactly the receptionist juggling several conversations herself, without the previous two topics' real thread or process overhead.

---

## 2. Core Concepts

### 2.1 async def, genuinely a coroutine function

async def fetch_data(): genuinely defines a coroutine function, calling it does not genuinely run the code immediately, exactly Module 19's generator functions, it returns a real, awaitable object instead.

### 2.2 await, genuinely pausing until something is ready

await some_coroutine() genuinely pauses the current coroutine until that real operation completes, letting another waiting task genuinely run during that exact pause.

### 2.3 A coroutine, genuinely similar to Module 19's generators

A coroutine genuinely pauses and resumes, exactly Module 19's yield-based generators, await is genuinely the async equivalent of that same pause-and-resume idea.

### 2.4 async and await genuinely must be used together

await can genuinely only be used inside a function defined with async def, this genuinely pairs the two keywords together as one real, matched unit.

| Keyword | Genuine Real Role |
|---|---|
| async def | Defines a genuine coroutine function |
| await | Genuinely pauses until an awaited operation completes |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, the receptionist juggling several conversations**
>
> async def check_status(vehicle_id): defines a genuine coroutine.Inside it, await asyncio.sleep(1) genuinely simulates a real wait.While genuinely paused waiting, another coroutine can actually run on the exact same single thread.Once the wait genuinely finishes, execution resumes right where it paused.

![await a slow real operation, genuinely yields control while waiting, another task genuinely runs during that exact wait](images/python-async-and-await-basics/1786107173947-204368136.png)

---

## 4. Architecture & System Design

### 4.1 Cooperative, genuinely single-threaded concurrency

async and await genuinely achieve concurrency cooperatively on one single thread, exactly the receptionist choosing when to switch conversations, distinctly different from the previous two topics' threading and multiprocessing, which genuinely rely on the operating system itself to switch between real threads or processes.

---

## 5. Examples

### 5.1 A simple example

A single async def function using await asyncio.sleep(), showing the genuine pause-and-resume pattern directly.

### 5.2 A slightly bigger example

Two coroutines genuinely defined, called individually to show that calling one alone does nothing without await or Module 23's next topic's event loop.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore courier office's single receptionist genuinely handles several customer status checks using async def and await, exactly this topic's real-life example, switching between them efficiently without the previous two topics' extra thread or process overhead.

---

## 6. Code Implementation

Here is the courier office receptionist's async status checks from this topic's production example, worked out fully in code.

```python
import asyncio

async def check_status(customer_name):
    print(f"Starting check for {customer_name}...")
    await asyncio.sleep(1)
    print(f"{customer_name}: Status confirmed")

async def main():
    await asyncio.gather(
        check_status("Arjun"),
        check_status("Divya"),
        check_status("Kiran"),
    )

asyncio.run(main())
```

---

## 7. Libraries & Ecosystem

- asyncio, genuinely part of Python's own standard library, providing await asyncio.sleep() and asyncio.run() used here.
- Module 19's generator functions, coroutines genuinely share that exact same pause-and-resume idea underneath.
- Module 23's very next topic, the asyncio event loop, explains exactly what genuinely runs and schedules coroutines like these.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely lighter weight than the previous two topics' threading and multiprocessing, no extra thread or process created.
- Handles genuinely thousands of waiting tasks efficiently, exactly a real, large-scale receptionist juggling many conversations.
- Reuses Module 19's pause-and-resume idea, a genuinely familiar concept applied here to concurrency.

### 8.2 Limitations

- await genuinely only works inside an async def function, requiring real, deliberate structure throughout a codebase.
- Does genuinely not help CPU-heavy work at all, exactly the second topic's GIL limitation, the previous topic's multiprocessing remains correct there.

### 8.3 Alternatives to consider

For a genuinely small number of waiting tasks, exactly the first topic's three-vehicle example, plain threading remains simpler and entirely adequate.

---

## 9. Best Practices

- Reach for async and await genuinely once a program needs to manage many waiting tasks efficiently, exactly this topic's core lesson.
- Never mix a genuinely blocking call, exactly time.sleep(), inside an async function, use await asyncio.sleep() instead.
- Keep every function needing await genuinely defined with async def, maintaining the required, real pairing.

---

## 10. Real Company Usage

Web frameworks at genuinely real companies, exactly FastAPI, rely heavily on async and await to handle genuinely thousands of concurrent real requests efficiently on far fewer real threads.

Any genuinely real service making many concurrent network calls, exactly checking several external APIs at once, commonly uses this exact async pattern rather than the previous topics' heavier threading or multiprocessing.

---

## 11. Hands-on Project

Let us build a small program using async and await to genuinely fetch order statuses for several customers concurrently.

```python
import asyncio

async def fetch_order_status(order_id):
    print(f"Fetching status for order {order_id}...")
    await asyncio.sleep(1)
    return f"Order {order_id}: Shipped"

async def main():
    order_ids = ["ORD101", "ORD102", "ORD103", "ORD104"]
    results = await asyncio.gather(*(fetch_order_status(oid) for oid in order_ids))
    for result in results:
        print(result)

asyncio.run(main())
```

Run this program and see all four genuine order status fetches complete in roughly the time of just one, exactly this topic's receptionist idea, one single thread efficiently juggling several waiting tasks at once, without creating any extra real threads or processes.

---

## 12. Production Tips & Debugging

- A "SyntaxError: await outside async function" genuinely means await was used inside a plain function, missing the required async def.
- A program that genuinely never speeds up despite using async almost always means a blocking call, exactly time.sleep(), was used instead of its await equivalent.
- Use asyncio.gather() to genuinely run several coroutines concurrently, exactly this topic's core pattern.

> **Common mistake**
>
> Genuinely calling an async def function directly without await or asyncio.run(), exactly check_status("Arjun") alone, this genuinely returns an unexecuted coroutine object rather than actually running the function at all, easily mistaken for a silent no-op.

---

## 13. Summary

async and await genuinely let one single thread manage many waiting tasks efficiently, exactly the Coimbatore courier office receptionist juggling several customer conversations herself, without the previous two topics' real thread or process overhead.

- async def genuinely defines a coroutine, await genuinely pauses it until an operation completes, letting another task run meanwhile.
- This approach genuinely shines for many concurrent waiting tasks, not CPU-heavy work, exactly the second topic's GIL limitation.
- The next topic, the asyncio event loop, covers exactly what genuinely runs and schedules these coroutines underneath asyncio.run().
