# Test Coverage

*Go › Testing*

Source: https://algorithmxlr8.io/languages/go/module-22-testing/go-test-coverage

Test coverage tells you which lines of your code ran while the tests ran. Go measures it with one flag. `go test -cover` prints a percentage and a profile file shows exactly which statements were missed. It is a map of untested code and not a score of quality.

![go test with cover adds a counter per block and tests bump them into a cover.out profile that go tool cover turns into percentages or an HTML page](../images/go-test-coverage/overview.png)

*How Go measures coverage*

This lesson shows how to get a coverage number and a per function report and an HTML view. You will learn how Go counts statements in blocks and why one hundred percent does not mean bug free. A full example raises coverage of a coconut grading package from sixty to one hundred percent.

---

## 1. Tests That Miss the Risky Part

A green test run feels safe. It only proves the code that ran works.

### 1.1 A story from Pollachi

> 💡 **Step by Step**
> 
> - Murugan runs a coconut trading yard in Pollachi that grades nuts by weight before pricing them.
> - His developer Revathi had tests for grade A and grade B and they always passed.
> - One season a scale sent zero weights and the code crashed a report job at night.
> - Running `go test -cover` showed the zero weight branch and grade C had never run in any test.
> - Revathi added two short tests and now the coverage report is part of every pull request.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a ticket checker walking through a long train. He marks each coach he has checked on his chart. At the end the chart shows which coaches he never entered.
> 
> **The coaches are blocks of your code. The marks are coverage counters. The chart is the coverage profile. A coach with no mark is code no test ever ran.**

---

## 2. Getting Coverage

Three commands cover nearly all daily use.

| Command | What you get |
|---|---|
| `go test -cover` | A percentage per package |
| `go test -coverprofile=cover.out` | A profile file with counts per block |
| `go tool cover -func=cover.out` | Percentage per function |
| `go tool cover -html=cover.out` | A browser page with green and red lines |

Add `-covermode=atomic` when tests run goroutines. It counts safely and is the default when `-race` is on.

---

## 3. How Go Counts

Before the tests run the compiler rewrites your package and adds a counter to each basic block. A block is a run of statements with no branches inside it.

![Grade has four blocks and TestGrade covers the A and B blocks while the error and C blocks are not covered yet](../images/go-test-coverage/blocks.png)

*Coverage is counted per block of statements*

1. Each block starts at zero.
2. When a test runs through a block its counter goes up.
3. Coverage is the share of statements inside blocks whose counter is above zero.
4. Only the packages under test are counted unless you add `-coverpkg`.

---

## 4. Full Example

The demo folder has a grading function and a price function. It needs Go 1.22 or newer.

```go
package coconuts

import "errors"

var ErrBadWeight = errors.New("weight must be positive")

func Grade(grams int) (string, error) {
	if grams <= 0 {
		return "", ErrBadWeight
	}
	switch {
	case grams >= 600:
		return "A", nil
	case grams >= 450:
		return "B", nil
	default:
		return "C", nil
	}
}

func Price(grade string) int {
	switch grade {
	case "A":
		return 32
	case "B":
		return 25
	}
	return 18
}
```

The first test file checks only the happy cases.

```go
package coconuts

import "testing"

func TestGrade(t *testing.T) {
	tests := []struct {
		grams int
		want  string
	}{
		{650, "A"},
		{500, "B"},
	}
	for _, tc := range tests {
		got, err := Grade(tc.grams)
		if err != nil || got != tc.want {
			t.Errorf("Grade(%d) = %q, %v, want %q", tc.grams, got, err, tc.want)
		}
	}
}

func TestPrice(t *testing.T) {
	if got := Price("A"); got != 32 {
		t.Errorf("Price(A) = %d, want 32", got)
	}
}
```

Run only those two tests with coverage. The run time is removed from the line because it changes on every machine.

```bash
go test -cover -run '^(TestGrade|TestPrice)$'
```

```plaintext
ok  	pollachi/coconuts	coverage: 60.0% of statements
```

A per function report shows where the gaps are.

```plaintext
pollachi/coconuts/grade.go:7:	Grade		66.7%
pollachi/coconuts/grade.go:21:	Price		50.0%
total:				(statements)	60.0%
```

A second file adds the missing branches.

```go
package coconuts

import (
	"errors"
	"testing"
)

func TestGradeEdges(t *testing.T) {
	if got, _ := Grade(300); got != "C" {
		t.Errorf("Grade(300) = %q, want C", got)
	}
	if _, err := Grade(0); !errors.Is(err, ErrBadWeight) {
		t.Errorf("Grade(0) error = %v, want ErrBadWeight", err)
	}
}

func TestPriceOthers(t *testing.T) {
	if got := Price("B"); got != 25 {
		t.Errorf("Price(B) = %d, want 25", got)
	}
	if got := Price("C"); got != 18 {
		t.Errorf("Price(C) = %d, want 18", got)
	}
}
```

Now run every test with `go test -cover`.

```plaintext
ok  	pollachi/coconuts	coverage: 100.0% of statements
```

1. The first run misses the error branch and grade C and two price cases.
2. Grade shows 66.7 percent because four of its six statements ran.
3. Price shows 50 percent because only the A case ran.
4. The edge tests cover every remaining block and the total reaches 100 percent.

Try these changes yourself.

- Run `go tool cover -html=cover.out` and look at the red lines.
- Add a new grade for nuts above 800 grams and watch coverage drop.
- Use `-coverpkg=./...` in a project with several packages.

---

## 5. Using Coverage Well

Coverage is a tool for finding gaps and not a target to game.

![Run go test with cover then open the HTML report and if red lines matter write a test for that behaviour and repeat or stop and ship](../images/go-test-coverage/loop.png)

*A simple loop for using coverage*

- Look at red lines in error handling and edge cases first.
- A test with no checks still raises coverage. Make every test assert something.
- Seventy to ninety percent is common for business logic. Generated code can be skipped.

---

## 6. Common Mistakes

Teams misuse coverage in a few predictable ways.

- Chasing one hundred percent with tests that never check results.
- Reading coverage of one package and assuming the whole module is tested.
- Forgetting that a covered line can still be wrong for inputs you never tried.
- Running coverage on goroutine heavy tests without atomic mode.

> **Golden Rule**
> 
> Use coverage to find untested behaviour and then write a real test with a real check for it.

---

## 7. Interview Questions

These come up when teams discuss test quality.

| Question | Short answer |
|---|---|
| How do you see coverage in Go? | go test with the cover flag |
| How do you find which lines are missed? | Write a profile and open it with go tool cover |
| Does full coverage mean no bugs? | No. It means every statement ran at least once |
| What does covermode atomic do? | Counts safely when goroutines run in tests |
| What unit does Go use for coverage? | Statements counted in basic blocks |

---

## 8. Quick Revision

Five things to remember.

- go test -cover prints a percentage per package.
- A coverprofile file feeds go tool cover for func and HTML views.
- The compiler adds a counter to each block of statements.
- Coverage shows untested code and not correct code.
- Fix gaps in error paths with tests that check results.

The next lesson **Mocking with Interfaces** shows how to test code that talks to databases and APIs without calling them.

