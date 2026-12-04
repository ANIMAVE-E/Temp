# sync.RWMutex

*Go › Synchronization*

Source: https://algorithmxlr8.io/languages/go/module-19-synchronization/go-sync-rwmutex

A `sync.RWMutex` is a reader writer lock. Many goroutines can hold it for reading at the same time while a writer gets it all alone. It fits data that is read very often and changed only now and then like a price list or a config map.

![Three readers enter the RWMutex together while a writer must enter alone before touching the rate card map](../images/go-sync-rwmutex/overview.png)

*Readers share the lock while a writer holds it alone*

This lesson shows the four methods of an RWMutex and how they differ from a plain mutex. You will see what happens when a writer arrives while readers are inside and when an RWMutex is the wrong choice. A full program serves spice prices to fifty readers at once.

---

## 1. Why a Plain Mutex Can Be Too Strict

A plain mutex treats every caller the same. Two readers block each other even though reading never harms the data.

### 1.1 A story from Kozhikode

> 💡 **Step by Step**
> 
> - Faisal runs a spice trading desk in Kozhikode that sends live pepper and cardamom rates to two hundred shops.
> - His developer Nimisha protected the rate map with a `sync.Mutex`.
> - Every shop app asked for prices many times a minute while the rate changed only a few times a day.
> - Reads lined up behind each other and response times grew during the morning rush.
> - Nimisha switched to `sync.RWMutex` so readers could share the lock and only price changes waited for an empty room.

### 1.2 The idea in one picture

> 💡 **Think of It Like This**
> 
> Think of a notice board outside a college office. Any number of students can stand and read it together. When the clerk wants to pin a new notice he waits for the crowd to step back and then nobody reads while he pins it.
> 
> **The board is the shared data. Students reading are goroutines holding the read lock. The clerk is the writer holding the full lock. Waiting for the crowd to step back is the writer waiting for readers to leave.**

---

## 2. The Four Methods

An RWMutex keeps the two methods of a mutex and adds two for readers.

| Method | Who uses it | Effect |
|---|---|---|
| `RLock()` | Reader | Joins other readers unless a writer holds or waits for the lock |
| `RUnlock()` | Reader | Leaves the reader group |
| `Lock()` | Writer | Waits for every reader and writer to leave then holds it alone |
| `Unlock()` | Writer | Lets waiting readers or the next writer in |

Pair each `RLock` with `RUnlock` and each `Lock` with `Unlock`. Mixing them up panics or leaves the lock stuck. The zero value is ready to use just like a plain mutex.

```go
r.mu.RLock()
defer r.mu.RUnlock()
return r.prices[item]
```

---

## 3. What Happens When a Writer Arrives

The interesting part is the moment a writer shows up while readers are inside.

![Readers hold the read lock then a writer waits for them to leave and holds the lock alone and new readers wait behind the writer](../images/go-sync-rwmutex/timeline.png)

*A waiting writer blocks new readers so it never starves*

1. Readers already inside keep reading. The writer does not interrupt them.
2. Once `Lock` is called new readers are made to wait even though only readers are inside.
3. When the last old reader calls `RUnlock` the writer gets the lock.
4. After the writer releases it the waiting readers enter together and see the new value.

Step two is the reason writers never starve. Without it a steady stream of readers could keep a writer waiting forever. It also means a goroutine must never call `RLock` twice in a row on the same lock. If a writer arrives between the two calls the second read waits for the writer and the writer waits for the first read. That is a deadlock.

---

## 4. When to Pick Which Lock

An RWMutex does more bookkeeping than a plain mutex so it is not always faster.

![If reads are far more common than writes and take some time use RWMutex otherwise use a plain Mutex and measure both](../images/go-sync-rwmutex/choose.png)

*Picking between Mutex and RWMutex*

| Situation | Better choice |
|---|---|
| Config read on every request and changed rarely | `sync.RWMutex` |
| Counter changed on every request | `sync.Mutex` |
| Critical section of one or two lines | `sync.Mutex` is usually enough |
| Large map scanned by many readers | `sync.RWMutex` |

When in doubt start with a plain mutex. Switch only after a benchmark shows readers waiting on each other.

---

## 5. Full Example

Fifty goroutines ask for the pepper price at the same time. Then one writer changes it and fifty readers ask again. The code needs Go 1.22 or newer for `range readers` over an integer.

```go
package main

import (
	"fmt"
	"sync"
)

type RateCard struct {
	mu     sync.RWMutex
	prices map[string]int
}

func (r *RateCard) Price(item string) int {
	r.mu.RLock()
	defer r.mu.RUnlock()
	return r.prices[item]
}

func (r *RateCard) SetPrice(item string, price int) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.prices[item] = price
}

func quoteAll(card *RateCard, item string, readers int) int {
	quotes := make([]int, readers)
	var wg sync.WaitGroup
	for i := range readers {
		wg.Add(1)
		go func() {
			defer wg.Done()
			quotes[i] = card.Price(item)
		}()
	}
	wg.Wait()
	sum := 0
	for _, q := range quotes {
		sum += q
	}
	return sum
}

func main() {
	card := &RateCard{prices: map[string]int{"pepper": 640, "cardamom": 2400}}
	fmt.Println("50 shops quoted pepper, total:", quoteAll(card, "pepper", 50))
	card.SetPrice("pepper", 700)
	fmt.Println("pepper now:", card.Price("pepper"))
	fmt.Println("50 shops quoted pepper, total:", quoteAll(card, "pepper", 50))
	fmt.Println("cardamom unchanged:", card.Price("cardamom"))
}
```

Save it as prices.go and run `go run -race prices.go` to get this output.

```plaintext
50 shops quoted pepper, total: 32000
pepper now: 700
50 shops quoted pepper, total: 35000
cardamom unchanged: 2400
```

1. `Price` takes the read lock so all fifty readers can be inside together.
2. `SetPrice` takes the full lock so no reader sees a half written map.
3. Each reader writes its quote into its own slot so the slice needs no lock.
4. Fifty quotes of 640 give 32000 and fifty quotes of 700 give 35000.
5. Cardamom was never written so it still reads 2400.

Try these changes yourself.

- Start the writer in its own goroutine during the second round and print only the price after `wg.Wait`.
- Replace `RLock` with `Lock` in `Price` and confirm the output does not change.
- Write a benchmark later in the testing module that compares both lock types.

---

## 6. Common Mistakes

These are the usual ways an RWMutex goes wrong.

- Writing to the map while holding only the read lock. The race detector reports it.
- Calling `RLock` twice in one goroutine which can deadlock once a writer waits.
- Trying to upgrade a read lock into a write lock. Go has no upgrade so release first and lock again.
- Using an RWMutex for a tiny counter where the extra bookkeeping makes it slower.

> **Golden Rule**
> 
> Take the read lock only to read and the full lock to change anything. Never hold one while asking for the other.

---

## 7. Interview Questions

Interviewers often ask these right after the plain mutex questions.

| Question | Short answer |
|---|---|
| How many readers can hold an RWMutex? | Any number at once as long as no writer holds or waits |
| Can a writer starve? | No. New readers wait once a writer has called Lock |
| Can you upgrade a read lock? | No. Release the read lock and then take the write lock |
| Is RWMutex always faster than Mutex? | No. It helps only when reads dominate and are not tiny |
| Why is recursive RLock risky? | A waiting writer between the two calls causes a deadlock |

---

## 8. Quick Revision

Here is the short version.

- An RWMutex lets many readers in together and one writer in alone.
- Readers use `RLock` and `RUnlock` while writers use the plain pair.
- A waiting writer blocks new readers so writers do not starve.
- There is no lock upgrade and recursive read locking can deadlock.
- Pick it for read heavy data and measure before assuming it is faster.

The next lesson **sync.Once** shows how to run setup code exactly one time no matter how many goroutines ask for it.

