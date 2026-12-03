# Processes vs Threads

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/processes-vs-threads

A small document scanning startup in Nanded built a server that turns photographed bills into text. Each upload went through an image cleaner and a PDF parser and a text extractor. To handle many uploads at once the developers started a new thread for every upload inside one big server process.

It worked well until a customer uploaded a damaged PDF. The parser library crashed with a memory error. Because every upload ran as a thread inside the same process the whole server went down. Forty other users lost their uploads mid way. Later a memory leak in the image cleaner slowly filled the shared heap and the server had to be restarted twice a day.

The team split the work. Fast safe steps still run as threads inside the server. The risky PDF parser now runs in a small pool of **separate worker processes**. If one crashes a supervisor starts a new one and only that single upload fails. Knowing when to use a **process** and when to use a **thread** turned a fragile server into a stable one.

![Process A contains heap and globals shared by its threads and thread 1 and thread 2 each with their own stack while process B has a separate heap and globals and its own thread and there is no direct memory access between the processes only IPC](../images/processes-vs-threads/memory.png)

*Threads share their process memory while processes are isolated from each other*

This topic explains **processes and threads**. You will learn what each one owns and what they share. You will also compare their cost and isolation and communication and see code that shows the difference in Java and C++ and Python. Finally you will learn when to choose each one and how real systems such as Chrome and Nginx and PostgreSQL decide.

---

## 1. What a Process Is

A process is a running program with its own private world.

- **Own address space:** its own memory that no other process can read directly.
- **Own resources:** open files and sockets and environment variables.
- **At least one thread:** the main thread that runs the code.
- **Process id:** the operating system tracks it with a PID.
- **Isolation:** a crash usually affects only that process.

### 1.1 What the OS Keeps for a Process

The operating system keeps a process control block for each process. It records the process id and state and memory maps and open files and scheduling details. Switching to another process means saving this context and loading another one including its memory maps. That extra work is a big part of why processes are heavier than threads.

Opening the same app twice usually creates two processes. Each has its own copy of all variables.

---

## 2. What a Thread Is

A thread is a path of execution inside a process. One process can have many threads.

| Owned by Each Thread | Shared by All Threads in a Process |
|---|---|
| Stack with local variables | Heap objects |
| Program counter | Global and static variables |
| CPU registers | Open files and sockets |
| Thread local storage | Code and loaded libraries |

### 2.1 Kinds of Threads

- **OS threads:** managed by the kernel and scheduled on CPU cores. Java platform threads and C++ std::thread map to these.
- **Green or virtual threads:** managed by the runtime and multiplexed onto a few OS threads. Java 21 virtual threads and Go goroutines work this way.
- **Why it matters:** virtual threads are cheap enough to create a lakh of them for waiting on network calls.

Because threads share the heap they can pass data simply by sharing objects. That same sharing is why threads need locks. Two threads changing one object at the same time can corrupt it. The **Thread Safety** topic explains this risk.

> 💡 **Think of Restaurants in a Food Court**
> 
> A food court has several restaurants. Each restaurant has its own kitchen and fridge and staff. If one kitchen catches fire the others keep cooking. To share something they must walk over and hand it across.
> 
> Inside one restaurant several cooks share the same kitchen and fridge. They can grab ingredients instantly but must take care not to use the same pan at once. A fire in that kitchen stops all its cooks.
> 
> **Each restaurant is a process and each cook is a thread. Processes are isolated and threads share everything inside their process.**

---

## 3. Side by Side Comparison

The differences decide which one to use.

| Aspect | Process | Thread |
|---|---|---|
| Memory | Separate address space | Shared with other threads |
| Creation cost | High | Low |
| Context switch | Slower because memory maps change | Faster within the same process |
| Communication | IPC such as pipes and sockets and shared memory | Shared variables |
| Crash impact | Usually only that process | Can bring down the whole process |
| Safety | Isolated by the OS | Needs locks for shared data |
| Scaling across machines | Natural | Limited to one machine |

![A chart compares typical times where creating a process takes about 1000 microseconds and creating an OS thread about 50 and switching between processes about 5 and switching between threads about 2](../images/processes-vs-threads/cost.png)

*Creating and switching processes is slower than threads*

The numbers are rough and depend on the operating system and hardware. The pattern holds everywhere. Processes are slower to start and switch because the OS must set up and swap separate memory. That is why thread pools and process pools reuse workers instead of creating new ones each time.

---

## 4. Seeing the Difference in Code

Threads see each other's changes because they share memory.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static int sharedCounter = 0;

    public static void main(String[] args) throws InterruptedException {
        List<Thread> workers = new ArrayList<>();
        for (int i = 0; i < 4; i++) {
            Thread t = new Thread(() -> {
                synchronized (Main.class) {
                    sharedCounter++;
                }
            });
            workers.add(t);
            t.start();
        }
        for (Thread t : workers) {
            t.join();
        }
        System.out.println("Counter seen by main: " + sharedCounter);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <mutex>
#include <thread>
#include <vector>

int sharedCounter = 0;
std::mutex counterLock;

int main() {
    std::vector<std::thread> workers;
    for (int i = 0; i < 4; i++) {
        workers.emplace_back([] {
            std::lock_guard<std::mutex> guard(counterLock);
            sharedCounter++;
        });
    }
    for (auto& t : workers) {
        t.join();
    }
    std::cout << "Counter seen by main: " << sharedCounter << std::endl;
}
```

**python**

```python
import threading

shared_counter = 0
counter_lock = threading.Lock()


def work():
    global shared_counter
    with counter_lock:
        shared_counter += 1


def main():
    workers = [threading.Thread(target=work) for _ in range(4)]
    for t in workers:
        t.start()
    for t in workers:
        t.join()

    print("Counter seen by main:", shared_counter)


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Threading;

class Program
{
    static int sharedCounter = 0;
    static readonly object counterLock = new object();

    static void Main(string[] args)
    {
        List<Thread> workers = new List<Thread>();
        for (int i = 0; i < 4; i++)
        {
            Thread t = new Thread(() =>
            {
                lock (counterLock)
                {
                    sharedCounter++;
                }
            });
            workers.Add(t);
            t.Start();
        }
        foreach (Thread t in workers)
        {
            t.Join();
        }
        Console.WriteLine("Counter seen by main: " + sharedCounter);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

var sharedCounter = 0
var counterLock sync.Mutex

func main() {
	var workers sync.WaitGroup
	for i := 0; i < 4; i++ {
		workers.Add(1)
		go func() {
			defer workers.Done()
			counterLock.Lock()
			sharedCounter++
			counterLock.Unlock()
		}()
	}
	workers.Wait()
	fmt.Println("Counter seen by main:", sharedCounter)
}
```

All four threads increment the same counter so the main thread prints 4. The lock is needed because the increment is not atomic.

### 4.1 Processes Do Not Share Variables

A child process gets its own copy of memory. Changing a variable in the child does not change the parent.

**java**

```java
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

public class Main {
    static int counter = 0;

    public static void main(String[] args) throws IOException, InterruptedException {
        if (args.length > 0) {
            counter++;
            System.out.println("Child sees counter: " + counter);
            return;
        }
        ProcessBuilder pb = new ProcessBuilder(childCommand());
        pb.inheritIO();
        Process child = pb.start();
        int exitCode = child.waitFor();
        System.out.println("Child exited with " + exitCode);
        System.out.println("Parent still sees counter: " + counter);
    }

    static List<String> childCommand() {
        ProcessHandle.Info info = ProcessHandle.current().info();
        List<String> command = new ArrayList<>();
        command.add(info.command().orElse(System.getProperty("java.home") + "/bin/java"));
        if (info.arguments().isPresent()) {
            for (String arg : info.arguments().get()) {
                command.add(arg);
            }
        } else {
            command.add("-cp");
            command.add(System.getProperty("java.class.path"));
            command.add("Main");
        }
        command.add("child");
        return command;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <sys/wait.h>
#include <unistd.h>

int counter = 0;

int main() {
    pid_t pid = fork();
    if (pid == 0) {
        counter++;
        std::cout << "Child sees counter: " << counter << std::endl;
        return 0;
    }
    int status = 0;
    waitpid(pid, &status, 0);
    std::cout << "Child exited with " << WEXITSTATUS(status) << std::endl;
    std::cout << "Parent still sees counter: " << counter << std::endl;
}
```

**python**

```python
from multiprocessing import Process

counter = 0


def child_work():
    global counter
    counter += 1
    print("Child sees counter:", counter)


if __name__ == "__main__":
    child = Process(target=child_work)
    child.start()
    child.join()
    print("Child exited with", child.exitcode)
    print("Parent still sees counter:", counter)
```

**csharp**

```csharp
using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;

class Program
{
    static int counter = 0;

    static void Main(string[] args)
    {
        if (args.Length > 0)
        {
            counter++;
            Console.WriteLine("Child sees counter: " + counter);
            return;
        }
        Process child = Process.Start(ChildStartInfo());
        string childOutput = child.StandardOutput.ReadToEnd();
        child.WaitForExit();
        Console.Write(childOutput);
        Console.WriteLine("Child exited with " + child.ExitCode);
        Console.WriteLine("Parent still sees counter: " + counter);
    }

    static ProcessStartInfo ChildStartInfo()
    {
        string host = Process.GetCurrentProcess().MainModule.FileName;
        string program = Assembly.GetEntryAssembly().Location;
        ProcessStartInfo info = new ProcessStartInfo();
        info.FileName = host;
        bool hosted = !string.Equals(
            Path.GetFileNameWithoutExtension(host),
            Path.GetFileNameWithoutExtension(program),
            StringComparison.OrdinalIgnoreCase);
        info.Arguments = hosted ? "\"" + program + "\" child" : "child";
        info.UseShellExecute = false;
        info.RedirectStandardOutput = true;
        return info;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"os"
	"os/exec"
)

var counter = 0

func main() {
	if len(os.Args) > 1 {
		counter++
		fmt.Println("Child sees counter:", counter)
		return
	}
	self, err := os.Executable()
	if err != nil {
		fmt.Println("Could not find own program:", err)
		return
	}
	child := exec.Command(self, "child")
	child.Stdout = os.Stdout
	child.Stderr = os.Stderr
	exitCode := 0
	if err := child.Run(); err != nil {
		if exitErr, ok := err.(*exec.ExitError); ok {
			exitCode = exitErr.ExitCode()
		} else {
			fmt.Println("Could not start child:", err)
			return
		}
	}
	fmt.Println("Child exited with", exitCode)
	fmt.Println("Parent still sees counter:", counter)
}
```

The child prints 1 but the parent still prints 0. In C++ fork copies the parent's memory using copy on write. In Python multiprocessing starts a separate process with its own interpreter. In Java the parent starts a new JVM. In every case the two processes must use IPC to exchange data.

---

## 5. Communication

How workers talk to each other is a major design factor.

| Mechanism | Between | Notes |
|---|---|---|
| Shared objects | Threads | Fastest but needs locks |
| Queues in memory | Threads | Safe hand off with a blocking queue |
| Pipes | Processes on one machine | Simple byte streams |
| Sockets | Processes anywhere | Works across machines |
| Shared memory segments | Processes on one machine | Very fast but needs careful syncing |
| Message brokers | Processes and services | Durable and scalable |

Sharing memory is fast but invites bugs. Message passing is safer and is the model behind actor systems and Go channels. A good rule is to share memory by communicating rather than communicate by sharing memory.

---

## 6. Isolation and Failure

Isolation is the biggest reason to choose processes.

![A bad PDF crashes the parser and if the parser runs as a thread in the server the whole server dies and all users are affected while if it runs in a separate worker process only that worker dies and a supervisor restarts it so other uploads keep working](../images/processes-vs-threads/crash.png)

*Risky code in its own process cannot take the server down*

- **Crash containment:** a segmentation fault kills one process and not its neighbours.
- **Memory leaks:** a leaking worker can be restarted on a schedule.
- **Security:** an untrusted plugin in its own process cannot read the main server's memory.
- **Resource limits:** the OS can cap memory and CPU for a single process.

---

## 7. Parallelism and Language Runtimes

Some runtimes change the answer.

| Runtime | Threads Run CPU Work in Parallel? | Common Choice |
|---|---|---|
| Java and C++ and Go | Yes | Threads or goroutines for parallel work |
| CPython | Only one thread runs Python code at a time because of the GIL | Processes for CPU heavy work and threads for I/O |
| Node.js | One main JavaScript thread | Worker threads or cluster processes for CPU work |

Python's global interpreter lock lets only one thread execute Python bytecode at a time. Threads still help with waiting on networks and disks. For CPU heavy work such as image processing Python programs usually use multiprocessing. Recent Python versions offer an experimental build without the GIL but most code still follows the older rule. The **Concurrency vs Parallelism** topic explains the difference.

---

## 8. When to Choose Which

Match the unit of work to the job.

| Situation | Choose | Why |
|---|---|---|
| Many small tasks sharing data | Threads | Cheap and shared memory |
| Waiting on network or disk | Threads or async I/O | Low cost per waiting task |
| CPU heavy work in CPython | Processes | Avoids the GIL |
| Running untrusted or crash prone code | Processes | Isolation |
| Scaling across machines | Processes or services | Threads cannot cross machines |
| Very many concurrent connections | Event loop or lightweight threads | OS threads are too heavy in huge numbers |

Most real systems mix both. A server may run several processes for isolation and many threads inside each for throughput. The **Thread Pools and Executors** topic shows how to manage threads efficiently.

---

## 9. A Worked Example

Here is the Nanded scanning server after the change.

> 💡 **Dry Run**
> 
> - **Load:** about 3,000 uploads an hour with up to 60 in progress at once.
> - **Before:** one process with a thread per upload. One bad PDF crashed the server and dropped about 40 uploads.
> - **Threads:** request handling and image cleaning stay as a pool of 32 threads in the main server.
> - **Processes:** PDF parsing moved to 8 worker processes fed through a queue.
> - **Supervisor:** restarts a crashed worker in about 1 second.
> - **Leak control:** each worker restarts after 500 jobs.
> - **Result:** a bad PDF now fails only its own upload. Server restarts for memory dropped from twice a day to zero.

| Measure | Threads Only | Threads Plus Worker Processes |
|---|---|---|
| Uploads lost per crash | About 40 | 1 |
| Manual restarts a day | 2 | 0 |
| Average upload time | About 4 seconds | About 4.2 seconds |
| Memory growth | Unbounded leak | Reset every 500 jobs |

---

## 10. Real World Examples

Well known software makes deliberate choices.

| Software | Choice |
|---|---|
| Google Chrome | Separate processes for tabs and extensions so one bad page cannot crash the browser |
| PostgreSQL | One process per client connection for isolation |
| MySQL | One server process with a thread per connection |
| Nginx | A few worker processes each running an event loop |
| Gunicorn for Python | Multiple worker processes to use all CPU cores |

---

## 11. Common Mistakes

These mistakes come from choosing the wrong unit.

- **Running crash prone code in a thread:** one failure kills everything.
- **Using threads for CPU work in CPython:** the GIL prevents real speedup.
- **Creating a new process per small task:** startup cost dominates.
- **Sharing data between threads without locks:** race conditions corrupt state.
- **Expecting processes to see each other's variables:** each has its own copy.
- **Thousands of OS threads for idle connections:** memory and switching costs explode.
- **No supervisor for worker processes:** crashed workers are never replaced.

---

## 12. Questions Interviewers Ask

This comparison is a classic interview question.

- **What is the main difference?** Processes have separate memory while threads share their process memory.
- **What does each thread own?** Its stack and registers and program counter.
- **Which is cheaper to create?** A thread.
- **Which is more isolated?** A process because the OS separates its memory.
- **How do processes communicate?** Through IPC such as pipes and sockets and shared memory.
- **Why use processes in Python for CPU work?** The GIL lets only one thread run Python code at a time.
- **Why does Chrome use many processes?** To isolate crashes and improve security.
- **When would you mix both?** Processes for isolation and threads inside each for throughput.

> **Golden Rule**
> 
> Use threads when tasks must share data cheaply and processes when failures or untrusted code must be contained. Most reliable systems combine both with pools.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Process | Running program with its own memory |
| Thread | Execution path inside a process |
| Thread owns | Stack and registers and program counter |
| Threads share | Heap and globals and files |
| Cost | Processes cost more to create and switch |
| Communication | Shared memory for threads and IPC for processes |
| Crash | Process isolates and thread spreads |
| Locks | Needed for shared thread data |
| CPython | GIL so use processes for CPU work |
| Mix | Processes for isolation and threads for throughput |
| Chrome | Process per tab |
| Pools | Reuse workers instead of creating new ones |
