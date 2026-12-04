# sync.Once

*Go › Synchronization*

Source: https://algorithmxlr8.io/languages/go/module-19-synchronization/go-sync-once

A `sync.Once` runs a function exactly one time even when many goroutines ask for it at the same moment. It is the standard way to do lazy setup in Go such as loading a config file or opening a database pool the first time someone needs it.

![Ten goroutines call Get and sync.Once lets only the first one run loadConfig while every caller gets the same config pointer](../images/go-sync-once/overview.png)

*One setup run shared by every caller*

This lesson covers the `Do` method and the newer helpers `OnceFunc` and `OnceValue`. You will see how Once works inside and why its other callers wait until setup finishes. A full program loads a lodge config once for ten goroutines.

---

## 1. The Problem with Lazy Setup

Lazy setup means doing expensive work only when it is first needed. With goroutines that first moment can arrive many times at once.

### 1.1 A story from Kumbakonam

> 💡 **Step by Step**
> 
> - Venkatesh runs a booking service for twelve lodges near the temples of Kumbakonam.
> - His developer Lavanya loaded the tariff file inside a function guarded by a check of `config == nil`.
> - During a festival weekend dozens of requests arrived at startup and each one saw a nil config.
> - The file was read thirty times and some requests even saw a half built config.
> - Lavanya replaced the nil check with `sync.Once` and the file was read exactly one time.

### 1.2 Why a nil check is not enough

Checking a variable and then setting it are two separate steps. Many goroutines can pass the check before any of them sets the value. Reading the variable while another goroutine writes it is also a data race.

> 💡 **Think of It Like This**
> 
> Think of the morning lamp at a temple. Many devotees arrive at dawn and each wants the lamp lit. The priest lights it once and everyone who comes later simply sees it burning.
> 
> **The lamp is the setup work. The priest is the first goroutine that runs it. The devotees who arrive later are the other callers and they see the result. Nobody lights a second lamp.**

---

## 2. Using Do

A `sync.Once` has one method named `Do` that takes a function with no arguments and no results.

```go
var once sync.Once

func Get() *Config {
	once.Do(loadConfig)
	return config
}
```

- The zero value is ready. Declare it as a package variable or a struct field.
- The first call to `Do` runs the function.
- Every later call returns without running it again even if you pass a different function.
- Callers that arrive while the first run is still going wait until it finishes.

The last point is the guarantee that matters. When `Do` returns the setup is complete and its writes are visible to the caller. That is why the plain read of `config` after it is safe.

---

## 3. How Once Works Inside

A Once is a done flag plus a mutex. The flag gives a fast path and the mutex handles the first race.

![Do checks the done flag and returns at once if set otherwise takes the inner mutex and runs the function only if still not done](../images/go-sync-once/inside.png)

*The fast path and the slow path inside Do*

1. Do reads the done flag with an atomic load. If it is set the call returns at once.
2. If not it takes an inner mutex so only one goroutine goes on.
3. It checks the flag again because another goroutine may have finished while this one waited.
4. It runs the function and sets the flag when the function returns.

After setup every call costs one atomic load. That makes Once cheap enough to call on every request.

---

## 4. OnceFunc and OnceValue

Go 1.21 added three helpers that wrap a Once and a function together.

| Helper | What you get back | Use it for |
|---|---|---|
| `sync.OnceFunc(f)` | A function that runs f once | Setup with no result |
| `sync.OnceValue(f)` | A function that returns f's value | One computed value |
| `sync.OnceValues(f)` | A function that returns a value and an error | Setup that can fail |

These helpers keep the result next to the Once so you do not need a separate global variable. If f panics then every call to the returned function panics with the same value.

---

## 5. Full Example

Ten goroutines ask for the lodge config at the same time. The program needs Go 1.22 or newer for the loop and Go 1.21 or newer for `OnceValue`.

```go
package main

import (
	"fmt"
	"sync"
)

type Config struct {
	Shop    string
	Rooms   int
	Tariffs map[string]int
}

var (
	once   sync.Once
	config *Config
	loads  int
)

func loadConfig() {
	loads++
	fmt.Println("reading config from disk")
	config = &Config{
		Shop:    "Temple View Lodge",
		Rooms:   24,
		Tariffs: map[string]int{"standard": 1200, "deluxe": 1800},
	}
}

func Get() *Config {
	once.Do(loadConfig)
	return config
}

var roomCount = sync.OnceValue(func() int {
	fmt.Println("counting rooms once")
	return Get().Rooms
})

func main() {
	var wg sync.WaitGroup
	seen := make([]*Config, 10)
	for i := range 10 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			seen[i] = Get()
		}()
	}
	wg.Wait()
	same := true
	for _, c := range seen {
		if c != seen[0] {
			same = false
		}
	}
	fmt.Println("loads:", loads)
	fmt.Println("all goroutines got the same config:", same)
	fmt.Println("deluxe tariff:", Get().Tariffs["deluxe"])
	fmt.Println("rooms:", roomCount())
	fmt.Println("rooms again:", roomCount())
}
```

Save it as config.go and run `go run -race config.go` to see this output.

```plaintext
reading config from disk
loads: 1
all goroutines got the same config: true
deluxe tariff: 1800
counting rooms once
rooms: 24
rooms again: 24
```

1. Ten goroutines call `Get` but the disk message prints only once.
2. The counter `loads` is 1 which proves the function ran a single time.
3. Every goroutine stored the same pointer so the check prints `true`.
4. `roomCount` prints its message on the first call only and returns 24 both times.
5. The race detector stays quiet because Do makes the setup visible to every caller.

Try these changes yourself.

- Replace `once.Do(loadConfig)` with a nil check and run with `-race`.
- Change `roomCount` to use `sync.OnceValues` and return an error too.
- Call `once.Do` with a second different function and confirm it never runs.

---

## 6. Common Mistakes

Once is small but there are still traps.

- Calling `once.Do` inside the function that Do is running. It waits for itself and deadlocks.
- Expecting a retry after the setup function fails. Once counts a failed run as done.
- Copying a struct that contains a Once so each copy runs the setup again.
- Keeping the error from setup in a variable nobody checks. Use `OnceValues` instead.

> **Golden Rule**
> 
> Use Once for setup that must happen one time only. If the setup can fail and needs a retry then use a mutex and your own flag.

---

## 7. Interview Questions

These questions test whether you know the guarantee and its limits.

| Question | Short answer |
|---|---|
| What does sync.Once guarantee? | The function runs one time and later callers see its finished result |
| Do other callers wait during the first run? | Yes. They block until the first run returns |
| Does Once retry after a panic or failure? | No. The run is counted as done |
| How cheap is Do after setup? | One atomic load on the fast path |
| What did Go 1.21 add? | OnceFunc and OnceValue and OnceValues |

---

## 8. Quick Revision

Keep these lines handy.

- Once runs a function exactly one time across all goroutines.
- Callers during the first run wait until it finishes.
- A nil check is not a safe replacement because it races.
- Once never retries so a failed setup stays failed.
- OnceValue and OnceValues bundle the result with the Once.

The next lesson **Atomic Operations** shows how to update a single number safely without any lock at all.

