# The cmp and slices Packages

*Go › Generics*

Source: https://algorithmxlr8.io/languages/go/module-15-generics/go-the-cmp-and-slices-packages

Go 1.21 added two small generic packages to the standard library. `cmp` holds the ordered constraint and helpers for comparing values. `slices` holds the everyday operations on slices such as sorting and searching and finding the smallest value. Together they replace dozens of hand written loops.

![Package cmp provides the Ordered constraint and Compare and Less and Or which power the slices package functions like Sort and BinarySearch and Contains that work on slices of any element type](../images/go-the-cmp-and-slices-packages/overview.png)

*Two generic packages that replace hand written loops*

This lesson tours the functions you will use most from both packages. You will learn the three way compare rule that sorting depends on and how `cmp.Or` builds a sort on several keys. The demo sorts jeans orders for a denim unit by waist and price and shop name.

---

## 1. The Problem

Before these packages every team wrote the same helpers again and again.

### 1.1 A story from Bellary

> 💡 **Step by Step**
> 
> - Basavaraj runs a denim stitching unit in Bellary that ships jeans to shops in nearby towns.
> - His order service had its own contains and indexOf and max helpers for ints and strings and orders.
> - His developer Rekha found that the max helper for orders broke on an empty list and crashed the morning report.
> - She deleted the helpers and used `slices` and `cmp` from the standard library with well tested behaviour.

> 💡 **Think of It Like This**
> 
> Think of the tailor's measuring tape. Every tailor in the town uses the same tape with the same markings so a measurement taken in one shop means the same thing in another.
> 
> **cmp is the tape because it gives one standard way to say smaller or equal or larger. slices is the set of tools that use that tape for sorting and finding and picking the biggest piece.**

---

## 2. Package cmp

The package is tiny but everything else builds on it.

| Name | What it does |
|---|---|
| cmp.Ordered | Constraint for types that support less than such as ints and floats and strings |
| cmp.Compare(a, b) | Returns negative one when a is smaller and zero when equal and one when larger |
| cmp.Less(a, b) | Reports whether a is less than b |
| cmp.Or(vals...) | Returns the first value that is not the zero value |

Go 1.21 also added the built in functions `min` and `max` for a few values. Use them for single numbers and the slices versions for whole slices.

---

## 3. Package slices

These are the functions you will reach for most.

| Function | Use |
|---|---|
| slices.Sort | Sorts a slice of an ordered type in place |
| slices.SortFunc | Sorts using your own three way compare function |
| slices.SortStableFunc | Like SortFunc but keeps equal items in their original order |
| slices.BinarySearch | Finds a value in a sorted slice and reports whether it exists |
| slices.Contains and Index | Linear search for a value |
| slices.IndexFunc | Linear search with a test function |
| slices.Min and Max | Smallest and largest item and they panic on an empty slice |
| slices.Compact | Removes consecutive duplicates |
| slices.Clone and Equal | Copy a slice and compare two slices |

---

## 4. Sorting on Several Keys

`SortFunc` wants a function that returns a negative number or zero or a positive number. `cmp.Or` chains several comparisons neatly.

![Two orders are compared by waist first and only when equal by price from high to low and only when that is equal by shop name](../images/go-the-cmp-and-slices-packages/sortfunc.png)

*cmp.Or falls through to the next key only on a tie*

1. The waist comparison decides the order whenever the waists differ.
2. On a tie it returns zero so `cmp.Or` moves to the price comparison.
3. Price is compared as b against a which puts the higher price first.
4. Shop names break the final tie so the output is the same on every run.

---

## 5. Full Demo Program

This program needs Go 1.22 or newer because `cmp.Or` arrived in that release.

```go
package main

import (
	"cmp"
	"fmt"
	"slices"
	"strings"
)

type order struct {
	shop  string
	waist int
	price int
}

func main() {
	waists := []int{34, 30, 32, 30, 36, 32}
	slices.Sort(waists)
	fmt.Println("sorted:", waists)
	fmt.Println("unique:", slices.Compact(slices.Clone(waists)))

	i, found := slices.BinarySearch(waists, 34)
	fmt.Println("34 at:", i, found)
	fmt.Println("has 38:", slices.Contains(waists, 38))
	fmt.Println("min max:", slices.Min(waists), slices.Max(waists))

	fmt.Println("compare:", cmp.Compare(30, 32), cmp.Compare("b", "a"), cmp.Compare(5, 5))

	orders := []order{
		{"Kurugodu", 32, 899},
		{"Hosapete", 30, 1199},
		{"Siruguppa", 32, 749},
		{"Sandur", 30, 1199},
	}
	slices.SortFunc(orders, func(a, b order) int {
		return cmp.Or(
			cmp.Compare(a.waist, b.waist),
			cmp.Compare(b.price, a.price),
			strings.Compare(a.shop, b.shop),
		)
	})
	for _, o := range orders {
		fmt.Println(o.waist, o.price, o.shop)
	}

	idx := slices.IndexFunc(orders, func(o order) bool { return o.price < 800 })
	fmt.Println("first cheap order:", orders[idx].shop)
	fmt.Println("label:", cmp.Or("", "", "plain denim"))
}
```

Save it as denim.go and run `go run denim.go` to see the output below.

```plaintext
sorted: [30 30 32 32 34 36]
unique: [30 32 34 36]
34 at: 4 true
has 38: false
min max: 30 36
compare: -1 1 0
30 1199 Hosapete
30 1199 Sandur
32 899 Kurugodu
32 749 Siruguppa
first cheap order: Siruguppa
label: plain denim
```

1. `slices.Sort` orders the waist sizes in place.
2. `Compact` on a clone removes repeated neighbours and leaves the original sorted slice untouched.
3. `BinarySearch` finds 34 at index 4 because the slice is sorted.
4. `cmp.Compare` returns negative one and one and zero for the three pairs.
5. The orders come out by waist then by price high to low then by shop name.
6. `cmp.Or` on strings skips the two empty values and returns plain denim.

Try these changes yourself.

- Sort the orders by price alone with `SortStableFunc` and see that equal prices keep their order.
- Call `slices.Max` on an empty slice and read the panic.
- Use `slices.Insert` to add waist 31 in the right sorted place.

---

## 6. Common Mistakes

Small details here cause wrong results without errors.

- Calling `BinarySearch` on a slice that is not sorted.
- Writing a compare function that returns only true or false like the old sort package.
- Forgetting that `Sort` and `Compact` change the slice you pass in.
- Calling `Min` or `Max` without checking for an empty slice.

> **Golden Rule**
> 
> Prefer slices and cmp over hand written helpers. Clone first when you must keep the original order.

---

## 7. Interview Questions

These packages show up in modern Go code reviews and interviews.

| Question | Short answer |
|---|---|
| What does cmp.Compare return? | Negative when smaller and zero when equal and positive when larger |
| What is cmp.Ordered? | A constraint for types that support the less than operator |
| How do you sort by several fields? | SortFunc with cmp.Or over several cmp.Compare calls |
| What does BinarySearch need? | A slice already sorted in ascending order |
| When were these packages added? | Go 1.21 with cmp.Or added in Go 1.22 |

---

## 8. Quick Revision

Close the generics module with these points.

- cmp gives Ordered and Compare and Less and Or.
- slices gives Sort and search and Min and Max and more.
- SortFunc uses a three way compare that returns a number.
- cmp.Or chains comparisons and falls through on zero.
- Several slices functions change the slice in place.

This completes Module 15. The next lesson **What is a Goroutine?** starts Module 16 on running work at the same time.

