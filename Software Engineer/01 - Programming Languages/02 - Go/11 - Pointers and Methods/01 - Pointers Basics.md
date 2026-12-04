# Pointers Basics

*Go › Pointers and Methods*

Source: https://algorithmxlr8.io/languages/go/module-11-pointers-and-methods/go-pointers-basics

A pointer is a value that holds the memory address of another value. With a pointer a function can change a variable that belongs to its caller. Go keeps pointers simple and safe. There is no pointer arithmetic and the garbage collector frees memory for you.

![p is set to the address of stock with type pointer to int and reading or writing through p touches the same memory as stock](../images/go-pointers-basics/overview.png)

*A pointer holds the address of a variable*

This lesson covers the address operator and the dereference operator and the nil pointer. You will see how pointers let functions change caller data. The demo tracks stock in a Ratlam sev shop.

---

## 1. Why Pointers Exist

Go passes every argument by value so functions get copies.

### 1.1 A story from Ratlam

> 💡 **Step by Step**
> 
> - Mukesh sells Ratlami sev from a shop in Ratlam and tracks stock in kilograms.
> - He wrote a function to add fresh stock but the count in main never changed.
> - The function was changing its own copy of the number.
> - Rekha changed the parameter to a pointer and the stock updated correctly.

### 1.2 A house address on a slip

> 💡 **Think of It Like This**
> 
> If you want a friend to water your plants you can bring them a photo of the plants or give them your house address. Watering the photo does nothing. With the address the friend can go to the real plants.
> 
> **The photo is a copy of a value. The address on a slip is a pointer. Going to the house and watering the plants is dereferencing. A blank slip with no address is a nil pointer.**

---

## 2. The Two Operators

Two symbols do all the work.

| Syntax | Meaning |
|---|---|
| `&stock` | The address of stock |
| `*int` | The type pointer to int |
| `*p` | The value stored at the address in p |
| `*p = 25` | Write 25 into that memory |
| `var p *int` | A nil pointer that points nowhere |

The star has two jobs. In a type it means pointer to. In an expression it means follow the pointer. Two pointers are equal when they hold the same address.

You can build a pointer to any type. A `*string` points at a string and a `*Order` points at a struct. Pointers to structs are so common that a later lesson in this module covers them on their own. For now focus on the simple case of a pointer to a number.

---

## 3. Changing Caller Data

Passing a pointer gives a function access to the original variable.

![addValue gets a copy so stock stays 25 while addPointer gets the address so writing through it makes stock 30](../images/go-pointers-basics/call.png)

*A copy cannot change the caller but a pointer can*

The function still receives a copy. It is a copy of the address. Both copies point to the same variable so writing through either one changes it. This is how Go gets the effect of pass by reference without a special keyword.

---

## 4. Nil and Safety

The zero value of a pointer is nil.

- Dereferencing a nil pointer panics with a nil pointer dereference error.
- Check `p != nil` when a pointer may be missing.
- Returning `&n` from a function is safe. The compiler moves n to the heap when it outlives the call.
- Go has no pointer arithmetic so you cannot walk off into random memory.

The compiler step that decides whether a value lives on the stack or the heap is called escape analysis. You can see its decisions with `go build -gcflags=-m`.

---

## 5. Full Demo Program

This program updates stock at a sev shop. It runs on any recent Go version. It never prints raw addresses because they change on every run.

```go
package main

import "fmt"

func addValue(kg int) {
	kg += 5
}

func addPointer(kg *int) {
	*kg += 5
}

func newCounter(start int) *int {
	n := start
	return &n
}

func main() {
	stock := 20
	p := &stock
	fmt.Println("stock:", stock, "via pointer:", *p)

	*p = 25
	fmt.Println("after *p = 25:", stock)

	addValue(stock)
	fmt.Println("after addValue:", stock)

	addPointer(&stock)
	fmt.Println("after addPointer:", stock)

	q := p
	*q -= 10
	fmt.Println("q and p share:", stock, p == q)

	c := newCounter(100)
	*c++
	fmt.Println("counter from function:", *c)

	var none *int
	fmt.Println("nil pointer:", none == nil)

	defer func() {
		fmt.Println("recovered:", recover())
	}()
	fmt.Println(*none)
}
```

Save it as sev.go and run `go run sev.go` to see this output.

```plaintext
stock: 20 via pointer: 20
after *p = 25: 25
after addValue: 25
after addPointer: 30
q and p share: 20 true
counter from function: 101
nil pointer: true
recovered: runtime error: invalid memory address or nil pointer dereference
```

1. `p` holds the address of stock so `*p` reads 20 and writing 25 changes stock.
2. `addValue` changes a copy and stock stays 25.
3. `addPointer` writes through the address and stock becomes 30.
4. `q := p` copies the address so both pointers change the same variable.
5. `newCounter` safely returns the address of a local and the nil dereference is recovered.

Try these changes yourself.

- Print `p` itself and run twice to see the address change.
- Add a nil check inside `addPointer` and call it with nil.
- Run `go build -gcflags=-m sev.go` and find the line that says n escapes.

---

## 6. Common Mistakes

Pointer bugs are few in Go but they still happen.

- Dereferencing a pointer before checking it is not nil.
- Passing a value and expecting the function to change the caller.
- Using pointers for tiny values everywhere when a copy is simpler.
- Fearing that returning the address of a local variable is unsafe.

> **Golden Rule**
> 
> Use a pointer when a function must change the caller's value or when copying is expensive. Check for nil before you follow it.

---

## 7. Interview Questions

Pointer questions are a staple of Go screening rounds.

| Question | Short answer |
|---|---|
| What does & do? | Takes the address of a variable |
| What does * do in an expression? | Reads or writes the value at an address |
| What is the zero value of a pointer? | nil |
| Is returning the address of a local safe? | Yes. Escape analysis moves it to the heap |
| Does Go have pointer arithmetic? | No |

---

## 8. Quick Revision

Five pointer facts.

- A pointer holds the address of another value.
- & takes an address and * follows it.
- Passing a pointer lets a function change caller data.
- A nil pointer panics when dereferenced.
- Go has no pointer arithmetic and returning local addresses is safe.

The next lesson **Methods** attaches functions to your own types.

