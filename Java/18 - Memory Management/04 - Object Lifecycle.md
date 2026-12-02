# Object Lifecycle

*Java › Memory Management*

Source: https://algorithmxlr8.io/languages/java/module-18-memory-management/object-lifecycle

Stack Memory covered where a method's own local variables and frames live, Heap Memory covered where the objects those variables point to actually live, and Garbage Collection covered the exact rule the JVM uses to decide one of those objects is garbage.  
This topic pulls all three together into one continuous story: what actually happens to a single object, from the moment new creates it to the moment its memory is finally reclaimed.

---

## 1. The Full Lifecycle, End to End

Every object a Java program ever creates moves through the same handful of stages, in the same order, whether it lives for a microsecond or for the entire lifetime of the application.

![An object is allocated, referenced and in use, then becomes unreachable, gets marked, and is finally reclaimed](images/object-lifecycle/1784364938181-136041505.png)

*Every one of these stages was already introduced across this module, this is simply the whole sequence drawn as one picture.*

| Stage | What Happens | Covered In |
|---|---|---|
| Allocation | new creates the object on the heap and a reference to it is stored somewhere reachable | Heap Memory |
| In use | Code reads and mutates the object through one or more live reference chains | Garbage Collection's GC roots |
| Unreachable | Every reference to the object disappears, no GC root can reach it anymore | Garbage Collection |
| Collected | A mark and sweep pass reclaims the object's memory | Garbage Collection |

---

## 2. Birth: Allocation on the Heap

An object's life begins the instant new runs: the JVM carves out space for it on the heap, exactly as Heap Memory described, and hands back a reference that gets stored somewhere, a local variable, an instance field, or an entry in a collection.  
A small Session class makes a concrete example to follow through the rest of this topic.

```java
public class Session {
    private final String userId;
    private long lastActiveAt;

    public Session(String userId) {
        this.userId = userId;
        this.lastActiveAt = System.currentTimeMillis();
    }

    public String getUserId() {
        return userId;
    }

    public void touch() {
        lastActiveAt = System.currentTimeMillis();
    }
}
```

---

## 3. Life: Referenced and Kept Alive

For as long as at least one chain of references leads back to some GC root, exactly the reachability rule Garbage Collection covered, an object stays alive, no matter how many separate places in the program hold a reference to it.  
A Session can easily end up referenced from two different places at once: a local variable in whichever method created it, and a map that tracks every currently active session.

```java
import java.util.HashMap;
import java.util.Map;

Map<String, Session> activeSessions = new HashMap<>();

Session session = new Session("user-42");
activeSessions.put(session.getUserId(), session); // a second reference, from the map

// Even after this method returns and the local variable session goes out of
// scope, the object stays alive: activeSessions still reaches it, and that
// map is itself reachable from a GC root such as a static field.
```

![A Session object stays reachable through both a local variable and an entry in the activeSessions map](images/object-lifecycle/1784364939999-117391954.png)

*Either reference chain alone would be enough to keep the object alive, it takes losing all of them to change that.*

---

## 4. Death: Becoming Unreachable

The object's life ends, in the reachability sense Garbage Collection covered, the moment every one of those reference chains gets cut.  
For the Session example above, that happens once its entry is explicitly removed from activeSessions, typically because the session expired, and no other reference to that same object exists anywhere else in the program.

```java
activeSessions.remove("user-42"); // the map's reference to that Session is gone

// If nothing else in the program still holds a reference to that same Session
// object, it is now unreachable, exactly the condition Garbage Collection
// covered as making an object eligible for collection.
```

![Removing the map entry and clearing the local variable cuts every reference chain to the Session object](images/object-lifecycle/1784364941518-304934794.png)

*Both references need to be gone, losing only one of them would still leave the object reachable through the other.*

> **Forgetting This Step Is Exactly How Leaks Happen**
>
> The activeSessions.remove call above is what makes this Session correctly become unreachable. Memory Leaks, later in this module, covers exactly what happens when a call like that gets forgotten, the map keeps growing forever, and every Session inside it stays reachable, and therefore alive, indefinitely.

---

## 5. Collection: Marked, Swept, and Reclaimed

Once unreachable, the Session object does not disappear immediately, it simply waits, taking up heap space, until some future garbage collection pass runs the mark and sweep process Garbage Collection covered: left unmarked during the mark phase, then reclaimed during sweep.  
Exactly when that happens is up to the JVM, not the program, which is precisely why System.gc() from that topic is only ever a suggestion.

> **How Long Reclaiming Takes Depends on the Generation**
>
> A short lived Session forgotten within milliseconds of creation is reclaimed by the very next minor GC in the Young Generation, covered in Heap Memory. A Session that happened to survive long enough to be promoted to the Old Generation before becoming unreachable instead waits for a rarer major or full GC, exactly the frequency difference that topic described.

---

## 6. Finalization: A Deprecated Safety Net

Older Java code sometimes relied on overriding **Object.finalize()**, a method the garbage collector was supposed to call once, right before reclaiming an object, as a last chance to release some resource that object was holding.  
In practice it never worked reliably: the JVM makes no guarantee about when finalize() runs, or even that it runs at all before the program exits, and a slow or broken finalize() method can measurably delay collection for every other object queued behind it.

```java
public class LegacyFileHandle {
    @Override
    protected void finalize() throws Throwable {
        System.out.println("Closing file, maybe, eventually"); // deprecated, unreliable
        super.finalize();
    }
}
```

![After an object becomes unreachable, finalize is only queued, with no promise on when or whether it actually runs](images/object-lifecycle/1784364943088-311797991.png)

*A resource left open here can outlive its usefulness for an unpredictable amount of time.*

> **finalize() Is Formally Deprecated**
>
> Object.finalize() was deprecated starting with Java 9 specifically because of this unreliability, and is planned for eventual removal. Modern Java code should not override it at all, not even as a backup safety net.

---

## 7. The Modern Answer: try-with-resources and AutoCloseable

File Handling, back in Module 16, already showed the actual fix: wrapping a resource in **try-with-resources** so its close() method, defined by the **AutoCloseable** interface, runs deterministically the instant the try block ends, success or failure, with no dependence on garbage collection timing at all.  
This is why virtually no modern Java code overrides finalize() for cleanup, try-with-resources solves the exact same problem correctly and predictably.

```java
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;

public class SessionLogReader {
    public static void main(String[] args) throws IOException {
        try (BufferedReader reader = new BufferedReader(new FileReader("session-log.txt"))) {
            String line = reader.readLine();
            System.out.println(line);
        } // reader.close() runs here automatically, whether the block succeeded or threw
    }
}
```

![A try-with-resources block calls close automatically and immediately once the block ends, whether it succeeded or threw](images/object-lifecycle/1784364944711-165136954.png)

*Contrast this guaranteed, immediate timing directly against finalize's unpredictable, uncertain timing above.*

| Approach | When Cleanup Runs | Reliability |
|---|---|---|
| Object.finalize(), deprecated | Whenever, or if ever, the garbage collector happens to reclaim the object | Unreliable, not guaranteed to run before the program exits |
| try-with-resources with AutoCloseable | Immediately when the try block ends, normally or via an exception | Guaranteed, runs deterministically every single time |

---

## 8. A Complete Example: Walking Through One Object's Whole Life

Putting every stage together into one program makes the whole lifecycle concrete, from the Session object's birth through its eventual, unpredictable end.

```java
import java.util.HashMap;
import java.util.Map;

public class SessionLifecycleDemo {
    public static void main(String[] args) {
        Map<String, Session> activeSessions = new HashMap<>();

        Session session = new Session("user-42");        // birth: allocated on the heap
        activeSessions.put(session.getUserId(), session); // life: kept alive by the map

        session.touch();
        System.out.println("Session active for user-42");

        activeSessions.remove("user-42"); // death: last reference removed
        session = null;                   // no other reference remains anywhere

        // The Session object is now unreachable. Some future garbage
        // collection pass will eventually mark it unmarked and sweep it away.
    }
}
```

![The Session object is created, referenced by two paths, has both references removed, and becomes unreachable before eventual collection](images/object-lifecycle/1784364946257-902468027.png)

*Every stage from the earlier lifecycle diagram maps directly onto one line of this exact program.*

---

## 9. Key Takeaways

- Every object moves through the same stages: allocated on the heap, referenced and in use, unreachable, and eventually marked and swept during collection.
- An object stays alive for as long as any chain of references reaches it from a GC root, exactly the reachability rule Garbage Collection introduced.
- Losing every one of those reference chains, not just one of several, is what actually makes an object unreachable and eligible for collection.
- Forgetting to clear a reference that should have been removed, like a map entry never cleaned up, is exactly how an object stays alive far longer than intended, the subject of Memory Leaks next.
- **Object.finalize()** is deprecated and unreliable, it makes no promise about when, or even whether, it runs before an object is reclaimed.
- **try-with-resources** and **AutoCloseable**, already used back in Module 16's File Handling, are the correct modern replacement, guaranteeing deterministic cleanup with no dependence on garbage collection timing.
