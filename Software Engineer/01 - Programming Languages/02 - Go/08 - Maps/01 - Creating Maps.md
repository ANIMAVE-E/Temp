# Creating Maps

*Go › Maps*

Source: https://algorithmxlr8.io/languages/go/module-8-maps/go-creating-maps

A map stores values under keys so you can find any value fast without scanning a list. You give it a key like an item name and it hands back the value like a price. Go builds maps into the language so you never need a library for them.

![The key lota is hashed by the runtime to find the right bucket in the map table which returns the price 450](../images/go-creating-maps/overview.png)

*A map turns a key into its value in one quick step*

This lesson covers the map type and the ways to create one. You will learn why a nil map can be read but not written. You will also see which types are allowed as keys and why maps behave like references when passed to functions.

---

## 1. Why Maps Exist

Searching a slice for a name gets slow as the list grows.

### 1.1 A story from Moradabad

> 💡 **Step by Step**
> 
> - Imran sells brass lotas and diyas and thalis from a workshop in Moradabad.
> - His billing script kept items in one slice and prices in another slice.
> - Every bill looped through all 600 items to find a matching name.
> - Nazia replaced both slices with one `map[string]int` and each price lookup became one line.

### 1.2 A shop register

> 💡 **Think of It Like This**
> 
> Think of the thick price register at a wholesale shop with tabs for every letter. To find the price of a lota you jump to the L tab and read the line. You never start reading from page one.
> 
> **The register is the map. The item name is the key and the price is the value. Jumping straight to the right tab is the hashing step that makes lookups fast.**

---

## 2. The Map Type

A map type names its key type and its value type.

```go
var prices map[string]int
```

Read it as a map from string keys to int values. Keys must be comparable with `==`. Strings and numbers and bools work. Arrays and structs work when their fields are comparable. Slices and maps and functions cannot be keys.

| Key type | Allowed |
|---|---|
| string or int or float64 | Yes |
| bool or a pointer or a channel | Yes |
| Struct with comparable fields | Yes |
| Array of comparable elements | Yes |
| Slice or map or function | No and the code does not compile |

---

## 3. Three Ways to Create a Map

Every working map comes from a literal or from make.

### 3.1 A map literal

```go
prices := map[string]int{
	"lota":  450,
	"diya":  120,
	"thali": 900,
}
```

Each line has a key and a colon and a value. The trailing comma after the last pair is required when the closing brace is on its own line.

### 3.2 make with no size

`stock := make(map[string]int)` gives an empty map that is ready for writes. Use it when entries arrive later.

### 3.3 make with a size hint

`make(map[int]string, 100)` tells the runtime to prepare room for about 100 entries. The map still starts with length 0. The hint only saves some growth work later.

![A literal and make with or without a hint give maps that accept writes while a nil map from var gives zero on reads and panics on writes](../images/go-creating-maps/ways.png)

*Only a nil map refuses writes*

---

## 4. The Nil Map Trap

Declaring a map with `var` and no value gives a nil map.

A nil map behaves like an empty map for reading. Its length is 0 and every lookup returns the zero value. Writing to it panics with the message assignment to entry in nil map. Always create the map with make or a literal before the first write.

Maps are also reference like. A map variable holds a pointer to the runtime table. Passing a map to a function lets the function add entries that the caller will see.

---

## 5. Full Demo Program

This program sets up maps for a brass workshop. It runs on any recent Go version. Printing a whole map with fmt shows keys in sorted order so the output is stable.

```go
package main

import "fmt"

type cell struct {
	row, col int
}

func addStock(stock map[string]int, item string, n int) {
	stock[item] = n
}

func main() {
	prices := map[string]int{
		"lota":  450,
		"diya":  120,
		"thali": 900,
	}
	fmt.Println("prices:", prices, "len:", len(prices))

	stock := make(map[string]int)
	addStock(stock, "lota", 25)
	addStock(stock, "bell", 40)
	fmt.Println("stock:", stock)

	orders := make(map[int]string, 100)
	orders[1001] = "Imran"
	fmt.Println("orders:", orders, len(orders))

	shelf := map[cell]string{{1, 2}: "kalash", {0, 0}: "urli"}
	fmt.Println("shelf:", shelf[cell{1, 2}])

	var empty map[string]int
	fmt.Println("nil map:", empty == nil, len(empty), empty["lota"])

	defer func() {
		fmt.Println("recovered:", recover())
	}()
	empty["lota"] = 1
}
```

Save it as brass.go and run `go run brass.go` to see this output.

```plaintext
prices: map[diya:120 lota:450 thali:900] len: 3
stock: map[bell:40 lota:25]
orders: map[1001:Imran] 1
shelf: kalash
nil map: true 0 0
recovered: assignment to entry in nil map
```

1. The literal creates three prices and `len` reports 3.
2. `addStock` writes into the map it receives and main sees both new entries.
3. The size hint of 100 does not change the length which is 1 after one write.
4. A struct with two ints works as a key so a shelf position maps to an item.
5. The nil map reads as empty but the write panics and the deferred function recovers it.

Try these changes yourself.

- Change the key type to `[]int` and read the compiler error.
- Remove the comma after the last literal entry and see the syntax error.
- Fix the nil map by adding `empty = map[string]int{}` before the write.

---

## 6. Common Mistakes

New Go developers hit these in the first week.

- Writing to a map declared with only `var` and getting a panic.
- Using a slice as a key and fighting the compiler.
- Expecting a size hint to create entries or set a maximum size.
- Assuming a function received a private copy of the map.

> **Golden Rule**
> 
> Create a map with make or a literal before the first write. A nil map is only good for reading.

---

## 7. Interview Questions

Map creation questions are common warm ups.

| Question | Short answer |
|---|---|
| What is the zero value of a map? | nil |
| What happens when you write to a nil map? | The program panics |
| Which types can be map keys? | Any comparable type such as string or int or a simple struct |
| What does the second argument to make do for a map? | It is a size hint to reduce growth work |
| Does passing a map copy its entries? | No. The function sees the same table |

---

## 8. Quick Revision

Remember these points about creating maps.

- A map type is written map[KeyType]ValueType.
- Create maps with a literal or with make.
- A nil map reads as empty and panics on writes.
- Keys must be comparable so slices and maps cannot be keys.
- Maps behave like references when passed to functions.

The next lesson **Adding, Reading and Deleting Keys** shows the everyday operations on a map.

