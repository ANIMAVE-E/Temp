# Arrays

*Go › Arrays and Slices*

Source: https://algorithmxlr8.io/languages/go/module-7-arrays-and-slices/go-arrays

An array in Go is a numbered row of values that all share one type and one fixed size. You decide the size when you write the code and it can never grow or shrink. Arrays are the ground floor of Go collections because slices are built on top of them.

![A declaration of seven ints creates seven slots in one block of memory and the size becomes part of the type](../images/go-arrays/overview.png)

*An array is a fixed row of slots in one piece of memory*

This lesson shows how to declare an array and fill it and loop over it. You will learn why the length is part of the type and why assigning an array copies every element. A full demo tracks a week of milk packet stock for a small dairy.

---

## 1. The Problem Arrays Solve

Many programs need to hold a known number of values together.

### 1.1 A story from Kurnool

> 💡 **Step by Step**
> 
> - Ravi runs a small dairy booth in Kurnool that sells milk packets every day of the week.
> - He kept seven separate variables named mon and tue and so on for the daily stock.
> - His niece Sunita wanted the weekly total and had to add seven names by hand.
> - She replaced them with one array of seven numbers and a loop did the sum in three lines.

### 1.2 Why a fixed size helps

> 💡 **Think of It Like This**
> 
> Think of a steel tiffin box with exactly seven compartments. You cannot add an eighth compartment later. Each compartment has a fixed place and you can reach any one of them directly.
> 
> **The tiffin box is the array. The compartments are its elements. Their fixed places are the indexes from 0 to 6. And the promise of seven compartments is the length that the compiler checks.**

---

## 2. Declaring and Filling Arrays

Go gives you a few ways to create an array.

### 2.1 The zero value

Writing `var sold [7]int` creates seven ints set to zero. Every element starts at the zero value of its type. Strings start empty and every bool starts as `false`.

### 2.2 Array literals

```go
stock := [7]int{30, 25, 40, 35, 20, 50, 45}
days := [...]string{"Mon", "Tue", "Wed"}
marks := [5]int{1: 90, 3: 75}
```

The three dots ask the compiler to count the values for you. So `days` has type `[3]string`. The last line sets only index 1 and index 3 and leaves the rest at zero.

| Way to create | What you get |
|---|---|
| Zero value with `var a [3]int` | Three zeros |
| Literal `[3]int{4, 5, 6}` | Exactly the three listed values |
| Counted literal `[...]int{4, 5}` | An array whose type is `[2]int` |
| Indexed literal `[4]int{2: 9}` | Index 2 holds 9 and the rest are zero |
| Built in `len(a)` | The length fixed at compile time |

### 2.3 Reading and writing elements

Use square brackets with an index that starts at 0. The last valid index is one less than the length. A constant index that is out of range fails at compile time. A variable index that is out of range makes the program panic at run time.

---

## 3. The Length Is Part of the Type

This is the rule that surprises people coming from other languages.

An array of 7 ints and an array of 5 ints are two different types. You cannot assign one to the other. A function that takes `[7]int` will not accept `[5]int`. This is one reason most Go code passes slices around instead of arrays.

Arrays of the same type can be compared with `==` when their element type is comparable. Two arrays are equal when every element matches. That also means an array can be a map key while a slice cannot.

---

## 4. Arrays Are Values

In Go an array variable holds the whole array and not a reference to it.

![Passing stock to restock copies all seven numbers so the function changes its own copy and returns a new array](../images/go-arrays/copy.png)

*Passing an array to a function copies every element*

When you assign an array to another variable Go copies all its elements. When you pass an array to a function the function gets its own copy too. Changes inside the function stay inside unless you return the array or pass a pointer to it.

Copying is cheap for seven ints. For an array of a million elements every call would copy a million values. Large data almost always lives in slices for this reason.

---

## 5. Full Demo Program

This program tracks a week of milk stock. It runs on any Go version and uses only the standard library.

```go
package main

import "fmt"

func restock(week [7]int) [7]int {
	for i := range week {
		week[i] += 10
	}
	return week
}

func main() {
	var sold [7]int
	sold[0] = 42
	sold[6] = 55
	fmt.Println("empty days:", sold)

	days := [...]string{"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"}
	stock := [7]int{30, 25, 40, 35, 20, 50, 45}

	fresh := restock(stock)
	fmt.Println("original:", stock)
	fmt.Println("restocked:", fresh)

	total := 0
	for i, n := range stock {
		total += n
		if n < 30 {
			fmt.Printf("%s is low with %d packets\n", days[i], n)
		}
	}
	fmt.Println("week total:", total, "length:", len(stock))

	copyOfStock := stock
	copyOfStock[0] = 0
	fmt.Println("same?", stock == copyOfStock, stock[0], copyOfStock[0])
}
```

Save it as stock.go and run `go run stock.go` in a terminal. You will see this output.

```plaintext
empty days: [42 0 0 0 0 0 55]
original: [30 25 40 35 20 50 45]
restocked: [40 35 50 45 30 60 55]
Tue is low with 25 packets
Fri is low with 20 packets
week total: 245 length: 7
same? false 30 0
```

1. `var sold [7]int` starts with seven zeros and two of them are then set by index.
2. `[...]string` lets the compiler count the seven day names.
3. `restock` receives a copy so `stock` in main keeps its old numbers.
4. The range loop gives both the index and the value and flags days below 30 packets.
5. `copyOfStock := stock` makes a full copy so changing it leaves the original alone and the comparison prints `false`.

Try these changes yourself.

- Change the restock function to take `*[7]int` and see the original change.
- Try to pass a `[5]int` to restock and read the compiler error.
- Read `stock[7]` with a constant index and note that the build fails.

---

## 6. Common Mistakes

These errors show up often in the first week of Go.

- Expecting a function to change the caller's array when it only received a copy.
- Using `len(a)` as an index when the last valid index is one less.
- Mixing up `[5]int` and `[]int`. The first is an array and the second is a slice.
- Passing huge arrays by value in a hot loop and paying for the copy every time.

> **Golden Rule**
> 
> An array is a value with a fixed size. Use it when the count is truly fixed and reach for a slice in all other cases.

---

## 7. Interview Questions

Interviewers often check that you know how arrays differ from slices.

| Question | Short answer |
|---|---|
| Can a Go array change size? | No. The size is fixed when the type is written |
| Are [3]int and [4]int the same type? | No. The length is part of the array type |
| What happens when you pass an array to a function? | The whole array is copied |
| Can arrays be compared with ==? | Yes when the element type is comparable |
| What does [...]int{1, 2} mean? | The compiler counts the values and the type is [2]int |

---

## 8. Quick Revision

Remember these points before the next lesson.

- An array holds a fixed number of values of one type in one block of memory.
- Elements start at the zero value and indexes run from 0 to length minus one.
- The length is part of the type so [7]int and [5]int never mix.
- Assigning or passing an array copies every element.
- Arrays can be compared and used as map keys when their elements allow it.

The next lesson **Slices** introduces the flexible view over an array that Go programs use almost everywhere.

