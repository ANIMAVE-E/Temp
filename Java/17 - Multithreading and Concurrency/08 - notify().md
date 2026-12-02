# notify()

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/notify

The previous topic left **SharedBuffer** half working: a producer calling **put()** on a full buffer, or a consumer calling **take()** on an empty one, would call **wait()** correctly and genuinely wait forever, since nothing in that topic had any way to wake it back up. **Object.notify()** and **Object.notifyAll()** are that missing piece.

Like wait(), both are instance methods defined on **Object**, both must be called while holding the object's lock, and both throw **IllegalMonitorStateException** otherwise, for exactly the same reason wait() does. This topic covers what each one actually wakes, why notifyAll is usually the safer default, and finishes completing the example from the previous topic.

---

## 1. What notify() Does

Every object's lock, its **monitor** from Synchronization, keeps a **wait set**: the group of threads currently paused inside a wait() call on that object. Calling **obj.notify()** picks **one** thread from that wait set, arbitrarily, and moves it out of the WAITING state so it can compete to reacquire the lock and resume.

Which thread gets picked is not specified by the Java language spec and not something code should ever depend on. It might be the thread that has waited longest, it might not, different JVMs are free to implement this differently. notify() only guarantees that **one** waiting thread, if any exist, is woken.

![notify wakes one arbitrary thread from the wait set, notifyAll wakes every thread in it](images/notify/1784306499627-628334855.png)

*Both remove threads from the wait set, they differ only in how many.*

---

## 2. What notifyAll() Does

**obj.notifyAll()** wakes **every** thread currently in that object's wait set, not just one. Each of those threads still has to reacquire the lock before its wait() call actually returns, so they resume one at a time in practice, but all of them get the chance to recheck their condition, not just whichever one notify() happened to pick.

This connects directly to the previous topic's point about **spurious wakeups**: every thread that wakes, whether from notify(), notifyAll(), or a spurious wakeup with no notify() at all, must recheck its actual condition in a while loop rather than assume waking up proves anything. notifyAll() simply gives more threads the opportunity to do that recheck at once.

```java
public synchronized void put(int value) throws InterruptedException {
    while (queue.size() == capacity) {
        wait();
    }
    queue.add(value);
    notifyAll(); // wake every waiting thread so it can recheck its condition
}
```

---

## 3. notify() vs notifyAll(): The Real Difference

The two are easy to confuse because both wake threads and both require the object's lock to call. The actual difference is scope: notify() wakes exactly one arbitrary waiter, notifyAll() wakes all of them, and only the woken threads get to recheck their while condition, the rest stay asleep until the next call.

| Aspect | notify() | notifyAll() |
|---|---|---|
| Threads woken | One, chosen arbitrarily | All threads in the wait set |
| Cost | Cheaper, less contention on reacquiring the lock | More threads compete to reacquire the lock at once |
| Risk if the wrong thread wakes | A mismatched thread wakes, finds its condition still false, waits again | Not applicable, every thread gets to recheck |
| Safe when the wait set is homogeneous | Yes, if every waiter is waiting on the identical condition | Yes, always safe |
| Safe when the wait set is mixed | No, can starve some waiters or wake the wrong kind | Yes, this is exactly what it is for |

---

## 4. Why notify() Can Starve the Wrong Thread

notify()'s arbitrary choice is only safe when every thread in the wait set is waiting on the **same** condition, so waking any one of them is equally correct. The moment a wait set mixes threads waiting on different conditions, notify() can repeatedly pick the wrong one and leave others waiting indefinitely, even while their own condition has become true.

![Two consumers wait on an empty buffer, an item arrives, notify wakes only one of them arbitrarily](images/notify/1784306505782-336009148.png)

*The unlucky consumer stays in the wait set even though an item is now available, because notify only ever wakes one.*

SharedBuffer's wait set can hold both producers, waiting for space, and consumers, waiting for items, at the same time. If notify() happens to wake a producer when a consumer just freed up space, that producer rechecks its while condition, finds the buffer still not full for a different reason, and waits again, while the consumer that should have been woken stays asleep.

> **This Is Exactly Why notifyAll Is the Safer Default**
>
> notify() is only correct when every waiter shares one identical condition, which is rare enough in real code that most teams default to notifyAll and only reach for notify() as a deliberate, justified optimization once profiling shows the extra wakeups actually cost something.

---

## 5. Completing the SharedBuffer Example

Completing the example from the previous topic just means adding one notifyAll() call to the end of each method, after the state actually changes. put() adds an item, so it wakes anyone waiting on the buffer no longer being empty. take() removes an item, so it wakes anyone waiting on the buffer no longer being full. Both waking calls use notifyAll(), not notify(), because SharedBuffer's wait set can hold both producers and consumers together.

```java
import java.util.LinkedList;
import java.util.Queue;

class SharedBuffer {
    private final Queue<Integer> queue = new LinkedList<>();
    private final int capacity;

    public SharedBuffer(int capacity) {
        this.capacity = capacity;
    }

    public synchronized void put(int value) throws InterruptedException {
        while (queue.size() == capacity) {
            wait();
        }
        queue.add(value);
        System.out.println("Produced: " + value);
        notifyAll(); // wake any consumer waiting on an empty buffer
    }

    public synchronized int take() throws InterruptedException {
        while (queue.isEmpty()) {
            wait();
        }
        int value = queue.remove();
        System.out.println("Consumed: " + value);
        notifyAll(); // wake any producer waiting on a full buffer
        return value;
    }
}

public class ProducerConsumerDemo {
    public static void main(String[] args) {
        SharedBuffer buffer = new SharedBuffer(5);

        Thread producer = new Thread(() -> {
            try {
                for (int i = 1; i <= 10; i++) {
                    buffer.put(i);
                }
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        });

        Thread consumer = new Thread(() -> {
            try {
                for (int i = 1; i <= 10; i++) {
                    buffer.take();
                }
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        });

        producer.start();
        consumer.start();
    }
}
```

![A producer waits on a full buffer, a consumer takes an item and calls notifyAll, the producer rechecks and proceeds](images/notify/1784306507833-609614030.png)

*This is the exact scenario the unfinished put in the previous topic could never recover from on its own.*

With both notifyAll() calls in place, SharedBuffer is now a genuinely working, bounded producer-consumer queue: a producer blocks only while actually full, a consumer blocks only while actually empty, and every state change wakes whichever side might now be able to proceed. This is the same core structure Java's own **BlockingQueue** implementations provide, built directly, using nothing but wait, notifyAll, and a synchronized lock.

---

## 6. Where to Place the notify Call

notifyAll() does not have to be the very last line of a synchronized method, but it must be called **after** the state change that makes the condition true, not before. Calling it before adding the item, for instance, would wake a consumer that then rechecks an empty queue and goes right back to waiting, wasting the wakeup entirely.

![put changes the queue then calls notifyAll, take changes the queue then calls notifyAll, both wake all current waiters](images/notify/1784306509718-77589136.png)

*The order matters: change the state first, announce the change second.*

> **A notify() Call With No One Listening Yet Is Not an Error**
>
> Calling notify() or notifyAll() when the wait set happens to be empty simply does nothing, it is not an exception and not a bug by itself. The real danger is the opposite ordering: notifying before any thread has called wait() yet, which is a lost wakeup the later waiter never learns about.

![A notify is called before any consumer has started waiting, the signal has nothing to wake and is lost](images/notify/1784306503934-921574228.png)

*This is exactly why put and take hold the same lock for their whole check-modify-notify sequence, so no notify can slip in before the matching wait.*

---

## 7. notifyAll() and the Wait Set: A Full Picture

Put together, a thread's path through wait() and notify() is a small, predictable cycle: acquire the lock, check the condition, wait and release the lock if it is false, get woken and reacquire the lock, recheck the condition, and either proceed or wait again.

![A thread holds the lock, calls wait, sits in the wait set, gets notified, reacquires the lock, and resumes](images/notify/1784306501965-733012099.png)

*This is the complete lifecycle wait and notify move a thread through, tying together Thread Lifecycle, wait, and this topic.*

![A mixed wait set of producers and consumers, notify risks waking the wrong kind, notifyAll always wakes both to recheck](images/notify/1784306511783-939747154.png)

*SharedBuffer is exactly this mixed case, which is why it uses notifyAll throughout.*

Since Module 17's earlier topic Executor Service and the ones that follow it move toward higher-level tools that hide this cycle behind simpler APIs, it is worth seeing it written out explicitly here at least once: wait, notify, and notifyAll are the low-level primitives that **BlockingQueue**, thread pools, and most other coordination tools in java.util.concurrent are themselves built on top of.

---

## 8. Key Takeaways

- **notify()** wakes exactly one arbitrary thread from the object's wait set, **notifyAll()** wakes every thread in it, both require holding the object's lock, exactly like wait().
- notify() is only safe when every waiting thread shares one identical condition, in a mixed wait set it can starve the correct waiter while repeatedly waking the wrong one.
- notifyAll() is the safer default for almost all real code, the small extra cost of waking more threads is worth never risking a starved waiter.
- notify or notifyAll must be called after the state change that makes a condition true, calling it too early can produce a lost wakeup with no thread listening yet.
- Completing the example from the previous topic only required adding one notifyAll() call to the end of put() and take(), after modifying the queue, turning SharedBuffer into a genuinely working bounded producer-consumer buffer.
- wait, notify, and notifyAll are the low-level primitives underneath higher-level tools like BlockingQueue, which the rest of Module 17 builds toward.
