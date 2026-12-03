# Concurrency vs Parallelism

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/concurrency-vs-parallelism

Imagine you're cooking dinner at home. You need to prepare rice, chop vegetables, cook curry, and make chapatis. If you're working alone, you switch between tasks while waiting for something to finish for example, while the rice is cooking, you chop vegetables. Multiple tasks are making progress, but you're still only doing one thing at a time. This is concurrency. Now imagine four people in the kitchen, each handling one task simultaneously. Rice is being cooked, vegetables are being chopped, curry is being prepared, and chapatis are being made at the exact same time.

**This is parallelism.** Both approaches help complete work faster, but they solve different problems. Concurrency is about managing many tasks efficiently, while parallelism is about executing multiple tasks simultaneously.

These two words get used interchangeably so often that the distinction feels pedantic until it isn't.

---

## 1. What is Concurrency & Parallelism

**Concurrency is about structure:** a program is built to deal with more than one task at a time, making progress on each by interleaving.

**Parallelism is about execution:** tasks are physically running at the same instant on different cores. A single-core machine can be concurrent but never parallel.

A program can be parallel without being concurrent in any interesting sense running the same loop body on four cores simultaneously is parallel, but there's no interleaving decision being made anywhere.

This lesson covers the formal distinction, a live visual demonstration of the difference, threads vs processes vs async, GIL implications in Python, and the mistakes that come from confusing one for the other.

> **Note**
> 
> The one-cook analogy
> One cook in a kitchen, juggling four dishes by switching between them every thirty seconds chopping vegetables for one, then stirring a pot for another, then back to chopping is concurrent. Nothing happens in parallel; at any single instant only one task is being worked on, but the structure of the work interleaves all four toward completion. Four cooks, each fully dedicated to one dish, working at literally the same moment, is parallel. Most real kitchens and most real programs are both: four cooks, each one juggling several dishes by interleaving.

---

## 2. Sequential Execution

In sequential execution, tasks run **one after another**. A task can only start when the previous task has completely finished.

**Flow:**

if Task 1 takes 5 seconds, Task 2 must wait those 5 seconds before it can begin. This is the simplest execution model but often leads to underutilization of CPU resources when tasks spend time waiting.

**Example:** A program reads a file, processes the data, saves it to the database, and then sends an email. Each step waits for the previous step to complete.

---

## 3. Concurrency (Single Core)

In concurrency, multiple tasks make progress during the same period of time, but a single CPU core can execute only one task at any instant.

The operating system rapidly switches between tasks using **time slices**, creating the illusion that all tasks are running simultaneously.

**Flow:**

The CPU gives Task 1 a small amount of time, then switches to Task 2, then Task 3, and so on. This process is called **context switching**.

**Example:** A web browser can download a file, play music, and respond to user clicks at the same time, even on a single CPU core.

**Key Point:** Multiple tasks are progressing together, but only one task is actually executing at any given moment.

---

## 4. Parallelism (Multiple Cores)

In parallelism, multiple CPU cores execute different tasks at the same time. Unlike concurrency, tasks are truly running simultaneously because each task has its own dedicated core.

**Flow:**

Since each core works independently, tasks do not need to wait for CPU time slices or context switches.

**Example:** Rendering a video where different frames are processed by different CPU cores simultaneously.

**Key Point:** Multiple tasks are executing at the exact same time on different CPU cores, leading to higher throughput and faster completion.

---

## 5. Formal definitions

**Concurrency**

- A property of program structure dealing with multiple tasks by interleaving
- Can exist on a single core via context switching
- About managing many things happening logically "at once"
- Concerned with correctness under interleaving: races, deadlocks, ordering
- Achieved with threads, coroutines, event loops, async/await

**Parallelism**

- A property of execution multiple tasks physically running at the same instant
- Requires multiple cores, processors, or machines
- About doing many things simultaneously to finish faster
- Concerned with throughput: speedup, load balancing, work distribution
- Achieved with multiple processes, multiple threads on multicore, GPUs, clusters

**Rob Pike's formulation**, from his well-known talk on the subject, is the cleanest summary: **concurrency is about dealing with lots of things at once, parallelism is about doing lots of things at once. **

The "**dealing with**" framing matters it implies a structural decision about how to manage tasks, independent of whether the hardware happens to run them at the same instant.

---

## 6. Threads, processes, and async

The mechanisms that give you concurrency and parallelism differ in cost and isolation. Understanding which one to reach for is the practical payoff of this distinction.

1. OS process **Full memory isolation. Heavyweight to create. True parallelism across cores. Crash in one doesn't take down another. Communication needs IPC (pipes, sockets, shared memory).
2. OS thread **Shares memory with siblings in the same process. Lighter than a process. True parallelism across cores (in languages without a GIL). Needs explicit synchronization to avoid races.
3. Coroutine / async task **Cooperative yields control voluntarily at await points. Runs on a single thread (typically). Concurrency without parallelism unless paired with a thread or process pool.
4. Green thread / fiber **Scheduled by a runtime, not the OS. Cheap to create thousands of them. Concurrency on one or more OS threads depending on the runtime's scheduler.

---

## 7. Concurrency without parallelism: async I/O on one thread

An async web server handling 10,000 connections on a single thread is the clearest example of concurrency with zero parallelism. While one request waits on a database response, the event loop switches to make progress on another.

At any single instant, only one piece of code is executing but thousands of requests are all "in flight" simultaneously from a structural standpoint.

**java**

```java
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

public class Main {
    static final int CARRIER_THREADS = 4;
    static final int TASKS = 10_000;
    static final HttpClient httpClient = new HttpClient();
    static final AtomicInteger processed = new AtomicInteger();
    static final AtomicLong bytesReceived = new AtomicLong();

    static void process(String result) {
        processed.incrementAndGet();
        bytesReceived.addAndGet(result.length());
    }

    public static void main(String[] args) throws InterruptedException {
        ExecutorService executor = Executors.newFixedThreadPool(CARRIER_THREADS);
        for (int i = 0; i < TASKS; i++) {
            final int id = i;
            executor.submit(() -> {
                String result = httpClient.get("/api/data/" + id);
                process(result);
            });
        }
        executor.shutdown();
        executor.awaitTermination(10, TimeUnit.SECONDS);

        System.out.println("Concurrent tasks submitted: " + TASKS);
        System.out.println("Carrier threads doing the work: " + CARRIER_THREADS);
        System.out.println("Tasks processed: " + processed.get());
        System.out.println("Bytes received: " + bytesReceived.get());
    }
}

class HttpClient {
    String get(String path) {
        Thread.yield();
        return "Response for " + path;
    }
}

```

**python**

```python
import threading
import time
from concurrent.futures import ThreadPoolExecutor

CARRIER_THREADS = 4
TASKS = 10_000


class HttpClient:
    def get(self, path):
        time.sleep(0)
        return "Response for " + path


http_client = HttpClient()
lock = threading.Lock()
processed = 0
bytes_received = 0


def process(result):
    global processed, bytes_received
    with lock:
        processed += 1
        bytes_received += len(result)


def main():
    def task(id):
        result = http_client.get("/api/data/" + str(id))
        process(result)

    with ThreadPoolExecutor(max_workers=CARRIER_THREADS) as executor:
        for i in range(TASKS):
            executor.submit(task, i)

    print("Concurrent tasks submitted: " + str(TASKS))
    print("Carrier threads doing the work: " + str(CARRIER_THREADS))
    print("Tasks processed: " + str(processed))
    print("Bytes received: " + str(bytes_received))


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <atomic>
#include <condition_variable>
#include <functional>
#include <iostream>
#include <mutex>
#include <queue>
#include <string>
#include <thread>
#include <vector>

using namespace std;

class HttpClient {
public:
    string get(const string& path) {
        this_thread::yield();
        return "Response for " + path;
    }
};

const int CARRIER_THREADS = 4;
const int TASKS = 10000;
HttpClient httpClient;
atomic<int> processed(0);
atomic<long long> bytesReceived(0);

void process(const string& result) {
    processed++;
    bytesReceived += (long long)result.size();
}

int main() {
    vector<thread> carriers;
    queue<function<void()>> tasks;
    mutex mtx;
    condition_variable cv;
    bool shutdown = false;

    for (int t = 0; t < CARRIER_THREADS; t++) {
        carriers.emplace_back([&] {
            for (;;) {
                unique_lock<mutex> lock(mtx);
                cv.wait(lock, [&] { return shutdown || !tasks.empty(); });
                if (tasks.empty()) return;
                auto task = move(tasks.front());
                tasks.pop();
                lock.unlock();
                task();
            }
        });
    }

    for (int id = 0; id < TASKS; id++) {
        {
            lock_guard<mutex> lock(mtx);
            tasks.push([id] {
                string result = httpClient.get("/api/data/" + to_string(id));
                process(result);
            });
        }
        cv.notify_one();
    }

    {
        lock_guard<mutex> lock(mtx);
        shutdown = true;
    }
    cv.notify_all();
    for (auto& c : carriers) c.join();

    cout << "Concurrent tasks submitted: " << TASKS << endl;
    cout << "Carrier threads doing the work: " << CARRIER_THREADS << endl;
    cout << "Tasks processed: " << processed.load() << endl;
    cout << "Bytes received: " << bytesReceived.load() << endl;
    return 0;
}

```

**go**

```go
package main

import (
	"fmt"
	"runtime"
	"strconv"
	"sync"
	"sync/atomic"
)

const carrierThreads = 4
const tasks = 10000

type HttpClient struct{}

func (h *HttpClient) Get(path string) string {
	runtime.Gosched()
	return "Response for " + path
}

var httpClient = &HttpClient{}
var processed int64
var bytesReceived int64

func process(result string) {
	atomic.AddInt64(&processed, 1)
	atomic.AddInt64(&bytesReceived, int64(len(result)))
}

func main() {
	executor := make(chan func(), tasks)
	var wg sync.WaitGroup
	for t := 0; t < carrierThreads; t++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for task := range executor {
				task()
			}
		}()
	}

	for i := 0; i < tasks; i++ {
		id := i
		executor <- func() {
			result := httpClient.Get("/api/data/" + strconv.Itoa(id))
			process(result)
		}
	}
	close(executor)
	wg.Wait()

	fmt.Println("Concurrent tasks submitted: " + strconv.Itoa(tasks))
	fmt.Println("Carrier threads doing the work: " + strconv.Itoa(carrierThreads))
	fmt.Println("Tasks processed: " + strconv.FormatInt(atomic.LoadInt64(&processed), 10))
	fmt.Println("Bytes received: " + strconv.FormatInt(atomic.LoadInt64(&bytesReceived), 10))
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Threading;

class HttpClient
{
    public string Get(string path)
    {
        Thread.Yield();
        return "Response for " + path;
    }
}

class Program
{
    const int CarrierThreads = 4;
    const int TaskCount = 10000;
    static readonly HttpClient httpClient = new HttpClient();
    static int processed = 0;
    static long bytesReceived = 0;

    static void Process(string result)
    {
        Interlocked.Increment(ref processed);
        Interlocked.Add(ref bytesReceived, result.Length);
    }

    static void Main(string[] args)
    {
        Queue<Action> tasks = new Queue<Action>();
        object mtx = new object();
        bool shutdown = false;
        List<Thread> carriers = new List<Thread>();

        for (int t = 0; t < CarrierThreads; t++)
        {
            Thread carrier = new Thread(() =>
            {
                while (true)
                {
                    Action task;
                    lock (mtx)
                    {
                        while (!shutdown && tasks.Count == 0)
                        {
                            Monitor.Wait(mtx);
                        }
                        if (tasks.Count == 0)
                        {
                            return;
                        }
                        task = tasks.Dequeue();
                    }
                    task();
                }
            });
            carriers.Add(carrier);
            carrier.Start();
        }

        for (int i = 0; i < TaskCount; i++)
        {
            int id = i;
            lock (mtx)
            {
                tasks.Enqueue(() =>
                {
                    string result = httpClient.Get("/api/data/" + id);
                    Process(result);
                });
                Monitor.Pulse(mtx);
            }
        }

        lock (mtx)
        {
            shutdown = true;
            Monitor.PulseAll(mtx);
        }
        foreach (Thread carrier in carriers)
        {
            carrier.Join();
        }

        Console.WriteLine("Concurrent tasks submitted: " + TaskCount);
        Console.WriteLine("Carrier threads doing the work: " + CarrierThreads);
        Console.WriteLine("Tasks processed: " + processed);
        Console.WriteLine("Bytes received: " + Interlocked.Read(ref bytesReceived));
    }
}

```

makes an HTTP request to an external service and waits for the response.

**java**

```java
public class Main {
    public static void main(String[] args) {
        HttpClient httpClient = new HttpClient();
        int id = 42;
        String result = httpClient.get("/api/data/" + id);
        System.out.println(result);
    }
}

class HttpClient {
    String get(String path) {
        try {
            Thread.sleep(5);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        return "Response for " + path;
    }
}

```

**python**

```python
import time


class HttpClient:
    def get(self, path):
        time.sleep(0.005)
        return "Response for " + path


def main():
    http_client = HttpClient()
    id = 42
    result = http_client.get("/api/data/" + str(id))
    print(result)


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <chrono>
#include <iostream>
#include <string>
#include <thread>

using namespace std;

class HttpClient {
public:
    string get(const string& path) {
        this_thread::sleep_for(chrono::milliseconds(5));
        return "Response for " + path;
    }
};

int main() {
    HttpClient httpClient;
    int id = 42;
    string result = httpClient.get("/api/data/" + to_string(id));
    cout << result << endl;
    return 0;
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"time"
)

type HttpClient struct{}

func (h *HttpClient) Get(path string) string {
	time.Sleep(5 * time.Millisecond)
	return "Response for " + path
}

func main() {
	httpClient := &HttpClient{}
	id := 42
	result := httpClient.Get("/api/data/" + strconv.Itoa(id))
	fmt.Println(result)
}

```

**csharp**

```csharp
using System;
using System.Threading;

class HttpClient
{
    public string Get(string path)
    {
        Thread.Sleep(5);
        return "Response for " + path;
    }
}

class Program
{
    static void Main(string[] args)
    {
        HttpClient httpClient = new HttpClient();
        int id = 42;
        string result = httpClient.Get("/api/data/" + id);
        Console.WriteLine(result);
    }
}

```

While this request is waiting on network I/O, the **virtual thread is blocked**, but the underlying OS thread is released and can be used to run other tasks.

This allows thousands of requests to be in progress concurrently, even though only a small number of OS threads are actually executing code.

---

## 8. Parallelism without much concurrency: a flat array sum

Summing a large array by splitting it into four chunks and giving each chunk to a separate core is parallelism in its purest form. There's no interleaving decision, no scheduler juggling tasks each worker just runs straight through its chunk independently and the results are combined at the end.

**java**

```java
import java.util.Arrays;
import java.util.concurrent.ForkJoinPool;
import java.util.concurrent.RecursiveTask;
import java.util.concurrent.atomic.AtomicInteger;

public class Main {
    public static void main(String[] args) {
        long[] data = new long[1_000_000];
        for (int i = 0; i < data.length; i++) {
            data[i] = i + 1;
        }

        long sum = Arrays.stream(data)
            .parallel()
            .sum();
        System.out.println("Parallel stream sum: " + sum);

        long forkJoinSum = ForkJoinPool.commonPool().invoke(new SumTask(data, 0, data.length));
        System.out.println("Fork/join sum: " + forkJoinSum);
        System.out.println("Chunks summed directly: " + SumTask.chunks.get());
        System.out.println("Both match: " + (sum == forkJoinSum));
    }
}

class SumTask extends RecursiveTask<Long> {
    static final int THRESHOLD = 125_000;
    static final AtomicInteger chunks = new AtomicInteger();
    private final long[] data;
    private final int start;
    private final int end;

    SumTask(long[] data, int start, int end) {
        this.data = data;
        this.start = start;
        this.end = end;
    }

    private long sumDirectly() {
        chunks.incrementAndGet();
        long total = 0;
        for (int i = start; i < end; i++) {
            total += data[i];
        }
        return total;
    }

    protected Long compute() {
        int length = end - start;
        if (length <= THRESHOLD) return sumDirectly();
        int mid = start + length / 2;
        SumTask left = new SumTask(data, start, mid);
        SumTask right = new SumTask(data, mid, end);
        left.fork();
        return right.compute() + left.join();
    }
}

```

**python**

```python
import threading
from concurrent.futures import ThreadPoolExecutor


def parallel_sum(data, num_workers=8):
    chunk_size = len(data) // num_workers
    bounds = []
    for t in range(num_workers):
        start = t * chunk_size
        end = len(data) if t == num_workers - 1 else start + chunk_size
        bounds.append((start, end))
    with ThreadPoolExecutor(max_workers=num_workers) as executor:
        partial_sums = list(executor.map(lambda b: sum(data[b[0]:b[1]]), bounds))
    return sum(partial_sums)


class SumTask:
    THRESHOLD = 125_000
    chunks = 0
    chunks_lock = threading.Lock()

    def __init__(self, data, start, end):
        self.data = data
        self.start = start
        self.end = end
        self.result = 0
        self.thread = None

    def sum_directly(self):
        with SumTask.chunks_lock:
            SumTask.chunks += 1
        return sum(self.data[self.start:self.end])

    def fork(self):
        def run():
            self.result = self.compute()
        self.thread = threading.Thread(target=run)
        self.thread.start()

    def join(self):
        self.thread.join()
        return self.result

    def compute(self):
        length = self.end - self.start
        if length <= SumTask.THRESHOLD:
            return self.sum_directly()
        mid = self.start + length // 2
        left = SumTask(self.data, self.start, mid)
        right = SumTask(self.data, mid, self.end)
        left.fork()
        return right.compute() + left.join()


def main():
    data = [i + 1 for i in range(1_000_000)]

    total = parallel_sum(data)
    print("Parallel stream sum: " + str(total))

    fork_join_sum = SumTask(data, 0, len(data)).compute()
    print("Fork/join sum: " + str(fork_join_sum))
    print("Chunks summed directly: " + str(SumTask.chunks))
    print("Both match: " + ("true" if total == fork_join_sum else "false"))


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <atomic>
#include <future>
#include <iostream>
#include <thread>
#include <vector>

using namespace std;

long long sumChunk(const vector<long long>& data, size_t start, size_t end) {
    long long total = 0;
    for (size_t i = start; i < end; i++) total += data[i];
    return total;
}

long long parallelSum(const vector<long long>& data) {
    const int numThreads = 8;
    size_t chunkSize = data.size() / numThreads;
    vector<thread> workers;
    vector<long long> partialSums(numThreads, 0);

    for (int t = 0; t < numThreads; t++) {
        size_t start = t * chunkSize;
        size_t end = (t == numThreads - 1) ? data.size() : start + chunkSize;
        workers.emplace_back([&, t, start, end] {
            partialSums[t] = sumChunk(data, start, end);
        });
    }
    for (auto& w : workers) w.join();

    long long total = 0;
    for (long long p : partialSums) total += p;
    return total;
}

class SumTask {
public:
    static const size_t THRESHOLD = 125000;
    static atomic<int> chunks;

    SumTask(const vector<long long>& data, size_t start, size_t end) : data(data), start(start), end(end) {}

    void fork() {
        pending = async(launch::async, [this] { return compute(); });
    }

    long long join() {
        return pending.get();
    }

    long long compute() {
        size_t length = end - start;
        if (length <= THRESHOLD) return sumDirectly();
        size_t mid = start + length / 2;
        SumTask left(data, start, mid);
        SumTask right(data, mid, end);
        left.fork();
        return right.compute() + left.join();
    }

private:
    const vector<long long>& data;
    size_t start;
    size_t end;
    future<long long> pending;

    long long sumDirectly() {
        chunks++;
        return sumChunk(data, start, end);
    }
};

atomic<int> SumTask::chunks(0);

int main() {
    vector<long long> data(1000000);
    for (size_t i = 0; i < data.size(); i++) data[i] = (long long)i + 1;

    long long sum = parallelSum(data);
    cout << "Parallel stream sum: " << sum << endl;

    SumTask root(data, 0, data.size());
    long long forkJoinSum = root.compute();
    cout << "Fork/join sum: " << forkJoinSum << endl;
    cout << "Chunks summed directly: " << SumTask::chunks.load() << endl;
    cout << "Both match: " << (sum == forkJoinSum ? "true" : "false") << endl;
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

func sumChunk(data []int64, start, end int) int64 {
	var total int64
	for i := start; i < end; i++ {
		total += data[i]
	}
	return total
}

func parallelSum(data []int64) int64 {
	const numWorkers = 8
	chunkSize := len(data) / numWorkers
	partialSums := make([]int64, numWorkers)
	var wg sync.WaitGroup
	for t := 0; t < numWorkers; t++ {
		start := t * chunkSize
		end := start + chunkSize
		if t == numWorkers-1 {
			end = len(data)
		}
		wg.Add(1)
		go func(t, start, end int) {
			defer wg.Done()
			partialSums[t] = sumChunk(data, start, end)
		}(t, start, end)
	}
	wg.Wait()

	var total int64
	for _, p := range partialSums {
		total += p
	}
	return total
}

const threshold = 125000

var chunks int64

type SumTask struct {
	data    []int64
	start   int
	end     int
	pending chan int64
}

func NewSumTask(data []int64, start, end int) *SumTask {
	return &SumTask{data: data, start: start, end: end}
}

func (s *SumTask) sumDirectly() int64 {
	atomic.AddInt64(&chunks, 1)
	return sumChunk(s.data, s.start, s.end)
}

func (s *SumTask) Fork() {
	s.pending = make(chan int64, 1)
	go func() {
		s.pending <- s.Compute()
	}()
}

func (s *SumTask) Join() int64 {
	return <-s.pending
}

func (s *SumTask) Compute() int64 {
	length := s.end - s.start
	if length <= threshold {
		return s.sumDirectly()
	}
	mid := s.start + length/2
	left := NewSumTask(s.data, s.start, mid)
	right := NewSumTask(s.data, mid, s.end)
	left.Fork()
	return right.Compute() + left.Join()
}

func main() {
	data := make([]int64, 1000000)
	for i := range data {
		data[i] = int64(i + 1)
	}

	sum := parallelSum(data)
	fmt.Printf("Parallel stream sum: %d\n", sum)

	forkJoinSum := NewSumTask(data, 0, len(data)).Compute()
	fmt.Printf("Fork/join sum: %d\n", forkJoinSum)
	fmt.Printf("Chunks summed directly: %d\n", atomic.LoadInt64(&chunks))
	fmt.Printf("Both match: %t\n", sum == forkJoinSum)
}

```

**csharp**

```csharp
using System;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

class SumTask
{
    public const int Threshold = 125000;
    public static int Chunks = 0;
    private readonly long[] data;
    private readonly int start;
    private readonly int end;
    private Task<long> pending;

    public SumTask(long[] data, int start, int end)
    {
        this.data = data;
        this.start = start;
        this.end = end;
    }

    private long SumDirectly()
    {
        Interlocked.Increment(ref Chunks);
        long total = 0;
        for (int i = start; i < end; i++)
        {
            total += data[i];
        }
        return total;
    }

    public void Fork()
    {
        pending = Task.Run(() => Compute());
    }

    public long Join()
    {
        return pending.Result;
    }

    public long Compute()
    {
        int length = end - start;
        if (length <= Threshold)
        {
            return SumDirectly();
        }
        int mid = start + length / 2;
        SumTask left = new SumTask(data, start, mid);
        SumTask right = new SumTask(data, mid, end);
        left.Fork();
        return right.Compute() + left.Join();
    }
}

class Program
{
    static void Main(string[] args)
    {
        long[] data = new long[1000000];
        for (int i = 0; i < data.Length; i++)
        {
            data[i] = i + 1;
        }

        long sum = data
            .AsParallel()
            .Sum();
        Console.WriteLine("Parallel stream sum: " + sum);

        long forkJoinSum = new SumTask(data, 0, data.Length).Compute();
        Console.WriteLine("Fork/join sum: " + forkJoinSum);
        Console.WriteLine("Chunks summed directly: " + SumTask.Chunks);
        Console.WriteLine("Both match: " + (sum == forkJoinSum ? "true" : "false"));
    }
}

```

Splits the large array into multiple chunks and distributes them across available CPU cores.

**java**

```java
import java.util.Arrays;

public class Main {
    public static void main(String[] args) {
        long[] data = new long[1_000_000];
        for (int i = 0; i < data.length; i++) {
            data[i] = i + 1;
        }

        long sum = Arrays.stream(data)
            .parallel()
            .sum();

        System.out.println("Sum of 1 to " + data.length + ": " + sum);
    }
}

```

**python**

```python
from concurrent.futures import ThreadPoolExecutor


def parallel_sum(data, parts=8):
    chunk_size = len(data) // parts
    chunks = []
    for t in range(parts):
        start = t * chunk_size
        end = len(data) if t == parts - 1 else start + chunk_size
        chunks.append(data[start:end])
    with ThreadPoolExecutor(max_workers=parts) as executor:
        return sum(executor.map(sum, chunks))


def main():
    data = [i + 1 for i in range(1_000_000)]

    total = parallel_sum(data)

    print("Sum of 1 to " + str(len(data)) + ": " + str(total))


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <future>
#include <iostream>
#include <numeric>
#include <vector>

using namespace std;

long long parallelSum(const vector<long long>& data) {
    const size_t parts = 8;
    size_t chunkSize = data.size() / parts;
    vector<future<long long>> partials;
    for (size_t t = 0; t < parts; t++) {
        auto first = data.begin() + t * chunkSize;
        auto last = (t == parts - 1) ? data.end() : first + chunkSize;
        partials.push_back(async(launch::async, [first, last] { return accumulate(first, last, 0LL); }));
    }
    long long total = 0;
    for (auto& p : partials) total += p.get();
    return total;
}

int main() {
    vector<long long> data(1000000);
    iota(data.begin(), data.end(), 1LL);

    long long sum = parallelSum(data);

    cout << "Sum of 1 to " << data.size() << ": " << sum << endl;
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

func parallelSum(data []int64) int64 {
	const parts = 8
	chunkSize := len(data) / parts
	partials := make([]int64, parts)
	var wg sync.WaitGroup
	for t := 0; t < parts; t++ {
		start := t * chunkSize
		end := start + chunkSize
		if t == parts-1 {
			end = len(data)
		}
		wg.Add(1)
		go func(t, start, end int) {
			defer wg.Done()
			var total int64
			for i := start; i < end; i++ {
				total += data[i]
			}
			partials[t] = total
		}(t, start, end)
	}
	wg.Wait()

	var sum int64
	for _, p := range partials {
		sum += p
	}
	return sum
}

func main() {
	data := make([]int64, 1000000)
	for i := range data {
		data[i] = int64(i + 1)
	}

	sum := parallelSum(data)

	fmt.Printf("Sum of 1 to %d: %d\n", len(data), sum)
}

```

**csharp**

```csharp
using System;
using System.Linq;

class Program
{
    static void Main(string[] args)
    {
        long[] data = new long[1000000];
        for (int i = 0; i < data.Length; i++)
        {
            data[i] = i + 1;
        }

        long sum = data
            .AsParallel()
            .Sum();

        Console.WriteLine("Sum of 1 to " + data.Length + ": " + sum);
    }
}

```

Each core calculates the sum of its assigned chunk simultaneously, and once all cores finish, the partial sums are combined to produce the final result. This is an example of **parallelism**, where multiple CPU cores perform computation at the same time.

---

## 9. Concurrency Yes, parallelism No (for pure Python)

CPython's Global Interpreter Lock allows only one thread to execute Python bytecode at a time, regardless of how many cores are available.

This makes `threading` in Python excellent for concurrency particularly I/O-bound work where threads spend most of their time waiting but useless for parallelizing CPU-bound pure Python code.

The workaround for CPU-bound work is `multiprocessing`, which sidesteps the GIL entirely by using separate processes, each with its own interpreter and memory space.

- Threading for I/O-bound work: **network calls, file reads, database queries. Threads release the GIL while waiting on I/O, so other threads run genuine concurrency, useful speedup.
- Threading for CPU-bound pure Python: **a tight loop doing arithmetic in pure Python gets no speedup from threads the GIL serializes byte code execution regardless of thread count.
- Multiprocessing for CPU-bound work: **separate processes, separate interpreters, separate GILs genuine parallelism across cores. Costs more memory and IPC overhead than threads.
- NumPy/native extensions release the GIL internally: **a call into NumPy's C layer can run on multiple cores even from threading, because the GIL is released for the duration of the native computation.

---

## 9. Java and C++:  Both threading and parallelism work directly

Neither Java nor C++ has a global interpreter lock. An OS thread in either language can run on its own core fully independently of every other thread, so multithreading genuinely parallelizes CPU-bound work no separate-process workaround required.

The trade-off moves entirely onto the programmer: more concurrency primitives are exposed (locks, atomics, memory barriers), and getting them wrong produces data races that the GIL would have prevented by accident in Python.

---

## 10. Why this distinction matters for LLD

- Choosing a concurrency model **I/O-bound service → async or thread-per-request (concurrency). CPU-bound batch job → multiprocessing or a thread pool on a non-GIL language (parallelism).
- Sizing thread/worker pools **For I/O-bound concurrency, pool size can exceed core count (threads spend time waiting). For CPU-bound parallelism, pool size should roughly match core count more workers than cores just adds context-switch overhead.
- Reasoning about correctness **Concurrency bugs (races, deadlocks) can occur even on a single core via interleaving. Parallelism doesn't introduce new categories of bugs beyond what concurrency already has it just makes them more likely to actually trigger.
- Capacity planning **Adding more concurrent tasks to a system with no spare parallel capacity doesn't increase throughput it increases context-switching overhead and latency per task. Know whether your bottleneck is structural or computational.

---

## 11. Common mistakes

**Mistake 1: assuming more threads means more speed**Adding threads to a CPU-bound pure Python program does nothing for throughput because of the GIL and even in Java or C++, adding far more threads than available cores adds scheduling overhead without adding real parallel capacity. Match worker count to the actual bottleneck.

**Mistake 2: using multiprocessing for I/O-bound work**Spinning up a process pool to handle network requests pays the overhead of process creation and inter-process communication for work that didn't need isolation in the first place. Threads or async would have been cheaper and just as effective, since the bottleneck is waiting, not computing.

**Mistake 3: treating async as "automatically parallel"**A function marked`async`in Python or backed by a single-threaded event loop in C++ does not run on multiple cores by default. CPU-heavy work inside an async function blocks the entire event loop every other "concurrent" task stalls until it finishes.

**Mistake 4: ignoring synchronization because "it's concurrent, not parallel"**Even on a single core, interleaved execution can produce race conditions if a context switch happens in the middle of a non-atomic read-modify-write. Concurrency requires the same correctness discipline as parallelism locks, atomics, or immutable data even without multiple cores in play.

---

## 12. Quick reference

- Concurrency: **Structural: dealing with multiple tasks by interleaving. Possible on one core. Threads, coroutines, async/await, event loops.
- Parallelism: **Execution: tasks running at the literal same instant. Requires multiple cores. Multiprocessing, parallel streams, GPUs.
- Can have both: **Multiple threads (parallel across cores), each running an event loop (concurrent within itself) the common real-world case.
- Python's GIL: **Threading = concurrency only for pure Python CPU work. Multiprocessing = real parallelism. I/O-bound threading works fine either way.
- Java / C++: **No GIL threads parallelize CPU-bound work directly. More power, more responsibility for correct synchronization.
- Pick by bottleneck **Waiting on I/O → concurrency (async/threads). Crunching numbers → parallelism (processes/multicore threads).

---

## 13. Remember

**Before "Concurrency without Parallelism"**

Imagine a restaurant with a single waiter serving hundreds of customers. The waiter cannot serve everyone at the exact same moment, but while one customer is deciding what to order, the waiter takes orders from another table. By constantly switching attention between customers, many requests are handled efficiently even though only one waiter is working. This is concurrency without parallelism.

**Before "Parallelism without Much Concurrency"**

Imagine a warehouse that needs to count one million packages. Instead of one worker counting everything, the packages are divided into four sections and assigned to four workers. Each worker counts their section independently, and the results are combined at the end. Everyone is working at the same time on different pieces of the same problem. This is parallelism in its purest form.
