# Type Constraints

*Go › Generics*

Source: https://algorithmxlr8.io/languages/go/module-15-generics/go-type-constraints

A type parameter constrained by `any` accepts every type but lets you do almost nothing with it. To add values or compare them you need a constraint that only allows types that support those operations. In Go a constraint is simply an interface and Go 1.18 taught interfaces to list types as well as methods.

![The Number constraint has a type set of int and int64 and float64 with tildes and every member supports plus and less than so the generic body may use them while string is not in the set](../images/go-type-constraints/overview.png)

*A constraint is a set of types that all support the same operations*

This lesson shows how to write constraint interfaces with type unions and the tilde sign. You will see how methods can appear in constraints and what the compiler says when a type does not fit. The demo adds up coal tonnage for mine shifts with a custom named type.

---

## 1. The Problem

Generic code with any is safe but too limited for arithmetic.

### 1.1 A story from Asansol

> 💡 **Step by Step**
> 
> - Subhash runs a coal washery near Asansol that records tonnage for every shift.
> - His developer Rituparna tried to write one generic `Sum` with `[T any]` for tonnes and ash readings.
> - The compiler refused the line `total += x` because not every type can be added.
> - She wrote a Number constraint that lists numeric types and the same function now adds both tonnes and ash readings.

> 💡 **Think of It Like This**
> 
> Think of the weighbridge at the mine gate. It accepts trucks and dumpers and tractors with trolleys but refuses bicycles. The rule is written on a board at the entry.
> 
> **The board is the constraint. The allowed vehicles form the type set of the constraint. Being able to weigh them all the same way is the operation every member supports. The bicycle turned away is a type that does not satisfy the constraint.**

---

## 2. Writing a Constraint

A constraint is an interface that may hold a union of types and may also list methods.

```go
type Number interface {
	~int | ~int64 | ~float64
}
```

| Form | Meaning |
|---|---|
| int \| float64 | Exactly these types |
| ~int | int and every named type whose underlying type is int |
| String() string | Types that have this method |
| ~int plus a method line | Both rules must hold |
| any | Every type with no operations allowed |

The set of types allowed by a constraint is called its type set and you will hear the term often. Inside the generic body you may use an operator only if every type in that group supports it.

### 2.1 Constraints with methods

A plain interface such as `fmt.Stringer` also works as a constraint. Then the body may call `String` on values of T. The demo uses this for a `Join` helper.

### 2.2 Inline constraints

Short constraints can be written in place such as `[T ~int | ~float64]`. Interfaces that contain type unions can only be used as constraints and never as normal variable types.

---

## 3. Why the Tilde Matters

Real code often wraps numbers in named types like `Tonnes` for clarity.

![Calling Sum with Tonnes makes the compiler look at the underlying type int and accept it only if Number lists ~int and reject it if Number lists plain int](../images/go-type-constraints/check.png)

*How the compiler checks a named type against a constraint*

If Number listed plain `int` the compiler would reject Tonnes. These are real messages from that version plus a call with strings.

```plaintext
./coal.go:47:27: Tonnes does not satisfy Number (possibly missing ~ for int in Number)
./coal.go:49:17: string does not satisfy Number (string missing in int | int64 | float64)
```

Notice the first message even suggests the fix of adding the tilde.

---

## 4. Full Demo Program

This program needs Go 1.18 or newer and uses only the standard library.

```go
package main

import (
	"fmt"
	"strings"
)

type Number interface {
	~int | ~int64 | ~float64
}

type Tonnes int

func (t Tonnes) String() string {
	return fmt.Sprintf("%dt", int(t))
}

func Sum[T Number](xs []T) T {
	var total T
	for _, x := range xs {
		total += x
	}
	return total
}

func Max[T Number](xs []T) T {
	best := xs[0]
	for _, x := range xs[1:] {
		if x > best {
			best = x
		}
	}
	return best
}

func Join[T fmt.Stringer](xs []T, sep string) string {
	parts := make([]string, len(xs))
	for i, x := range xs {
		parts[i] = x.String()
	}
	return strings.Join(parts, sep)
}

func main() {
	shifts := []Tonnes{412, 398, 455}
	fmt.Println("shifts:", Join(shifts, " + "))
	fmt.Println("total:", Sum(shifts))
	fmt.Println("best shift:", Max(shifts))

	ash := []float64{31.5, 29.25, 33.0}
	fmt.Println("ash readings sum:", Sum(ash))
	fmt.Println("highest ash reading:", Max(ash))
}
```

Save it as coal.go and run `go run coal.go` to get the output below.

```plaintext
shifts: 412t + 398t + 455t
total: 1265t
best shift: 455t
ash readings sum: 93.75
highest ash reading: 33
```

1. `Join` accepts Tonnes because Tonnes has a `String` method.
2. `Sum` accepts Tonnes because its underlying type int matches `~int`.
3. The total is still a Tonnes value so printing it uses the String method and shows 1265t.
4. `Max` uses the greater than operator which every type in Number supports.
5. The same two functions work on float64 ash readings with no extra code.

Try these changes yourself.

- Remove the tilde before int and read the compile error for Tonnes.
- Add `~float32` to Number and call Sum on a float32 slice.
- Write a constraint that needs both `~int` and a `String` method.

---

## 5. Common Mistakes

Constraint errors are clear once you know the rules.

- Forgetting the tilde so named types like Tonnes or time.Duration are rejected.
- Using a union interface as a normal parameter type outside generics.
- Assuming an operator works because most types in the set support it.
- Writing your own ordered constraint when the standard `cmp.Ordered` already exists.

> **Golden Rule**
> 
> Add a tilde to every basic type in a union unless you truly want to reject named types.

---

## 6. Interview Questions

Constraints are where generics questions get harder.

| Question | Short answer |
|---|---|
| What is a type constraint in Go? | An interface that limits which types a type parameter accepts |
| What does the tilde mean? | Any type whose underlying type is the listed one |
| What is a type set? | The set of all types that satisfy a constraint |
| Can a constraint require methods? | Yes. Any interface with methods works as a constraint |
| Can a union interface be a variable type? | No. It can only be used as a constraint |

---

## 7. Quick Revision

Keep these in mind.

- Constraints are interfaces that can list types with the pipe symbol.
- A tilde includes named types built on the listed type.
- Operators are allowed only when every type in the set supports them.
- Interfaces with methods also work as constraints.
- Union interfaces are only for constraints.

The next lesson **Generic Types** applies type parameters to structs and their methods.

