# The comparable and any Constraints

*Go › Generics*

Source: https://algorithmxlr8.io/languages/go/module-15-generics/go-the-comparable-and-any-constraints

Go ships two constraints that you will use more than any you write yourself. `any` accepts every type. `comparable` accepts only types whose values can be checked with `==` and that can therefore be map keys. Picking the right one decides which operations your generic code may use.

![Ints and strings and comparable structs satisfy both comparable and any and can be map keys while slices maps and funcs satisfy only any and can only be stored and passed](../images/go-the-comparable-and-any-constraints/overview.png)

*comparable is a smaller set inside any*

This lesson explains exactly what each constraint allows and why maps need comparable keys. You will see the compile error for a slice and the one runtime panic that can still happen. The demo counts vegetable sales at a market with generic helpers.

---

## 1. The Problem

Generic code that compares values needs a promise that comparison is possible.

### 1.1 A story from Begusarai

> 💡 **Step by Step**
> 
> - Amit runs a wholesale vegetable stall at the mandi in Begusarai and tracks sales on a small Go service.
> - His developer Khushboo wrote a generic `Count` with `[K any]` that stored items in a map.
> - The compiler stopped her because a map key must be comparable and any is too wide.
> - She changed the constraint to `comparable` and the same function now counts vegetable names and stall numbers.

> 💡 **Think of It Like This**
> 
> Think of the token counter at the mandi gate. Every cart gets a printed token number and the clerk can tell at a glance if two tokens match. Loose heaps of vegetables cannot be matched that way because there is nothing simple to compare.
> 
> **Things with a token are comparable types. The clerk checking two tokens is the == operator. The ledger indexed by token is a map. The loose heap is a slice or map value which has no simple equality.**

---

## 2. The any Constraint

`any` is an alias for `interface{}` added in Go 1.18. As a constraint it allows every type.

- You may store and pass and return values of T.
- You may print them with fmt or put them in slices of T.
- You may not use `==` or arithmetic or ordering on T.
- Use it for containers and wrappers that never inspect their contents.

---

## 3. The comparable Constraint

`comparable` is a built in constraint for types that support `==` and `!=`.

| Type | Comparable |
|---|---|
| int and string and bool and float64 | Yes |
| Pointers and channels | Yes |
| Arrays of comparable elements | Yes |
| Structs whose fields are all comparable | Yes |
| Slices and maps and functions | No |
| Interface types like any | Yes from Go 1.20 with a runtime risk |

Passing a slice type to a comparable parameter fails at compile time.

```plaintext
./mandi.go:7:11: []int does not satisfy comparable
```

---

## 4. The Interface Catch

Since Go 1.20 interface types such as `any` satisfy comparable. That makes code like `Index[any]` legal but it moves one check to run time.

![Comparing two interface values gives false when dynamic types differ and compares normally for strings but panics when both hold int slices](../images/go-the-comparable-and-any-constraints/runtime.png)

*What happens when comparable is instantiated with an interface type*

1. Two interface values with different dynamic types are simply not equal.
2. Two values of the same comparable type compare normally.
3. Two values that both hold a slice cause a runtime panic because slices have no equality.

---

## 5. Full Demo Program

The program needs Go 1.20 or newer because it instantiates comparable with `any`.

```go
package main

import "fmt"

func Index[T comparable](xs []T, target T) int {
	for i, x := range xs {
		if x == target {
			return i
		}
	}
	return -1
}

func Count[K comparable](xs []K) map[K]int {
	counts := make(map[K]int)
	for _, x := range xs {
		counts[x]++
	}
	return counts
}

func Describe[T any](v T) string {
	return fmt.Sprintf("%v (%T)", v, v)
}

type stall struct {
	row, num int
}

func main() {
	sales := []string{"onion", "potato", "onion", "brinjal", "onion"}
	fmt.Println("first potato at:", Index(sales, "potato"))
	fmt.Println("first garlic at:", Index(sales, "garlic"))

	c := Count(sales)
	fmt.Println("onion:", c["onion"], "brinjal:", c["brinjal"])

	stalls := []stall{{1, 4}, {2, 7}, {1, 4}}
	fmt.Println("stall 2-7 at:", Index(stalls, stall{2, 7}))
	fmt.Println("stall counts:", len(Count(stalls)))

	fmt.Println(Describe([]int{40, 25}))
	fmt.Println(Describe(map[string]int{"onion": 3}))

	defer func() {
		fmt.Println("recovered:", recover())
	}()
	boxes := []any{"tomato", []int{1}}
	fmt.Println(Index(boxes, any([]int{1})))
}
```

Save it as mandi.go and run `go run mandi.go` to see the output below.

```plaintext
first potato at: 1
first garlic at: -1
onion: 3 brinjal: 1
stall 2-7 at: 1
stall counts: 2
[40 25] ([]int)
map[onion:3] (map[string]int)
recovered: runtime error: comparing uncomparable type []int
```

1. `Index` finds potato at position 1 and returns minus one for garlic.
2. `Count` uses the comparable K as a map key and finds three onions.
3. A struct of two ints is comparable so stalls work as values and as keys with two distinct stalls.
4. `Describe` uses any so it accepts a slice and a map that comparable would reject.
5. Comparing two interface values that both hold slices panics and the deferred recover prints the message.

Try these changes yourself.

- Change `Count` to use `[K any]` and read the error about map keys.
- Add a slice field to `stall` and watch Index stop compiling for stalls.
- Remove the slice from `boxes` and confirm the program finishes without a panic.

---

## 6. Common Mistakes

These mix up the two constraints.

- Using any for a type parameter that later becomes a map key.
- Assuming comparable means ordered. It allows equality but not less than.
- Instantiating comparable with an interface type and forgetting the runtime panic risk.
- Writing `interface{}` in new code when any reads better.

> **Golden Rule**
> 
> Start with any. Switch to comparable the moment you need equality or map keys and use an ordered constraint only when you need less than.

---

## 7. Interview Questions

These test precise knowledge of the built in constraints.

| Question | Short answer |
|---|---|
| What is any? | An alias for interface{} that allows every type |
| What does comparable allow? | Types that support == and != which can be map keys |
| Are slices comparable? | No. Neither are maps or functions |
| Can any satisfy comparable? | Yes from Go 1.20 but comparing uncomparable values panics |
| Does comparable allow less than? | No. It covers equality only |

---

## 8. Quick Revision

The essentials in five lines.

- any accepts every type and allows no operators on T.
- comparable accepts types that support equality.
- Map keys in generic code need comparable.
- Structs and arrays are comparable when all their parts are.
- Interface types satisfy comparable since Go 1.20 with a runtime panic risk.

The next lesson **The cmp and slices Packages** shows the standard library helpers built on these generic ideas.

