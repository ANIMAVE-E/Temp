# RAII and Exception Safety

*C++ › Exception Handling*

Source: https://algorithmxlr8.io/languages/cpp/module-21-exception-handling/cpp-raii-and-exception-safety

A function that opens a file or allocates memory or locks a mutex has to release that resource no matter how the function ends. That includes the ordinary case where it runs to completion but also the case where an exception cuts it short partway through.

Manually placing cleanup code right before every return statement and inside every catch block gets unreliable fast especially once a function has more than one resource open at a time. RAII solves this by tying a resource's lifetime directly to an object's lifetime instead of to a specific line of code.

---

## 1. What This Topic Means By RAII

RAII stands for Resource Acquisition Is Initialization. The idea is to acquire a resource inside a constructor and release it inside the matching destructor. C++ guarantees a destructor runs whenever an object goes out of scope whether that happens through a normal exit or through an exception. So the resource is guaranteed to be released no matter how that scope ends.

---

## 2. A Minimal RAII Wrapper

A tiny class that wraps a raw resource and manages it entirely through its constructor and destructor is the clearest way to see the pattern.

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
class FileHandle {
public:
    explicit FileHandle(const std::string& path) {
        file = std::fopen(path.c_str(), "r");
        if (!file) {
            throw std::runtime_error("could not open file: " + path);
        }
    }
    ~FileHandle() {
        if (file) std::fclose(file);
    }
    FILE* file;
};

void readSomething(const std::string& path) {
    FileHandle handle(path); // acquired here
    throw std::runtime_error("something went wrong while reading");
    // handle's destructor still runs during unwinding, file still gets closed
}

int main() {
    try {
        readSomething("data.txt");
    } catch (const std::exception& e) {
        std::cout << "Caught: " << e.what() << std::endl;
    }
    return 0;
}
```

The file gets closed the moment handle goes out of scope regardless of whether that happens through a normal return or through the exception shown here. No cleanup code had to be written at the point of the throw at all.

---

## 3. What The Non RAII Version Looks Like

Without RAII a function has to remember to release every resource on every possible exit path including every catch block that might run.

```cpp
void readSomethingRisky(const std::string& path) {
    FILE* file = std::fopen(path.c_str(), "r");
    if (!file) throw std::runtime_error("could not open file");

    try {
        throw std::runtime_error("something went wrong while reading");
    } catch (...) {
        std::fclose(file); // must remember this here
        throw; // rethrow after cleanup
    }
    std::fclose(file); // and also remember it here for the normal path
}
```

> **Two places to get right instead of one**
>
> Every additional exit path in a function without RAII is one more place cleanup logic has to be duplicated and one more place it can be forgotten. RAII collapses all of those places down to a single destructor.

---

## 4. Smart Pointers Are RAII For Memory

std::unique_ptr and std::shared_ptr from earlier in this course are themselves RAII wrappers. Their entire job is acquiring a heap allocation in their constructor and releasing it in their destructor.

```cpp
#include <iostream>
#include <memory>
#include <stdexcept>
void useResource() {
    auto data = std::make_unique<int[]>(1000);
    data[0] = 42;
    throw std::runtime_error("interrupted");
    // data's destructor still runs, the array is still freed, no leak
}

int main() {
    try {
        useResource();
    } catch (const std::exception& e) {
        std::cout << "Caught: " << e.what() << std::endl;
    }
    return 0;
}
```

---

## 5. Mutex Locking Is RAII Too

std::lock_guard from the concurrency parts of C++ applies the exact same pattern to a mutex. It locks the mutex in its constructor and unlocks it in its destructor which means a mutex can never stay locked forever just because an exception was thrown while it was held.

```cpp
#include <iostream>
#include <mutex>
#include <stdexcept>
std::mutex m;

void updateSharedState(bool shouldFail) {
    std::lock_guard<std::mutex> lock(m); // locked here
    if (shouldFail) {
        throw std::runtime_error("update failed");
    }
    // lock released automatically here too, on either path
}

int main() {
    try {
        updateSharedState(true);
    } catch (const std::exception& e) {
        std::cout << "Caught: " << e.what() << std::endl;
    }
    updateSharedState(false); // mutex was correctly released, this does not deadlock
    return 0;
}
```

> **A manual lock and unlock would be dangerous here**
>
> Calling m.lock() and m.unlock() directly would leave the mutex locked forever if the exception happened between those two calls. Every future attempt to lock it would then block forever.

---

## 6. Exception Safety Guarantees

Exception safety describes what a piece of code promises about its own state after an exception passes through it. There are four commonly recognized levels and knowing which one a function offers tells a caller exactly how much they can trust that function's state after catching an error from it.

| Guarantee | What It Promises |
|---|---|
| No throw guarantee | The operation never throws at all, it is guaranteed to succeed |
| Strong guarantee | If an exception is thrown the operation has no visible effect at all, as if it was never called |
| Basic guarantee | If an exception is thrown no resources leak and the program stays in a valid but possibly changed state |
| No guarantee | Nothing is promised, the state after an exception is unspecified |

---

## 7. The No Throw Guarantee In Practice

Destructors and swap functions and move constructors are the classic places the no throw guarantee matters most. Marking them noexcept lets both the compiler and other library code rely on that promise.

```cpp
#include <iostream>
#include <utility>
class Buffer {
public:
    Buffer(size_t n) : size(n), data(new int[n]) {}
    ~Buffer() { delete[] data; }

    Buffer(Buffer&& other) noexcept : size(other.size), data(other.data) {
        other.data = nullptr;
        other.size = 0;
    }

    size_t size;
    int* data;
};

int main() {
    Buffer a(100);
    Buffer b(std::move(a)); // move constructor promises never to throw
    std::cout << b.size << std::endl;
    return 0;
}
```

> **Why this matters to containers**
>
> std::vector only uses a type's move constructor during reallocation if that move constructor is marked noexcept. Otherwise it falls back to the slower copy constructor so it can still offer the strong guarantee if the move were to fail partway through.

---

## 8. The Strong Guarantee In Practice

The copy and swap idiom is the standard way to give an operation the strong guarantee. Build the new state completely in a temporary first. Only after that succeeds does the code swap it into place using an operation that cannot fail.

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <utility>
class Inventory {
public:
    Inventory(std::vector<std::string> initial) : items(std::move(initial)) {}

    Inventory& operator=(Inventory other) { // takes a copy, built entirely before we touch *this
        swap(*this, other); // noexcept, cannot fail partway through
        return *this;
    }

    friend void swap(Inventory& a, Inventory& b) noexcept {
        std::swap(a.items, b.items);
    }

    std::vector<std::string> items;
};

int main() {
    Inventory a({"sword", "shield"});
    Inventory b({"potion"});
    a = b; // if building the copy of b had thrown, a would be untouched
    std::cout << a.items.size() << std::endl;
    return 0;
}
```

If constructing the parameter copy inside operator= throws then that failure happens before swap ever runs. The object being assigned to is left completely unchanged which is exactly what the strong guarantee promises.

---

## 9. The Basic Guarantee In Practice

The basic guarantee is weaker but still valuable. It only promises no leaks and no broken invariants rather than that the object stays unchanged.

```cpp
#include <iostream>
#include <vector>
class Queue {
public:
    void addBatch(const std::vector<int>& values) {
        for (int v : values) {
            data.push_back(v); // if one push_back throws, earlier ones already happened
        }
    }
    std::vector<int> data;
};

int main() {
    Queue q;
    std::cout << q.data.size() << std::endl;
    return 0;
}
```

> **Partially applied but still valid**
>
> If addBatch throws partway through then some values were added and some were not. The Queue object itself is still perfectly valid and safe to keep using or destroy. That partial completion is acceptable under the basic guarantee even though it would not satisfy the strong guarantee.

---

## 10. Why Destructors Must Never Throw

If a destructor throws while it is already running as part of stack unwinding from another exception the program calls std::terminate immediately with no further chance to recover. This is why every destructor including custom RAII wrappers should treat any error during cleanup as something to log or ignore rather than throw.

```cpp
class RiskyCleanup {
public:
    ~RiskyCleanup() {
        try {
            releaseResource(); // might internally throw
        } catch (...) {
            // swallow it here, never let it escape a destructor
        }
    }
    void releaseResource() { /* ... */ }
};
```

> **Destructors are implicitly noexcept**
>
> Since C++11 a destructor is treated as noexcept by default unless explicitly declared otherwise. An exception that tries to escape one triggers std::terminate rather than propagating normally.

---

## 11. Destruction Order With Multiple RAII Objects

When a scope has several RAII objects they are destroyed in the reverse order they were constructed. This matters when one resource depends on another such as a log file that a database connection writes shutdown messages to.

```cpp
#include <iostream>
class Logger {
public:
    Logger() { std::cout << "Logger opened" << std::endl; }
    ~Logger() { std::cout << "Logger closed" << std::endl; }
};

class Database {
public:
    Database() { std::cout << "Database connected" << std::endl; }
    ~Database() { std::cout << "Database disconnected, wrote to logger" << std::endl; }
};

int main() {
    Logger logger;     // constructed first
    Database db;       // constructed second, can safely use logger while shutting down
    return 0;
    // db destroyed first, then logger, exactly reverse of construction order
}
```

![RAII cleanup path with and without an exception](images/cpp-raii-and-exception-safety/1789195048475-677991682.png)

*How a destructor runs whether a scope exits normally or through stack unwinding after an exception*

---

## 12. Prefer Standard RAII Types Over Hand Rolled Ones

Writing a custom wrapper class like FileHandle earlier in this topic is a fine way to learn the pattern but real code should reach for std::unique_ptr with a custom deleter or std::lock_guard or std::fstream and similar standard RAII types whenever one already exists for the resource in question.

```cpp
#include <iostream>
#include <algorithm>
#include <memory>
int main() {
    // preferred over a hand written FileHandle class shown earlier
    std::unique_ptr<FILE, decltype(&std::fclose)> file(
        std::fopen("data.txt", "r"), &std::fclose);
    if (file) {
        std::cout << "File opened successfully" << std::endl;
    }
    return 0;
}
```

> **Less code to get wrong**
>
> A hand written RAII class has to get its copy constructor and move constructor and destructor all correct. Reusing std::unique_ptr with a custom deleter reuses code that has already been carefully written and tested.

---

## 13. A Realistic Worked Example Combining Several RAII Pieces

A function that opens a connection and locks a mutex to update shared state and allocates a buffer all at once shows how naturally RAII pieces stack on top of each other without any manual cleanup code anywhere in the function body.

```cpp
#include <iostream>
#include <mutex>
#include <memory>
#include <stdexcept>
std::mutex sharedMutex;

class Connection {
public:
    Connection() { std::cout << "Connection opened" << std::endl; }
    ~Connection() { std::cout << "Connection closed" << std::endl; }
};

void processRequest(bool shouldFail) {
    Connection conn;
    std::lock_guard<std::mutex> lock(sharedMutex);
    auto buffer = std::make_unique<char[]>(1024);

    if (shouldFail) {
        throw std::runtime_error("request processing failed");
    }
    std::cout << "Request processed" << std::endl;
}

int main() {
    try {
        processRequest(true);
    } catch (const std::exception& e) {
        std::cout << "Caught: " << e.what() << std::endl;
    }
    return 0;
}
```

All three resources here the connection the mutex lock and the buffer clean themselves up correctly even though the function throws partway through. They are destroyed in reverse order of construction with zero explicit cleanup code written anywhere in processRequest.

---

## 14. A Generic Scope Guard Built On RAII

Not every cleanup action fits neatly into an existing RAII type. A small generic scope guard class runs any lambda when it goes out of scope which brings the same guarantee to arbitrary cleanup code.

```cpp
#include <iostream>
#include <functional>
#include <stdexcept>
#include <utility>
class ScopeGuard {
public:
    explicit ScopeGuard(std::function<void()> onExit) : action(std::move(onExit)) {}
    ~ScopeGuard() { action(); }
    std::function<void()> action;
};

int main() {
    std::cout << "Step started" << std::endl;
    ScopeGuard guard([]() { std::cout << "Cleanup ran" << std::endl; });

    try {
        throw std::runtime_error("failed midway");
    } catch (const std::exception& e) {
        std::cout << "Caught: " << e.what() << std::endl;
    }
    return 0;
    // guard's destructor already ran before this point during the earlier stack activity
}
```

> **Useful for one off cleanup**
>
> A ScopeGuard is handy for cleanup actions that only happen once in a codebase and do not justify writing a dedicated RAII class of their own.

---

## 15. RAII And The Rule Of Zero

A class built entirely out of members that already manage themselves such as std::string and std::vector and std::unique_ptr often needs no custom destructor or copy constructor or move constructor at all. The compiler generated versions call each member's own destructor automatically which is RAII working one level up.

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <utility>
class Report {
public:
    Report(std::string t, std::vector<int> data) : title(std::move(t)), values(std::move(data)) {}
    // no destructor written, none needed
    std::string title;
    std::vector<int> values;
};

int main() {
    Report r("Sales", {10, 20, 30});
    std::cout << r.title << " has " << r.values.size() << " entries" << std::endl;
    return 0;
}
```

> **Prefer this over the rule of five when possible**
>
> A class following the rule of zero has far less code that could get exception safety wrong since it relies entirely on members whose own RAII behavior has already been written and tested.

---

## 16. A Checklist For Reviewing Exception Safety

A short set of questions applied while reviewing a function or class tends to catch most exception safety problems before they reach production.

- Does every acquired resource have a matching RAII type responsible for releasing it
- Could any destructor in this code throw under any circumstance
- If this operation is interrupted partway through what state is left behind
- Does an assignment operator or similar mutating operation need the strong guarantee to be safe
- Are move constructors marked noexcept wherever that is actually true

---

## 17. RAII Does Not Replace All Error Handling

RAII guarantees cleanup happens. It says nothing about whether the operation that failed should be retried or reported to a user or logged somewhere. RAII and exception handling work together rather than one replacing the need for the other.

> **Two separate jobs**
>
> RAII answers the question of what happens to resources when something goes wrong. try catch and custom exception types answer the question of what the program should actually do about the failure itself.

---

## 18. Common Mistakes

- Managing a resource with plain new and delete instead of wrapping it in an RAII type
- Letting an exception escape from a destructor which can call std::terminate during unwinding
- Calling mutex.lock() and mutex.unlock() manually instead of using std::lock_guard or std::unique_lock
- Assuming the basic guarantee is enough everywhere when an operation like an assignment operator often needs the strong guarantee to be safe to use
- Forgetting that std::vector needs a noexcept move constructor to use it during reallocation instead of falling back to copying
- Writing a custom RAII class without correctly handling its copy constructor which can lead to a resource being released twice
- Choosing the strong guarantee for a hot path where the basic guarantee would have been fast enough and simpler to implement

> **Match the guarantee to the situation**
>
> The strong guarantee is valuable but it usually costs an extra copy compared to the basic guarantee. Reserve it for operations where callers genuinely need to trust that a failed attempt left nothing changed.

Taken together RAII and a clear exception safety guarantee for every public function are what let a large C++ codebase stay reliable even as error paths through it grow more complicated over time.

---

## 19. Key Takeaways

- RAII ties a resource's lifetime to an object's lifetime by acquiring in the constructor and releasing in the destructor
- A destructor runs during stack unwinding just as reliably as it does on a normal return
- std::unique_ptr and std::shared_ptr and std::lock_guard and std::fstream are all standard RAII types
- The four exception safety levels are no throw and strong and basic and no guarantee
- The copy and swap idiom is the standard technique for giving an operation the strong guarantee
- A destructor must never let an exception escape since that can trigger std::terminate during unwinding
- Multiple RAII objects in the same scope are destroyed in reverse order of construction
- Prefer existing standard RAII types over a hand written wrapper whenever one already covers the resource
- A noexcept move constructor lets std::vector use moving instead of copying during reallocation
- A class made entirely of self managing members often needs no custom destructor at all under the rule of zero
