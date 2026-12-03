# Thread Pools and Executors

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/thread-pools-and-executors

An online pharmacy in Hapur generates a PDF receipt for every order. In the first version the order service started a brand new thread for each receipt. On normal days this was fine with a few hundred orders an hour.

During a Diwali sale orders jumped to about 600 a minute. The service created a new thread for every one. Within minutes there were over 4,000 threads. Each thread reserved about 1 MB of stack memory and the operating system spent more time switching between threads than doing real work. The service ran out of memory and crashed in the middle of the sale.

The team switched to a **thread pool**. A fixed set of 8 worker threads now takes receipt tasks from a bounded queue. When the queue is full a clear rule decides what happens. Memory stays flat and throughput is higher than before because threads are reused instead of created. The next sale passed without a single crash.

![Incoming orders submit tasks to a bounded task queue that holds up to 500 tasks and worker 1 and worker 2 up to worker 8 take tasks from it and produce receipt PDFs while a full queue triggers the rejection policy](../images/thread-pools-and-executors/pool.png)

*A fixed group of workers takes tasks from a bounded queue*

This topic explains **thread pools** and **executors**. You will learn why creating a thread per task fails and how a pool reuses workers. You will also learn how to size a pool and choose a queue and handle rejections. Finally you will see pool code in Java and C++ and Python and learn how to shut a pool down safely.

---

## 1. Why Not a Thread per Task

Creating a new thread for every task looks simple but has hidden costs.

| Cost | Why It Hurts |
|---|---|
| Creation time | The OS must allocate a stack and set up scheduling |
| Memory | Each thread reserves a stack often around 1 MB |
| Context switching | Thousands of threads fight for a few CPU cores |
| No upper limit | A traffic spike creates unlimited threads |

A thread pool solves all four. Threads are created once and reused. Their number is capped. Extra work waits in a queue instead of creating more threads.

> 💡 **Think of Billing Counters at a Supermarket**
> 
> A supermarket has eight billing counters with eight cashiers. Customers join a queue and the next free cashier serves the next customer. The store does not hire a new cashier for every customer who walks in.
> 
> On a very busy day the queue grows. If the queue reaches the door the manager stops letting new people in until the queue shrinks. Cashiers stay calm and keep billing at a steady pace.
> 
> **The cashiers are the worker threads and the queue is the task queue. Stopping people at the door is the rejection policy.**

---

## 2. Parts of a Thread Pool

Every pool has the same building blocks.

| Part | Job |
|---|---|
| Worker threads | Long lived threads that run tasks one after another |
| Task queue | Holds submitted tasks until a worker is free |
| Submit method | Adds a task and returns quickly |
| Future or promise | Lets the caller get the result later |
| Rejection policy | Decides what happens when the pool is full |
| Shutdown | Stops accepting tasks and lets workers finish |

An **executor** is the interface that hides these details. Code submits a task to an executor and does not care which thread runs it. Java's ExecutorService and Python's concurrent.futures are executors.

---

## 3. Using a Pool in Code

Here is the receipt service with a pool. Java and Python use the standard executors. C++ has no standard pool so the example builds a small one.

**java**

```java
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Future;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;

public class Main {
    public static void main(String[] args) throws Exception {
        ReceiptService service = new ReceiptService();
        long[] orderIds = {101, 102, 103, 104, 105};
        List<Future<String>> futures = new ArrayList<>();
        for (long orderId : orderIds) {
            futures.add(service.renderReceipt(orderId));
        }
        for (int i = 0; i < orderIds.length; i++) {
            System.out.println("Receipt ready for " + orderIds[i] + " at " + futures.get(i).get());
        }
        service.shutdown();
        System.out.println("Pool shut down");
    }
}

class PdfRenderer {
    static String render(long orderId) {
        return "receipts/order-" + orderId + ".pdf";
    }
}

class ReceiptService {
    private final ExecutorService pool = new ThreadPoolExecutor(
        8,
        16,
        60, TimeUnit.SECONDS,
        new ArrayBlockingQueue<>(500),
        new ThreadPoolExecutor.CallerRunsPolicy()
    );

    Future<String> renderReceipt(long orderId) {
        return pool.submit(() -> PdfRenderer.render(orderId));
    }

    void shutdown() throws InterruptedException {
        pool.shutdown();
        if (!pool.awaitTermination(30, TimeUnit.SECONDS)) {
            pool.shutdownNow();
        }
    }
}
```

**cpp**

```cpp
#include <condition_variable>
#include <functional>
#include <future>
#include <iostream>
#include <memory>
#include <mutex>
#include <queue>
#include <string>
#include <thread>
#include <vector>

class ThreadPool {
public:
    explicit ThreadPool(size_t workers) {
        for (size_t i = 0; i < workers; i++) {
            threads_.emplace_back([this] { workerLoop(); });
        }
    }

    ~ThreadPool() {
        {
            std::lock_guard<std::mutex> lock(mutex_);
            stopping_ = true;
        }
        ready_.notify_all();
        for (auto& t : threads_) t.join();
    }

    void submit(std::function<void()> task) {
        {
            std::lock_guard<std::mutex> lock(mutex_);
            tasks_.push(std::move(task));
        }
        ready_.notify_one();
    }

private:
    void workerLoop() {
        while (true) {
            std::function<void()> task;
            {
                std::unique_lock<std::mutex> lock(mutex_);
                ready_.wait(lock, [this] { return stopping_ || !tasks_.empty(); });
                if (stopping_ && tasks_.empty()) return;
                task = std::move(tasks_.front());
                tasks_.pop();
            }
            task();
        }
    }

    std::vector<std::thread> threads_;
    std::queue<std::function<void()>> tasks_;
    std::mutex mutex_;
    std::condition_variable ready_;
    bool stopping_ = false;
};

class PdfRenderer {
public:
    static std::string render(long orderId) {
        return "receipts/order-" + std::to_string(orderId) + ".pdf";
    }
};

class ReceiptService {
public:
    ReceiptService() : pool_(new ThreadPool(8)) {}

    std::future<std::string> renderReceipt(long orderId) {
        auto task = std::make_shared<std::packaged_task<std::string()>>(
            [orderId] { return PdfRenderer::render(orderId); });
        std::future<std::string> result = task->get_future();
        pool_->submit([task] { (*task)(); });
        return result;
    }

    void shutdown() {
        pool_.reset();
    }

private:
    std::unique_ptr<ThreadPool> pool_;
};

int main() {
    ReceiptService service;
    std::vector<long> orderIds = {101, 102, 103, 104, 105};
    std::vector<std::future<std::string>> futures;
    for (long orderId : orderIds) {
        futures.push_back(service.renderReceipt(orderId));
    }
    for (size_t i = 0; i < orderIds.size(); i++) {
        std::cout << "Receipt ready for " << orderIds[i] << " at " << futures[i].get() << "\n";
    }
    service.shutdown();
    std::cout << "Pool shut down\n";
    return 0;
}
```

**python**

```python
from concurrent.futures import ThreadPoolExecutor, as_completed


class PdfRenderer:
    @staticmethod
    def render(order_id):
        return "receipts/order-" + str(order_id) + ".pdf"


pdf_renderer = PdfRenderer()


def render_receipt(order_id):
    return pdf_renderer.render(order_id)


def main():
    order_ids = [101, 102, 103, 104, 105]
    lines = {}
    with ThreadPoolExecutor(max_workers=8) as pool:
        futures = {pool.submit(render_receipt, oid): oid for oid in order_ids}
        for future in as_completed(futures):
            order_id = futures[future]
            try:
                path = future.result()
                lines[order_id] = "Receipt ready for " + str(order_id) + " at " + path
            except Exception as err:
                lines[order_id] = "Receipt failed for " + str(order_id) + " " + str(err)
    for order_id in order_ids:
        print(lines[order_id])
    print("Pool shut down")


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;

public class Program
{
    public static void Main(string[] args)
    {
        ReceiptService service = new ReceiptService();
        long[] orderIds = { 101, 102, 103, 104, 105 };
        List<Task<string>> futures = new List<Task<string>>();
        foreach (long orderId in orderIds)
        {
            futures.Add(service.RenderReceipt(orderId));
        }
        for (int i = 0; i < orderIds.Length; i++)
        {
            Console.WriteLine("Receipt ready for " + orderIds[i] + " at " + futures[i].Result);
        }
        service.Shutdown();
        Console.WriteLine("Pool shut down");
    }
}

class PdfRenderer
{
    public static string Render(long orderId)
    {
        return "receipts/order-" + orderId + ".pdf";
    }
}

class ReceiptService
{
    private readonly SemaphoreSlim workers = new SemaphoreSlim(8, 8);
    private readonly List<Task> running = new List<Task>();
    private readonly object sync = new object();
    private bool stopped = false;

    public Task<string> RenderReceipt(long orderId)
    {
        lock (sync)
        {
            if (stopped)
            {
                throw new InvalidOperationException("Pool is shut down");
            }
            Task<string> task = Task.Run(() =>
            {
                workers.Wait();
                try
                {
                    return PdfRenderer.Render(orderId);
                }
                finally
                {
                    workers.Release();
                }
            });
            running.Add(task);
            return task;
        }
    }

    public void Shutdown()
    {
        Task[] pending;
        lock (sync)
        {
            stopped = true;
            pending = running.ToArray();
        }
        Task.WaitAll(pending, TimeSpan.FromSeconds(30));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"sync"
)

type PdfRenderer struct{}

func (PdfRenderer) Render(orderID int64) string {
	return "receipts/order-" + strconv.FormatInt(orderID, 10) + ".pdf"
}

type ReceiptService struct {
	tasks chan func()
	wg    sync.WaitGroup
}

func NewReceiptService() *ReceiptService {
	s := &ReceiptService{tasks: make(chan func(), 500)}
	for i := 0; i < 8; i++ {
		s.wg.Add(1)
		go func() {
			defer s.wg.Done()
			for task := range s.tasks {
				task()
			}
		}()
	}
	return s
}

func (s *ReceiptService) RenderReceipt(orderID int64) <-chan string {
	result := make(chan string, 1)
	task := func() {
		result <- PdfRenderer{}.Render(orderID)
	}
	select {
	case s.tasks <- task:
	default:
		task()
	}
	return result
}

func (s *ReceiptService) Shutdown() {
	close(s.tasks)
	s.wg.Wait()
}

func main() {
	service := NewReceiptService()
	orderIDs := []int64{101, 102, 103, 104, 105}
	futures := make([]<-chan string, 0, len(orderIDs))
	for _, orderID := range orderIDs {
		futures = append(futures, service.RenderReceipt(orderID))
	}
	for i, orderID := range orderIDs {
		fmt.Println("Receipt ready for " + strconv.FormatInt(orderID, 10) + " at " + <-futures[i])
	}
	service.Shutdown()
	fmt.Println("Pool shut down")
}
```

### 3.1 Reading the Java Version

- **8 core threads:** always kept alive.
- **16 maximum threads:** extra threads start only when the queue is full.
- **60 seconds keep alive:** extra threads above 8 stop after a minute of idleness.
- **Queue of 500:** bounded so memory stays safe.
- **CallerRunsPolicy:** when everything is full the submitting thread runs the task itself which slows the producer down naturally.

### 3.2 Reading the C++ Version

Each worker waits on a condition variable until a task arrives or the pool is stopping. It takes one task under the lock and runs it outside the lock so other workers are not blocked. The destructor sets the stopping flag and wakes every worker and joins them. The **Synchronization** topic explains condition variables.

---

## 4. Futures and Results

Submitting a task returns at once with a future that will hold the result.

![The caller submits render receipt for order 7781 to the executor and gets a future back at once then the executor hands the task to a worker thread when one is free and the worker returns the PDF path and when the caller calls get on the future it receives the PDF path](../images/thread-pools-and-executors/lifecycle.png)

*Submit returns a future immediately and the result arrives later*

- **get or result:** blocks until the task finishes.
- **Timeouts:** get with a timeout so a stuck task does not hang the caller forever.
- **Exceptions:** an exception inside the task is rethrown when the caller reads the result.
- **Composition:** Java CompletableFuture and Python asyncio let you chain steps without blocking.

### 4.1 Cancelling Tasks

A future can also cancel its task. If the task has not started it will never run. If it is running the pool can interrupt the worker. Task code should check for interruption in long loops so cancellation actually stops work instead of only marking the future as cancelled.

Always read futures or attach a callback. An exception in a task that nobody reads disappears silently.

---

## 5. Sizing the Pool

Too few threads leave CPUs idle. Too many waste memory and switching time.

![Ask what tasks spend time on and if mostly CPU use threads about equal to CPU cores and if mostly waiting multiply cores by one plus the wait to compute ratio and then measure and tune under real load](../images/thread-pools-and-executors/sizing.png)

*Start from the task type and then measure*

| Task Type | Starting Size | Example |
|---|---|---|
| CPU bound | About the number of cores | Image resizing on 8 cores uses about 8 threads |
| I/O bound | Cores times 1 plus wait time divided by compute time | Tasks waiting 90 ms per 10 ms of work on 8 cores need about 80 threads |
| Mixed | Separate pools for CPU and I/O work | One pool for PDF rendering and another for API calls |

The formula from Java Concurrency in Practice is a starting point. Real tuning comes from measuring throughput and latency under load. Little's Law also helps. The number of busy threads equals the task arrival rate times the task duration. The **Concurrency Limits** topic explains this idea.

---

## 6. Choosing the Queue

The queue decides how a pool behaves under pressure.

| Queue | Behaviour | Risk |
|---|---|---|
| Unbounded queue | Never rejects and grows forever | Out of memory during spikes |
| Bounded queue | Rejects or blocks when full | Must choose a rejection policy |
| Synchronous hand off | No storage and a task goes straight to a thread | Needs many threads or rejects quickly |
| Priority queue | Runs urgent tasks first | Low priority tasks may wait long |

Java's Executors.newFixedThreadPool always uses an unbounded queue. That hides overload until memory runs out. Production code should usually build a ThreadPoolExecutor with a bounded queue as shown above.

---

## 7. Rejection Policies

When threads and queue are both full the pool must decide.

| Policy | What Happens | Good For |
|---|---|---|
| Abort | Throw an exception to the caller | When the caller can retry or report an error |
| Caller runs | The caller does the work on its own thread | Natural back pressure on producers |
| Discard | Silently drop the task | Only for tasks that truly do not matter |
| Discard oldest | Drop the oldest queued task | Latest data matters more such as live prices |

Silent dropping is dangerous for business tasks such as receipts. Prefer abort or caller runs so overload is visible. The **Admission Control** topic explains why rejecting early is healthier than queueing forever.

---

## 8. Shutting Down Safely

A pool must be stopped cleanly when the app exits or redeploys.

1. Call shutdown so no new tasks are accepted.
2. Wait for running and queued tasks with a time limit.
3. If time runs out call shutdownNow to interrupt the rest.
4. Log tasks that never ran so they can be retried.

Worker threads that are not daemon threads keep a Java program alive. Forgetting to shut a pool down can stop an app from exiting. Python's with block on an executor waits for all tasks automatically.

---

## 9. Common Executor Types

Libraries provide ready made executors for common needs.

| Executor | Use |
|---|---|
| Fixed thread pool | Steady CPU work with a known number of threads |
| Cached thread pool | Many short tasks with bursts but threads are unbounded |
| Scheduled executor | Run tasks after a delay or on a fixed schedule |
| ForkJoinPool | Split big tasks into small ones with work stealing |
| Virtual thread per task executor | Java 21 cheap threads for blocking I/O tasks |

Name your pool threads such as receipt worker 3. When something goes wrong a thread dump then shows which pool is stuck. Also export metrics such as active threads and queue size and rejected tasks so overload is visible on dashboards before customers notice.

Work stealing lets idle workers take tasks from busy workers' queues. It keeps all cores busy when tasks create sub tasks such as parallel sorting.

---

## 10. A Worked Example

Here is the Hapur pharmacy after the change.

> 💡 **Dry Run**
> 
> - **Peak load:** about 600 orders a minute or 10 a second.
> - **Task time:** about 0.6 seconds per receipt mostly CPU on an 8 core server.
> - **Little's Law:** 10 a second times 0.6 seconds means about 6 busy threads on average.
> - **Pool:** 8 core threads and 16 maximum with a queue of 500.
> - **Before:** a thread per receipt reached over 4,000 threads and crashed the service.
> - **Memory:** stacks dropped from about 4 GB to about 16 MB.
> - **Overload:** caller runs policy slows order intake briefly instead of crashing.
> - **Result:** zero crashes in the next sale and median receipt time fell from 3 seconds to 0.8 seconds.

| Measure | Thread per Task | Thread Pool |
|---|---|---|
| Threads at peak | Over 4,000 | 8 to 16 |
| Stack memory at peak | About 4 GB | About 16 MB |
| Median receipt time | About 3 seconds | About 0.8 seconds |
| Crashes during the sale | Yes | None |

---

## 11. Real World Examples

Thread pools sit inside most servers.

| Software | Pool |
|---|---|
| Apache Tomcat | A pool of request processing threads with a configurable maximum |
| Java ExecutorService | Standard pools used across Java applications |
| Python concurrent.futures | ThreadPoolExecutor and ProcessPoolExecutor |
| Database drivers | Connection pools work on the same reuse idea |
| Node.js libuv | A small thread pool for file system and DNS work |

---

## 12. Common Mistakes

These mistakes make pools unsafe or slow.

- **Creating a new pool per request:** defeats the purpose of reuse.
- **Unbounded queues:** memory grows until the app crashes.
- **Never shutting down:** threads leak and the app cannot exit.
- **Ignoring futures:** task exceptions vanish silently.
- **One pool for CPU and blocking I/O:** slow calls starve CPU work.
- **Tasks waiting on other tasks in the same small pool:** every worker blocks and the pool deadlocks.
- **Thread local data not cleared:** a reused thread carries data from a previous task.

---

## 13. Questions Interviewers Ask

Thread pools are a common LLD and Java interview topic.

- **Why use a thread pool?** Reuse threads and cap how many exist.
- **What is an executor?** An interface that runs submitted tasks without exposing threads.
- **How do you size a pool for CPU work?** About the number of cores.
- **How do you size it for I/O work?** Cores times one plus wait time over compute time.
- **Why avoid unbounded queues?** They hide overload until memory runs out.
- **What does caller runs do?** The producer executes the overflow task itself and so slows down.
- **What is a future?** A handle to a result that will be ready later.
- **How can a pool deadlock?** Tasks wait for other tasks that cannot get a free worker.

> **Golden Rule**
> 
> Reuse a small fixed set of threads and put a bound on the queue. Choose a visible rejection policy and always shut the pool down cleanly.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | Thread per task wastes memory and time |
| Pool | Fixed reusable workers |
| Executor | Submit tasks and get futures |
| CPU work | Threads about equal to cores |
| I/O work | Scale up by the wait to compute ratio |
| Queue | Bounded to avoid memory blowups |
| Rejection | Abort or caller runs |
| Futures | Read them to see exceptions |
| Shutdown | shutdown then await then shutdownNow |
| Separate pools | CPU and I/O apart |
| Work stealing | ForkJoinPool keeps cores busy |
| Virtual threads | Cheap threads for blocking I/O |
