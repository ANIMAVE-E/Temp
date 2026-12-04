# Fuzz Testing

*Go › Testing*

Source: https://algorithmxlr8.io/languages/go/module-22-testing/go-fuzz-testing

Fuzz testing lets Go invent test inputs for you. You give it a few seed inputs and a check that must always hold. The fuzzer then mutates those inputs millions of times and stops when it finds one that makes your code panic or fail the check. It finds the strange cases a person would never think to write.

![Seed inputs are mutated by the fuzzer and run through the target and inputs that reach new code join the corpus while a panic saves the failing input in testdata](../images/go-fuzz-testing/overview.png)

*The fuzzing loop*

This lesson shows how to write a fuzz target with `testing.F` and how to run it. You will see a real crash the fuzzer found in a weight parser and how the saved input becomes a permanent regression test. You will also learn what makes a good property to check.

---

## 1. Inputs Nobody Thought Of

Hand written tests check the cases you imagined. Real users and scales and networks send far stranger data.

### 1.1 A story from Rae Bareli

> 💡 **Step by Step**
> 
> - Anand runs a grain procurement centre in Rae Bareli where digital scales send weights like 25kg to a Go service.
> - His developer Gunjan wrote a parser and tested it with clean values from the scale manual.
> - One morning a scale with a loose cable sent a single character and the whole service crashed.
> - Gunjan wrote a fuzz test with the same two seeds and the fuzzer found the crash in under a second.
> - She fixed the parser and kept the saved crash input so every future test run checks it.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a toddler let loose on a new television remote. The toddler presses buttons in every order nobody planned. If there is a combination that freezes the TV the toddler will find it.
> 
> **The toddler is the fuzzer. The button presses are mutated inputs. The frozen TV is a panic. Writing down the exact buttons pressed is the failing input file saved in testdata.**

---

## 2. Writing a Fuzz Target

A fuzz test is a function named `FuzzXxx` that takes `f *testing.F`. It lives in a _test.go file.

| Part | Job |
|---|---|
| `f.Add(...)` | Adds a seed input to the corpus |
| `f.Fuzz(func(t *testing.T, s string))` | The target that runs once per input |
| Argument types | string and []byte and ints and floats and bool |
| Inside the target | Check a property that must hold for every input |

Good properties do not need the exact answer. Never panic is one. Round trip is another. If a weight parses to n then formatting n and parsing again must give n.

---

## 3. Two Ways to Run

The same function behaves differently depending on the flags.

![Plain go test runs seeds and testdata files fast and repeatably while go test with the fuzz flag also generates new inputs until a failure or the time limit](../images/go-fuzz-testing/modes.png)

*Fuzz tests run as normal tests unless you ask to fuzz*

- `go test` runs only the seeds and the files in `testdata/fuzz`. This is fast and runs in CI.
- `go test -fuzz=FuzzParseWeight` keeps generating inputs on all cores.
- `-fuzztime=30s` sets a limit. Without it fuzzing runs until it finds a failure.
- Only one fuzz target can be fuzzed per command.

---

## 4. A Real Crash

The first version of the parser cut the last two bytes without checking the length.

```go
s = strings.TrimSpace(s)
if s[len(s)-2:] != "kg" {
	return 0, ErrFormat
}
```

With only the seeds 25kg and 40 kg plain tests passed. Fuzzing found a crash at once. These are the lines of that run that do not change between machines.

```plaintext
--- FAIL: FuzzParseWeight
    --- FAIL: FuzzParseWeight
        testing.go:2078: panic: runtime error: slice bounds out of range [-1:]
    Failing input written to testdata/fuzz/FuzzParseWeight/771e938e4458e983
    To re-run:
    go test -run=FuzzParseWeight/771e938e4458e983
FAIL
```

The saved file holds the smallest input that still fails. The fuzzer shrank it to a single character.

```plaintext
go test fuzz v1
string("0")
```

---

## 5. Full Example

The fixed parser uses `strings.CutSuffix` which reports whether the suffix was there. The demo folder needs Go 1.22 or newer.

```go
package scale

import (
	"errors"
	"strconv"
	"strings"
)

var ErrFormat = errors.New("want a number followed by kg")

func ParseWeight(s string) (int, error) {
	s = strings.TrimSpace(s)
	num, ok := strings.CutSuffix(s, "kg")
	if !ok {
		return 0, ErrFormat
	}
	n, err := strconv.Atoi(strings.TrimSpace(num))
	if err != nil || n < 0 {
		return 0, ErrFormat
	}
	return n, nil
}
```

The fuzz test adds the empty and bare kg cases as seeds and checks the round trip property.

```go
package scale

import (
	"strconv"
	"testing"
)

func FuzzParseWeight(f *testing.F) {
	f.Add("25kg")
	f.Add(" 40 kg ")
	f.Add("kg")
	f.Add("")
	f.Fuzz(func(t *testing.T, s string) {
		n, err := ParseWeight(s)
		if err != nil {
			return
		}
		if n < 0 {
			t.Fatalf("ParseWeight(%q) = %d, negative weight", s, n)
		}
		again, err := ParseWeight(strconv.Itoa(n) + "kg")
		if err != nil || again != n {
			t.Fatalf("round trip of %d gave %d, %v", n, again, err)
		}
	})
}
```

Run `go test -v` and the saved crash input runs next to the seeds. The run time is removed from the last line.

```plaintext
=== RUN   FuzzParseWeight
=== RUN   FuzzParseWeight/seed#0
=== RUN   FuzzParseWeight/seed#1
=== RUN   FuzzParseWeight/seed#2
=== RUN   FuzzParseWeight/seed#3
=== RUN   FuzzParseWeight/771e938e4458e983
--- PASS: FuzzParseWeight (0.00s)
    --- PASS: FuzzParseWeight/seed#0 (0.00s)
    --- PASS: FuzzParseWeight/seed#1 (0.00s)
    --- PASS: FuzzParseWeight/seed#2 (0.00s)
    --- PASS: FuzzParseWeight/seed#3 (0.00s)
    --- PASS: FuzzParseWeight/771e938e4458e983 (0.00s)
PASS
ok  	raebareli/scale
```

![The fuzzer finds input 0 and saves it in testdata then the length check is fixed with CutSuffix and plain go test runs that file so the bug cannot return](../images/go-fuzz-testing/fix.png)

*From a found crash to a permanent test*

Try these changes yourself.

- Run `go test -fuzz=FuzzParseWeight -fuzztime=10s` on the fixed code.
- Remove the `n < 0` check and add a seed of `-5kg` to see the property fail.
- Write a fuzz target for a function that reverses a string and check that reversing twice gives the input.

---

## 6. Common Mistakes

Fuzzing is powerful only with a useful check.

- Writing a target with no check so only panics are found.
- Deleting the testdata folder and losing the regression inputs.
- Fuzzing code that calls the network so each run is slow and flaky.
- Leaving a fuzz job running in CI with no time limit.

> **Golden Rule**
> 
> Commit the testdata fuzz folder. Every saved input is a bug that must never come back.

---

## 7. Interview Questions

Fuzzing questions are becoming common for backend roles.

| Question | Short answer |
|---|---|
| What is a fuzz test in Go? | A FuzzXxx function where Go generates inputs for a target |
| What does plain go test do with it? | Runs only the seeds and saved testdata inputs |
| Where are failing inputs stored? | In testdata/fuzz under the target name |
| What is a good fuzz property? | Never panic or round trip or compare with a simple version |
| Which Go version added native fuzzing? | Go 1.18 |

---

## 8. Quick Revision

Five points to keep.

- Fuzz tests start with Fuzz and take testing.F.
- f.Add gives seeds and f.Fuzz holds the check.
- Use the fuzz flag with a time limit to search for failures.
- Failing inputs are minimised and saved in testdata.
- Plain go test replays saved inputs as regression tests.

This completes Module 22. The next lesson **Building an HTTP Server** starts Module 23 on web and networking.

