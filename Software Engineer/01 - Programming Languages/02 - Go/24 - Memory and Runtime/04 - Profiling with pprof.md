# Profiling with pprof

*Go › Memory and Runtime*

Source: https://algorithmxlr8.io/languages/go/module-24-memory-and-runtime/go-profiling-with-pprof

pprof is Go's built in profiler. It records where your program spends CPU time and where it allocates memory and what its goroutines are waiting on. You read the result with `go tool pprof` which shows the hottest functions in a table or a graph. It turns guesses about performance into facts.

![A running Go program has its stacks sampled by the runtime into a profile file that go tool pprof shows as a top table or graph so the hot function is found](../images/go-profiling-with-pprof/overview.png)

*From a running program to the hot function*

This lesson covers the main profile types and three ways to collect them. You will write a heap profile from code and read it with the top view. You will also learn how to read the flat and cum columns and what to do next.

---

## 1. Finding the Real Hot Spot

The function you suspect is rarely the one that costs the most.

### 1.1 A story from Tezpur

> 💡 **Step by Step**
> 
> - Pranjal runs a tea estate management service in Tezpur that prints a daily report for every garden.
> - His developer Dimpi saw the report job use lots of memory and blamed the database driver.
> - Before changing anything she collected an allocation profile from the job.
> - The profile showed nearly all bytes came from one loop that built the report with string plus.
> - One change to `strings.Builder` cut the job's allocations by more than ninety percent.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a traffic constable on a busy chowk who notes down which road each vehicle came from every few seconds. By evening the notebook shows which road brings the most traffic without counting every single car.
> 
> **The constable is the runtime sampler. Each note is a stack sample. The notebook is the profile file. Reading it in the evening is `go tool pprof`. The busiest road is your hot function.**

---

## 2. Profile Types

Pick the profile that matches the problem you see.

![Ask what is slow or too big then collect a CPU profile for time or an allocs profile for bytes allocated or heap inuse for memory held or a goroutine profile for what is blocked](../images/go-profiling-with-pprof/kinds.png)

*Choose the profile for the problem*

| Profile | Answers |
|---|---|
| CPU | Which functions use the most processor time |
| allocs | Which functions allocated the most bytes over the run |
| heap inuse | Which functions hold memory right now |
| goroutine | Where every goroutine is currently waiting |
| block and mutex | Where goroutines wait on channels and locks |

---

## 3. Three Ways to Collect

All of them produce the same file format so pprof reads them the same way.

![Profiles can come from go test with a cpuprofile flag or from runtime/pprof writing a file or from net/http/pprof debug endpoints and go tool pprof reads them all](../images/go-profiling-with-pprof/ways.png)

*Where profiles come from*

- `go test -bench . -cpuprofile cpu.out -memprofile mem.out` profiles a benchmark.
- `runtime/pprof` lets any program write a profile to a file.
- Importing `net/http/pprof` adds `/debug/pprof/` endpoints to a server so you can profile it while it runs. Never expose them to the public internet.

---

## 4. Full Example

The program builds the same report two ways and writes an allocation profile. Setting `runtime.MemProfileRate` to 1 records every allocation so the numbers are exact for a small demo. The folder has a go.mod and needs Go 1.22 or newer.

```go
package main

import (
	"flag"
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"runtime/pprof"
	"strconv"
	"strings"
)

func slowReport(n int) string {
	s := ""
	for i := range n {
		s += "garden " + strconv.Itoa(i) + "\n"
	}
	return s
}

func fastReport(n int) string {
	var b strings.Builder
	for i := range n {
		b.WriteString("garden ")
		b.WriteString(strconv.Itoa(i))
		b.WriteByte('\n')
	}
	return b.String()
}

func main() {
	out := flag.String("out", "", "where to write the heap profile")
	flag.Parse()
	runtime.MemProfileRate = 1

	slow := slowReport(2000)
	fast := fastReport(2000)
	fmt.Println("reports match:", slow == fast)

	path := *out
	if path == "" {
		dir, err := os.MkdirTemp("", "pprof")
		if err != nil {
			panic(err)
		}
		defer os.RemoveAll(dir)
		path = filepath.Join(dir, "heap.out")
	}
	f, err := os.Create(path)
	if err != nil {
		panic(err)
	}
	defer f.Close()
	runtime.GC()
	if err := pprof.Lookup("allocs").WriteTo(f, 0); err != nil {
		panic(err)
	}
	fmt.Println("heap profile written")
}
```

Run `go run .` and it writes the profile to a temporary folder.

```plaintext
reports match: true
heap profile written
```

To read it build the binary and pass `-out heap.out` and then run the top view on just your own functions.

```bash
go build -o report .
./report -out heap.out
go tool pprof -top -sample_index=alloc_space -show='main\.' -nodefraction=0 report heap.out
```

This is a real run with the date line removed. The last digits may shift a little between runs because the runtime allocates a few bytes of its own.

```plaintext
Type: alloc_space
Active filters:
   show=main\.
Showing nodes accounting for 23087.52kB, 99.84% of 23125.57kB total
      flat  flat%   sum%        cum   cum%
22967.57kB 99.32% 99.32% 22967.57kB 99.32%  main.slowReport
  117.47kB  0.51% 99.82%   117.47kB  0.51%  main.fastReport
    2.48kB 0.011% 99.84% 23087.52kB 99.84%  main.main
```

1. `flat` is memory allocated inside the function itself.
2. `cum` adds everything allocated by functions it called.
3. slowReport allocated about 22 MB because each `+=` copied the whole string again.
4. fastReport allocated about 117 kB for the same report.
5. main has a small flat value but a large cum value because it called both.

Try these changes yourself.

- Run the top view with `-sample_index=alloc_objects` to count allocations instead of bytes.
- Open the browser view with `go tool pprof -http=:0 report heap.out` and look at the flame graph.
- Write a CPU profile with `pprof.StartCPUProfile` around the two report calls.

---

## 5. Common Mistakes

Profiling is simple but easy to misread.

- Optimising before profiling and fixing the wrong function.
- Reading flat when the problem is in a callee shown only in cum.
- Leaving `MemProfileRate` at 1 in production which slows every allocation.
- Exposing net/http/pprof on a public port.

> **Golden Rule**
> 
> Measure first and change one thing at a time. Profile again after each change to confirm it helped.

---

## 6. Interview Questions

Performance interviews often start with how you would find a slow spot.

| Question | Short answer |
|---|---|
| What does pprof show? | Where a program spends CPU or allocates memory or blocks |
| flat versus cum? | flat is the function itself and cum includes its callees |
| How do you profile a live server? | Import net/http/pprof and fetch its debug endpoints |
| allocs versus heap inuse? | allocs counts all bytes ever allocated and inuse counts what is held now |
| How do you profile a benchmark? | go test with the bench and cpuprofile or memprofile flags |

---

## 7. Quick Revision

Five points to keep.

- pprof samples stacks to show where time and memory go.
- Pick CPU or allocs or heap or goroutine by the symptom.
- Collect from tests or code or a running server.
- Read flat for the function and cum for its whole call tree.
- Profile before and after every optimisation.

This completes Module 24. The next lesson **Reflection** starts Module 25 and shows how Go code can inspect types at run time.

