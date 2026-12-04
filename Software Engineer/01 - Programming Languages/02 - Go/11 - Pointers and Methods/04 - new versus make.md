# new versus make

*Go › Pointers and Methods*

Source: https://algorithmxlr8.io/languages/go/module-11-pointers-and-methods/go-new-versus-make

Go has two built in functions that allocate memory. `new` works with any type and gives you a pointer to a zeroed value. `make` works only with slices and maps and channels and gives you a ready to use value. Mixing them up leads to nil maps and confused code.

![new works on any type and returns a pointer to zeroed memory while make works only on slices maps and channels and builds their inner structure](../images/go-new-versus-make/overview.png)

*What new and make each return*

This lesson compares the two side by side. You will see why make exists at all and why a pointer from `new` to a map is not usable. The demo sets up stock records for an anklet workshop.

---

## 1. Why Two Allocators

Some types need more than zeroed memory before they work.

### 1.1 A story from Salem

> 💡 **Step by Step**
> 
> - Murugan makes silver anklets in Salem and keeps stock counts in a map.
> - He created the map with `new` because he thought it meant create a new one.
> - The first write panicked with assignment to entry in nil map.
> - Kalai switched to `make` and explained that maps need a hash table built first.

### 1.2 A plot versus a ready house

> 💡 **Think of It Like This**
> 
> Buying an empty plot gives you land with an address and nothing on it. For a simple shed that is enough. But a shop needs walls and wiring and shelves before it can open. A builder must set those up first.
> 
> **The empty plot with an address is `new` which returns a pointer to zeroed memory. The finished shop is `make` which builds the inner parts of a slice or map or channel. A map without its table is like a shop without shelves.**

---

## 2. The new Function

`new(T)` allocates a zero value of T and returns its address.

```go
count := new(int)
*count += 12

b := new(Batch)
b.Pairs = 40
```

It works with every type. In practice Go developers rarely write it because `&Batch{}` does the same job and can set fields at once. Since Go 1.26 `new` also accepts an expression so `new(450)` returns a pointer to an int holding 450. That is handy for optional fields that need a pointer.

---

## 3. The make Function

`make` builds the hidden structure behind three types.

| Call | What gets built | Result type |
|---|---|---|
| `make([]int, 3, 10)` | A backing array of 10 ints | `[]int` |
| `make(map[string]int)` | An empty hash table | `map[string]int` |
| `make(chan string, 2)` | A channel with a buffer of 2 | `chan string` |

Notice that make returns the value itself and not a pointer. Slices and maps and channels already contain pointers to their inner data so passing them around is cheap.

---

## 4. The Nil Map Trap

Using `new` on these three types gives a pointer to a nil value.

![new on a map type allocates a nil map header so a write panics while make builds a real hash table ready for writes](../images/go-new-versus-make/trap.png)

*new gives a nil map and make gives a working one*

- A pointer to a nil slice is fine because append works on nil.
- A pointer to a nil map panics on the first write.
- A pointer to a nil channel blocks forever on send or receive.

So the rule is simple. Use make for slices and maps and channels. Use a composite literal or `new` for every other type.

---

## 5. Full Demo Program

This program prepares stock records for an anklet workshop. It needs Go 1.26 or newer for `new` with an expression.

```go
package main

import "fmt"

type Batch struct {
	Design string
	Pairs  int
}

func main() {
	count := new(int)
	*count += 12
	fmt.Println("new(int):", *count)

	b := new(Batch)
	b.Design = "ghungroo"
	b.Pairs = 40
	fmt.Printf("new(Batch): %+v\n", *b)

	price := new(450)
	fmt.Println("new(450):", *price)

	weights := make([]int, 3, 10)
	fmt.Println("make slice:", weights, len(weights), cap(weights))

	stock := make(map[string]int)
	stock["payal"] = 25
	fmt.Println("make map:", stock)

	orders := make(chan string, 2)
	orders <- "Kalai"
	fmt.Println("make chan:", len(orders), cap(orders))

	ps := new([]int)
	fmt.Println("new slice is nil:", *ps == nil, len(*ps))

	pm := new(map[string]int)
	fmt.Println("new map is nil:", *pm == nil)
	defer func() {
		fmt.Println("recovered:", recover())
	}()
	(*pm)["payal"] = 1
}
```

Save it as anklets.go and run `go run anklets.go` to see this output.

```plaintext
new(int): 12
new(Batch): {Design:ghungroo Pairs:40}
new(450): 450
make slice: [0 0 0] 3 10
make map: map[payal:25]
make chan: 1 2
new slice is nil: true 0
new map is nil: true
recovered: assignment to entry in nil map
```

1. `new(int)` and `new(Batch)` give pointers to zeroed values that are then filled.
2. `new(450)` returns a pointer to an int that already holds 450.
3. make builds a slice with room for 10 and a map and a buffered channel.
4. `new([]int)` points to a nil slice with length 0.
5. Writing through a pointer from `new` to a map panics and the deferred function recovers it.

Try these changes yourself.

- Replace `new(Batch)` with `&Batch{Design: "ghungroo"}`.
- Append to `*ps` and print the new length.
- Initialise the map pointer with `*pm = make(map[string]int)` before the write.

---

## 6. Common Mistakes

Most confusion comes from the name new which sounds like it builds a complete object. It only hands back zeroed memory.

- Creating a map with `new` and then writing to it.
- Expecting make to return a pointer.
- Calling make on a struct type which does not compile.
- Writing `new(Batch)` when a literal with fields would read better.

> **Golden Rule**
> 
> make is for slices and maps and channels. Everything else uses a literal or `new`.

---

## 7. Interview Questions

This comparison is a favourite Go interview question.

| Question | Short answer |
|---|---|
| What does new return? | A pointer to a zero value of the type |
| Which types can make create? | Slices and maps and channels |
| Does make return a pointer? | No. It returns the value itself |
| Why does new on a map type cause a panic later? | It gives a pointer to a nil map |
| What changed for new in Go 1.26? | It accepts an expression such as new(450) |

---

## 8. Quick Revision

Five points to remember.

- `new(T)` returns `*T` pointing to a zero value.
- make builds slices and maps and channels and returns them directly.
- new on a map type points to a nil map that panics on writes.
- `&T{}` is usually clearer than `new(T)` for structs.
- Since Go 1.26 new also takes an expression.

The next lesson **Pointers to Structs** shows how Go code passes and edits structs through pointers.

