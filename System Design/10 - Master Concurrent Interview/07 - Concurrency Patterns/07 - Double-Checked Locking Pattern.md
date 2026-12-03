# Double-Checked Locking Pattern

*Master Concurrent Interview › Concurrency Patterns*

Source: https://algorithmxlr8.io/concurrency/double-checked-locking-pattern

*Picture checking whether the front door is already unlocked before bothering to dig out your keys at all and only reaching for those keys if the door genuinely turns out to be locked. Checking first avoids the entirely unnecessary work of fumbling for keys on the vast majority of days when the door was already open. Double checked locking applies this exact same quick check first idea to lazy initialization. It avoids an expensive lock on every single call after the very first one.*

---

## 1. The Problem With Always Locking

A naive thread safe lazy initialization method acquires a lock on every single call even though the actual initialization only ever needs to happen exactly once. Every call after that first one pays the full locking cost for absolutely no benefit at all.

![Every single call acquiring the lock unnecessarily even long after the underlying value has already been initialized. This pays that same locking cost repeatedly forever with no actual benefit](../images/double-checked-locking-pattern/1788724872447-316774583.png)

> 💡 **Definition**
> 
> Double checked locking checks a condition twice once without a lock and once with it in order to avoid unnecessary synchronization overhead on repeated calls such as lazy initialization. The lock is only ever acquired on the rare path where initialization genuinely still needs to happen.

---

## 2. How Double Checked Locking Actually Works

The method first checks whether initialization already happened without acquiring any lock at all. If it already happened it returns immediately with zero locking overhead. If not it acquires the lock and checks again since another thread could have already finished initializing between the first check and acquiring that lock.

![A first check performed without any lock returning immediately if already initialized. Otherwise it acquires the lock and performs a second check that either finds another thread already finished or proceeds to initialize it now before releasing the lock](../images/double-checked-locking-pattern/1788724873470-175700946.png)

**java**

```java
private volatile Config instance;
public Config getInstance() {
    if (instance == null) {           // first check, no lock at all
        synchronized (this) {
            if (instance == null) {   // second check, now holding the lock
                instance = loadConfig();
            }
        }
    }
    return instance;
}
```

*The classic double checked locking implementation where the vast majority of calls after the first successful initialization never acquire the lock at all*

---

## 3. Why The Field Absolutely Must Be Volatile

Constructing an object involves several steps under the hood and the underlying memory model permits those steps to be reordered from another thread's perspective. Without volatile another thread could observe a reference to the field before the object it points to is actually fully constructed.

![Object construction steps being reordered under the memory model letting another thread observe a reference to a half built object before construction is genuinely finished. This can cause subtle failures when that half built object gets used](../images/double-checked-locking-pattern/1788724874286-240080267.png)

> **Interview Tip**
> 
> This is one of the most famous historical concurrency bugs in Java specifically. Before Java five the language memory model did not properly support this pattern at all. Volatile is the exact fix that makes it correct today.

---

## 4. How Volatile Actually Fixes This

Marking the field volatile establishes a proper happens before relationship between finishing construction and publishing the reference. Any other thread that observes the volatile field holding a non null reference is guaranteed to see the fully constructed object behind it rather than a partially built one.

![Marking the field volatile preventing the exact reordering that could otherwise expose a half built object. This guarantees any thread observing that reference sees a fully constructed object behind it](../images/double-checked-locking-pattern/1788724874919-72321297.png)

---

## 5. Why This Pattern Was Historically Considered Broken

Before the Java five memory model revision double checked locking was actually broken even with careful code since the language specification at the time did not guarantee the ordering volatile now provides. This history is exactly why interviewers still enjoy asking about this specific pattern.

---

## 6. Alternatives That Avoid This Pattern Entirely

Java's class initialization mechanism guarantees a static field is initialized exactly once in a thread safe manner automatically. This sidesteps double checked locking entirely for the extremely common singleton scenario.

**java**

```java
private static class Holder {
    static final Config INSTANCE = loadConfig();
}
public static Config getInstance() {
    return Holder.INSTANCE;
}
```

*The initialization on demand holder idiom relying entirely on the class loader's own thread safety guarantees rather than any explicit locking at all*

---

## 7. Double Checked Locking Across The Languages Covered In This Course

C plus plus eleven and later guarantees that a function local static variable initializes exactly once in a thread safe manner automatically which similarly sidesteps the need for manual double checked locking. C sharp's Lazy type provides the same guarantee directly. Go's sync.Once provides an explicit primitive built specifically for this exact once only initialization need.

---

## 8. Using sync.Once In Go

**go**

```go
var once sync.Once
var instance *Config
func GetInstance() *Config {
    once.Do(func() {
        instance = loadConfig()
    })
    return instance
}
```

*Go's sync.Once guaranteeing the initialization function runs exactly once across any number of concurrent callers without requiring any manual double checked locking at all*

---

## 9. When This Pattern Still Genuinely Matters

Modern languages increasingly provide a built in mechanism that makes manual double checked locking unnecessary for the common singleton scenario. Understanding the pattern still matters for reading legacy code for languages without such a mechanism and because interviewers continue to ask about it as a classic concurrency correctness question.

---

## 10. Common Mistakes Engineers Make

- Forgetting to mark the field volatile which silently reintroduces the exact bug this pattern is meant to fix
- Reaching for manual double checked locking in Java or Go where a built in mechanism already solves the same problem more simply
- Assuming the pattern is correct in every language without checking that language's actual memory model guarantees
- Performing expensive work inside the second check block far beyond the minimal initialization actually required

---

## 11. Why Interviewers Test This

This topic checks whether a candidate understands memory visibility at a level deeper than simply knowing to add a lock somewhere. It also reveals whether a candidate knows the historical context behind why volatile is required here specifically.

---

## 12. How To Explain This Cleanly In An Interview

1. Define double checked locking as checking a condition once without a lock and again while holding it
2. Explain why the first unlocked check exists purely as a fast path to avoid unnecessary locking overhead
3. State clearly that the shared field must be volatile to prevent exposing a half built object
4. Mention a simpler built in alternative such as the holder idiom or sync.Once where one is available

---

## 13. Common Misconceptions

- Double checked locking without volatile is not merely inefficient since it is genuinely broken under the memory model
- This pattern is not unique to Java since the same underlying idea appears across many languages in different forms
- The second check inside the lock is not redundant since another thread could have finished initializing in between
- A built in alternative like sync.Once is not simply a convenience since it also correctly handles the same memory visibility concerns

---

## 14. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does the first unlocked check exist at all if the second check inside the lock is the one that actually matters
2. Why does the shared field in this pattern need to be volatile
3. What historical Java memory model issue made this pattern broken before Java five
4. What built in alternative would you reach for instead of manually implementing this pattern today

> 💡 **Self Check**
> 
> If you can explain exactly why removing volatile can expose a half built object to another thread you have genuinely internalized this topic.

---

## 15. Key Terminology Recap

- Double checked locking checks a condition once without a lock and again while holding it
- The unlocked first check exists purely to avoid unnecessary locking overhead on repeated calls
- The shared field must be volatile to prevent exposing a half built object to another thread
- Built in alternatives like the holder idiom and sync.Once solve the same problem more simply where available

---

## 16. Key Takeaway

1. Double checked locking avoids paying a locking cost on every call after the very first successful initialization
2. Volatile is not optional here since it directly prevents a genuine memory visibility bug
3. Modern languages increasingly offer a simpler built in mechanism that sidesteps this pattern entirely
4. The next topic applies everything covered across this entire concurrency patterns section together in hands on exercises
