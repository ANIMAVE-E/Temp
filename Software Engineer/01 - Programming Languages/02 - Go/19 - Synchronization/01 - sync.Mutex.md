# sync.Mutex

*Go › Synchronization*

Source: https://algorithmxlr8.io/languages/go/module-19-synchronization/go-sync-mutex

A `sync.Mutex` is a lock that lets only one goroutine at a time run a piece of code. When many goroutines touch the same map or counter you wrap that touch with `Lock` and `Unlock` and the data stays correct. The name comes from mutual exclusion.

![Three goroutines call Lock on one mutex which lets one of them at a time update the shared stock](../images/go-sync-mutex/overview.png)

*A mutex lets one goroutine at a time into the critical section*

In this lesson you will see why shared data breaks without a lock and how `Lock` and `Unlock` fix it. You will learn the standard pattern of a struct that owns its mutex and the common mistakes that cause deadlocks. A full program updates a shop stock from a hundred goroutines.

---

## 1. The Problem of Shared Data

Goroutines run at the same time and share memory. That is fast but it is also where bugs hide.

### 1.1 A story from Kottayam

> 💡 **Step by Step**
> 
> - Thomas runs a small banana chips factory in Kottayam that sells to forty bakeries.
> - His developer Anjali wrote a Go service where each bakery order runs in its own goroutine and adds to a shared stock map.
> - On a busy Saturday the totals came out lower than the packets that were actually packed.
> - Anjali found that two goroutines read the same old count and both wrote back their own result.
> - She added a `sync.Mutex` around the map and the totals matched the shelves from that day on.

### 1.2 Why updates get lost

A line like `count++` looks like one step. Inside the machine it reads the value and adds one and writes it back. If two goroutines read before either writes then one update vanishes. Writing to a Go map from two goroutines at once is worse because the runtime can stop the program with a fatal error.

![Without a mutex two goroutines read 10 and both write 11 while with a mutex the updates happen one after the other and reach 12](../images/go-sync-mutex/race.png)

*How a lost update happens and how a lock prevents it*

> 💡 **Think of It Like This**
> 
> Think of the single key to the storeroom at a village ration shop. Whoever holds the key goes in and counts the rice bags. Everyone else waits at the door until the key comes back.
> 
> **The storeroom is the shared data. The key is the mutex. Taking the key is `Lock` and handing it back is `Unlock`. The people waiting at the door are goroutines blocked inside Lock.**

---

## 2. Taking and Releasing the Lock

A mutex has two main methods and one rule.

| Method | What it does |
|---|---|
| `Lock()` | Takes the lock or waits until it is free |
| `Unlock()` | Releases the lock so one waiting goroutine can take it |
| `TryLock()` | Takes the lock only if it is free right now and reports success |
| Zero value | A free mutex that is ready to use with no setup |

The rule is simple. Every `Lock` must be followed by exactly one `Unlock` on every path through the code. The usual way to promise that is `defer`.

```go
mu.Lock()
defer mu.Unlock()
balance += amount
```

The code between `Lock` and `Unlock` is called the critical section. Keep it short. Do the slow work like network calls before you take the lock and only touch the shared data while you hold it.

---

## 3. How a Mutex Works Inside

A mutex is a small struct with a state field and a semaphore. You never touch those fields yourself.

![A free mutex is taken by A while B is parked and when A releases it B wakes up and holds it](../images/go-sync-mutex/states.png)

*What happens when a second goroutine asks for a held lock*

1. When the lock is free `Lock` flips the state with one atomic instruction and returns at once.
2. When the lock is held the caller spins for a very short time and then the runtime parks it.
3. A parked goroutine uses no CPU. It sits in a queue linked to that mutex.
4. `Unlock` clears the state and wakes one waiter.
5. If a waiter has waited more than one millisecond the mutex switches to starvation mode and hands the lock directly to the oldest waiter.

A mutex is not tied to a goroutine in Go. One goroutine may lock and another may call `Unlock`. That is legal but it makes code hard to follow so keep both calls in the same function.

---

## 4. The Struct That Owns Its Lock

Idiomatic Go puts the mutex inside the struct it protects. The field usually sits just above the fields it guards.

- Name the field `mu` and keep it unexported.
- Lock it inside every method that reads or writes the guarded fields.
- Use a pointer receiver so all callers share one mutex.
- Never copy a struct that holds a mutex after you start using it.

Copying is the quiet killer. A copy gets its own lock so two goroutines can hold two different locks over the same map. The tool `go vet` warns about this with its copylocks check.

---

## 5. Full Example

This program sends a hundred goroutines to add packets to one stock. It needs Go 1.22 or newer because it uses `range 100` and the per iteration loop variable.

```go
package main

import (
	"fmt"
	"sync"
)

type Stock struct {
	mu    sync.Mutex
	items map[string]int
}

func (s *Stock) Add(name string, qty int) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.items[name] += qty
}

func (s *Stock) Count(name string) int {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.items[name]
}

func main() {
	stock := &Stock{items: map[string]int{}}
	var wg sync.WaitGroup
	for i := range 100 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			if i%2 == 0 {
				stock.Add("banana chips", 2)
			} else {
				stock.Add("jackfruit chips", 1)
			}
		}()
	}
	wg.Wait()
	fmt.Println("banana chips:", stock.Count("banana chips"))
	fmt.Println("jackfruit chips:", stock.Count("jackfruit chips"))
	fmt.Println("total packets:", stock.Count("banana chips")+stock.Count("jackfruit chips"))
}
```

Save it as stock.go and run `go run -race stock.go` in a terminal. The race detector stays silent and the output never changes.

```plaintext
banana chips: 100
jackfruit chips: 50
total packets: 150
```

1. `Stock` holds the mutex right above the map it guards.
2. `Add` locks and defers `Unlock` and then changes the map.
3. The `Count` method also locks because reading while another goroutine writes is still a race.
4. Even values of `i` add two banana packets and odd values add one jackfruit packet.
5. Fifty even goroutines give 100 and fifty odd ones give 50 so the total is 150 every time.

Try these changes yourself.

- Remove the two lines with `mu` in `Add` and run with `-race` to see the report.
- Change the receiver of `Add` to a value receiver and run `go vet` to see the copylocks warning.
- Add a `Move` method that takes stock from one item to another under one lock.

---

## 6. Common Mistakes

Most mutex bugs fall into a few groups.

- Forgetting `Unlock` on an early exit. Use `defer` right after the lock.
- Locking the same mutex twice in one goroutine. Go mutexes are not reentrant so the second call blocks forever.
- Holding the lock during a slow network or disk call and making every other goroutine wait.
- Locking only the writes and leaving the reads unprotected.
- Passing the struct by value so each copy has its own separate lock.

> **Golden Rule**
> 
> Lock as late as you can and release as early as you can. Always pair each `Lock` with a deferred `Unlock` in the same function.

---

## 7. Interview Questions

These come up whenever an interviewer asks about Go concurrency.

| Question | Short answer |
|---|---|
| What is a critical section? | The code between `Lock` and `Unlock` that touches shared data |
| Is a Go mutex reentrant? | No. Locking it twice in one goroutine deadlocks |
| Why defer the release call? | It runs on every return path including a panic |
| Can you copy a struct with a mutex? | Not after use. The copy gets a separate lock and go vet warns |
| What is starvation mode? | After a long wait the lock is handed straight to the oldest waiter |

---

## 8. Quick Revision

Remember these points before the next lesson.

- A mutex lets one goroutine at a time into a critical section.
- Its zero value is a free lock ready to use.
- Pair every `Lock` with a deferred `Unlock`.
- Put the mutex inside the struct and use pointer receivers.
- Lock reads as well as writes and keep the locked part short.

The next lesson **sync.RWMutex** shows a lock that lets many readers in together while writers still get the room alone.

