# Creating Threads

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/cpp-creating-threads

*Picture a C plus plus program that spins up a background thread to process a large file while the main thread continues handling user input. Everything compiles cleanly and the program appears to run correctly during testing. Then one day in production the program crashes instantly the moment that background thread's function returns with no exception and no helpful message beyond a cryptic call to something named terminate. The missing piece turns out to be a single method call the original author forgot entirely. This topic covers exactly how threads are created in C plus plus through the standard library's thread class and exactly which small details like this one are easy to overlook and expensive to get wrong.*

---

## 1. The Standard Thread Class

C plus plus eleven introduced std thread as the standard cross platform way to create a thread directly in the language itself rather than relying on platform specific application programming interfaces.

Before this standard library addition every codebase had to reach for a platform specific threading library such as pthreads on Linux or the native Windows threading calls which made portable multi threaded code far harder to write.

![A callable object being passed into a std thread constructor which immediately begins running that callable on a brand new thread](../images/cpp-creating-threads/1788699045319-701609485.png)

**cpp**

```cpp
#include <thread>

void downloadFile(std::string url) {
    std::cout << "downloading " << url << std::endl;
}

std::thread t(downloadFile, "https://example.com/file");
```

*Constructing a std thread with a function and its arguments which starts running immediately rather than waiting for a separate start call*

---

## 2. Threads Start Immediately

Unlike the Thread classes covered in the Java and Python sections a std thread begins executing the moment it is constructed. There is no separate start method to call afterward.

This detail matters because any setup that needs to happen before the thread's work begins must happen before the thread object is actually constructed rather than in a separate step afterward.

---

## 3. Passing A Lambda Instead Of A Named Function

Just like the modern lambda style covered in the Java section a std thread can be constructed directly from a lambda expression which avoids needing a separately named function for simple cases.

**cpp**

```cpp
std::thread t([]() {
    std::cout << "hello from a thread" << std::endl;
});
```

*A lambda expression standing in for a named function when constructing a std thread*

---

## 4. Passing Arguments By Value

Arguments supplied after the callable in the std thread constructor are copied by value into the new thread by default which means the new thread gets its own independent copy rather than sharing the original variable.

![A local variable in the main thread being copied by value into the new thread by default versus being explicitly wrapped to share the original variable instead](../images/cpp-creating-threads/1788699047502-850616859.png)

---

## 5. Passing Arguments By Reference

Sharing the original variable instead of a copy requires explicitly wrapping it with std ref since the constructor's variadic argument forwarding otherwise always copies by value even for arguments that look like references in the target function signature.

**cpp**

```cpp
void increment(int& counter) { counter++; }

int value = 0;
std::thread t(increment, std::ref(value));
t.join();
std::cout << value << std::endl; // prints 1
```

*Std ref explicitly requesting that the original variable be shared rather than copied into the new thread*

---

## 6. Joinable And Join

A std thread object is considered joinable once it represents an actual running thread of execution. Calling join blocks the calling thread until that thread finishes exactly like the join methods covered throughout this course in other languages.

![A joinable std thread object either being joined so the caller blocks until it finishes or being detached so it runs independently and can never be joined afterward](../images/cpp-creating-threads/1788699046150-59537518.png)

**cpp**

```cpp
std::thread t(downloadFile, "https://example.com/file");
t.join();
std::cout << "download finished" << std::endl;
```

*Blocking the calling thread until the download thread finishes before continuing*

---

## 7. Detach For Independent Execution

Calling detach instead lets the thread continue running completely independently of the std thread object that created it. Once detached that thread can never be joined and its object no longer represents it in any meaningful way.

**cpp**

```cpp
std::thread t(backgroundLogger);
t.detach();
```

*Letting a background logging thread run independently for the remaining lifetime of the program*

---

## 8. The Crash At The Center Of The Opening Scenario

If a std thread object is destroyed while it is still joinable meaning neither join nor detach was ever called the C plus plus standard library calls std terminate which crashes the entire program immediately.

![A std thread object going out of scope without join or detach having been called which triggers std terminate and crashes the entire program](../images/cpp-creating-threads/1788699046835-708518867.png)

**cpp**

```cpp
void run() {
    std::thread t(backgroundWork);
} // t goes out of scope here still joinable, calling std::terminate
```

*The exact bug from this topic's opening scenario where a forgotten join or detach crashes the program the instant the thread object leaves scope*

---

## 9. Why C Plus Plus Chose This Strict Behavior

This strict crash on destruction was a deliberate design choice specifically to make an easy mistake immediately obvious during testing rather than allowing a silently abandoned thread to linger unnoticed until it causes harder to diagnose problems later.

---

## 10. RAII Handles This Cleanly

Wrapping a std thread in a small RAII guard class that calls join automatically in its destructor is the standard way to guarantee this crash can never happen regardless of how a function actually exits. This exact idea gets its own dedicated deep dive in the very next topic.

---

## 11. Std Jthread A Safer Alternative

C plus plus twenty introduced std jthread which automatically joins in its own destructor removing the need to remember join or detach manually for ordinary everyday use.

![A std jthread automatically joining itself in its destructor the moment it goes out of scope rather than requiring an explicit join or detach call](../images/cpp-creating-threads/1788699048149-63301740.png)

**cpp**

```cpp
void run() {
    std::jthread t(backgroundWork);
} // automatically joined here, no crash
```

*The exact same scenario as the earlier crash example but safe by default since jthread joins automatically*

---

## 12. Cooperative Cancellation With Jthread

Std jthread also integrates with std stop_token which lets calling code request cooperative cancellation of a running thread's work in a standard way rather than every codebase inventing its own cancellation flag from scratch.

**cpp**

```cpp
std::jthread t([](std::stop_token token) {
    while (!token.stop_requested()) {
        doWork();
    }
});
```

*A jthread checking a standard stop token so it can be asked to stop cooperatively from outside code*

---

## 13. Getting A Thread's Identifier

Every std thread carries a unique identifier accessible through get_id which is useful for logging and debugging in exactly the same way thread identifiers are used throughout every other language covered in this course.

**cpp**

```cpp
std::cout << std::this_thread::get_id() << std::endl;
```

*Printing the current thread's own unique identifier from inside code running on that thread*

---

## 14. Sleeping A Thread

Std this_thread sleep_for pauses the calling thread for a given duration which is the standard portable way to introduce a deliberate delay without relying on any platform specific sleep function.

**cpp**

```cpp
std::this_thread::sleep_for(std::chrono::milliseconds(500));
```

*Pausing the current thread for half a second using the standard chrono duration types*

---

## 15. Querying Available Hardware Concurrency

Std thread hardware_concurrency returns an implementation defined estimate of how many threads can genuinely run in parallel on the current machine which is commonly used to decide a reasonable worker thread count.

![Querying the hardware concurrency estimate and using that number to decide how many worker threads a program should reasonably create](../images/cpp-creating-threads/1788699048720-7872676.png)

**cpp**

```cpp
unsigned int workers = std::thread::hardware_concurrency();
if (workers == 0) workers = 4; // fall back if the value is not available
```

*Sizing a worker pool based on the machine's own reported hardware concurrency with a sensible fallback*

---

## 16. Exceptions Thrown Inside A Thread

An exception that escapes a std thread's top level function without being caught calls std terminate and crashes the entire program rather than propagating back to whichever code created that thread.

**cpp**

```cpp
std::thread t([]() {
    try {
        riskyWork();
    } catch (const std::exception& e) {
        logFailure(e.what());
    }
});
t.join();
```

*Catching every exception inside the thread's own function since nothing outside can catch it once it escapes*

---

## 17. Moving A Thread Rather Than Copying

A std thread object cannot be copied at all since copying would leave two objects representing the same single underlying thread. It can only be moved which transfers ownership of that thread to a new object.

**cpp**

```cpp
std::thread t1(backgroundWork);
std::thread t2 = std::move(t1); // t1 no longer represents a thread
t2.join();
```

*Moving ownership of a running thread from one std thread object to another since copying is not allowed*

---

## 18. Storing Threads In A Container

Because threads support moving but not copying storing several of them requires a container compatible with move only types such as a std vector combined with emplace_back or std move.

**cpp**

```cpp
std::vector<std::thread> threads;
for (int i = 0; i < 4; i++) {
    threads.emplace_back(worker, i);
}
for (auto& t : threads) t.join();
```

*Storing several move only thread objects in a vector and joining each one afterward*

This exact pattern of launching a batch of workers into a vector and joining every one of them afterward shows up constantly in real C plus plus concurrency code and is worth committing to memory.

---

## 19. Why Emplace Back Rather Than Push Back

Emplace_back constructs the thread object directly inside the vector's own storage while push_back would require constructing a temporary thread object first and then moving it which is unnecessary extra ceremony for a move only type like std thread.

---

## 20. Comparing Std Thread To Java And Python Threads

Std thread maps directly onto a real operating system thread exactly like a Java platform thread and there is no equivalent to the Python global interpreter lock limiting parallel computation across std threads.

This means a purely CPU bound workload spread across several std threads genuinely can achieve true parallel speedup on a multi core machine without needing a separate process the way Python required in its own dedicated topic.

---

## 21. Thread Local Storage

The thread_local keyword gives every thread its own independent instance of a variable which mirrors the same idea covered as threading dot local in the Python section of this course.

**cpp**

```cpp
thread_local int callCount = 0;

void trackCall() {
    callCount++;
}
```

*Every thread that calls trackCall increments its own independent copy of callCount*

---

## 22. Std Async As A Higher Level Alternative

For simple cases that just need a result back from background work std async covered in full in a later topic of this section offers a higher level alternative to manually managing a std thread and a shared variable.

---

## 23. Naming A Thread On Supported Platforms

Std thread itself has no portable way to set a thread's name but many platforms expose a native handle through native_handle that platform specific application programming interfaces can use to assign a descriptive name for debugging.

**cpp**

```cpp
std::thread t(worker);
// platform specific naming through t.native_handle() where supported
```

*Reaching into the platform specific native handle since std thread offers no portable naming method itself*

---

## 24. Real World Example A Parallel File Processor

A tool that processes several independent files can launch one std thread per file storing each in a vector and joining every one of them once all the work has been dispatched.

---

## 25. Real World Example A Detached Background Logger

A long running application might detach a single logging thread at startup that flushes log entries periodically for the remaining lifetime of the process without ever needing to be joined explicitly.

---

## 26. Real World Example A Parallel Matrix Multiplication

Splitting a large matrix multiplication across a number of std threads matching hardware_concurrency is a classic demonstration of true multi core speedup that a Python program running plain threads could never achieve on its own.

---

## 27. Debugging A Terminate Crash In Practice

A crash reported simply as terminate called without an active exception almost always traces back to either a joinable thread destroyed without join or detach or an uncaught exception escaping a thread's function.

**cpp**

```cpp
// a debugger backtrace at the crash typically shows
// std::terminate -> std::thread::~thread -> your function
```

*The typical call stack shape that points directly back to a forgotten join or detach on a std thread object*

---

## 28. Common Mistakes Engineers Make

- Letting a joinable std thread object go out of scope without calling join or detach and crashing the program
- Assuming an argument passed to a thread's function is shared by reference without explicitly using std ref
- Trying to copy a std thread object instead of moving it and hitting a compile error
- Letting an exception escape a thread's top level function uncaught and crashing the entire program
- Detaching a thread that still holds references to local variables of a function that has already returned

---

## 29. A Short Checklist Before Shipping Threaded Code

1. Confirm every std thread object is either joined or detached before it goes out of scope
2. Confirm every exception that could be thrown inside a thread's function is caught inside that same function
3. Confirm any argument that should be shared by reference is explicitly wrapped with std ref
4. Prefer std jthread over plain std thread wherever the newer standard is available

---

## 30. Why Interviewers Test This

This topic checks whether a candidate understands the strict resource ownership rules C plus plus imposes on threads rather than assuming garbage collected language habits transfer directly.

A strong candidate can explain precisely why a forgotten join or detach crashes the program and can name jthread as the modern safer alternative.

This topic also reveals whether a candidate is current with the standard since jthread and stop tokens are relatively recent additions that many existing codebases have not yet fully adopted.

---

## 31. How To Explain This Cleanly In An Interview

1. State that std thread begins running immediately upon construction with no separate start call
2. Explain that a joinable thread destroyed without join or detach calls std terminate and crashes the program
3. Mention std ref as required to share a variable by reference rather than copying it into the new thread
4. Recommend std jthread as the modern safer default that joins automatically in its own destructor

---

## 32. Common Misconceptions

- A std thread does not need a separate start call and begins running the moment it is constructed
- Arguments are not shared by reference by default and require std ref to avoid being copied
- A std thread object can be moved but never copied since copying would represent one thread with two objects
- Jthread does not remove the need to design a proper stop mechanism and instead standardizes how to request one

---

## 33. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does destroying a joinable std thread object without calling join or detach crash the program
2. Why must std ref be used to pass an argument by reference into a new thread
3. What advantage does std jthread offer over a plain std thread
4. Why can a std thread object be moved but never copied

> 💡 **Self Check**
> 
> If you can explain the exact mechanics behind the opening scenario's crash without looking it up you have genuinely internalized this topic.

---

## 34. Key Terminology Recap

- Std thread begins executing immediately upon construction with no separate start method
- A joinable thread destroyed without join or detach calls std terminate and crashes the program
- Std ref explicitly requests that an argument be shared by reference rather than copied
- Std jthread automatically joins in its own destructor and supports cooperative cancellation through stop tokens

---

## 35. Key Takeaway

1. C plus plus threads begin running immediately and must always be either joined or detached before destruction
2. Arguments are copied by value into a new thread by default unless explicitly wrapped with std ref
3. A std thread can be moved but never copied since it uniquely represents one specific running thread
4. Std jthread offers a modern safer default that removes the classic forgotten join or detach crash entirely
5. The next topic builds on this foundation by explaining the C plus plus memory model that governs how threads observe each other's writes
