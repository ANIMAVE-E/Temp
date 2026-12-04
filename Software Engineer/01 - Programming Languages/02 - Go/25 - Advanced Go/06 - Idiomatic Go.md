# Idiomatic Go

*Go › Advanced Go*

Source: https://algorithmxlr8.io/languages/go/module-25-advanced-go/go-idiomatic-go

Idiomatic Go is code that looks the way experienced Go developers expect. It is not about clever tricks. It is about a small set of shared habits like formatting with gofmt and handling errors right where they happen and keeping interfaces small. Code written this way is quick for any Go developer to read and review.

![Code that compiles becomes code any Go developer reads fast when it follows habits like gofmt and short names and errors as values and small interfaces and useful zero values](../images/go-idiomatic-go/overview.png)

*Habits turn working code into idiomatic code*

This last lesson gathers the habits you have met across the course into one place. You will see error wrapping and guard clauses and useful zero values in one small program. You will also get a checklist to use in your own code reviews.

---

## 1. Code That Works but Feels Foreign

Developers who come from Java or Python often write Go that compiles but reads like another language.

### 1.1 A story from Vizianagaram

> 💡 **Step by Step**
> 
> - Suresh runs a jute procurement centre in Vizianagaram that records how many kilos each farmer delivers.
> - His new developer Hemalatha came from a Java team and wrote getters and setters and deep class like hierarchies in Go.
> - Reviews took days because senior Go developers had to translate her code in their heads.
> - She studied the standard library and rewrote the ledger with small types and plain errors and early returns.
> - The rewrite was half the size and reviews now finish in an hour.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of the Indian railway timetable format. Every station board uses the same columns and the same 24 hour times. A traveller from any state can read any board in seconds.
> 
> **The shared board format is idiomatic Go. gofmt is the printing press that sets every board the same way. Clear column names are short Go names. A traveller reading quickly is a reviewer who already knows the patterns.**

---

## 2. Errors Are Values

Go has no exceptions for normal failures. A function returns an error and the caller deals with it right away.

![ledger.Total wraps ErrUnknownFarmer with fmt.Errorf and the percent w verb so errors.Is finds the sentinel and the caller decides what to do](../images/go-idiomatic-go/errors.png)

*Wrap with context and check with errors.Is*

- Return an error as the last result and check it on the next line.
- Add context with `fmt.Errorf("total for %q: %w", name, err)`.
- Define sentinel errors like `ErrUnknownFarmer` for cases callers must detect.
- Compare with `errors.Is` and extract types with `errors.As`.
- Use panic only for programmer bugs that should never happen.

---

## 3. Shape of a Function

Handle problems first and return early. The normal path then runs down the left margin.

![Nested if blocks hide the real work three levels deep while guard clauses return errors early and keep the happy path at the left margin](../images/go-idiomatic-go/shape.png)

*Guard clauses keep the main path flat*

| Habit | Example |
|---|---|
| Short clear names | `i` in a loop and `buf` for a buffer |
| No Get prefix | `Total()` instead of `GetTotal()` |
| Accept interfaces | `WriteReport(w io.Writer)` |
| Return concrete types | Return `*Ledger` not an interface |
| Useful zero value | `var ledger Ledger` is ready to use |

---

## 4. Full Example

The program keeps a jute ledger that shows most of these habits at once. It runs on any recent Go version.

```go
package main

import (
	"errors"
	"fmt"
	"io"
	"os"
	"sort"
	"strings"
	"sync"
)

var ErrUnknownFarmer = errors.New("unknown farmer")

type Ledger struct {
	mu    sync.Mutex
	kilos map[string]int
}

func (l *Ledger) Add(farmer string, kg int) error {
	if kg <= 0 {
		return fmt.Errorf("add %s: weight %d must be positive", farmer, kg)
	}
	l.mu.Lock()
	defer l.mu.Unlock()
	if l.kilos == nil {
		l.kilos = make(map[string]int)
	}
	l.kilos[farmer] += kg
	return nil
}

func (l *Ledger) Total(farmer string) (int, error) {
	l.mu.Lock()
	defer l.mu.Unlock()
	kg, ok := l.kilos[farmer]
	if !ok {
		return 0, fmt.Errorf("total for %q: %w", farmer, ErrUnknownFarmer)
	}
	return kg, nil
}

func (l *Ledger) WriteReport(w io.Writer) error {
	l.mu.Lock()
	defer l.mu.Unlock()
	names := make([]string, 0, len(l.kilos))
	for name := range l.kilos {
		names = append(names, name)
	}
	sort.Strings(names)
	for _, name := range names {
		if _, err := fmt.Fprintf(w, "%-8s %4d kg\n", name, l.kilos[name]); err != nil {
			return err
		}
	}
	return nil
}

func main() {
	var ledger Ledger
	for _, entry := range []struct {
		farmer string
		kg     int
	}{{"Ramana", 120}, {"Lakshmi", 80}, {"Ramana", 45}, {"Appa Rao", 0}} {
		if err := ledger.Add(entry.farmer, entry.kg); err != nil {
			fmt.Println("skipped:", err)
		}
	}

	if _, err := ledger.Total("Satyam"); errors.Is(err, ErrUnknownFarmer) {
		fmt.Println("lookup failed:", err)
	}

	var sb strings.Builder
	if err := ledger.WriteReport(&sb); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	fmt.Print(sb.String())
}
```

Save it as ledger.go and run `go run -race ledger.go` to see this output.

```plaintext
skipped: add Appa Rao: weight 0 must be positive
lookup failed: total for "Satyam": unknown farmer
Lakshmi    80 kg
Ramana    165 kg
```

1. `var ledger Ledger` works with no constructor because Add creates the map when needed.
2. Add rejects a zero weight with a clear error that names the farmer.
3. Total wraps `ErrUnknownFarmer` so the caller can test it with `errors.Is`.
4. WriteReport accepts any `io.Writer` so it can write to a file or a buffer or a response.
5. Names are sorted before printing because map order is random.

Try these changes yourself.

- Pass `os.Stdout` straight to WriteReport and remove the builder.
- Add a custom error type for bad weight and detect it with `errors.As`.
- Run `go vet` and a linter like staticcheck on your last project.

---

## 5. A Review Checklist

Use these questions on every pull request.

- Is it formatted with gofmt and does go vet pass?
- Is every error checked and wrapped with useful context?
- Do goroutines have a clear way to stop through a context?
- Are interfaces small and defined where they are used?
- Would a new teammate understand each name without a comment?

---

## 6. Common Mistakes

These are signs that code was translated from another language.

- Getters and setters for every field.
- Huge interfaces declared next to their only implementation.
- Ignoring errors with the blank identifier to make code shorter.
- Using panic and recover as an exception system.

> **Golden Rule**
> 
> Clear is better than clever. When two ways work pick the one the standard library uses.

---

## 7. Interview Questions

Senior Go interviews often end with style and design questions.

| Question | Short answer |
|---|---|
| How should Go code handle errors? | Return them as values and check them right away |
| What does the percent w verb do? | Wraps an error so errors.Is and errors.As can find it |
| Why accept interfaces and return structs? | Callers stay flexible and results keep full detail |
| What is a useful zero value? | A type that works without a constructor |
| Why avoid a Get prefix? | Go style names the getter after the field itself |

---

## 8. Quick Revision

Five habits to carry into every Go project.

- Format with gofmt and keep names short and clear.
- Treat errors as values and wrap them with context.
- Return early and keep the happy path flat.
- Accept small interfaces and return concrete types.
- Design types whose zero value is ready to use.

This completes Module 25 and the Go course. You now have the tools to build and test and ship real Go services and the habits to make that code feel natural to every Go developer who reads it.

