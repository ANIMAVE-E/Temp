# Functions as Values

*Go › Functions*

Source: https://algorithmxlr8.io/languages/go/module-6-functions/go-functions-as-values

In Go a function is a value just like an int or a string. You can store it in a variable and pass it to another function and keep it in a map. This lets code choose behaviour at run time without long if chains.

![retail and wholesale have the same function type so either can be stored in var rule and passed to applyAll which returns a new price list](../images/go-functions-as-values/overview.png)

*Passing a function as a value*

This lesson covers function types and how to assign and pass functions. You will build a small table of pricing rules and sort a list with a function that decides the order.

---

## 1. Why Treat Functions as Values

Many programs apply one of several rules to the same data. Hard coding each rule in an if chain makes adding a new rule painful.

### 1.1 A story from Jamnagar

> 💡 **Step by Step**
> 
> - Hitesh makes brass taps and hinges in Jamnagar and sells to shops and wholesalers and buyers abroad.
> - His price list code had one loop for retail and a copy of it for wholesale and another copy for export.
> - Each new customer type meant one more copied loop that someone forgot to change.
> - His developer Kinjal wrote one loop that takes the pricing rule as a function and the copies disappeared.

### 1.2 Recipe cards

> 💡 **Think of It Like This**
> 
> Think of a cook at a wedding caterer with a box of recipe cards. The cook is the same and the stove is the same. Only the card handed over decides what comes out.
> 
> **The loop is the cook. Each pricing function is a recipe card. Passing a function is handing over a card. The cook does not change when a new card is added to the box.**

---

## 2. Function Types

Every function has a type made of its parameter types and result types. Names do not matter.

![retail wholesale and export all have type func of float64 returning float64 so they fit type pricer while a func of int returning int does not fit](../images/go-functions-as-values/type.png)

*Which functions match a function type*

```go
type pricer func(float64) float64

var rule pricer = retail
rule = wholesale
```

- Any function with the same parameter and result types can be assigned.
- A named type such as `pricer` makes signatures shorter and clearer.
- The zero value of a function variable is nil.
- Calling a nil function panics with a nil pointer dereference.
- Functions can be compared only with nil. `a == b` fails with func can only be compared to nil.

---

## 3. Passing Functions to Functions

A function that takes another function as a parameter is called a higher order function.

```go
func applyAll(costs []float64, rule pricer) []float64 {
	out := make([]float64, len(costs))
	for i, c := range costs {
		out[i] = rule(c)
	}
	return out
}
```

The standard library uses this pattern everywhere. `sort.Slice` takes a function that says whether one item should come before another. `strings.Map` takes a function that changes each rune.

---

## 4. A Table of Functions

A map from names to functions replaces a switch over rule names.

![The key export looks up the map of name to pricer which gives the export function and calling it with 200 returns 350](../images/go-functions-as-values/lookup.png)

*Picking a function from a map by name*

Adding a new rule now means adding one entry to the map. Always check that a key exists before calling the result because a missing key gives a nil function.

---

## 5. A Brass Pricing Program

Kinjal's program stores rules in variables and in a map and sorts parts with an inline function. Any recent Go release can run it.

```go
package main

import (
	"fmt"
	"sort"
)

type pricer func(float64) float64

func retail(cost float64) float64    { return cost * 1.50 }
func wholesale(cost float64) float64 { return cost * 1.25 }
func export(cost float64) float64    { return cost * 1.75 }

func applyAll(costs []float64, rule pricer) []float64 {
	out := make([]float64, len(costs))
	for i, c := range costs {
		out[i] = rule(c)
	}
	return out
}

func main() {
	costs := []float64{80, 120, 200}

	var rule pricer = retail
	fmt.Printf("%T\n", rule)
	fmt.Println("retail:", applyAll(costs, rule))

	rule = wholesale
	fmt.Println("wholesale:", applyAll(costs, rule))

	rules := map[string]pricer{"retail": retail, "export": export}
	fmt.Println("export of 200:", rules["export"](200))

	parts := []string{"tap", "hinge", "bolt", "padlock"}
	sort.Slice(parts, func(i, j int) bool { return len(parts[i]) < len(parts[j]) })
	fmt.Println("by name length:", parts)

	var missing pricer
	fmt.Println("missing is nil:", missing == nil)
}
```

Save it as brass.go and run `go run brass.go` to see this output.

```plaintext
main.pricer
retail: [120 180 300]
wholesale: [100 150 250]
export of 200: 350
by name length: [tap bolt hinge padlock]
missing is nil: true
```

1. `%T` shows that rule has the named type main.pricer.
2. The same applyAll gives retail and wholesale lists by swapping the rule.
3. The map lookup returns export and the call gives 350 for a cost of 200.
4. `sort.Slice` uses the inline function to order parts by name length.
5. An unassigned function variable is nil.

Try these changes yourself.

- Add a festival rule at 1.10 times cost and put it in the map.
- Call `missing(100)` and read the panic.
- Sort the parts in reverse length order by changing one symbol.

---

## 6. Common Mistakes

These cause crashes or confusion.

- Calling a function value that was never assigned.
- Calling a map entry without checking that the key exists.
- Writing `rule = retail()` which calls retail instead of storing it.
- Trying to compare two function values with ==.

> **Golden Rule**
> 
> Store a function by writing its name without brackets. Check for nil before calling any function value that might be unset.

---

## 7. Interview Questions

Function value questions test how well you know Go types.

| Question | Short answer |
|---|---|
| Are functions first class values in Go? | Yes. They can be stored and passed and returned |
| What decides a function's type? | Its parameter types and result types |
| What is the zero value of a function variable? | nil |
| Can you compare two functions? | Only with nil |
| Name a standard function that takes a function | sort.Slice |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- Functions are values with types built from parameters and results.
- Assign a function by name without calling it.
- Pass functions to other functions to swap behaviour.
- Maps of functions replace long switches over names.
- Function values are nil until set and compare only with nil.

The next lesson **Anonymous Functions and Closures** shows functions without names that remember variables around them.

