# The Empty Interface and any

*Go › Interfaces*

Source: https://algorithmxlr8.io/languages/go/module-12-interfaces/go-the-empty-interface-and-any

An interface with no methods is satisfied by every type. Go spells it `interface{}` and since Go 1.18 also gives it the short name `any`. A variable of type any can hold an int or a string or a struct or any other value.

![Values of every type such as ints and strings and structs and slices satisfy any so one slice of any can hold them all but using a value needs a type assertion](../images/go-the-empty-interface-and-any/overview.png)

*any accepts every type*

This lesson shows where any is useful and what it costs. You will see how fmt and encoding/json use it. You will also meet two traps: comparing values that cannot be compared and the nil pointer stored inside an interface value.

---

## 1. Why an Empty Interface

Some code truly does not know the type of the data in advance.

### 1.1 A story from Shillong

> 💡 **Step by Step**
> 
> - Daniel runs a guitar and music shop in Shillong and receives orders as JSON from a website.
> - Some fields were numbers and some were text and some were true or false values.
> - He did not want a struct for every experimental form the website tried.
> - Grace decoded the forms into `map[string]any` and read each field after checking its type.

### 1.2 A cloak room counter

> 💡 **Think of It Like This**
> 
> A cloak room at a concert accepts anything. Bags and jackets and umbrellas and guitar cases all go in. The attendant gives a token and writes what kind of item it is. To use the item later you must collect it and know what it is.
> 
> **The cloak room is any. Every item fits because nothing is required. The written note is the dynamic type stored inside. Collecting and checking the item is the type assertion you need before using the value.**

---

## 2. Where any Appears

You already use any every day.

| Place | Why any is used |
|---|---|
| `fmt.Println(a ...any)` | Print values of every type |
| `map[string]any` from JSON | Fields of unknown shape |
| `[]any` | A list with mixed types |
| Generic code before Go 1.18 | Containers that held any value |

JSON numbers decoded into any become `float64` even when they look like whole numbers. That surprises many people the first time.

---

## 3. The Cost of any

Accepting everything means the compiler checks nothing.

- You cannot call methods or do arithmetic on an any value directly.
- You must use a type assertion or a type switch to get the real type back.
- Mistakes that the compiler would catch become run time panics.
- Storing small values in an interface may allocate memory.

Prefer a concrete type or a small interface or generics when you know the shape. Reach for any at the edges of a program where data really is unknown.

---

## 4. Comparison and nil Traps

Two any values compare equal only when both the dynamic type and the value match.

So `any(7) == any(int64(7))` is false because int and int64 are different types. Comparing two any values that hold slices compiles but panics at run time because slices are not comparable.

![An empty any has nil type and nil value so it equals nil while storing a nil Guitar pointer gives it a type so box == nil is false](../images/go-the-empty-interface-and-any/nil.png)

*A nil pointer inside an interface is not a nil interface*

The second trap is subtle. Storing a nil `*Guitar` in an any gives the interface a type even though the pointer is nil. The interface is no longer nil. This often breaks error checks and later lessons return to it.

---

## 5. Full Demo Program

This program handles mixed data in a music shop. It runs on Go 1.18 or newer.

```go
package main

import (
	"encoding/json"
	"fmt"
)

type Guitar struct {
	Model string
	Price int
}

func describe(v any) string {
	return fmt.Sprintf("%v (%T)", v, v)
}

func main() {
	var box any
	fmt.Println("empty any is nil:", box == nil)

	items := []any{42, "Grace", 3.5, true, Guitar{"Cajun", 18000}, []int{1, 2}}
	for _, it := range items {
		fmt.Println(describe(it))
	}

	var order map[string]any
	_ = json.Unmarshal([]byte(`{"buyer":"Daniel","qty":2,"gift":false}`), &order)
	fmt.Printf("qty is %v of type %T\n", order["qty"], order["qty"])

	var a any = 7
	var b any = 7
	var c any = int64(7)
	fmt.Println("a == b:", a == b, "a == c:", a == c)

	var g *Guitar
	box = g
	fmt.Println("holds nil pointer, box == nil:", box == nil)

	defer func() {
		fmt.Println("recovered:", recover())
	}()
	var s1 any = []int{1}
	var s2 any = []int{1}
	fmt.Println(s1 == s2)
}
```

Save it as guitars.go and run `go run guitars.go` to see this output.

```plaintext
empty any is nil: true
42 (int)
Grace (string)
3.5 (float64)
true (bool)
{Cajun 18000} (main.Guitar)
[1 2] ([]int)
qty is 2 of type float64
a == b: true a == c: false
holds nil pointer, box == nil: false
recovered: runtime error: comparing uncomparable type []int
```

1. A fresh any is nil because it has no type and no value.
2. One slice of any holds six values of six different types and %T prints each type.
3. The JSON quantity arrives as a float64 value and not as a whole number type.
4. 7 as int equals 7 as int but not 7 as int64.
5. A nil Guitar pointer makes the any non nil and comparing slices panics.

Try these changes yourself.

- Write `box + 1` with box holding 7 and read the compile error.
- Decode the JSON into a struct with an int field and compare the result.
- Store `nil` directly in box and check `box == nil` again.

---

## 6. Common Mistakes

any is convenient and that makes it easy to overuse.

- Using any for every parameter and losing compile time checks.
- Expecting JSON numbers in any to be ints.
- Comparing any values that might hold slices or maps.
- Returning a nil pointer as any and then checking for nil.

> **Golden Rule**
> 
> Use any only when the type is truly unknown. Convert it to a real type as soon as you can.

---

## 7. Interview Questions

These show up whenever interfaces are discussed.

| Question | Short answer |
|---|---|
| What is any? | An alias for interface{} that every type satisfies |
| When was any added? | Go 1.18 |
| What type do JSON numbers get in any? | float64 |
| Is an any holding a nil pointer equal to nil? | No. It still has a type |
| Can comparing two any values panic? | Yes when they hold uncomparable types such as slices |

---

## 8. Quick Revision

Five facts about any.

- interface{} has no methods so every type satisfies it.
- any is the short alias added in Go 1.18.
- fmt and encoding/json rely on any for unknown data.
- You need an assertion before using the stored value.
- Equality checks type and value and a typed nil is not nil.

The next lesson **Type Assertions** shows how to take the real value back out of an interface variable.

