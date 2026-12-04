# Atomic Operations

*Go › Synchronization*

Source: https://algorithmxlr8.io/languages/go/module-19-synchronization/go-atomic-operations

An atomic operation reads or changes one value in a single step that no other goroutine can split. The package `sync/atomic` gives you these steps for integers and booleans and pointers. For a simple counter or flag they are faster than a mutex because no goroutine ever has to sleep.

![Four gate goroutines call Add on one atomic counter and each add happens as one CPU instruction](../images/go-atomic-operations/overview.png)

*Many goroutines update one counter with atomic adds*

This lesson shows the typed atomic values added in Go 1.19 and the operations `Load` and `Store` and `Add` and `Swap` and `CompareAndSwap`. You will learn where atomics fit and where a mutex is still the right tool. A full program counts tickets from four entry gates.

---

## 1. When a Lock Feels Too Heavy

A mutex is great for guarding a group of fields. For one number that every request bumps it is more than you need.

### 1.1 A story from Kurukshetra

> 💡 **Step by Step**
> 
> - Gurpreet runs the ticket scanners for a winter festival in Kurukshetra with four entry gates.
> - His developer Ritika kept the scan count in an int guarded by a mutex.
> - Every scan from every gate took the same lock just to add one.
> - Profiling showed goroutines spending time waiting for that lock at peak hours.
> - Ritika changed the count to `atomic.Int64` and the waits disappeared with the same correct totals.

### 1.2 What atomic means

The word atomic means it cannot be cut into smaller parts. The CPU does the read and the change and the write as one instruction. Another goroutine sees the value either before or after but never in the middle.

> 💡 **Think of It Like This**
> 
> Think of a token machine at a railway reservation counter. Each person presses the button and gets the next number. Two people pressing at the same moment never get the same token.
> 
> **The token machine is the atomic counter. Pressing the button is `Add`. The printed token is the new value returned to that goroutine. The machine handles the crowd without a guard at the door.**

---

## 2. The Typed Atomic Values

Since Go 1.19 the package has types that wrap a value and offer methods. Use these instead of the older functions like `atomic.AddInt64` because the type stops you from reading the value without atomics.

| Type | Holds | Common use |
|---|---|---|
| `atomic.Int32` and `atomic.Int64` | Signed integers | Counters and gauges |
| `atomic.Uint64` | Unsigned integer | IDs and byte counts |
| `atomic.Bool` | true or false | Shutdown and ready flags |
| `atomic.Pointer[T]` | A pointer to T | Swapping a whole config at once |
| `atomic.Value` | Any value of one type | Older code before generics |

The zero value of each type is ready to use. Like a mutex these types must not be copied after first use.

---

## 3. The Five Operations

Every typed value supports the same small set of methods.

| Method | What it does |
|---|---|
| `Load()` | Reads the current value |
| `Store(v)` | Writes a new value |
| `Add(d)` | Adds d and returns the new value for integer types |
| `Swap(v)` | Writes v and returns the old value |
| `CompareAndSwap(old, new)` | Writes new only if the value still equals old |

### 3.1 Compare and swap

Compare and swap is the building block of lock free code. It checks and writes in one step so only one goroutine can win a race to change the value.

![CompareAndSwap checks if the value is still 0 and writes 1 returning true or leaves it and returns false so one caller wins](../images/go-atomic-operations/cas.png)

*Compare and swap lets exactly one caller win*

A common pattern is a retry loop. Load the value and compute a new one and try to swap it in. If the swap fails another goroutine got there first so you load again and retry.

---

## 4. Atomics or a Mutex

Atomics guard one value at a time. That is their strength and their limit.

![If only one value changes use sync/atomic and if several change together use a mutex around the group](../images/go-atomic-operations/choose.png)

*Choosing between atomics and a mutex*

If two fields must change together such as a balance and a history list then two atomics are not enough. A reader could see the new balance with the old list. Use a mutex there. A neat trick for read heavy config is `atomic.Pointer` where you build a fresh config and swap the pointer in one step.

---

## 5. Full Example

Four gates scan 250 tickets each in separate goroutines. The code needs Go 1.22 or newer for the loop and Go 1.19 or newer for the typed atomics.

```go
package main

import (
	"fmt"
	"sync"
	"sync/atomic"
)

type Stats struct {
	scans    atomic.Int64
	rejected atomic.Int64
	open     atomic.Bool
	firstVIP atomic.Int32
}

func main() {
	var s Stats
	s.open.Store(true)
	var wg sync.WaitGroup
	for gate := 1; gate <= 4; gate++ {
		for ticket := range 250 {
			wg.Add(1)
			go func() {
				defer wg.Done()
				if !s.open.Load() {
					return
				}
				s.scans.Add(1)
				if ticket%50 == 0 {
					s.rejected.Add(1)
				}
				if ticket == 7 {
					s.firstVIP.CompareAndSwap(0, 1)
				}
			}()
		}
	}
	wg.Wait()
	fmt.Println("tickets scanned:", s.scans.Load())
	fmt.Println("tickets rejected:", s.rejected.Load())
	fmt.Println("vip flag set:", s.firstVIP.Load())
	swapped := s.firstVIP.CompareAndSwap(0, 2)
	fmt.Println("second swap worked:", swapped)
	old := s.scans.Swap(0)
	fmt.Println("reset counter, old value:", old, "new value:", s.scans.Load())
}
```

Save it as gates.go and run `go run -race gates.go` for this output.

```plaintext
tickets scanned: 1000
tickets rejected: 20
vip flag set: 1
second swap worked: false
reset counter, old value: 1000 new value: 0
```

1. A thousand goroutines each call `scans.Add(1)` and the total is exactly 1000.
2. Ticket numbers 0 and 50 and 100 and 150 and 200 are rejected at each gate so the count is 20.
3. The four goroutines with ticket 7 race on `CompareAndSwap(0, 1)` and only one wins.
4. The later swap from 0 to 2 fails because the flag already holds 1.
5. `Swap(0)` resets the counter and hands back the old value in one step.

Try these changes yourself.

- Make `scans` a plain int64 and run with `-race` to see the report.
- Store false in `open` before the loop and check that nothing is counted.
- Write a retry loop with `CompareAndSwap` that doubles a value safely.

---

## 6. Common Mistakes

Atomics are easy to call and easy to misuse.

- Mixing atomic and plain access to the same variable. Every access must be atomic.
- Reading with `Load` then writing with `Store` and expecting the pair to be safe. Use `Add` or a compare and swap loop.
- Protecting two related fields with two atomics and expecting them to stay in step.
- Copying a struct that holds atomic values after it is in use.

> **Golden Rule**
> 
> Use atomics for one independent value. The moment two values must change together reach for a mutex.

---

## 7. Interview Questions

These come up in most Go concurrency rounds.

| Question | Short answer |
|---|---|
| What makes an operation atomic? | It runs as one step that no other goroutine can observe halfway |
| Why prefer atomic.Int64 over atomic.AddInt64? | The type forces every access to go through atomics |
| What does CompareAndSwap return? | True if it wrote the new value and false if the value had changed |
| When is a mutex better? | When several fields must change together |
| Is Load then Store a safe increment? | No. Another goroutine can write between the two calls |

---

## 8. Quick Revision

Five points to carry forward.

- The `sync/atomic` package updates one value without a lock.
- Typed values like `atomic.Int64` and `atomic.Bool` are the modern way.
- Load and Store and Add and Swap and CompareAndSwap cover nearly every need.
- Compare and swap lets exactly one goroutine win a change.
- Use a mutex when more than one value must stay consistent.

The next lesson **The Race Detector** shows how Go finds the data races these tools are meant to prevent.

