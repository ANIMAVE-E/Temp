# The Race Detector

*Go › Synchronization*

Source: https://algorithmxlr8.io/languages/go/module-19-synchronization/go-the-race-detector

A data race happens when two goroutines touch the same memory at the same time and at least one of them writes. Go ships a race detector that finds these bugs while your program runs. You turn it on with the `-race` flag on `go run` or `go test` or `go build`.

![go run with the race flag adds checks to each memory access and the program either prints a data race report or runs normally](../images/go-the-race-detector/overview.png)

*The race detector watches memory while the program runs*

This lesson explains what counts as a data race and how the detector catches one. You will read a real race report line by line and fix the bug with a mutex. You will also learn the limits of the tool and where to run it in a team.

---

## 1. Bugs That Hide in Plain Sight

A data race often gives the right answer on your laptop and the wrong one in production. That is what makes it so dangerous.

### 1.1 A story from Lucknow

> 💡 **Step by Step**
> 
> - Saurabh runs a kebab delivery kitchen in Lucknow that takes orders from three apps.
> - His developer Zoya wrote a Go service that counts orders in a plain integer shared by many goroutines.
> - Every test passed and the count looked right on her machine.
> - During Eid the evening totals in the dashboard were lower than the printed bills.
> - Zoya ran the tests with `-race` and the detector pointed to the exact line within seconds.

### 1.2 What counts as a data race

Three things must be true at once. Two goroutines access the same variable. At least one access is a write. Nothing orders the two accesses such as a mutex or a channel send and receive or a WaitGroup.

> 💡 **Think of It Like This**
> 
> Think of a CCTV camera in a shared kitchen. It does not stop two cooks from reaching for the same pot. It records the moment and shows you who did what so you can set a rule.
> 
> **The kitchen is your program. The cooks are goroutines and the pot is a shared variable. The camera is the race detector. The rule you set afterwards is the mutex or channel that orders their access.**

---

## 2. Turning It On

The same flag works on the main go commands.

| Command | What happens |
|---|---|
| `go run -race main.go` | Builds with checks and runs the program |
| `go test -race ./...` | Runs every test in the module with checks |
| `go build -race` | Makes a binary with checks that you can run later |
| `GORACE="halt_on_error=1"` | Stops the program at the first race found |

A program with a race prints the report and still finishes. At the end it exits with status 66 so a CI job fails even if the output looked fine.

---

## 3. How the Detector Works

The detector is built on ThreadSanitizer from the LLVM project. It changes your program in two ways.

1. The compiler adds a small call before every memory read and write.
2. The runtime keeps shadow memory that remembers which goroutine last touched each word and at what logical time.
3. Every lock and channel and WaitGroup operation updates a vector clock that records which events happen before others.
4. When an access is not ordered after the previous conflicting access the detector prints a report.

![Goroutine 7 and goroutine 8 both read and write orders and with no lock or channel between them the detector reports a race](../images/go-the-race-detector/happens.png)

*Two unordered accesses to the same variable*

This has a cost. Programs use about five to ten times more memory and run two to twenty times slower. That is fine for tests and staging but too heavy for every production server.

---

## 4. Reading a Race Report

Here is a small program with a race. Two goroutines add to `orders` with no lock.

```go
package main

import (
	"fmt"
	"sync"
)

func main() {
	orders := 0
	var wg sync.WaitGroup
	for range 2 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			orders++
		}()
	}
	wg.Wait()
	fmt.Println("orders:", orders)
}
```

Run it with `go run -race racy.go` and you get the report below. The addresses and goroutine numbers will differ on your machine.

```plaintext
==================
WARNING: DATA RACE
Read at 0x00c0000c4038 by goroutine 7:
  main.main.func1()
      /home/zoya/orders/racy.go:15 +0x68

Previous write at 0x00c0000c4038 by goroutine 8:
  main.main.func1()
      /home/zoya/orders/racy.go:15 +0x78

Goroutine 7 (running) created at:
  main.main()
      /home/zoya/orders/racy.go:13 +0x6c

Goroutine 8 (finished) created at:
  main.main()
      /home/zoya/orders/racy.go:13 +0x6c
==================
orders: 2
Found 1 data race(s)
exit status 66
```

1. The first block names the read and the line where it happened.
2. The second block names the earlier write from another goroutine on the same line.
3. The last two blocks show where each goroutine was started.
4. The program still printed `orders: 2` which proves a correct looking answer can hide a race.
5. The final line shows exit status 66 which fails a build script.

---

## 5. Fixing the Race

Any tool that orders the two accesses removes the race. Here a mutex does it. The code needs Go 1.22 or newer for `range 2`.

```go
package main

import (
	"fmt"
	"sync"
)

func main() {
	orders := 0
	var mu sync.Mutex
	var wg sync.WaitGroup
	for range 2 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			mu.Lock()
			orders++
			mu.Unlock()
		}()
	}
	wg.Wait()
	fmt.Println("orders:", orders)
}
```

Run `go run -race fixed.go` and the detector prints nothing extra.

```plaintext
orders: 2
```

Try these changes yourself.

- Replace the mutex with an `atomic.Int64` and run again with the flag.
- Remove `wg.Wait` and see the detector report the final read in main.
- Write a test that calls the racy code and run `go test -race`.

---

## 6. Limits of the Detector

The detector finds only races that actually happen during the run.

- Code paths that never run are never checked so good test coverage matters.
- It has no false positives. Every report is a real race.
- It needs cgo support and works on common platforms like Linux and macOS and Windows on amd64 and arm64.
- A deadlock or a logic bug with correct locking is not a data race and will not be reported.

---

## 7. Common Mistakes

Teams usually get the tool right but use it too rarely.

- Running the detector only once by hand instead of on every CI build.
- Ignoring a report because the program output looked correct.
- Adding `time.Sleep` to make a race go away. Sleep does not order memory.
- Testing with one goroutine so the racy path never runs at the same time.

> **Golden Rule**
> 
> Run `go test -race ./...` in CI on every pull request. A race report is always a real bug so fix it before merging.

---

## 8. Interview Questions

Interviewers like to check that you know both the tool and the theory.

| Question | Short answer |
|---|---|
| What is a data race? | Two unordered accesses to the same memory where at least one writes |
| Does the detector give false positives? | No. It may miss races that do not run but every report is real |
| What does it cost? | Roughly five to ten times memory and two to twenty times slower |
| Which exit code does a racy run return? | 66 by default |
| Can sleep fix a race? | No. Only a mutex or channel or atomic orders memory |

---

## 9. Quick Revision

The short list before the next module.

- A data race needs two goroutines and one write and no ordering.
- Add `-race` to run or test or build to enable the detector.
- It uses ThreadSanitizer with shadow memory and vector clocks.
- Reports show both accesses and where each goroutine started.
- Run it in CI because it only sees code that actually runs.

This completes Module 19. The next lesson **The context Package** starts Module 20 and shows how to carry deadlines and cancel signals across goroutines.

