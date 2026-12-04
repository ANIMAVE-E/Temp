# Benchmarks

*Go › Testing*

Source: https://algorithmxlr8.io/languages/go/module-22-testing/go-benchmarks

A benchmark is a function that measures how long your code takes and how much memory it allocates. Go benchmarks live in the same `_test.go` files as tests and run with `go test -bench`. They turn arguments about speed into numbers you can compare.

![A benchmark run with go test bench loops with b.Loop while the runtime grows the count until about one second and reports ns per op and bytes and allocs](../images/go-benchmarks/overview.png)

*How go test runs a benchmark*

This lesson shows how to write a benchmark with `b.Loop` and how to read every column of the output. You will compare two ways to build a receipt string and see why allocations matter. You will also learn the habits that keep benchmark numbers honest.

---

## 1. Guessing Is Not Measuring

Most slow code is slow for a reason nobody guessed. A benchmark shows you the real cost.

### 1.1 A story from Porbandar

> 💡 **Step by Step**
> 
> - Kishore runs a fish trading desk at the Porbandar harbour that prints a receipt for every boat that lands its fish.
> - His developer Dhara noticed the receipt service used a lot of CPU during the morning auction.
> - A teammate was sure the database was the problem and wanted to add a cache.
> - Dhara wrote two benchmarks for the receipt builder and found string joining with `+=` made fifty allocations per receipt.
> - Switching to `strings.Builder` cut the time per receipt by about eight times with no cache needed.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a cricket coach with a stopwatch at the nets. He does not ask the bowler how fast he feels. He times a hundred deliveries and looks at the average.
> 
> **The deliveries are loop iterations. The stopwatch is the testing package timer. The average time per ball is ns per op. Comparing two bowlers is comparing two benchmarks on the same pitch.**

---

## 2. Writing a Benchmark

A benchmark is a function named `BenchmarkXxx` that takes `b *testing.B`.

```go
func BenchmarkJoinBuilder(b *testing.B) {
	items := catch()
	for b.Loop() {
		JoinBuilder(items)
	}
}
```

- Setup before the loop is not timed.
- `b.Loop()` from Go 1.24 returns true until enough runs are done.
- It also stops the compiler from removing the call as dead code.
- Older code uses `for i := 0; i < b.N; i++` which still works.

---

## 3. Running Benchmarks

Benchmarks do not run with a plain `go test`. You ask for them.

| Flag | Meaning |
|---|---|
| `-bench .` | Run benchmarks whose names match the pattern |
| `-run '^$'` | Skip normal tests so only benchmarks run |
| `-benchmem` | Report bytes and allocations per operation |
| `-count 10` | Repeat each benchmark to see the spread |
| `-benchtime 3s` | Run each benchmark for longer |

---

## 4. Full Example

The demo folder has a go.mod and two ways to build a receipt of fifty lines. It needs Go 1.24 or newer for `b.Loop`.

```go
package receipts

import (
	"strconv"
	"strings"
)

func JoinPlus(items []string) string {
	s := ""
	for i, it := range items {
		s += strconv.Itoa(i+1) + ". " + it + "\n"
	}
	return s
}

func JoinBuilder(items []string) string {
	var b strings.Builder
	b.Grow(len(items) * 20)
	for i, it := range items {
		b.WriteString(strconv.Itoa(i + 1))
		b.WriteString(". ")
		b.WriteString(it)
		b.WriteByte('\n')
	}
	return b.String()
}
```

The test file checks that both give the same text and then benchmarks each one.

```go
package receipts

import "testing"

func catch() []string {
	items := make([]string, 50)
	for i := range items {
		items[i] = "pomfret 1 kg"
	}
	return items
}

func TestSameOutput(t *testing.T) {
	items := catch()
	if JoinPlus(items) != JoinBuilder(items) {
		t.Fatal("JoinPlus and JoinBuilder disagree")
	}
}

func BenchmarkJoinPlus(b *testing.B) {
	items := catch()
	for b.Loop() {
		JoinPlus(items)
	}
}

func BenchmarkJoinBuilder(b *testing.B) {
	items := catch()
	for b.Loop() {
		JoinBuilder(items)
	}
}
```

Run the command below in the folder. Timing numbers are real but will differ on your machine. The allocation counts will match.

```bash
go test -run '^$' -bench . -benchmem
```

```plaintext
goos: darwin
goarch: arm64
pkg: porbandar/receipts
cpu: Apple M5 Pro
BenchmarkJoinPlus-15       	  271330	      4620 ns/op	   22496 B/op	      50 allocs/op
BenchmarkJoinBuilder-15    	 2316289	       548.1 ns/op	    1024 B/op	       1 allocs/op
PASS
ok  	porbandar/receipts
```

### 4.1 Reading the output

![The JoinBuilder line shows 2316289 iterations then 548.1 ns per op then 1024 bytes per op then 1 allocation per op](../images/go-benchmarks/read.png)

*What each column of a benchmark line means*

1. The suffix 15 is the GOMAXPROCS value used for the run.
2. The second column is how many times the loop ran.
3. ns/op is the average time for one call.
4. B/op and allocs/op come from `-benchmem` and show heap use per call.

![JoinPlus makes a new string for every line giving 50 allocs per call while JoinBuilder grows once and appends in place giving 1 alloc](../images/go-benchmarks/compare.png)

*Why the Builder version wins*

Strings in Go cannot change. Every `+=` copies the old text into a new string. The Builder grows its buffer once and then appends into it.

### 4.2 Sub benchmarks

Like tests a benchmark can call `b.Run(name, func(b *testing.B))` to measure the same code with several input sizes. A loop over 10 and 100 and 1000 items shows how cost grows with size. That tells you whether code is linear or worse long before production traffic does.

Try these changes yourself.

- Remove the `Grow` call and see the allocations per op rise.
- Run with `-count 5` and look at how much ns/op moves between runs.
- Add a third version using `fmt.Fprintf` into the Builder and compare.

---

## 5. Common Mistakes

Benchmarks are easy to fool.

- Doing expensive setup inside the loop so you time the setup.
- Comparing numbers from a laptop on battery with numbers from a desktop.
- Trusting one run. Use `-count` and the benchstat tool to compare.
- Benchmarking code whose result is unused so the compiler removes it. b.Loop guards against that trap.

> **Golden Rule**
> 
> Measure before you optimise and compare runs on the same machine. Look at allocs/op first because it rarely lies.

---

## 6. Interview Questions

Performance questions often start here.

| Question | Short answer |
|---|---|
| How is a benchmark named? | BenchmarkXxx taking b *testing.B |
| What does b.Loop do? | Runs the body enough times and keeps the call from being removed |
| What does the benchmem flag add? | Bytes and allocations per operation |
| Why skip tests with run and a pattern that matches nothing? | So only the benchmarks run |
| Why is += slow for building strings? | Each step copies the whole string into a new one |

---

## 7. Quick Revision

The short list.

- Benchmarks live in _test.go files and start with Benchmark.
- Use for b.Loop with setup outside the loop.
- Run with -bench and -benchmem and skip tests with -run.
- Read ns/op and B/op and allocs/op on each line.
- Repeat runs and compare on the same machine.

The next lesson **Test Coverage** shows how to see which lines your tests actually run.

