# The testing Package

*Go › Testing*

Source: https://algorithmxlr8.io/languages/go/module-22-testing/go-the-testing-package

Go has testing built into the toolchain. You write tests in files that end with `_test.go` using the standard `testing` package and run them with `go test`. There is no extra framework to install and every Go project tests the same way.

![Package billing holds bill.go and bill_test.go and go test builds a test binary that reports PASS or FAIL with the file and line](../images/go-the-testing-package/overview.png)

*How go test finds and runs your tests*

This lesson shows the naming rules for test files and functions and the main methods of `*testing.T`. You will see what passing and failing output looks like and the difference between Errorf and Fatalf. A full example tests a small billing package.

---

## 1. Why Tests Pay for Themselves

A test is code that calls your code and checks the answer. It runs in seconds and never gets tired.

### 1.1 A story from Pali

> 💡 **Step by Step**
> 
> - Mahendra runs a bandhej saree workshop in Pali that sells to boutiques across Rajasthan.
> - His developer Leela wrote the billing code that gives a ten percent discount on orders of ₹5000 or more.
> - A new hire changed the discount line while fixing a rounding bug and nobody noticed for a week.
> - Boutiques were charged too much and several asked for refunds.
> - Leela added a test for the discount and the next wrong change failed on the developer's laptop in one second.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of the weighing scale check at a ration shop. An inspector puts a known one kilo weight on the scale. If the needle does not show one kilo the scale fails the check before any customer is cheated.
> 
> **The known weight is your test input. The expected reading is the want value. The inspector is `go test`. A wrong reading is a failed test caught before users see it.**

---

## 2. The Naming Rules

go test finds tests by name alone. There is no registration step.

| Rule | Example |
|---|---|
| Test files end with `_test.go` | `bill_test.go` |
| Test functions start with Test and a capital letter | `TestDiscount` |
| They take one argument | `t *testing.T` |
| Same package gives access to unexported names | `package billing` |
| A `_test` package tests only the public API | `package billing_test` |

Test files are left out of normal builds. They only exist when you run go test.

---

## 3. Methods on testing.T

The T value is how a test talks to the test runner.

| Method | What it does |
|---|---|
| `t.Errorf` | Reports a failure and keeps going |
| `t.Fatalf` | Reports a failure and stops this test |
| `t.Log` | Prints a note shown with `-v` or on failure |
| `t.Helper()` | Makes failures point to the caller of a helper |
| `t.Skip` | Skips the test with a reason |
| `t.Cleanup(f)` | Runs f when the test ends |

![t.Errorf marks the test failed and keeps running the next checks while t.Fatalf marks it failed and stops the test at once](../images/go-the-testing-package/errfatal.png)

*Errorf keeps going and Fatalf stops*

Use Fatalf when the rest of the test cannot run. A nil result you are about to use is a good example. Use Errorf for separate checks so one run shows every problem.

---

## 4. Full Example

The demo lives in its own folder with a go.mod file. The code under test parses order lines and adds prices and works out a discount. It needs Go 1.22 or newer.

```go
package billing

import (
	"errors"
	"strconv"
	"strings"
)

func Total(prices []int) int {
	sum := 0
	for _, p := range prices {
		sum += p
	}
	return sum
}

func Discount(total int) int {
	if total >= 5000 {
		return total * 10 / 100
	}
	return 0
}

var ErrBadLine = errors.New("bad line")

func ParseLine(line string) (string, int, error) {
	name, qty, ok := strings.Cut(line, ":")
	if !ok {
		return "", 0, ErrBadLine
	}
	n, err := strconv.Atoi(strings.TrimSpace(qty))
	if err != nil {
		return "", 0, ErrBadLine
	}
	return strings.TrimSpace(name), n, nil
}
```

The tests sit beside it in bill_test.go.

```go
package billing

import (
	"errors"
	"testing"
)

func TestTotal(t *testing.T) {
	got := Total([]int{1200, 850, 3000})
	want := 5050
	if got != want {
		t.Errorf("Total = %d, want %d", got, want)
	}
}

func TestDiscount(t *testing.T) {
	if got := Discount(5050); got != 505 {
		t.Errorf("Discount(5050) = %d, want 505", got)
	}
	if got := Discount(4999); got != 0 {
		t.Errorf("Discount(4999) = %d, want 0", got)
	}
}

func TestParseLine(t *testing.T) {
	name, qty, err := ParseLine("bandhej saree: 4")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if name != "bandhej saree" || qty != 4 {
		t.Errorf("got %q %d, want %q %d", name, qty, "bandhej saree", 4)
	}
	t.Log("parsed", name, qty)
}

func TestParseLineBad(t *testing.T) {
	_, _, err := ParseLine("no colon here")
	if !errors.Is(err, ErrBadLine) {
		t.Errorf("err = %v, want ErrBadLine", err)
	}
}
```

Run `go test -v` inside the folder. The output below drops the run time from the last line because it changes on every machine.

```plaintext
=== RUN   TestTotal
--- PASS: TestTotal (0.00s)
=== RUN   TestDiscount
--- PASS: TestDiscount (0.00s)
=== RUN   TestParseLine
    bill_test.go:33: parsed bandhej saree 4
--- PASS: TestParseLine (0.00s)
=== RUN   TestParseLineBad
--- PASS: TestParseLineBad (0.00s)
PASS
ok  	pali/billing
```

1. Each test prints a RUN line and a PASS line because of `-v`.
2. `t.Log` output appears under TestParseLine with its file and line.
3. TestParseLine uses Fatalf for the error so it never checks fields of a failed parse.
4. TestParseLineBad checks the error with `errors.Is` instead of comparing text.

### 4.1 What a failure looks like

Change the discount to five percent and run `go test` without `-v`. Only the failing test is shown with the exact file and line.

```plaintext
--- FAIL: TestDiscount (0.00s)
    bill_test.go:18: Discount(5050) = 252, want 505
FAIL
FAIL	pali/billing
FAIL
```

Try these changes yourself.

- Run `go test -run Parse -v` to run only tests whose name matches Parse.
- Move the tests to `package billing_test` and import the package by its module path.
- Add a helper that calls `t.Helper` and see how the reported line changes.

---

## 5. Useful go test Flags

A few flags cover most daily use.

- `-v` prints every test name and its logs.
- `-run regex` picks tests by name.
- `-count=1` skips the test cache and runs again.
- `-race` turns on the race detector.
- `./...` tests every package under the current folder.

---

## 6. Common Mistakes

New Go testers hit these quickly.

- Naming a function `Testdiscount` with a lower case letter after Test so it never runs.
- Using Fatalf inside a goroutine started by the test. Fatal must run on the test goroutine.
- Comparing error messages as strings instead of using `errors.Is`.
- Writing a got and want message without saying which input was used.

> **Golden Rule**
> 
> Write failure messages as `Func(input) = got, want want`. Anyone reading a red test can then fix it without opening the file.

---

## 7. Interview Questions

These cover the basics every Go developer should know.

| Question | Short answer |
|---|---|
| How does go test find tests? | Files ending in _test.go and functions named TestXxx |
| Errorf versus Fatalf? | Errorf continues and Fatalf stops the current test |
| What does t.Helper do? | Reports failures at the caller line instead of inside the helper |
| How do you run one test? | go test with the run flag and a name pattern |
| Why use package name_test? | To test only the exported API like a real user |

---

## 8. Quick Revision

Keep these in mind.

- Tests live in _test.go files and are run with go test.
- Each test is `func TestXxx(t *testing.T)`.
- Errorf records a failure and Fatalf also stops the test.
- Use -v and -run and -count=1 and -race as needed.
- Good failure messages show the input and the got and want values.

The next lesson **Table Driven Tests** shows the idiomatic way to check many inputs with one test function.

