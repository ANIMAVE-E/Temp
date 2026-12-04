# Table Driven Tests

*Go › Testing*

Source: https://algorithmxlr8.io/languages/go/module-22-testing/go-table-driven-tests

A table driven test puts every input and expected output in a slice of structs and then loops over it with one block of check code. It is the most common style of test in Go. Adding a new case means adding one line to the table instead of writing a new function.

![A table of cases with name input and want feeds a loop that calls t.Run for each case so the same check code runs as a named subtest](../images/go-table-driven-tests/overview.png)

*One table and one loop test many cases*

This lesson shows how to build the table and why each case should run as a named subtest with `t.Run`. You will see how to test error cases in the same table and how to run a single case from the command line. A full example tests taxi fares.

---

## 1. Too Many Nearly Identical Tests

When a function has many edge cases separate test functions quickly turn into copy and paste.

### 1.1 A story from Pathankot

> 💡 **Step by Step**
> 
> - Harjeet runs a taxi stand near the Pathankot railway station that also serves trips to the airport and the hills.
> - His developer Simran wrote a fare function with a base fare and a per kilometre charge and a night surcharge.
> - She first wrote one test function per case and soon had nine functions that differed only in two numbers.
> - A change to the check logic meant editing all nine and one was missed.
> - Simran moved every case into one table so new edge cases now take one line and the check code lives in one place.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a school answer key. The teacher does not write a new marking method for each question. She keeps a table of question numbers and right answers and checks every sheet the same way.
> 
> **The answer key is the table of cases. Each row is one input with its expected answer. The teacher's marking method is the loop body. Each question checked is one subtest.**

---

## 2. Building the Table

The table is usually an anonymous struct slice declared inside the test.

```go
tests := []struct {
	name    string
	km      int
	night   bool
	want    int
	wantErr error
}{
	{name: "airport by day", km: 12, want: 226},
	{name: "zero distance", km: 0, wantErr: ErrBadDistance},
}
```

- Give every case a `name` that reads like a sentence.
- Use field names in each row so zero values can be left out.
- Put the expected error in the same row as a `wantErr` field.
- Keep one behaviour per table so the check code stays simple.

---

## 3. Running Each Case with t.Run

`t.Run(name, func(t *testing.T))` starts a subtest. Each subtest gets its own T and its own pass or fail result.

![TestFare runs case 1 and case 2 with t.Run and a Fatalf stops only case 1 while case 2 still runs and the parent fails if any child fails](../images/go-table-driven-tests/subtest.png)

*A Fatalf stops one subtest and the others still run*

| Benefit | Why it matters |
|---|---|
| Named output | A failure line says which case broke |
| Fatalf is local | One broken case does not hide the rest |
| Selective runs | `-run TestFare/airport` runs matching cases only |
| Parallel option | Call `t.Parallel()` inside a subtest to run cases together |

Spaces in names turn into the `_` character in the output. Since Go 1.22 each loop iteration has its own `tc` variable so closures inside t.Run are safe even with t.Parallel.

---

## 4. Full Example

The fare package lives in its own folder with a go.mod. The fare starts at ₹100 for five km and adds ₹18 per extra km and a quarter more at night. It needs Go 1.22 or newer.

```go
package fares

import "errors"

var ErrBadDistance = errors.New("distance must be positive")

func Fare(km int, night bool) (int, error) {
	if km <= 0 {
		return 0, ErrBadDistance
	}
	fare := 100
	if km > 5 {
		fare += (km - 5) * 18
	}
	if night {
		fare += fare / 4
	}
	return fare, nil
}
```

Here is the table driven test for it.

```go
package fares

import (
	"errors"
	"testing"
)

func TestFare(t *testing.T) {
	tests := []struct {
		name    string
		km      int
		night   bool
		want    int
		wantErr error
	}{
		{name: "short day ride", km: 3, want: 100},
		{name: "exactly five km", km: 5, want: 100},
		{name: "airport by day", km: 12, want: 226},
		{name: "airport at night", km: 12, night: true, want: 282},
		{name: "zero distance", km: 0, wantErr: ErrBadDistance},
		{name: "negative distance", km: -4, wantErr: ErrBadDistance},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			got, err := Fare(tc.km, tc.night)
			if !errors.Is(err, tc.wantErr) {
				t.Fatalf("Fare(%d, %v) error = %v, want %v", tc.km, tc.night, err, tc.wantErr)
			}
			if got != tc.want {
				t.Errorf("Fare(%d, %v) = %d, want %d", tc.km, tc.night, got, tc.want)
			}
		})
	}
}
```

Run `go test -v` in the folder. The run time is removed from the last line because it changes on every machine.

```plaintext
=== RUN   TestFare
=== RUN   TestFare/short_day_ride
=== RUN   TestFare/exactly_five_km
=== RUN   TestFare/airport_by_day
=== RUN   TestFare/airport_at_night
=== RUN   TestFare/zero_distance
=== RUN   TestFare/negative_distance
--- PASS: TestFare (0.00s)
    --- PASS: TestFare/short_day_ride (0.00s)
    --- PASS: TestFare/exactly_five_km (0.00s)
    --- PASS: TestFare/airport_by_day (0.00s)
    --- PASS: TestFare/airport_at_night (0.00s)
    --- PASS: TestFare/zero_distance (0.00s)
    --- PASS: TestFare/negative_distance (0.00s)
PASS
ok  	pathankot/fares
```

1. Each row becomes one subtest named after its `name` field.
2. Twelve km by day is 100 plus seven times 18 which is 226.
3. At night a quarter of 226 is added giving 282.
4. The two bad distances return `ErrBadDistance` and the zero fare matches the zero want.
5. `errors.Is(nil, nil)` is true so success rows pass the error check too.

### 4.1 Running only some cases

The run flag matches the parent and the subtest name separated by a slash.

```bash
go test -run 'TestFare/airport' -v
```

```plaintext
=== RUN   TestFare
=== RUN   TestFare/airport_by_day
=== RUN   TestFare/airport_at_night
--- PASS: TestFare (0.00s)
    --- PASS: TestFare/airport_by_day (0.00s)
    --- PASS: TestFare/airport_at_night (0.00s)
PASS
ok  	pathankot/fares
```

Try these changes yourself.

- Add a row for a one km night ride and work out the fare first.
- Break the night surcharge on purpose and see which subtests fail.
- Add `t.Parallel()` as the first line of the subtest.

---

## 5. Common Mistakes

Tables are simple but a few habits keep them useful.

- Leaving cases without names so failures show only numbers.
- Putting branching logic inside the loop body for special rows.
- Mixing several functions into one table and picking the function per row.
- Using positional struct literals so adding a field breaks every row.

> **Golden Rule**
> 
> One table per behaviour and one t.Run per row. If the loop body needs an if for some rows then split the table.

---

## 6. Interview Questions

Interviewers often ask you to write one on the spot.

| Question | Short answer |
|---|---|
| What is a table driven test? | A slice of cases checked by one loop of code |
| Why use t.Run for each case? | Named results and a Fatalf that stops only one case |
| How do you run one case? | Use the run flag with Parent slash case name |
| How do you test errors in the table? | Add a wantErr field and compare with errors.Is |
| What changed in Go 1.22 for these loops? | Each iteration gets a new loop variable |

---

## 7. Quick Revision

Five lines to remember.

- Put inputs and expected outputs in a slice of structs.
- Loop once and call t.Run with each case name.
- Include error cases in the same table with a wantErr field.
- Select cases with the run flag and a slash pattern.
- Keep one behaviour per table and use named fields.

The next lesson **Benchmarks** shows how to measure how fast your code runs with the same testing package.

