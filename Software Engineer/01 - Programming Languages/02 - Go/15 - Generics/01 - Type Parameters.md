# Type Parameters

*Go › Generics*

Source: https://algorithmxlr8.io/languages/go/module-15-generics/go-type-parameters

Before Go 1.18 a function had to name the exact type of every parameter. If you wanted the last item of a slice of ints and also of strings you wrote two functions or used `interface{}` and lost type safety. Type parameters fix that. You write the function once with a placeholder type and the compiler fills it in at each call.

![One generic function Last with type parameter T is used with int and string and a struct type and returns the matching type each time](../images/go-type-parameters/overview.png)

*One generic function serves many types*

This lesson shows the syntax for type parameters on functions and how the compiler infers them. You will see when you must write the type yourself and how to return a zero value of an unknown type. The demo filters and maps groundnut sacks with three small generic helpers.

---

## 1. The Problem

Copying a function for every type is slow to write and easy to get wrong.

### 1.1 A story from Anantapur

> 💡 **Step by Step**
> 
> - Suresh runs a groundnut collection yard in Anantapur that weighs sacks from forty farmers every evening.
> - His developer Anusha had written FilterSacks and FilterInts and FilterNames with the same loop three times.
> - A bug fix in one copy was forgotten in the other two and the yard report showed wrong totals for a week.
> - Anusha replaced all three with one generic Filter and the bug could only ever be fixed in one place.

> 💡 **Think of It Like This**
> 
> Think of a weighing scale at the yard. The same scale weighs groundnut sacks and sunflower sacks and bags of fertiliser. You do not buy a new scale for each crop. You only write the crop name on the slip.
> 
> **The scale is the generic function. The crop name on the slip is the type argument. Writing the slip once per weighing is the compiler filling in T at each call.**

---

## 2. Syntax

Type parameters sit in square brackets between the function name and the normal parameters.

```go
func Last[T any](items []T) (T, bool) {
	var zero T
	if len(items) == 0 {
		return zero, false
	}
	return items[len(items)-1], true
}
```

| Part | Meaning |
|---|---|
| [T any] | Declares a type parameter T |
| any | The constraint. Here it allows every type |
| []T | A slice of whatever type T becomes |
| var zero T | The zero value of T such as 0 or empty text |
| [T, U any] | Two type parameters with the same constraint |

Inside the body you can only do things that every allowed type supports. With `any` that means storing and passing and returning values but not adding or comparing them. The next lesson on constraints opens up more operations.

---

## 3. Calling a Generic Function

Most of the time you call it exactly like a normal function.

![A call to Filter with a slice of sacks lets the compiler infer T as sack and check every use of T before producing code or reporting a compile error](../images/go-type-parameters/infer.png)

*The compiler infers the type and checks it at compile time*

### 3.1 Inference

The compiler looks at the arguments and works out each type parameter. Passing a `[]sack` to `Filter` makes T equal to sack with no extra typing.

### 3.2 Explicit instantiation

When there is nothing to infer from you write the type in brackets. `Last[string](nil)` needs it because nil alone has no element type. You can also instantiate without calling and store the result such as `toText := Map[int, string]`.

### 3.3 Compile time safety

All checks happen before the program runs. If the function passed to `Map` takes a string but the slice holds ints the build fails. Nothing is converted or checked at run time like it was with `interface{}`.

---

## 4. Full Demo Program

This program needs Go 1.18 or newer for generics and uses only the standard library.

```go
package main

import (
	"fmt"
	"strings"
)

func Map[T, U any](items []T, f func(T) U) []U {
	out := make([]U, 0, len(items))
	for _, it := range items {
		out = append(out, f(it))
	}
	return out
}

func Filter[T any](items []T, keep func(T) bool) []T {
	var out []T
	for _, it := range items {
		if keep(it) {
			out = append(out, it)
		}
	}
	return out
}

func Last[T any](items []T) (T, bool) {
	var zero T
	if len(items) == 0 {
		return zero, false
	}
	return items[len(items)-1], true
}

type sack struct {
	farmer string
	kg     int
}

func main() {
	sacks := []sack{{"Ramesh", 48}, {"Lalitha", 52}, {"Obulesu", 39}, {"Jyothi", 55}}

	heavy := Filter(sacks, func(s sack) bool { return s.kg >= 50 })
	names := Map(heavy, func(s sack) string { return strings.ToUpper(s.farmer) })
	fmt.Println("heavy sacks:", names)

	weights := Map(sacks, func(s sack) int { return s.kg })
	fmt.Println("weights:", weights)

	last, ok := Last(weights)
	fmt.Println("last weight:", last, ok)

	none, ok := Last[string](nil)
	fmt.Printf("empty: %q %v\n", none, ok)

	toText := Map[int, string]
	fmt.Println(toText(weights, func(n int) string { return fmt.Sprint(n, "kg") }))
}
```

Save it as harvest.go and run `go run harvest.go` to get the output below.

```plaintext
heavy sacks: [LALITHA JYOTHI]
weights: [48 52 39 55]
last weight: 55 true
empty: "" false
[48kg 52kg 39kg 55kg]
```

1. `Filter` keeps sacks of 50 kg or more and T is inferred as sack.
2. `Map` turns those sacks into upper case names so T is sack and U is string.
3. A second `Map` call turns every sack into its weight so U becomes `int`.
4. `Last` returns 55 and true for the weights.
5. `Last[string](nil)` needs the explicit type and returns empty text and false as the second value.
6. `Map[int, string]` is stored in a variable and called later like any function value.

Try these changes yourself.

- Write a generic `First` function and call it on the names slice.
- Pass a function that takes a string to the weights `Map` call and read the error.
- Write `Reverse[T any]` that returns a new slice in the opposite order.

---

## 5. Common Mistakes

Generics are new to many Go developers and these slips are common.

- Trying to use `+` or `<` on a T constrained only by any.
- Writing generic code for a function that is only ever used with one type.
- Returning nil for T when T might be an integer type. Use a zero value variable instead.
- Writing a generic function when a plain interface parameter would be simpler.

> **Golden Rule**
> 
> Reach for type parameters when the same logic really repeats across types. If only one type uses it keep the plain function.

---

## 6. Interview Questions

Generics questions are now standard in Go interviews.

| Question | Short answer |
|---|---|
| When were generics added to Go? | Go 1.18 in March 2022 |
| Where do type parameters go? | In square brackets after the function name |
| What is type inference? | The compiler works out type arguments from the call |
| When must you write the type explicitly? | When no argument tells the compiler what T is |
| How do you get a zero value of T? | Declare var zero T and return it |

---

## 7. Quick Revision

Remember these before the next lesson.

- Type parameters let one function work with many types safely.
- They are declared in square brackets with a constraint such as any.
- Inference usually fills in the types from the arguments.
- Write the type explicitly when there is nothing to infer from.
- With any you can only store and pass and return values of T.

The next lesson **Type Constraints** shows how to allow operators like plus and less than on type parameters.

