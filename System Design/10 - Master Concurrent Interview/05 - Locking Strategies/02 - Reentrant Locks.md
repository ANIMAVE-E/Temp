# Reentrant Locks

*Master Concurrent Interview › Locking Strategies*

Source: https://algorithmxlr8.io/concurrency/reentrant-locks

*Picture a locked office door where the only key belongs to whoever is currently inside. Now imagine that same person steps briefly into an adjoining closet inside their own office and finds the closet door requires the exact same key they are already holding. If that closet door somehow refused to recognize the person already holding its key they would be locked out of their own closet while standing right next to it. A reentrant lock exists specifically to prevent this exact absurd situation from happening to a thread that already holds a lock and simply needs to use it again.*

---

## 1. The Problem A Plain Lock Creates

A plain non reentrant lock has no concept of who currently holds it. If the exact same thread that already holds that lock tries to acquire it again through a nested call it blocks waiting for itself to release a lock it is still holding. That release can never happen.

![A thread acquiring a plain non reentrant lock and then calling a second method that needs the same lock again. This causes that thread to block waiting for a lock it already holds and deadlock against itself forever](../images/reentrant-locks/1788722802308-567285972.png)

> 💡 **Definition**
> 
> A reentrant lock allows the exact same thread that already holds it to acquire it again without blocking against itself. An internal hold count tracks how many times that same thread has acquired it so far.

---

## 2. How A Reentrant Lock Solves This

A reentrant lock tracks which thread currently owns it along with an internal hold count. When the owning thread requests the lock again the hold count simply increments instead of blocking since the lock recognizes its own current owner.

![A thread acquiring a reentrant lock and then calling a second method that needs the same lock again where the hold count simply increments to two and the same thread proceeds without blocking at all](../images/reentrant-locks/1788722803228-807038390.png)

**java**

```java
public class Account {
    private final Object lock = new Object();

    public synchronized void withdraw(int amount) {
        // synchronized methods use Java's built in reentrant monitor lock
        validateAndDeduct(amount);
    }

    private synchronized void validateAndDeduct(int amount) {
        // same lock, same thread, no deadlock here at all
    }
}
```

*A synchronized method calling another synchronized method on the same object works correctly only because Java's built in intrinsic lock is reentrant by design*

---

## 3. How The Internal Hold Count Actually Works

Every time the owning thread acquires the lock again the internal count goes up by one. Every unlock call brings that same count back down by one and the lock only becomes truly available to other threads once the count reaches zero.

![A first lock call setting the hold count to one then a second lock call by the same thread setting it to two then a first unlock call dropping it back to one and a second unlock call dropping it to zero which finally releases the lock](../images/reentrant-locks/1788722803962-780321907.png)

**java**

```java
ReentrantLock lock = new ReentrantLock();
lock.lock();
try {
    lock.lock(); // same thread, hold count now two
    try {
        doWork();
    } finally {
        lock.unlock(); // hold count back to one
    }
} finally {
    lock.unlock(); // hold count back to zero, truly released
}
```

*Every lock call by the owning thread must be matched by exactly one unlock call for the lock to actually become available to other threads again*

---

## 4. Why Every Lock Call Needs A Matching Unlock Call

Forgetting even one unlock call for every corresponding lock call leaves the hold count permanently above zero which means the lock never actually becomes available to any other thread even though the owning thread believes it has fully released it.

> **Interview Tip**
> 
> A common mistake in a live coding interview is unbalancing lock and unlock calls inside nested try blocks. Wrapping every single lock call with its own dedicated try finally pair is the safest habit to demonstrate.

---

## 5. Why Method Overriding And Inheritance Need Reentrancy

A subclass method that overrides a synchronized parent method and calls super inside it needs to acquire the exact same lock the parent method already holds. Without reentrancy this extremely common inheritance pattern would deadlock every single time.

![A parent class method that is synchronized and acquires the lock and a child class overriding that method and calling super which needs the same lock. This works correctly only because a reentrant lock allows this common inheritance pattern](../images/reentrant-locks/1788722804630-591814830.png)

---

## 6. Java's Two Reentrant Options Compared

Java's built in synchronized keyword uses an intrinsic monitor lock that is reentrant by default with no extra effort required. The explicit ReentrantLock class from java.util.concurrent.locks is also reentrant but additionally supports features like try lock timed lock and fair ordering that synchronized does not offer.

| Aspect | synchronized Keyword | ReentrantLock Class |
|---|---|---|
| Reentrant by default | Yes automatically | Yes automatically |
| Try lock support | Not available | Available through tryLock |
| Fair ordering option | Not available | Available through a constructor flag |

---

## 7. Reentrant Locks Across The Languages Covered In This Course

C plus plus offers std recursive_mutex specifically for this same reentrant behavior since a plain std mutex is not reentrant on its own. C sharp's Monitor used by the lock keyword is reentrant automatically. Go deliberately does not provide a reentrant mutex at all since the language philosophy favors restructuring code to avoid needing reentrancy in the first place.

---

## 8. Why Go Deliberately Avoids Reentrant Locks

Go's standard sync.Mutex is not reentrant and will deadlock if the same goroutine tries to lock it twice. This is an intentional design choice since the Go team considers needing reentrancy a sign that a function should be refactored to separate the locked and unlocked portions of its logic more clearly.

---

## 9. The Real Cost Of Reentrancy

Supporting reentrancy requires the lock to track ownership and maintain a hold count which adds a small amount of overhead compared against a simpler lock that only tracks whether it is held at all. This cost is small enough that most general purpose languages accept it as the sensible choice.

---

## 10. A Recursive Function That Needs Reentrancy

A recursive function that acquires a lock at the top of every recursive call before touching shared state is a natural real world case where reentrancy is required. Each recursive call is still running on the exact same thread so it must be allowed to reacquire the lock it already holds.

**java**

```java
public synchronized void processTree(Node node) {
    if (node == null) return;
    handle(node);
    processTree(node.left);  // same thread reacquiring the same lock
    processTree(node.right); // same thread reacquiring the same lock again
}
```

*A recursive method relying on synchronized being reentrant so each recursive call can safely reacquire the same lock the outer call already holds*

---

## 11. Common Mistakes Engineers Make

- Assuming every lock type is automatically reentrant across every language without checking
- Unbalancing lock and unlock calls so the hold count never actually returns to zero
- Reaching for a plain std mutex in C plus plus when a recursive_mutex is actually what the code needs
- Writing deeply recursive locking code in Go without realizing sync.Mutex will deadlock immediately

---

## 12. Why Interviewers Test This

This topic checks whether a candidate understands what actually happens when the same thread tries to acquire a lock it already holds. It also reveals whether a candidate knows which specific languages and lock types support this behavior out of the box.

---

## 13. How To Explain This Cleanly In An Interview

1. Define a reentrant lock as one that allows the same thread that already holds it to acquire it again safely
2. Explain the internal hold count that increments on each acquire and decrements on each release
3. State that Java's synchronized keyword and ReentrantLock class are both reentrant by default
4. Mention that Go's sync.Mutex is deliberately not reentrant as a language design choice

---

## 14. Common Misconceptions

- A reentrant lock is not the same thing as a lock that allows multiple different threads in at once
- Reentrancy does not eliminate the need to match every lock call with a corresponding unlock call
- Not every language treats reentrancy as the safe default the way Java does
- A recursive_mutex in C plus plus does not remove the requirement to eventually unlock it the same number of times it was locked

---

## 15. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What specific problem does a reentrant lock solve that a plain lock does not
2. How does the internal hold count track whether a reentrant lock is truly free
3. Why does calling super from an overridden synchronized method require reentrancy to work
4. Why does Go deliberately choose not to make sync.Mutex reentrant

> 💡 **Self Check**
> 
> If you can explain exactly why a non reentrant lock would deadlock a recursive synchronized method you have genuinely internalized this topic.

---

## 16. Key Terminology Recap

- A reentrant lock allows the same thread that already holds it to acquire it again without blocking
- An internal hold count tracks how many nested acquisitions the owning thread currently has
- Java's synchronized keyword and ReentrantLock class are reentrant by default
- Go's sync.Mutex is deliberately not reentrant as an intentional design decision

---

## 17. Key Takeaway

1. A reentrant lock prevents a thread from deadlocking against a lock it already holds itself
2. Every lock acquisition must be matched by exactly one release for the lock to truly become free again
3. Recursive functions and inheritance patterns calling super both commonly depend on reentrancy working correctly
4. The next topic covers try lock and timed locking which avoid blocking indefinitely on any lock at all
