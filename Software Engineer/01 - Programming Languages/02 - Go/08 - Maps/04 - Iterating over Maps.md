# Iterating over Maps

*Go › Maps*

Source: https://algorithmxlr8.io/languages/go/module-8-maps/go-iterating-over-maps

A range loop visits every key and value in a map. It is the only way to see all entries. The surprise is that the order is not fixed. Go deliberately changes it from run to run so that no program can depend on it.

![Ranging over the crates map starts at a random point so two runs visit the four villages in different orders](../images/go-iterating-over-maps/overview.png)

*The same map can be visited in a different order each run*

This lesson shows the range forms for maps and why the order is random. You will learn to produce a stable order by sorting the keys. You will also see which changes to a map are safe while a loop is running.

---

## 1. Why Order Matters

Reports and tests often need the same order every time.

### 1.1 A story from Nanded

> 💡 **Step by Step**
> 
> - Amol buys bananas from villages around Nanded and keeps crate counts in a map.
> - His daily report printed villages straight from a range loop over the map.
> - Truck drivers complained that the list order changed every morning.
> - Snehal sorted the village names first and the report became the same every day.

### 1.2 A bag of name chits

> 💡 **Think of It Like This**
> 
> Picture name chits in a cloth bag. You can pull out every chit one by one and read each name. But you cannot promise which chit comes out first. If you want alphabetical order you must lay the chits on a table and arrange them.
> 
> **The bag is the map. Pulling chits is the range loop. The random first chit is the random iteration order. Arranging them on the table is sorting the keys into a slice.**

---

## 2. Range Forms

Range over a map gives keys and values.

| Form | What you get |
|---|---|
| `for k, v := range m` | Each key with its value |
| `for k := range m` | Only the keys |
| `for _, v := range m` | Only the values |
| `for range m` | One turn per entry with no variables |

Ranging over a nil map is fine and simply runs zero times. The variables are fresh copies so changing `v` inside the loop does not change the map. Write `m[k] = newValue` when you want to change a stored value.

---

## 3. Why the Order Is Random

The Go team randomised map iteration on purpose.

Early Go programs began to rely on the order that a map happened to use. When the runtime changed those programs broke. Now each range loop starts at a random position. A bug that depends on order shows up in testing instead of in production. Operations that do not care about order such as sums and counts are always safe.

Printing a whole map with fmt works differently. The fmt package sorts keys before printing so its output is stable.

---

## 4. Getting a Stable Order

Collect the keys and sort them and then range over the sorted slice.

![maps.Keys gives an iterator over keys which slices.Sorted turns into a sorted slice that gives the same report every run](../images/go-iterating-over-maps/sorted.png)

*Sort the keys when order matters*

```go
villages := slices.Sorted(maps.Keys(crates))
for _, v := range villages {
	fmt.Println(v, crates[v])
}
```

`maps.Keys` returns an iterator and `slices.Sorted` collects and sorts it. Both need Go 1.23 or newer. For a custom order use `slices.SortedFunc` with a compare function.

### 4.1 Changing a map during a loop

Deleting entries during a range loop is safe. A deleted entry that has not been reached yet will not be produced. Adding entries during a loop is allowed but the new entries may or may not show up in that same loop. Avoid depending on them.

---

## 5. Full Demo Program

This program builds a banana collection report. It needs Go 1.23 or newer for the maps and slices iterator helpers.

```go
package main

import (
	"fmt"
	"maps"
	"slices"
)

func main() {
	crates := map[string]int{
		"Ardhapur": 120,
		"Hadgaon":  75,
		"Bhokar":   40,
		"Mudkhed":  95,
	}

	total := 0
	for _, n := range crates {
		total += n
	}
	fmt.Println("total crates:", total)

	villages := slices.Sorted(maps.Keys(crates))
	for _, v := range villages {
		fmt.Printf("%-9s %3d\n", v, crates[v])
	}

	for v, n := range crates {
		if n < 50 {
			delete(crates, v)
		}
	}
	fmt.Println("after removing small loads:", len(crates))

	same := 0
	first := fmt.Sprint(slices.Collect(maps.Keys(crates)))
	for i := 0; i < 50; i++ {
		if fmt.Sprint(slices.Collect(maps.Keys(crates))) == first {
			same++
		}
	}
	fmt.Println("order matched first run every time:", same == 50)

	byCount := slices.SortedFunc(maps.Keys(crates), func(a, b string) int {
		return crates[b] - crates[a]
	})
	fmt.Println("biggest first:", byCount)
}
```

Save it as banana.go and run `go run banana.go` to see this output.

```plaintext
total crates: 330
Ardhapur  120
Bhokar     40
Hadgaon    75
Mudkhed    95
after removing small loads: 3
order matched first run every time: false
biggest first: [Ardhapur Mudkhed Hadgaon]
```

1. The sum loop ignores order so the total is always 330.
2. Sorted keys print the villages in alphabetical order on every run.
3. Deleting Bhokar while ranging is safe and three villages remain.
4. Fifty collections of keys never all match the first order which shows the randomness.
5. `slices.SortedFunc` orders villages by crate count with the biggest first.

Try these changes yourself.

- Replace the sorted loop with a direct range and run the program a few times.
- Sort the villages in reverse alphabetical order with `slices.SortedFunc`.
- Double every value inside a range loop by writing back with the key.

---

## 6. Common Mistakes

Order bugs are easy to miss on your own laptop.

- Printing a report straight from a range loop and expecting a fixed order.
- Writing tests that compare a slice built from map iteration.
- Changing `v` in the loop and expecting the map to change.
- Adding keys during a loop and assuming they will be visited.

> **Golden Rule**
> 
> Never trust the order of a map. Sort the keys whenever a person or a test will read the result.

---

## 7. Interview Questions

Iteration order is a favourite Go interview topic.

| Question | Short answer |
|---|---|
| Is map iteration order fixed? | No. It is randomised on purpose |
| Why did Go randomise it? | So code cannot depend on an order the runtime may change |
| How do you print a map in key order? | Sort the keys and range over the sorted slice |
| Is it safe to delete during a range? | Yes. Deleted entries that are not reached are skipped |
| Why is fmt output of a map stable? | fmt sorts the keys before printing |

---

## 8. Quick Revision

The rules of looping over maps.

- for k, v := range m visits every entry once.
- The order is random and changes between runs.
- Sort keys with slices.Sorted(maps.Keys(m)) for a stable order.
- Deleting during a loop is safe and adding is unpredictable.
- Loop variables are copies so write back through the key.

The next lesson **Maps with Struct and Slice Values** stores richer data under each key.

