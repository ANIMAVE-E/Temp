# Singleton

*Master Low Level Design › Creational Design Patterns*

Source: https://algorithmxlr8.io/lld/singleton

Some things in software should only exist once.

A logger. A config manager. A database connection pool. Create more than one of these and you get inconsistent behavior, wasted resources, and hard-to-trace bugs.

This is exactly what the **Singleton Pattern** solves.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245773261-5d57476d.png

The idea is straightforward: a class that controls its own creation and guarantees only one instance ever exists no matter how many times you try to create it.

Simple to understand. Surprisingly tricky to implement correctly. Easy to misuse.

In this chapter we will cover what Singleton is, how it works, different ways to implement it, real-world examples, and the trade-offs you should know before using it.

---

## 1. What is the Singleton Pattern?

Singleton is a creational design pattern that guarantees a class has only one instance and provides a global point of access to it.

Two things define it:

1. **Single instance** no matter how many times any part of your code asks for it, the same object comes back.
2. **Global access** any component can reach it directly without it being passed around through constructors or parameters.

---

##### Real-World Analogy

Think of a country's central bank. There is one. Every financial institution connects to the same one. If every bank created its own central bank, monetary policy would collapse into chaos. One instance coordinates everything.

Singleton works the same way.

---

### Where It's Actually Used

1. Loggers **one logging object writes to one output stream consistently across the entire app.
2. Database connection pools** one pool manages and reuses connections so the system doesn't spin up hundreds of them.
3. Cache objects** one in-memory cache shared across the application so every component reads the same data.
4. Thread pools** one pool of worker threads shared system-wide to prevent resource overuse.
5. Configuration managers** one object holds app settings so every part of the system reads from the same source.
6. App state** one object tracks user session or application state so nothing falls out of sync.

The pattern everywhere the same answer: one instance, shared by all, controlled by itself.

---

## 2. Class Diagram

For a class to behave as a Singleton, we need to take away the ability of outside code to freely create instances. The class itself must be the only one in charge of its own creation.

On top of that, there must be a controlled doorway through which the rest of the application can reach that single instance.

![image.png](../images/singleton/1778245773356-718bd60d.png)

- The `instance` field holds the one object that the entire application shares.
- The private constructor makes it impossible for any outside code to create a fresh instance using `new`.
- The `getInstance()` method is the only entry point call it from anywhere and you always get back the exact same object.

---

##### Why not just use a global variable?

On the surface, global variables seem to do the same job. But they only handle access they do nothing about creation. A Singleton goes further. It decides exactly when the object gets created, supports lazy initialization so the object only exists when it is first needed, handles thread safety during startup, and actively prevents duplicate instances from ever being born.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245773584-1e2c5bc3.jpg

---

## 3. How It Works

The Singleton workflow is straightforward:

![image.png](../images/singleton/1778245773696-53fc686a.png)

**Step 1: First Request** A client calls `Singleton.getInstance()`. The method checks if an instance already exists.

**Step 2: Instance Creation** No instance exists yet so the method creates one using the private constructor and stores it in the static field.

**Step 3: Return Instance** The freshly created instance is returned to the caller.

**Step 4: Subsequent Requests** Every future call to `getInstance()` finds the instance already sitting in the static field and returns it immediately no creation, no overhead.

The sequence diagram shows two clients requesting the instance. The first triggers creation. The second gets the existing one back. Both end up pointing to the exact same object in memory.

---

## 4. Implementation

Singleton implementation varies across languages. The central challenge is thread safety: if two threads call `getInstance()`simultaneously when no instance exists yet, both might create separate instances breaking the entire guarantee.

We will start with the simplest approach and progressively improve it.

---

#### 1. Lazy Initialization (Not Thread-Safe)

This approach creates the Singleton instance only when it is first needed saving resources if the Singleton is never actually used.

**javascript**

```javascript
class LazySingleton {
    // Holds the single shared instance (initially not created)
    private static LazySingleton instance;

    // Private constructor prevents creating objects from outside the class
    private LazySingleton() {}

    // Global access point to get the Singleton instance
    public static LazySingleton getInstance() {

        // Create the instance only when first requested (lazy initialization)
        if (instance == null) {
            instance = new LazySingleton();
        }

        // Return the shared instance
        return instance;
    }
}

```

**python**

```python
class LazySingleton:
    # Holds the single shared instance (initially not created)
    _instance = None

    # Global access point to get the Singleton instance
    @classmethod
    def get_instance(cls):
        # Create the instance only when first requested (lazy initialization)
        if cls._instance is None:
            cls._instance = cls()
        # Return the shared instance
        return cls._instance


if __name__ == "__main__":
    a = LazySingleton.get_instance()
    b = LazySingleton.get_instance()

    print("Same instance? " + str(a is b).lower())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        LazySingleton a = LazySingleton.getInstance();
        LazySingleton b = LazySingleton.getInstance();

        System.out.println("Same instance? " + (a == b));
    }
}

class LazySingleton {
    // Holds the single shared instance (initially not created)
    private static LazySingleton instance;

    // Private constructor prevents creating objects from outside the class
    private LazySingleton() {}

    // Global access point to get the Singleton instance
    public static LazySingleton getInstance() {

        // Create the instance only when first requested (lazy initialization)
        if (instance == null) {
            instance = new LazySingleton();
        }

        // Return the shared instance
        return instance;
    }
}

```

**cpp**

```cpp
#include <iostream>

class LazySingleton {
private:
    static LazySingleton* instance;

    // Private constructor prevents creating objects from outside the class
    LazySingleton() {}

public:
    LazySingleton(const LazySingleton&) = delete;
    LazySingleton& operator=(const LazySingleton&) = delete;

    // Global access point to get the Singleton instance
    static LazySingleton* getInstance() {
        // Create the instance only when first requested (lazy initialization)
        if (instance == nullptr) {
            instance = new LazySingleton();
        }
        // Return the shared instance
        return instance;
    }
};

LazySingleton* LazySingleton::instance = nullptr;

int main() {
    LazySingleton* a = LazySingleton::getInstance();
    LazySingleton* b = LazySingleton::getInstance();

    std::cout << std::boolalpha << "Same instance? " << (a == b) << std::endl;
    return 0;
}
```

**go**

```go
package main

import "fmt"

type LazySingleton struct {
	name string
}

var instance *LazySingleton

func GetInstance() *LazySingleton {
	if instance == nil {
		instance = &LazySingleton{name: "lazy"}
	}
	return instance
}

func main() {
	a := GetInstance()
	b := GetInstance()

	fmt.Println("Same instance?", a == b)
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        LazySingleton a = LazySingleton.GetInstance();
        LazySingleton b = LazySingleton.GetInstance();

        Console.WriteLine("Same instance? " + (a == b ? "true" : "false"));
    }
}

class LazySingleton
{
    private static LazySingleton instance;

    private LazySingleton() { }

    public static LazySingleton GetInstance()
    {
        if (instance == null)
        {
            instance = new LazySingleton();
        }

        return instance;
    }
}

```

`getInstance()`checks if an instance already exists. If not, it creates and stores one. If it does, it simply returns the existing instance.

![image.png](../images/singleton/1778245773799-931e76db.png)

This implementation has a serious flaw. If two threads call `getInstance()` at the same time while `instance` is still `null`, both can pass the null check and create separate objects. This breaks the Singleton guarantee.

That’s why simple lazy initialization is not safe in a multi-threaded environment.

---

#### 2. Thread-Safe Singleton

This approach extends lazy initialization by ensuring the Singleton is safe in multi-threaded environments. When multiple threads try to access the instance at the same time, synchronization ensures only one thread creates the object while others wait.

![image.png](../images/singleton/1778245773917-3a59c6f2.png)

The instance is created only when it is first requested. When a thread enters `getInstance()`, it acquires a lock, forcing other threads to wait. Once the lock is released, the waiting threads proceed and find that the instance has already been created. As a result, only one instance is ever created even under heavy concurrent access.

**javascript**

```javascript
class ThreadSafeSingleton {
    private static ThreadSafeSingleton instance;

    private ThreadSafeSingleton() {}

    public static synchronized ThreadSafeSingleton getInstance() {
        if (instance == null) {
            instance = new ThreadSafeSingleton();
        }

        return instance;
    }
}

```

**python**

```python
import threading


class ThreadSafeSingleton:
    _instance = None
    _lock = threading.Lock()

    @classmethod
    def get_instance(cls):
        # Acquire the lock so only one thread can create the instance
        with cls._lock:
            if cls._instance is None:
                cls._instance = cls()
            return cls._instance


if __name__ == "__main__":
    a = ThreadSafeSingleton.get_instance()
    b = ThreadSafeSingleton.get_instance()

    print("Same instance? " + str(a is b).lower())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ThreadSafeSingleton a = ThreadSafeSingleton.getInstance();
        ThreadSafeSingleton b = ThreadSafeSingleton.getInstance();

        System.out.println("Same instance? " + (a == b));
    }
}

class ThreadSafeSingleton {
    private static ThreadSafeSingleton instance;

    private ThreadSafeSingleton() {}

    public static synchronized ThreadSafeSingleton getInstance() {
        if (instance == null) {
            instance = new ThreadSafeSingleton();
        }

        return instance;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <mutex>

class ThreadSafeSingleton {
private:
    static ThreadSafeSingleton* instance;
    static std::mutex mtx;

    ThreadSafeSingleton() {}

public:
    ThreadSafeSingleton(const ThreadSafeSingleton&) = delete;
    ThreadSafeSingleton& operator=(const ThreadSafeSingleton&) = delete;

    static ThreadSafeSingleton* getInstance() {
        // Every call takes the lock, mirroring Java's synchronized method
        std::lock_guard<std::mutex> lock(mtx);
        if (instance == nullptr) {
            instance = new ThreadSafeSingleton();
        }
        return instance;
    }
};

ThreadSafeSingleton* ThreadSafeSingleton::instance = nullptr;
std::mutex ThreadSafeSingleton::mtx;

int main() {
    ThreadSafeSingleton* a = ThreadSafeSingleton::getInstance();
    ThreadSafeSingleton* b = ThreadSafeSingleton::getInstance();

    std::cout << std::boolalpha << "Same instance? " << (a == b) << std::endl;
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type ThreadSafeSingleton struct {
	name string
}

var (
	instance *ThreadSafeSingleton
	mu       sync.Mutex
)

func GetInstance() *ThreadSafeSingleton {
	mu.Lock()
	defer mu.Unlock()
	if instance == nil {
		instance = &ThreadSafeSingleton{name: "thread safe"}
	}
	return instance
}

func main() {
	a := GetInstance()
	b := GetInstance()

	fmt.Println("Same instance?", a == b)
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        ThreadSafeSingleton a = ThreadSafeSingleton.GetInstance();
        ThreadSafeSingleton b = ThreadSafeSingleton.GetInstance();

        Console.WriteLine("Same instance? " + (a == b ? "true" : "false"));
    }
}

class ThreadSafeSingleton
{
    private static ThreadSafeSingleton instance;
    private static readonly object padlock = new object();

    private ThreadSafeSingleton() { }

    public static ThreadSafeSingleton GetInstance()
    {
        lock (padlock)
        {
            if (instance == null)
            {
                instance = new ThreadSafeSingleton();
            }

            return instance;
        }
    }
}

```

### 

### Performance Consideration

While this approach is correct and thread-safe, it has a performance drawback. Every call to `getInstance()` requires acquiring a lock, even after the instance has already been initialized.

![image.png](../images/singleton/1778245774037-71452869.png)

#### 3. Double-Checked Locking

Double-checked locking reduces performance overhead by only synchronizing during the first object creation. After the instance exists, threads skip the lock entirely.

**javascript**

```javascript
class DoubleCheckedSingleton {
    // volatile prevents reordering of instructions in: instance = new Singleton()
    // since it involves three steps: allocate memory, call constructor, assign reference
    private static volatile DoubleCheckedSingleton instance;

    // Private constructor prevents external instantiation
    private DoubleCheckedSingleton() {}

    // Global access point to get the Singleton instance
    public static DoubleCheckedSingleton getInstance() {

        // Fast path: first check without locking
        if (instance == null) {
            // Lock only when the instance might need to be created
            synchronized (DoubleCheckedSingleton.class) {
                // Second check inside the lock (prevents double creation)
                if (instance == null) {
                    instance = new DoubleCheckedSingleton();
                }
            }
        }

        // Return the shared instance (existing or newly created)
        return instance;
    }
}

```

**python**

```python
import threading


class DoubleCheckedSingleton:
    _instance = None
    _lock = threading.Lock()

    @classmethod
    def get_instance(cls):
        # Fast path: first check without locking
        if cls._instance is None:
            with cls._lock:
                # Second check inside the lock (prevents double creation)
                if cls._instance is None:
                    cls._instance = cls()
        # Return the shared instance (existing or newly created)
        return cls._instance


if __name__ == "__main__":
    a = DoubleCheckedSingleton.get_instance()
    b = DoubleCheckedSingleton.get_instance()

    print("Same instance? " + str(a is b).lower())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        DoubleCheckedSingleton a = DoubleCheckedSingleton.getInstance();
        DoubleCheckedSingleton b = DoubleCheckedSingleton.getInstance();

        System.out.println("Same instance? " + (a == b));
    }
}

class DoubleCheckedSingleton {
    // volatile prevents reordering of instructions in: instance = new Singleton()
    // since it involves three steps: allocate memory, call constructor, assign reference
    private static volatile DoubleCheckedSingleton instance;

    // Private constructor prevents external instantiation
    private DoubleCheckedSingleton() {}

    // Global access point to get the Singleton instance
    public static DoubleCheckedSingleton getInstance() {

        // Fast path: first check without locking
        if (instance == null) {
            // Lock only when the instance might need to be created
            synchronized (DoubleCheckedSingleton.class) {
                // Second check inside the lock (prevents double creation)
                if (instance == null) {
                    instance = new DoubleCheckedSingleton();
                }
            }
        }

        // Return the shared instance (existing or newly created)
        return instance;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <mutex>
#include <atomic>

class DoubleCheckedSingleton {
private:
    // atomic prevents reordering of the three steps behind "new":
    // allocate memory, call constructor, assign pointer
    static std::atomic<DoubleCheckedSingleton*> instance;
    static std::mutex mtx;

    DoubleCheckedSingleton() {}

public:
    DoubleCheckedSingleton(const DoubleCheckedSingleton&) = delete;
    DoubleCheckedSingleton& operator=(const DoubleCheckedSingleton&) = delete;

    static DoubleCheckedSingleton* getInstance() {
        // Fast path: first check without locking
        DoubleCheckedSingleton* tmp = instance.load(std::memory_order_acquire);
        if (tmp == nullptr) {
            std::lock_guard<std::mutex> lock(mtx);
            tmp = instance.load(std::memory_order_relaxed);
            // Second check inside the lock (prevents double creation)
            if (tmp == nullptr) {
                tmp = new DoubleCheckedSingleton();
                instance.store(tmp, std::memory_order_release);
            }
        }
        return tmp;
    }
};

std::atomic<DoubleCheckedSingleton*> DoubleCheckedSingleton::instance{nullptr};
std::mutex DoubleCheckedSingleton::mtx;

int main() {
    DoubleCheckedSingleton* a = DoubleCheckedSingleton::getInstance();
    DoubleCheckedSingleton* b = DoubleCheckedSingleton::getInstance();

    std::cout << std::boolalpha << "Same instance? " << (a == b) << std::endl;
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"sync"
	"sync/atomic"
)

type DoubleCheckedSingleton struct {
	name string
}

var (
	instance *DoubleCheckedSingleton
	created  uint32
	mu       sync.Mutex
)

func GetInstance() *DoubleCheckedSingleton {
	if atomic.LoadUint32(&created) == 0 {
		mu.Lock()
		defer mu.Unlock()
		if created == 0 {
			instance = &DoubleCheckedSingleton{name: "double checked"}
			atomic.StoreUint32(&created, 1)
		}
	}
	return instance
}

func main() {
	a := GetInstance()
	b := GetInstance()

	fmt.Println("Same instance?", a == b)
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        DoubleCheckedSingleton a = DoubleCheckedSingleton.GetInstance();
        DoubleCheckedSingleton b = DoubleCheckedSingleton.GetInstance();

        Console.WriteLine("Same instance? " + (a == b ? "true" : "false"));
    }
}

class DoubleCheckedSingleton
{
    private static volatile DoubleCheckedSingleton instance;
    private static readonly object padlock = new object();

    private DoubleCheckedSingleton() { }

    public static DoubleCheckedSingleton GetInstance()
    {
        if (instance == null)
        {
            lock (padlock)
            {
                if (instance == null)
                {
                    instance = new DoubleCheckedSingleton();
                }
            }
        }

        return instance;
    }
}

```

- First check avoids locking when the instance already exists fast path for all subsequent calls.
- Second check inside the lock catches the edge case where multiple threads passed the first check simultaneously.
- The instance is only created when both checks confirm it does not exist yet.

**Good Performance.** Once the instance exists, threads hit the first check, see it is not null, and return immediately no locking, no waiting, no overhead.

#### 4. Eager Initialization

In eager initialization, the Singleton instance is created as soon as the class is loaded before any thread can access it. That makes it inherently thread-safe without any explicit locks, because initialization happens exactly once during class loading.

This approach works well when your application always uses the Singleton, or when the cost of creating it is minimal.

**javascript**

```javascript
class EagerSingleton {
    // Instance created immediately at class load time
    private static final EagerSingleton instance = new EagerSingleton();

    // Private constructor prevents creating objects from outside the class
    private EagerSingleton() {}

    // Global access point to get the Singleton instance
    public static EagerSingleton getInstance() {
        // Return the already-created shared instance
        return instance;
    }
}

```

**python**

```python
class EagerSingleton:
    _instance = None

    # Global access point to get the Singleton instance
    @staticmethod
    def get_instance():
        # Return the already-created shared instance
        return EagerSingleton._instance


# Instance created immediately at module import time
EagerSingleton._instance = EagerSingleton()


if __name__ == "__main__":
    a = EagerSingleton.get_instance()
    b = EagerSingleton.get_instance()

    print("Same instance? " + str(a is b).lower())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        EagerSingleton a = EagerSingleton.getInstance();
        EagerSingleton b = EagerSingleton.getInstance();

        System.out.println("Same instance? " + (a == b));
    }
}

class EagerSingleton {
    // Instance created immediately at class load time
    private static final EagerSingleton instance = new EagerSingleton();

    // Private constructor prevents creating objects from outside the class
    private EagerSingleton() {}

    // Global access point to get the Singleton instance
    public static EagerSingleton getInstance() {
        // Return the already-created shared instance
        return instance;
    }
}

```

**cpp**

```cpp
#include <iostream>

class EagerSingleton {
private:
    static EagerSingleton instance;

    // Private constructor prevents creating objects from outside the class
    EagerSingleton() {}

public:
    EagerSingleton(const EagerSingleton&) = delete;
    EagerSingleton& operator=(const EagerSingleton&) = delete;

    // Global access point to get the Singleton instance
    static EagerSingleton& getInstance() {
        // Return the already-created shared instance
        return instance;
    }
};

// Instance created immediately during static initialization
EagerSingleton EagerSingleton::instance;

int main() {
    EagerSingleton& a = EagerSingleton::getInstance();
    EagerSingleton& b = EagerSingleton::getInstance();

    std::cout << std::boolalpha << "Same instance? " << (&a == &b) << std::endl;
    return 0;
}
```

**go**

```go
package main

import "fmt"

type EagerSingleton struct {
	name string
}

var instance = &EagerSingleton{name: "eager"}

func GetInstance() *EagerSingleton {
	return instance
}

func main() {
	a := GetInstance()
	b := GetInstance()

	fmt.Println("Same instance?", a == b)
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        EagerSingleton a = EagerSingleton.GetInstance();
        EagerSingleton b = EagerSingleton.GetInstance();

        Console.WriteLine("Same instance? " + (a == b ? "true" : "false"));
    }
}

class EagerSingleton
{
    private static readonly EagerSingleton instance = new EagerSingleton();

    private EagerSingleton() { }

    public static EagerSingleton GetInstance()
    {
        return instance;
    }
}

```

![image.png](../images/singleton/1778245774165-d0b3ad37.png)

A`static final`field stores the single shared instance. The instance is created when the class is loaded, not when it is first requested. No synchronization or locks are required because the JVM guarantees that static fields are initialized only once in a thread-safe manner.

![BE0AE421-691D-4ECD-A870-087FFBC0D516_1_201_a.jpeg](../images/singleton/1778245774329-51e38728.jpg)

If the Singleton is lightweight and always needed eager initialization is the simplest and cleanest choice. If it is expensive to create or might never be used lazy initialization is the better option.

---

## Singleton Implementations

**Approach 1: **Bill Pugh / Initialization-on-Demand Holder

This approach uses a static inner class to defer instance creation until `getInstance()` is first called. The JVM guarantees that inner classes are not loaded until they are referenced giving us lazy initialization without any synchronization.

**javascript**

```javascript
public class BillPughSingleton {
    private BillPughSingleton() { }

    // Inner class is not loaded until getInstance() is called
    private static class Holder {
        private static final BillPughSingleton INSTANCE = new BillPughSingleton();
    }

    public static BillPughSingleton getInstance() {
        return Holder.INSTANCE;
    }
}
```

**python**

```python
class BillPughSingleton:
    _instance = None

    class _Holder:
        # Holder is only populated the first time get_instance() runs,
        # mirroring the JVM's lazy class-loading trick.
        instance = None

    @classmethod
    def get_instance(cls):
        if cls._Holder.instance is None:
            cls._Holder.instance = cls()
        return cls._Holder.instance


if __name__ == "__main__":
    a = BillPughSingleton.get_instance()
    b = BillPughSingleton.get_instance()

    print("Same instance? " + str(a is b).lower())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        BillPughSingleton a = BillPughSingleton.getInstance();
        BillPughSingleton b = BillPughSingleton.getInstance();

        System.out.println("Same instance? " + (a == b));
    }
}

class BillPughSingleton {
    private BillPughSingleton() { }

    // Inner class is not loaded until getInstance() is called
    private static class Holder {
        private static final BillPughSingleton INSTANCE = new BillPughSingleton();
    }

    public static BillPughSingleton getInstance() {
        return Holder.INSTANCE;
    }
}

```

**cpp**

```cpp
#include <iostream>

class BillPughSingleton {
private:
    BillPughSingleton() {}

public:
    BillPughSingleton(const BillPughSingleton&) = delete;
    BillPughSingleton& operator=(const BillPughSingleton&) = delete;

    // A function-local static is initialized on first call only, and the
    // C++11 standard guarantees that initialization is thread-safe -
    // the C++ equivalent of Java's lazy static holder class.
    static BillPughSingleton& getInstance() {
        static BillPughSingleton instance;
        return instance;
    }
};

int main() {
    BillPughSingleton& a = BillPughSingleton::getInstance();
    BillPughSingleton& b = BillPughSingleton::getInstance();

    std::cout << std::boolalpha << "Same instance? " << (&a == &b) << std::endl;
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type BillPughSingleton struct {
	name string
}

var (
	instance *BillPughSingleton
	once     sync.Once
)

func GetInstance() *BillPughSingleton {
	once.Do(func() {
		instance = &BillPughSingleton{name: "holder"}
	})
	return instance
}

func main() {
	a := GetInstance()
	b := GetInstance()

	fmt.Println("Same instance?", a == b)
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        BillPughSingleton a = BillPughSingleton.GetInstance();
        BillPughSingleton b = BillPughSingleton.GetInstance();

        Console.WriteLine("Same instance? " + (a == b ? "true" : "false"));
    }
}

class BillPughSingleton
{
    private BillPughSingleton() { }

    private static class Holder
    {
        internal static readonly BillPughSingleton INSTANCE = new BillPughSingleton();

        static Holder() { }
    }

    public static BillPughSingleton GetInstance()
    {
        return Holder.INSTANCE;
    }
}

```

`Holder` is not loaded when `BillPughSingleton` is loaded. It is only loaded when `getInstance()` is called for the first time triggering the initialization of `INSTANCE`. Class initialization in Java is guaranteed thread-safe by the JLS with no explicit synchronization needed.

The Bill Pugh approach delivers a perfect balance of lazy initialization, thread safety, and performance without the complexity of double-checked locking.

---

**Approach 2: **Enum Singleton (Recommended)

This is the simplest and safest approach in Java. Joshua Bloch recommends it in *Effective Java* as the best way to implement a Singleton.

**javascript**

```javascript
enum EnumSingleton {
    INSTANCE;

    // Add any singleton logic here
    public void doSomething() {
        System.out.println("Singleton doing something.");
    }
}
```

**python**

```python
from enum import Enum


class EnumSingleton(Enum):
    INSTANCE = "instance"

    # Add any singleton logic here
    def do_something(self):
        print("Singleton doing something.")


if __name__ == "__main__":
    EnumSingleton.INSTANCE.do_something()

    print("Same instance? " + str(EnumSingleton.INSTANCE is EnumSingleton.INSTANCE).lower())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        EnumSingleton.INSTANCE.doSomething();

        System.out.println("Same instance? " + (EnumSingleton.INSTANCE == EnumSingleton.INSTANCE));
    }
}

enum EnumSingleton {
    INSTANCE;

    // Add any singleton logic here
    public void doSomething() {
        System.out.println("Singleton doing something.");
    }
}

```

**cpp**

```cpp
#include <iostream>

class EnumSingleton {
private:
    EnumSingleton() {}

public:
    EnumSingleton(const EnumSingleton&) = delete;
    EnumSingleton& operator=(const EnumSingleton&) = delete;

    // C++ has no enum-with-methods idiom like Java; a function-local static
    // instance is the closest safe, simple global access point.
    static EnumSingleton& instance() {
        static EnumSingleton INSTANCE;
        return INSTANCE;
    }

    void doSomething() {
        std::cout << "Singleton doing something." << std::endl;
    }
};

int main() {
    EnumSingleton::instance().doSomething();

    std::cout << std::boolalpha << "Same instance? "
              << (&EnumSingleton::instance() == &EnumSingleton::instance()) << std::endl;
    return 0;
}
```

**go**

```go
package main

import "fmt"

type EnumSingleton struct {
	name string
}

var Instance = &EnumSingleton{name: "INSTANCE"}

func (s *EnumSingleton) DoSomething() {
	fmt.Println("Singleton doing something.")
}

func main() {
	Instance.DoSomething()

	fmt.Println("Same instance?", Instance == Instance)
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        EnumSingleton.INSTANCE.DoSomething();

        Console.WriteLine("Same instance? " + (EnumSingleton.INSTANCE == EnumSingleton.INSTANCE ? "true" : "false"));
    }
}

sealed class EnumSingleton
{
    public static readonly EnumSingleton INSTANCE = new EnumSingleton();

    private EnumSingleton() { }

    public void DoSomething()
    {
        Console.WriteLine("Singleton doing something.");
    }
}

```

The JVM provides four guarantees no other approach can match:

- **Thread-safe initialization** enum constants are initialized exactly once at class load time.
- **Serialization safety** deserializing always returns the same instance, never a duplicate.
- **Reflection safety** the JVM blocks creating enum instances via reflection entirely.
- **Single instance guaranteed** enforced at the JVM level, not by your own code.

The only limitation enums cannot extend other classes. If your Singleton needs a base class, this approach won't work.

---

**Approach 3: Static Block Initialization**

Similar to eager initialization but uses a static initializer block. The key advantage is the ability to handle exceptions during instance creation gracefully.

**javascript**

```javascript
class StaticBlockSingleton {
    private static StaticBlockSingleton instance;

    private StaticBlockSingleton() {}

    // Static block for initialization
    static {
        try {
            instance = new StaticBlockSingleton();
        } catch (Exception e) {
            throw new RuntimeException("Exception occurred in creating singleton instance");
        }
    }

    public static StaticBlockSingleton getInstance() {
        return instance;
    }
}
```

**python**

```python
class StaticBlockSingleton:
    _instance = None

    @staticmethod
    def get_instance():
        return StaticBlockSingleton._instance


# Module-level initializer, the Python equivalent of Java's static block.
# It runs once, the first time this module is imported.
try:
    StaticBlockSingleton._instance = StaticBlockSingleton()
except Exception as exc:
    raise RuntimeError("Exception occurred in creating singleton instance") from exc


if __name__ == "__main__":
    a = StaticBlockSingleton.get_instance()
    b = StaticBlockSingleton.get_instance()

    print("Same instance? " + str(a is b).lower())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        StaticBlockSingleton a = StaticBlockSingleton.getInstance();
        StaticBlockSingleton b = StaticBlockSingleton.getInstance();

        System.out.println("Same instance? " + (a == b));
    }
}

class StaticBlockSingleton {
    private static StaticBlockSingleton instance;

    private StaticBlockSingleton() {}

    // Static block for initialization
    static {
        try {
            instance = new StaticBlockSingleton();
        } catch (Exception e) {
            throw new RuntimeException("Exception occurred in creating singleton instance");
        }
    }

    public static StaticBlockSingleton getInstance() {
        return instance;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>

class StaticBlockSingleton {
private:
    static StaticBlockSingleton* instance;

    StaticBlockSingleton() {}

public:
    StaticBlockSingleton(const StaticBlockSingleton&) = delete;
    StaticBlockSingleton& operator=(const StaticBlockSingleton&) = delete;

    static StaticBlockSingleton* getInstance() {
        return instance;
    }

    // Runs once, before main(), the C++ equivalent of Java's static block
    static void init() {
        try {
            instance = new StaticBlockSingleton();
        } catch (const std::exception&) {
            throw std::runtime_error("Exception occurred in creating singleton instance");
        }
    }
};

StaticBlockSingleton* StaticBlockSingleton::instance = nullptr;

namespace {
    struct StaticBlockSingletonInitializer {
        StaticBlockSingletonInitializer() { StaticBlockSingleton::init(); }
    } staticBlockSingletonInitializer;
}

int main() {
    StaticBlockSingleton* a = StaticBlockSingleton::getInstance();
    StaticBlockSingleton* b = StaticBlockSingleton::getInstance();

    std::cout << std::boolalpha << "Same instance? " << (a == b) << std::endl;
    return 0;
}
```

**go**

```go
package main

import "fmt"

type StaticBlockSingleton struct {
	name string
}

var instance *StaticBlockSingleton

func newStaticBlockSingleton() (*StaticBlockSingleton, error) {
	return &StaticBlockSingleton{name: "static block"}, nil
}

func init() {
	s, err := newStaticBlockSingleton()
	if err != nil {
		panic("Exception occurred in creating singleton instance")
	}
	instance = s
}

func GetInstance() *StaticBlockSingleton {
	return instance
}

func main() {
	a := GetInstance()
	b := GetInstance()

	fmt.Println("Same instance?", a == b)
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        StaticBlockSingleton a = StaticBlockSingleton.GetInstance();
        StaticBlockSingleton b = StaticBlockSingleton.GetInstance();

        Console.WriteLine("Same instance? " + (a == b ? "true" : "false"));
    }
}

class StaticBlockSingleton
{
    private static StaticBlockSingleton instance;

    private StaticBlockSingleton() { }

    static StaticBlockSingleton()
    {
        try
        {
            instance = new StaticBlockSingleton();
        }
        catch (Exception e)
        {
            throw new Exception("Exception occurred in creating singleton instance", e);
        }
    }

    public static StaticBlockSingleton GetInstance()
    {
        return instance;
    }
}

```

- The static block executes once when the class is loaded by the JVM.
- If an exception occurs during creation it is caught and wrapped cleanly in a `RuntimeException`.
- Thread-safe but not lazy-loaded.

Use this when the constructor might throw checked exceptions and you want to handle them gracefully during class loading rather than letting them propagate as unhandled errors. Thread-safe but not lazy-loaded which might be a drawback if initialization is resource-intensive or the Singleton is never actually used.

---

## 5. Practical Example: Application Logger

Imagine you are building an application where multiple components HTTP handlers, database layer, background jobs all need to log messages to the same output file.

You want one shared logger so that all log messages appear in order, in one place, without duplicate writes or conflicting file handles.

**javascript**

```javascript
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

enum Logger {
    INSTANCE;

    private static final DateTimeFormatter formatter =
        DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    public void log(String level, String message) {
        String timestamp = LocalDateTime.now().format(formatter);
        System.out.println("[" + timestamp + "] [" + level + "] " + message);
    }

    public void info(String message) {
        log("INFO", message);
    }

    public void warn(String message) {
        log("WARN", message);
    }

    public void error(String message) {
        log("ERROR", message);
    }
}

// --- Main ---
public class Main {
    public static void main(String[] args) {
        // Both references point to the same Logger instance
        Logger logger1 = Logger.INSTANCE;
        Logger logger2 = Logger.INSTANCE;

        System.out.println("Same instance? " + (logger1 == logger2)); // true

        // Different components logging through the same instance
        logger1.info("User:42 logged in successfully");
        logger2.warn("Payment retry attempt for Order:99");
        logger1.error("Database connection timeout");
        logger2.info("Background job completed");
    }
}
```

**python**

```python
from datetime import datetime
from enum import Enum


DEMO_TIME = datetime(2024, 1, 15, 10, 23, 1)


class Logger(Enum):
    INSTANCE = "instance"

    def log(self, level, message):
        timestamp = DEMO_TIME.strftime("%Y-%m-%d %H:%M:%S")
        tag = f"[{level}]"
        print(f"[{timestamp}] {tag:<7} {message}")

    def info(self, message):
        self.log("INFO", message)

    def warn(self, message):
        self.log("WARN", message)

    def error(self, message):
        self.log("ERROR", message)


if __name__ == "__main__":
    # Both references point to the same Logger instance
    logger1 = Logger.INSTANCE
    logger2 = Logger.INSTANCE

    print("Same instance? " + str(logger1 is logger2).lower())  # true

    # Different components logging through the same instance
    logger1.info("User:42 logged in successfully")
    logger2.warn("Payment retry attempt for Order:99")
    logger1.error("Database connection timeout")
    logger2.info("Background job completed")

```

**java**

```java
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class Main {
    public static void main(String[] args) {
        // Both references point to the same Logger instance
        Logger logger1 = Logger.INSTANCE;
        Logger logger2 = Logger.INSTANCE;

        System.out.println("Same instance? " + (logger1 == logger2)); // true

        // Different components logging through the same instance
        logger1.info("User:42 logged in successfully");
        logger2.warn("Payment retry attempt for Order:99");
        logger1.error("Database connection timeout");
        logger2.info("Background job completed");
    }
}

enum Logger {
    INSTANCE;

    private static final DateTimeFormatter formatter =
        DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private static final LocalDateTime DEMO_TIME = LocalDateTime.of(2024, 1, 15, 10, 23, 1);

    public void log(String level, String message) {
        String timestamp = DEMO_TIME.format(formatter);
        System.out.println(String.format("[%s] %-7s %s", timestamp, "[" + level + "]", message));
    }

    public void info(String message) {
        log("INFO", message);
    }

    public void warn(String message) {
        log("WARN", message);
    }

    public void error(String message) {
        log("ERROR", message);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <ctime>
#include <sstream>
#include <iomanip>

class Logger {
private:
    Logger() {}

    static std::string timestamp() {
        std::tm tm = {};
        tm.tm_year = 2024 - 1900;
        tm.tm_mon = 0;
        tm.tm_mday = 15;
        tm.tm_hour = 10;
        tm.tm_min = 23;
        tm.tm_sec = 1;
        std::ostringstream oss;
        oss << std::put_time(&tm, "%Y-%m-%d %H:%M:%S");
        return oss.str();
    }

public:
    Logger(const Logger&) = delete;
    Logger& operator=(const Logger&) = delete;

    static Logger& instance() {
        static Logger INSTANCE;
        return INSTANCE;
    }

    void log(const std::string& level, const std::string& message) {
        std::ostringstream line;
        line << "[" << timestamp() << "] " << std::left << std::setw(7) << ("[" + level + "]") << " " << message;
        std::cout << line.str() << std::endl;
    }

    void info(const std::string& message) { log("INFO", message); }
    void warn(const std::string& message) { log("WARN", message); }
    void error(const std::string& message) { log("ERROR", message); }
};

int main() {
    // Both references point to the same Logger instance
    Logger& logger1 = Logger::instance();
    Logger& logger2 = Logger::instance();

    std::cout << std::boolalpha << "Same instance? " << (&logger1 == &logger2) << std::endl;

    // Different components logging through the same instance
    logger1.info("User:42 logged in successfully");
    logger2.warn("Payment retry attempt for Order:99");
    logger1.error("Database connection timeout");
    logger2.info("Background job completed");
    return 0;
}

```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type Logger struct {
	layout string
}

var Instance = &Logger{layout: "2006-01-02 15:04:05"}

var demoTime = time.Date(2024, time.January, 15, 10, 23, 1, 0, time.UTC)

func (l *Logger) Log(level, message string) {
	timestamp := demoTime.Format(l.layout)
	fmt.Printf("[%s] %-7s %s\n", timestamp, "["+level+"]", message)
}

func (l *Logger) Info(message string) {
	l.Log("INFO", message)
}

func (l *Logger) Warn(message string) {
	l.Log("WARN", message)
}

func (l *Logger) Error(message string) {
	l.Log("ERROR", message)
}

func main() {
	logger1 := Instance
	logger2 := Instance

	fmt.Println("Same instance?", logger1 == logger2)

	logger1.Info("User:42 logged in successfully")
	logger2.Warn("Payment retry attempt for Order:99")
	logger1.Error("Database connection timeout")
	logger2.Info("Background job completed")
}

```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        Logger logger1 = Logger.INSTANCE;
        Logger logger2 = Logger.INSTANCE;

        Console.WriteLine("Same instance? " + (logger1 == logger2 ? "true" : "false"));

        logger1.Info("User:42 logged in successfully");
        logger2.Warn("Payment retry attempt for Order:99");
        logger1.Error("Database connection timeout");
        logger2.Info("Background job completed");
    }
}

sealed class Logger
{
    public static readonly Logger INSTANCE = new Logger();

    private const string Format = "yyyy-MM-dd HH:mm:ss";

    private static readonly DateTime DemoTime = new DateTime(2024, 1, 15, 10, 23, 1);

    private Logger() { }

    public void Log(string level, string message)
    {
        string timestamp = DemoTime.ToString(Format, CultureInfo.InvariantCulture);
        Console.WriteLine(string.Format("[{0}] {1,-7} {2}", timestamp, "[" + level + "]", message));
    }

    public void Info(string message)
    {
        Log("INFO", message);
    }

    public void Warn(string message)
    {
        Log("WARN", message);
    }

    public void Error(string message)
    {
        Log("ERROR", message);
    }
}

```

**javascript**

```javascript
Same instance? true
[2024-01-15 10:23:01] [INFO]  User:42 logged in successfully
[2024-01-15 10:23:01] [WARN]  Payment retry attempt for Order:99
[2024-01-15 10:23:01] [ERROR] Database connection timeout
[2024-01-15 10:23:01] [INFO]  Background job completed
```

**Benefits Achieved:**

- One shared logger no duplicate file handles or conflicting writes  

- Every component's log message appears in the same ordered output  

- Timestamp formatting handled in one place consistently  

- Thread-safe by design using Enum Singleton  

- No need to pass logger references through constructors or parameters

## 6. Pros and Cons of Singleton Pattern

![6110BAA2-287A-452B-868D-875FB7E1A983_1_201_a.jpeg](../images/singleton/1778245774491-1093360a.jpg)

Use Singleton judiciously. When loose coupling and testability matter and they usually do consider dependency injection as a cleaner alternative.
