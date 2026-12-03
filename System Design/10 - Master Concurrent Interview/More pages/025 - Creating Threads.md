# Creating Threads

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/python-creating-threads

*Picture a small script that downloads a handful of files from the internet one after another. Each download spends most of its time simply waiting on the network rather than doing any real computation on the machine itself. Running these downloads one after another wastes an enormous amount of time sitting idle when the machine could easily be waiting on several of them at once. Python's threading module exists precisely for this kind of workload and this topic covers exactly how to create a thread in Python the two classic ways this language supports along with the everyday details around naming daemon status and waiting for a thread to finish that every single Python program using threads eventually needs.*

---

## 1. Two Ways To Create A Thread In Python

Python's threading module offers two familiar styles for creating a thread. You can pass a plain function as the target a new Thread object should run or you can subclass Thread and override its run method.

Both styles ultimately create a real operating system thread managed by the interpreter and both are fully supported today. Which one to reach for depends mostly on whether the work being run needs to carry its own state across multiple methods.

---

## 2. Using The Threading Module Function Style

The most common way to start a thread in Python passes an ordinary function as the target argument to Thread along with whatever arguments that function needs.

![A plain function being passed as the target to a Thread object which then runs that function on a brand new operating system thread once start is called](../images/python-creating-threads/1788697607564-957563693.png)

**python**

```python
import threading

def download(url):
    print(f"downloading {url}")

t = threading.Thread(target=download, args=("https://example.com/file",))
t.start()
```

*Passing a plain function as the target along with the arguments it needs through the args tuple*

---

## 3. Function Style Step By Step

1. Define an ordinary function containing the work that should run concurrently
2. Create a Thread object passing that function as the target keyword argument
3. Supply any arguments the function needs through the args or kwargs keyword arguments
4. Call start on the Thread object rather than calling the target function directly

---

## 4. Subclassing Thread

The second style defines a class that inherits from Thread and overrides its run method with whatever work that thread should perform once started.

![A class extending Thread and overriding its run method which executes automatically on a new operating system thread the moment start is called on an instance of that class](../images/python-creating-threads/1788697608450-911395698.png)

**python**

```python
import threading

class Downloader(threading.Thread):
    def __init__(self, url):
        super().__init__()
        self.url = url

    def run(self):
        print(f"downloading {self.url}")

t = Downloader("https://example.com/file")
t.start()
```

*Subclassing Thread to bundle the download target together with whatever state that specific download needs to track*

---

## 5. Subclassing Step By Step

1. Define a class that inherits from threading dot Thread
2. Call the parent constructor through super before storing any of your own instance state
3. Override run with the work that thread should perform once started
4. Instantiate the class and call start on that instance

---

## 6. Choosing Between The Two Styles

The function style stays simpler for a quick one off task with little state to track while subclassing becomes more natural once a thread needs to carry several related pieces of state across its own lifetime.

Neither style is considered more idiomatic than the other in Python the way implementing Runnable is generally preferred over extending Thread in Java since Python does not impose the same single inheritance cost discussed in that language's own topic.

Most real world Python code favors the function style simply because it keeps the thread creation call site short and readable for the common case of a single self contained task.

---

## 7. Passing Arguments To A Thread

Arguments reach a function style thread through the args tuple and keyword arguments through the kwargs dictionary both supplied when constructing the Thread object.

**python**

```python
t = threading.Thread(target=process_item, args=(item,), kwargs={"retries": 3})
t.start()
```

*Passing both positional and keyword arguments through the Thread constructor*

---

## 8. Naming A Thread

Every thread carries a name that defaults to something generic unless explicitly set which becomes valuable the moment you are reading a traceback or log line trying to identify which thread produced it.

**python**

```python
t = threading.Thread(target=worker, name="file-watcher")
t.start()
print(threading.current_thread().name)
```

*Giving a thread a descriptive name and reading the current thread's own name from inside running code*

---

## 9. Reading Thread Metadata

A running thread can inspect its own identity through current_thread and every thread carries a unique numeric identifier accessible through its ident attribute once it has actually started.

**python**

```python
print(threading.current_thread().ident)
print(threading.active_count())
```

*Reading the current thread's unique identifier and counting how many threads are presently alive*

---

## 10. Starting Versus Calling Run Directly

Calling start actually asks the operating system to allocate a new thread that then invokes run. Calling run directly on either a Thread instance or a subclass instead executes that method like an ordinary function call on the current thread with no new thread involved at all.

This is the exact same trap covered in the equivalent Java topic and it produces the exact same symptom here since the mistaken code still runs and often still produces correct looking output while never actually running concurrently.

---

## 11. Why Python Threads Feel Different From Java Threads

A Python thread is a genuine operating system thread exactly like a Java platform thread. The meaningful difference shows up once several threads try to run pure Python computation at the same time which the next topic on the global interpreter lock explains in full.

> **Coming Later**
> 
> The global interpreter lock and exactly how it limits true parallelism for Python threads running CPU heavy code gets its own complete dedicated topic immediately after this one.

---

## 12. Daemon Threads

A daemon thread never keeps the Python interpreter running by itself. The moment every remaining non daemon thread finishes the interpreter exits and kills any daemon thread still running without warning.

![The interpreter staying alive while a non daemon thread keeps running but exiting immediately and killing any daemon thread the instant only daemon threads remain](../images/python-creating-threads/1788697609150-757621391.png)

**python**

```python
t = threading.Thread(target=monitor_health, daemon=True)
t.start()
```

*Marking a thread as a daemon through the constructor so it never prevents the interpreter from exiting on its own*

---

## 13. Setting Daemon Correctly

The daemon flag can be passed directly to the Thread constructor or set on the daemon attribute before start is called. Setting it after the thread has already started raises an exception rather than silently taking effect.

Background monitoring tasks and periodic heartbeat threads are classic examples of daemon threads since neither one should ever be the reason a script refuses to exit.

---

## 14. Waiting For A Thread With Join

Calling join on a thread blocks the calling thread until that target thread finishes running completely which is exactly what you need whenever later code depends on a background task being fully done first.

![The main thread calling join and blocking until the worker thread finishes its own independent work before the main thread is allowed to continue](../images/python-creating-threads/1788697609880-104818129.png)

**python**

```python
t = threading.Thread(target=load_config)
t.start()
t.join()
start_application()
```

*The main thread waiting for the worker to finish loading configuration before continuing*

---

## 15. Join With A Timeout

Join also accepts an optional timeout in seconds so the calling thread waits only up to that bounded amount of time rather than potentially waiting forever on a thread that never finishes.

**python**

```python
t.join(timeout=3)
if t.is_alive():
    handle_still_running()
```

*Waiting at most three seconds and checking is_alive afterward to detect whether the thread actually finished*

---

## 16. Checking If A Thread Is Still Alive

Is_alive returns whether a thread has been started and has not yet finished which is the standard way to check on a thread's progress without blocking on it the way join would.

---

## 17. Thread Local Data

Threading dot local creates an object where each thread automatically sees and stores its own independent copy of whatever attributes get set on it despite every thread sharing a reference to the exact same object.

![Two different threads both referencing the same thread local object but each one seeing and storing its own independent copy of the data inside it](../images/python-creating-threads/1788697610502-6257278.png)

---

## 18. A Thread Local Example

**python**

```python
data = threading.local()

def worker():
    data.value = threading.current_thread().name
    print(data.value)

threading.Thread(target=worker).start()
threading.Thread(target=worker).start()
```

*Each worker thread setting and reading its own independent value on the shared thread local object with no interference between them*

---

## 19. Enumerating Active Threads

Threading dot enumerate returns a list of every currently alive Thread object in the process which is useful for diagnostics or for cleanly joining every worker a program has started without tracking each one by hand.

**python**

```python
for t in threading.enumerate():
    print(t.name, t.is_alive())
```

*Listing every currently alive thread along with whether it is still running*

---

## 20. The Main Thread

Every Python program runs its initial code on a special main thread and threading dot main_thread returns a reference to it which is occasionally useful for code that needs to behave differently when running on that specific thread.

![The main thread starting the program and spawning several independent worker threads that run alongside it](../images/python-creating-threads/1788697611115-809334615.png)

---

## 21. Handling Exceptions Inside A Thread

An unhandled exception raised inside a thread's target function does not propagate back to whichever code called start. It simply prints a traceback to standard error and terminates that one thread.

**python**

```python
def risky():
    raise ValueError("something went wrong")

t = threading.Thread(target=risky)
t.start()
t.join()
print("main thread continues normally")
```

*The main thread continuing normally even though the worker thread raised an unhandled exception internally*

---

## 22. A Custom Excepthook For Threads

Threading dot excepthook can be replaced with a custom function to centrally capture and report every uncaught exception raised inside any thread rather than letting each one print its own traceback independently.

**python**

```python
def report(args):
    log_failure(args.thread, args.exc_value)

threading.excepthook = report
```

*Registering one central handler that captures uncaught exceptions from every thread in the process*

---

## 23. Why Python Threads Do Not Give True Parallelism For CPU Work

Even though Python threads are genuine operating system threads only one of them can execute Python bytecode at any given instant inside a single process which limits how much a CPU heavy workload actually benefits from adding more threads.

This limitation does not apply to time spent waiting on the network or on disk which is exactly why threading remains an excellent tool for the kind of workload that opened this topic despite that underlying restriction.

---

## 24. When Python Threads Still Make Sense

Any workload dominated by waiting on a network call a file read or another external resource benefits from threading since that wait releases the restriction just described and lets other threads make progress in the meantime.

---

## 25. Creating Many Threads Directly Is Rarely The Right Answer

Spinning up a fresh operating system thread for every single small task adds real overhead and stops scaling gracefully once the number of tasks climbs into the thousands which is exactly why the concurrent dot futures module covered later in this section exists.

---

## 26. Real World Example Background File Watcher

A tool that watches a directory for new files while the rest of a program continues its own work is a natural fit for a daemon thread dedicated purely to polling the filesystem in a loop.

---

## 27. Real World Example Concurrent Network Requests

A script fetching data from several independent web services can launch one thread per request and join all of them afterward finishing in roughly the time of the single slowest request rather than the sum of every request.

---

## 28. Real World Example A Periodic Heartbeat Thread

A long running service that needs to report its own health to a monitoring system every few seconds is a natural fit for a small daemon thread running an infinite loop with a short sleep between each heartbeat.

---

## 29. Locks For Protecting Shared State

Sharing mutable state across threads still requires the same protection covered earlier in this course. Python's threading module provides Lock and RLock for exactly this purpose using the same mutual exclusion idea as any other language.

**python**

```python
lock = threading.Lock()
with lock:
    shared_counter += 1
```

*Using the lock as a context manager so it always releases automatically even if an exception is raised inside the block*

A full dedicated explanation of Python's locking tools condition variables and synchronization primitives sits in its own topic later in this course rather than being repeated here.

---

## 30. Interrupting A Sleeping Thread

Python threads have no built in way to force stop another thread the way some other languages briefly allowed. A cooperative flag checked periodically by the thread itself remains the standard safe way to ask a thread to stop early.

**python**

```python
stop_flag = threading.Event()

def worker():
    while not stop_flag.is_set():
        do_work()

stop_flag.set()  # asks the worker to stop on its next check
```

*A shared Event object used as a cooperative stop signal rather than forcibly killing the thread*

---

## 31. Threads Versus The Multiprocessing Module

Everything covered in this topic creates a real thread sharing the same process and the same memory space. The next topic explains exactly why CPU heavy work often reaches for a separate process instead through the multiprocessing module.

---

## 32. Common Mistakes Engineers Make

- Calling run directly instead of start and never noticing the thread never actually ran concurrently
- Forgetting to mark a background monitoring thread as a daemon and wondering why the script never exits
- Assuming threading speeds up a purely CPU bound computation without first understanding the limitation covered in the next topic
- Creating a fresh thread per task in a hot loop instead of reaching for a pool from concurrent dot futures

---

## 33. Why Interviewers Test This

This topic checks whether a candidate understands the mechanics of Python threading well enough to know both how to create one correctly and when threading is actually the right tool to reach for at all.

A strong candidate can explain why threading helps a waiting heavy workload while stopping short of claiming it speeds up arbitrary CPU heavy code which sets up the deeper explanation covered in the very next topic.

---

## 34. How To Explain This Cleanly In An Interview

1. State that Python supports both a function style Thread constructor and subclassing Thread
2. Explain that start creates a new operating system thread while calling run directly does not
3. Mention join for waiting on completion and daemon threads for background work that should not block exit
4. Note that threading helps waiting heavy workloads far more than purely CPU bound computation

---

## 35. Common Misconceptions

- Calling run instead of start compiles and runs fine while never creating any real concurrency
- A Python thread is a genuine operating system thread and not some kind of lightweight simulated thread
- Daemon status must be set before a thread starts and cannot be changed once it is already running
- Threading does not automatically speed up CPU heavy Python code the way it can for input output heavy code

---

## 36. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does calling run directly on a Thread object fail to create real concurrency
2. What is the difference between the function style and the subclassing style of creating a thread
3. Why would you mark a background thread as a daemon thread
4. Why does threading help a network heavy workload more than a CPU heavy one

> 💡 **Self Check**
> 
> If you can explain why threading helps waiting heavy work without yet fully explaining the global interpreter lock you have set yourself up perfectly for the next topic.

---

## 37. Key Terminology Recap

- The function style passes a plain function as the target argument to a new Thread object
- Subclassing Thread overrides its run method with the work that thread should perform
- Calling start creates a new operating system thread while calling run directly does not
- A daemon thread never keeps the interpreter alive by itself and is killed the moment only daemons remain

---

## 38. Key Takeaway

1. Python offers the same two classic thread creation styles seen throughout this course in other languages
2. Start actually launches a new operating system thread while calling run directly only executes on the current one
3. Join and daemon threads round out the basic toolkit for coordinating and cleaning up threads you create directly
4. Threading shines for waiting heavy work while the next topic explains exactly why CPU heavy work behaves differently
