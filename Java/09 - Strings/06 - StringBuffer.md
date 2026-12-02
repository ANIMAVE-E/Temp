# StringBuffer

*Java › Strings*

Source: https://algorithmxlr8.io/languages/java/module-9-strings/stringbuffer

StringBuffer was Java's original mutable string building class, present since JDK 1.0, years before StringBuilder existed. It exposes almost exactly the same API, append, insert, delete, deleteCharAt, reverse, capacity, but every one of its methods is **synchronized**, making it safe to call from multiple threads without external locking.  
This topic covers what that synchronization actually buys, the real, measurable cost it carries, and the honest answer to when StringBuffer is actually the right choice over StringBuilder, which turns out to be a genuinely rare situation in most real code.

---

## 1. Same API, One Key Difference: Synchronization

StringBuffer and StringBuilder both extend the same internal base class and expose an almost identical set of methods, with the same names and the same signatures. Code written against one can usually be switched to the other by changing only the type name, everything covered in the previous StringBuilder topic, append, insert, delete, deleteCharAt, reverse, capacity, works exactly the same way on a StringBuffer.

![StringBuilder and StringBuffer expose the identical method names and signatures for append, insert, delete, and reverse](images/stringbuffer/1784225696321-782163485.png)

*The two classes are near mirror images of each other at the API level.*

```java
StringBuffer buf = new StringBuffer("Order");
buf.append(" A101").append(" processed"); // identical method calls to StringBuilder
System.out.println(buf); // Order A101 processed
```

The one real difference is that every method on StringBuffer is declared synchronized, while StringBuilder's methods are not synchronized at all. That single keyword is the entire reason both classes exist side by side.

---

## 2. What synchronized Actually Means Here

Marking a method synchronized means a thread must acquire the lock on that specific object before the method body can run, and releases it again once the method finishes. If a second thread calls a synchronized method on the same object while the first thread is still inside it, the second thread simply waits until the lock is free.

![A thread calling append on a StringBuffer first acquires the lock on that instance, runs the append alone, then releases the lock for the next caller](images/stringbuffer/1784225698339-1851129.png)

*Each individual synchronized call is guaranteed to run start to finish without another thread interleaving inside it.*

This guarantees that any single method call, one append, one insert, one delete, completes safely and atomically even if many threads are calling methods on the same StringBuffer at once. It does not, on its own, make a multi-step sequence of calls atomic, checking length() and then deciding whether to append() based on it is still two separate synchronized calls, with a gap between them that another thread can interleave into.

> **Synchronization protects each call, not a sequence of calls**
>
> A pattern like if (buf.length() < 100) { buf.append(more); } is still not fully thread-safe on a shared StringBuffer, because another thread could change the length between the check and the append. Protecting a whole sequence like that still requires the caller to synchronize around the entire block itself.

---

## 3. The Real Danger: Sharing a StringBuilder Across Threads

StringBuilder was introduced specifically because most string building happens entirely within a single thread, a local variable inside one method, where synchronization buys nothing but still costs something. But if a StringBuilder is ever genuinely shared and appended to by more than one thread at the same time, there is no protection at all, and the internal buffer can be corrupted.

![Two threads appending to the same unsynchronized StringBuilder at the same time can corrupt its internal array, lose characters, or throw an exception](images/stringbuffer/1784225700011-67736846.png)

*An unsynchronized shared buffer offers no protection against concurrent modification.*

```java
StringBuilder unsafe = new StringBuilder();
Runnable task = () -> {
    for (int i = 0; i < 1000; i++) unsafe.append("x");
};

Thread t1 = new Thread(task);
Thread t2 = new Thread(task);
t1.start(); t2.start();
t1.join(); t2.join();

System.out.println(unsafe.length());
// Expected 2000, but the actual result is unreliable, it can come out lower,
// or occasionally throw an exception, because the two threads raced on the
// same unsynchronized internal buffer
```

---

## 4. StringBuffer Fixes the Corruption, With a Real Cost

Running the exact same two-thread scenario against a shared StringBuffer produces a reliable, correct result every time, because every append() call is synchronized and can never interleave with another thread's call on the same instance.

![The same two threads appending to a shared StringBuffer both complete cleanly every time, since each append is protected by the lock](images/stringbuffer/1784225702474-924190520.png)

*StringBuffer trades some performance for a genuine safety guarantee on a shared instance.*

```java
StringBuffer safe = new StringBuffer();
Runnable task = () -> {
    for (int i = 0; i < 1000; i++) safe.append("x");
};

Thread t1 = new Thread(task);
Thread t2 = new Thread(task);
t1.start(); t2.start();
t1.join(); t2.join();

System.out.println(safe.length()); // reliably 2000, every single time
```

> **Synchronization prevents corruption, it does not guarantee ordering**
>
> The final text still interleaves the two threads' characters in whatever order the scheduler happened to run them, that part is still nondeterministic. What synchronized guarantees is that the buffer itself never gets corrupted, not the exact order the content ends up in.

---

## 5. The Performance Cost of Synchronization

Acquiring and releasing a lock is not free, even when no other thread is ever actually contending for it. Every single StringBuffer method call pays this cost, checking and updating lock state, whether or not the buffer is genuinely shared with anyone. Modern JVMs optimize the uncontended, single-thread case considerably, but the overhead is still real and still nonzero compared to a plain, unsynchronized StringBuilder call.

![StringBuilder append has no locking machinery at all, StringBuffer append pays extra overhead for acquiring and releasing a lock on every single call, even when completely alone](images/stringbuffer/1784225704992-441752380.png)

*The synchronization overhead is paid on every call, regardless of whether it was ever actually needed.*

| Aspect | StringBuilder | StringBuffer |
|---|---|---|
| Thread safety | None, not safe to share across threads | Each individual method call is synchronized |
| Per-call overhead | Lower, no locking involved | Higher, locking machinery runs on every call |
| Introduced | Java 5, as the unsynchronized replacement | JDK 1.0, the original mutable string class |
| Right default choice | Yes, for the overwhelming majority of code | Only when genuinely shared across threads |

> **Building a string in a loop inside one single-threaded method should use StringBuilder**
>
> Reaching for StringBuffer purely out of habit, or because it "sounds safer," pays a real synchronization cost on every append for a safety guarantee that a purely local, single-threaded buffer never actually needed in the first place.

---

## 6. When StringBuffer Is Actually the Right Choice

The genuine use case for StringBuffer is narrow: one specific buffer instance that is truly shared and mutated by more than one thread at the same time, where the corruption shown earlier in this topic is a real risk that has to be prevented. A shared log accumulator that several worker threads append status lines into before it is flushed together is the classic textbook example.

![The overwhelming majority of code should default to StringBuilder, StringBuffer is reserved for the rare case where one buffer is genuinely shared and appended to by multiple threads at once](images/stringbuffer/1784225706753-475388395.png)

*The decision comes down to one question: is this specific buffer instance actually shared across threads.*

In modern practice, even that shared-log scenario is often solved differently, giving each thread its own local StringBuilder and merging the results afterward, or using a dedicated concurrent collection instead of a shared text buffer. Genuinely correct, necessary uses of StringBuffer are uncommon in real, current codebases, but the class still exists and is still the right answer in that narrow situation.

---

## 7. Key Takeaways

- StringBuffer exposes essentially the same API as StringBuilder, append, insert, delete, deleteCharAt, reverse, and the rest, with matching method names and signatures.
- Every StringBuffer method is synchronized, so any single method call is safe to run from multiple threads without external locking, StringBuilder offers no such protection.
- Synchronization guarantees a single call cannot be corrupted by another thread, it does not make a multi-step sequence of calls atomic, and it does not guarantee the ordering of interleaved content from different threads.
- Sharing an unsynchronized StringBuilder across threads that append to it concurrently can corrupt the internal buffer or throw an exception, StringBuffer avoids that corruption.
- Synchronization has a real, nonzero performance cost on every single call, even when the buffer is never actually shared with another thread, which is why StringBuilder should be the default choice.
- Reach for StringBuffer only in the narrow, genuinely rare case where one specific buffer instance is truly shared and mutated by more than one thread at the same time.
