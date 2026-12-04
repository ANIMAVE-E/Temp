# The Comma Ok Idiom

*Go › Maps*

Source: https://algorithmxlr8.io/languages/go/module-8-maps/go-the-comma-ok-idiom

A plain map lookup gives back the zero value when a key is missing. That is convenient until a real stored value is also zero. Go solves this with a second return value called ok that tells you whether the key was actually found.

![A comma ok lookup checks whether the key is present and gives the stored value with true or the zero value with false](../images/go-the-comma-ok-idiom/overview.png)

*The second value says whether the key was found*

This lesson shows the two value lookup and the usual ways to write it. You will see how it separates a stored zero from a missing key. You will also build a simple set and spot the same idiom in other parts of Go.

---

## 1. The Problem of the Silent Zero

A missing key and a stored zero look exactly the same with a single value lookup.

### 1.1 A story from Mysore

> 💡 **Step by Step**
> 
> - Suresh sells Mysore silk sarees and keeps design prices in a map.
> - Free sample swatches were stored with a price of 0.
> - His billing screen showed unknown designs as free samples because both read 0.
> - Deepa switched to a two value lookup and unknown designs now show a clear message.

### 1.2 Asking the storekeeper

> 💡 **Think of It Like This**
> 
> You ask a storekeeper how many red sarees are left. He says zero. Did he check the shelf and find it empty or does the shop never stock red sarees at all? A good storekeeper answers with the count and also says whether the item is in his list.
> 
> **The count is the value. The extra answer about the list is ok. A shelf that exists but is empty is a stored zero with ok set to true here. An item the shop never had is the zero value with ok reporting false here.**

---

## 2. The Comma Ok Form

Ask for two values on the left side of a lookup.

```go
p, ok := stock[design]
```

| Key state | p | ok |
|---|---|---|
| Present with a real price | That price | true |
| Present with price 0 | 0 | true |
| Not in the map | 0 | false |

The name ok is a convention and not a keyword. You may call it found or exists. Go programmers expect ok so most code uses it.

![A single value lookup reads 0 for both sample swatch and kasuti while the comma ok lookup returns true for the stored zero and false for the missing key](../images/go-the-comma-ok-idiom/zero.png)

*Only comma ok can tell a stored zero from a missing key*

---

## 3. Common Shapes in Real Code

The idiom appears in a few standard patterns.

### 3.1 Inside an if statement

```go
if p, ok := stock[design]; ok {
	fmt.Println("price", p)
}
```

The variables live only inside the if block. This keeps the outer scope clean.

### 3.2 Ignoring the value

When you only need presence write `_, ok := stock[design]`. The blank identifier throws the value away.

### 3.3 A set built from a map

Go has no built in collection for unique items. A `map[string]struct{}` fills that gap. The empty struct takes zero bytes and the comma ok check tells you if an item was already added.

### 3.4 The same idiom elsewhere

Type assertions use `v, ok := x.(T)` and channel receives use `v, ok := <-ch`. In each case ok reports whether the first value is real. Later modules cover both.

---

## 4. Full Demo Program

This program prices silk designs and finds repeat customers. It runs on Go 1.22 or newer.

```go
package main

import "fmt"

func price(stock map[string]int, design string) string {
	p, ok := stock[design]
	if !ok {
		return design + ": not in catalogue"
	}
	if p == 0 {
		return design + ": free sample"
	}
	return fmt.Sprintf("%s: Rs %d", design, p)
}

func main() {
	stock := map[string]int{
		"peacock border": 8500,
		"temple zari":    12000,
		"sample swatch":  0,
	}

	plain := stock["sample swatch"]
	missing := stock["kasuti"]
	fmt.Println("plain reads:", plain, missing)

	for _, d := range []string{"temple zari", "sample swatch", "kasuti"} {
		fmt.Println(price(stock, d))
	}

	if _, ok := stock["kasuti"]; !ok {
		stock["kasuti"] = 9800
	}
	fmt.Println("added kasuti:", stock["kasuti"])

	seen := map[string]struct{}{}
	for _, c := range []string{"C12", "C07", "C12", "C30", "C07"} {
		if _, dup := seen[c]; dup {
			fmt.Println("duplicate customer:", c)
			continue
		}
		seen[c] = struct{}{}
	}
	fmt.Println("unique customers:", len(seen))
}
```

Save it as silk.go and run `go run silk.go` to see this output.

```plaintext
plain reads: 0 0
temple zari: Rs 12000
sample swatch: free sample
kasuti: not in catalogue
added kasuti: 9800
duplicate customer: C12
duplicate customer: C07
unique customers: 3
```

1. Both plain reads print 0 so they cannot tell the swatch from kasuti.
2. `price` uses ok to return a clear message for every design.
3. The if form adds kasuti only when it is missing.
4. The set of customers reports each repeat and counts three unique ones.
5. The output is stable because the program never ranges over a map.

Try these changes yourself.

- Rename ok to found and confirm the code still compiles.
- Change the set to `map[string]bool` and compare the code.
- Delete the sample swatch and check what `price` prints for it.

---

## 5. Common Mistakes

Most bugs here come from skipping the check.

- Using a plain lookup when zero is a valid stored value.
- Declaring ok inside an if and then trying to use it after the block.
- Building a set with bool values and forgetting that false is also stored.
- Writing `ok := m[k]` which gives the value and not presence.

> **Golden Rule**
> 
> If zero is a valid value in your map then always use comma ok.

---

## 6. Interview Questions

Comma ok questions are short but reveal care.

| Question | Short answer |
|---|---|
| What does ok mean in v, ok := m[k]? | Whether the key exists in the map |
| What is v when ok is false? | The zero value of the value type |
| Is ok a keyword? | No. It is only a naming convention |
| How do you build a set in Go? | A map with struct{} values and comma ok checks |
| Where else does comma ok appear? | Type assertions and channel receives |

---

## 7. Quick Revision

Keep these lines in mind.

- v, ok := m[k] gives the value plus a presence flag.
- ok is false and v is zero when the key is missing.
- A stored zero still reports ok as `true`.
- Use the if form to keep v and ok in a small scope.
- A map of empty structs plus comma ok works as a set in Go.

The next lesson **Iterating over Maps** loops through every key and explains why the order changes.

