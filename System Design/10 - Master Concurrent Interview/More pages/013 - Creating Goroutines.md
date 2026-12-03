# Creating Goroutines

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/go-creating-goroutines

*Picture a Go program that launches ten thousand goroutines to handle ten thousand simultaneous network connections without a second thought. That is something that would require careful thread pool tuning in most other languages covered in this course. Go was designed from the very beginning around exactly this kind of massive concurrency being the normal case rather than the exception and the go keyword sits right at the center of that design. This topic covers exactly how goroutines get created how astonishingly cheap they actually are compared with an operating system thread and the small set of everyday mistakes that catch nearly every engineer coming to Go from a more traditional threading background.*

---

## 1. The Go Keyword

Placing the go keyword directly before a function call launches that call as an independent goroutine and immediately continues executing the next line without waiting for it to finish at all.

![The go keyword being placed before a function call which spawns a new goroutine while the calling code continues executing the very next line immediately](../images/go-creating-goroutines/1788706719434-148352426.png)

**go**

```go
func downloadFile(url string) {
    fmt.Println("downloading", url)
}

go downloadFile("https://example.com/file")
fmt.Println("this line runs immediately, not after the download")
```

*The go keyword launching a function as an independent goroutine while the calling code continues immediately*

---

## 2. What A Goroutine Actually Is

A goroutine is a lightweight function managed entirely by the Go runtime rather than the operating system and starts with a growable stack only a few kilobytes in size compared with roughly one megabyte for a typical operating system thread.

![An operating system thread reserving roughly one megabyte of stack memory compared with a goroutine starting with only a few kilobytes in a growable stack](../images/go-creating-goroutines/1788706720329-782511823.png)

> 💡 **Definition**
> 
> A goroutine is a lightweight function scheduled by the Go runtime onto a small number of real operating system threads rather than requiring its own dedicated thread.

---

## 3. Why Goroutines Are So Cheap

Because a goroutine's stack starts tiny and grows automatically only as needed a single Go program can comfortably run hundreds of thousands of goroutines at once on hardware that could never support anywhere near that many raw operating system threads.

---

## 4. Goroutines Are Not Threads Directly

Many goroutines are multiplexed onto a much smaller number of real operating system threads by the Go scheduler. This mirrors the exact same carrier thread relationship covered for Java's virtual threads earlier in this course.

> **Coming Later**
> 
> Exactly how the Go scheduler multiplexes goroutines onto operating system threads gets its own complete dedicated topic immediately after this one.

---

## 5. Goroutines Have No Return Value Directly

A goroutine launched with go cannot return a value directly to the caller the way an ordinary function call can since the calling code has already moved on before the goroutine even finishes running.

Getting a result back out of a goroutine requires an explicit channel covered in its own dedicated topic shortly which is precisely the idiomatic Go way to communicate between goroutines safely.

---

## 6. Waiting For Goroutines With WaitGroup

Sync dot WaitGroup lets the main goroutine wait for a group of other goroutines to finish by incrementing a counter before launching each one and calling Done inside each goroutine once its own work completes.

![The main goroutine blocking on Wait until several other goroutines each call Done bringing the shared WaitGroup counter down to zero](../images/go-creating-goroutines/1788706720963-869126821.png)

**go**

```go
var wg sync.WaitGroup
for i := 0; i < 3; i++ {
    wg.Add(1)
    go func() {
        defer wg.Done()
        doWork()
    }()
}
wg.Wait()
```

*Launching three goroutines and waiting for all of them to finish before the main goroutine continues*

---

## 7. The Classic Loop Variable Capture Mistake

Before Go one point twenty two every goroutine launched inside a for loop that referenced the loop variable directly captured the exact same shared variable. This almost always produced the same final value in every goroutine rather than the distinct value each iteration actually intended.

![A for loop variable being captured by reference so every launched goroutine shares the exact same variable compared with explicitly passing that variable as an argument so each goroutine gets its own independent copy](../images/go-creating-goroutines/1788706721614-153656506.png)

**go**

```go
// the classic bug on older Go versions
for i := 0; i < 3; i++ {
    go func() {
        fmt.Println(i) // often prints 3, 3, 3 instead of 0, 1, 2
    }()
}

// the fix that always works
for i := 0; i < 3; i++ {
    go func(i int) {
        fmt.Println(i)
    }(i)
}
```

*Passing the loop variable explicitly as an argument gives each goroutine its own independent copy rather than sharing the loop's single variable*

---

## 8. Why Go One Point Twenty Two Changed This

Starting with that release the language itself changed loop variable semantics so each iteration gets its own fresh variable automatically. This fixes the classic mistake at the language level for any code compiled against that version or later.

---

## 9. Panics Inside A Goroutine

An unrecovered panic inside any single goroutine crashes the entire program immediately regardless of how many other goroutines are still running. This is notably stricter than the silent termination behavior covered in some other languages in this course.

![A panic inside a goroutine either being caught by a deferred recover call inside that same goroutine or crashing the entire program immediately if no such recovery was set up](../images/go-creating-goroutines/1788706722246-693181191.png)

**go**

```go
func safeWorker() {
    defer func() {
        if r := recover(); r != nil {
            log.Println("recovered from panic:", r)
        }
    }()
    riskyWork()
}

go safeWorker()
```

*A deferred recover call catching a panic inside this specific goroutine before it can crash the entire program*

---

## 10. Recover Only Works In The Same Goroutine

A deferred recover call only catches a panic occurring within that exact same goroutine. It cannot catch a panic thrown by a completely different goroutine which is precisely why every goroutine that might panic needs its own recovery logic.

---

## 11. Sync Dot Once For One Time Initialization

Sync dot Once guarantees a piece of initialization code runs exactly one time no matter how many goroutines call it concurrently. This is Go's idiomatic answer to the lazy singleton pattern covered in the Java and C sharp memory model topics of this course.

**go**

```go
var once sync.Once
var instance *Singleton

func GetInstance() *Singleton {
    once.Do(func() {
        instance = &Singleton{}
    })
    return instance
}
```

*Guaranteeing the singleton is constructed exactly once regardless of how many goroutines call GetInstance concurrently*

---

## 12. Goroutine Leaks

A goroutine blocked forever on a channel operation that will never complete never gets cleaned up automatically and simply accumulates as a leak. This is the Go specific equivalent of the thread leakage concern covered earlier in this course.

**go**

```go
func leaky() {
    ch := make(chan int)
    go func() {
        val := <-ch // blocks forever since nothing ever sends on ch
    }()
} // the goroutine above leaks permanently every time leaky is called
```

*A goroutine that blocks forever on an unbuffered channel with no sender, leaking silently every time this function runs*

---

## 13. Detecting Goroutine Leaks

Runtime dot NumGoroutine reports how many goroutines are currently alive and watching that number grow steadily over time in a long running service is one of the simplest ways to catch a leak before it becomes a production incident.

**go**

```go
fmt.Println("active goroutines:", runtime.NumGoroutine())
```

*A quick diagnostic check that becomes especially useful when monitored over time in a long running service*

---

## 14. Debugging Goroutines With Pprof

The net http pprof package exposes a live endpoint showing every currently running goroutine along with its full stack trace. This is the standard way to diagnose exactly where a suspected leak or deadlock is stuck in a running Go service.

---

## 15. A Preview Of Select And Context

The select statement for coordinating multiple channels and the context package for propagating cancellation and deadlines across goroutines both get their own complete dedicated coverage shortly. Together they round out the everyday goroutine coordination toolkit beyond WaitGroup alone.

> **Coming Later**
> 
> Channels select and the context package together form the idiomatic Go answer to nearly every coordination problem covered so far in this course through locks and condition variables in other languages.

---

## 16. Errgroup For Coordinated Goroutines With Errors

The widely used golang.org/x/sync/errgroup package extends the WaitGroup idea by also propagating the first error any goroutine in the group returns and optionally cancelling the rest. This is the closest Go equivalent to Java's structured concurrency covered in the virtual threads topic.

**go**

```go
var g errgroup.Group
for _, url := range urls {
    url := url
    g.Go(func() error {
        return fetch(url)
    })
}
if err := g.Wait(); err != nil {
    log.Fatal(err)
}
```

*Launching several goroutines together and capturing the first error any of them returns through errgroup*

---

## 17. GOMAXPROCS And True Parallelism

GOMAXPROCS controls how many operating system threads the Go runtime actually uses to run goroutines in true parallel and defaults to the number of available CPU cores on the machine.

![The GOMAXPROCS setting controlling how many real operating system threads the Go runtime uses to run goroutines in genuine parallel execution](../images/go-creating-goroutines/1788706722831-866287028.png)

**go**

```go
runtime.GOMAXPROCS(4) // explicitly limit to four OS threads running goroutines in parallel
```

*Explicitly capping how many operating system threads the runtime uses, though the default core count is almost always the right choice*

---

## 18. Goroutines Versus Threads In Other Languages

Unlike raw threads covered throughout this course in Java C plus plus and C sharp goroutines are managed entirely by the Go runtime's own cooperative scheduler rather than by the operating system directly. This is closer in spirit to Java's virtual threads than to any traditional platform thread.

---

## 19. Race Conditions Still Apply To Goroutines

Every classic race condition covered earlier in this course can still happen between goroutines touching the same shared memory without proper synchronization since goroutines are still genuinely concurrent and Go provides no automatic protection against this on its own.

**go**

```go
counter := 0
for i := 0; i < 1000; i++ {
    go func() {
        counter++ // classic race condition, needs a mutex or atomic operation
    }()
}
```

*A shared counter incremented from many goroutines with no synchronization, racing exactly like an unprotected counter would in any other language*

---

## 20. The Race Detector

Go ships with a built in race detector activated through the dash race flag that instruments memory access at compile time and flags exactly this kind of unsynchronized concurrent access during testing.

**bash**

```bash
go test -race ./...
go run -race main.go
```

*Running tests or a program with the race detector enabled to catch unsynchronized concurrent memory access automatically*

---

## 21. Real World Example A Concurrent Web Crawler

A crawler launching one goroutine per page fetch and collecting results through a channel and a WaitGroup can comfortably handle thousands of simultaneous fetches on hardware that would struggle badly with an equivalent number of raw operating system threads.

---

## 22. Real World Example A Web Server Handling Requests

Go's standard library HTTP server automatically launches one goroutine per incoming request. This is exactly why Go became a popular choice for building highly concurrent network services without engineers needing to manage a thread pool manually at all.

---

## 23. Real World Example Coordinated Parallel Fetches With Errgroup

A service that needs to fetch data from five independent APIs and fail fast the instant any single one of them errors is a textbook errgroup use case rather than manually wiring a WaitGroup alongside separate error handling logic.

---

## 24. Common Mistakes Engineers Make

- Forgetting that a goroutine cannot return a value directly and needs a channel to communicate its result back
- Launching goroutines inside a loop on an older Go version without passing the loop variable explicitly as an argument
- Letting a panic inside a goroutine crash the entire program instead of setting up a deferred recover
- Assuming goroutines are automatically safe from race conditions simply because they are lightweight
- Launching a goroutine that blocks forever on a channel with no possible sender and leaking it silently
- Never running tests with the race detector enabled and missing an unsynchronized access until production

---

## 25. A Short Checklist Before Shipping Goroutine Based Code

1. Confirm every launched goroutine has a clear path to actually finishing rather than blocking forever
2. Confirm every goroutine that might panic has its own deferred recover if a crash is unacceptable
3. Run the test suite with the race detector enabled at least occasionally in continuous integration
4. Confirm loop variables are captured correctly for the Go version the project actually targets

---

## 26. Why Interviewers Test This

This topic checks whether a candidate understands what makes goroutines genuinely different from threads in other languages rather than treating the go keyword as some kind of magic performance trick.

A strong candidate can explain precisely why the classic loop variable capture bug happened on older Go versions and how it was fixed.

---

## 27. How To Explain This Cleanly In An Interview

1. Define a goroutine as a lightweight function managed by the Go runtime rather than the operating system directly
2. Explain that goroutines start with a tiny growable stack which is why so many can run at once
3. Mention WaitGroup as the standard tool for waiting on a group of goroutines to finish
4. Explain that an unrecovered panic inside any goroutine crashes the entire program

---

## 28. Common Misconceptions

- Goroutines are not automatically immune to race conditions despite being lightweight and cheap to create
- A goroutine cannot return a value directly to its caller and requires a channel to communicate a result
- Recover only catches a panic within the exact same goroutine and never one from a different goroutine
- GOMAXPROCS does not limit how many goroutines can exist and only limits how many run in true parallel at once

---

## 29. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why can a single Go program comfortably run far more goroutines than an equivalent number of raw threads
2. Why did the classic for loop goroutine bug happen on older versions of Go
3. Why does an unrecovered panic in one goroutine crash the entire program rather than just that goroutine
4. What tool does Go provide specifically for detecting unsynchronized concurrent memory access

> 💡 **Self Check**
> 
> If you can explain why goroutines are cheap in terms of their growable stack size rather than just calling them lightweight you have genuinely internalized this topic.

---

## 30. Key Terminology Recap

- A goroutine is a lightweight function scheduled by the Go runtime with a small growable stack
- The go keyword launches a function as an independent goroutine without waiting for it to finish
- WaitGroup lets the main goroutine wait for a group of other goroutines to finish
- GOMAXPROCS controls how many operating system threads actually run goroutines in true parallel

---

## 31. Key Takeaway

1. Goroutines are dramatically cheaper than raw operating system threads which is why Go encourages massive concurrency
2. A goroutine communicates its result back only through an explicit channel rather than a direct return value
3. Every classic race condition and panic handling concern from earlier in this course still applies to goroutines
4. The next topic explains exactly how the Go scheduler multiplexes goroutines onto real operating system threads
