# Defining Structs

*Go › Structs*

Source: https://algorithmxlr8.io/languages/go/module-10-structs/go-defining-structs

A struct groups related values under one name. Each value is a field with its own name and type. Go has no classes so structs are how you model real things like a booking or a customer or an order.

![The declaration type Booking struct creates one value with named fields such as Guest and Room and Nights and SeaView and RatePaid](../images/go-defining-structs/overview.png)

*A struct bundles named fields into one type*

This lesson shows how to declare a struct type and read and write its fields. You will learn the zero value of a struct and why copying a struct copies every field. You will also see how field order affects memory.

---

## 1. Why Structs Exist

Loose variables drift apart as a program grows.

### 1.1 A story from Puducherry

> 💡 **Step by Step**
> 
> - Vijay runs a small guest house near the Puducherry promenade.
> - His booking script kept guest names and room numbers and night counts in three separate slices.
> - One deleted guest shifted only the name slice and every later booking got the wrong room.
> - Selvi defined a `Booking` struct so each guest carried all of its data together.

### 1.2 A registration card

> 💡 **Think of It Like This**
> 
> Every guest house asks you to fill a registration card. The card has printed boxes for name and room and nights and rate. Every card has the same boxes but each guest writes different values.
> 
> **The printed card design is the struct type. Each box is a field. A filled card is a struct value. A blank card is the zero value where every box is empty.**

---

## 2. Declaring a Struct Type

Use `type` with a name and the `struct` keyword.

```go
type Booking struct {
	Guest    string
	Room     int
	Nights   int
	SeaView  bool
	RatePaid float64
}
```

Each line names a field and its type. Fields of the same type may share a line as in `Room, Nights int`. A field name that starts with a capital letter is exported and visible from other packages. A lowercase field is private to its package.

| Part | Meaning |
|---|---|
| `type Booking` | Creates a new named type |
| `struct { ... }` | Lists the fields |
| Capital field name | Exported to other packages |
| Lowercase field name | Visible only inside its package |

---

## 3. Using Struct Values

Declare a variable of the struct type and use a dot to reach fields.

```go
var b Booking
b.Guest = "Selvi"
b.Room = 12
fmt.Println(b.Guest, b.Room)
```

A struct declared with `var` is ready at once. Every field holds its zero value so strings are empty and numbers are 0 and every bool starts as `false`. You never need a constructor just to get a usable struct.

Structs are values like ints. Assigning a struct copies all its fields. Passing it to a function copies it too. Changes inside the function stay inside unless you pass a pointer which Module 11 covers.

---

## 4. Fields in Memory

The fields of a struct sit next to each other in memory.

![A struct with bool then int64 then bool needs padding and takes 24 bytes while ordering int64 first packs the bools and takes 16 bytes](../images/go-defining-structs/layout.png)

*Field order changes struct size*

The CPU reads an int64 fastest when it starts at a multiple of 8. So the compiler adds padding bytes to line fields up. Putting larger fields first often removes padding. This matters for slices holding millions of structs and is a common senior interview question.

---

## 5. Full Demo Program

This program records a guest house booking. It runs on any recent Go version.

```go
package main

import (
	"fmt"
	"unsafe"
)

type Booking struct {
	Guest    string
	Room     int
	Nights   int
	SeaView  bool
	RatePaid float64
}

type loose struct {
	a bool
	b int64
	c bool
}

type tight struct {
	b int64
	a bool
	c bool
}

func bill(b Booking) float64 {
	return float64(b.Nights) * b.RatePaid
}

func main() {
	var empty Booking
	fmt.Printf("zero value: %+v\n", empty)

	var b Booking
	b.Guest = "Selvi"
	b.Room = 12
	b.Nights = 3
	b.SeaView = true
	b.RatePaid = 2500
	fmt.Printf("booking: %+v\n", b)
	fmt.Println("bill:", bill(b))

	copyB := b
	copyB.Room = 14
	fmt.Println("rooms:", b.Room, copyB.Room)

	fmt.Println("sizes:", unsafe.Sizeof(loose{}), unsafe.Sizeof(tight{}))
}
```

Save it as guesthouse.go and run `go run guesthouse.go` to see this output.

```plaintext
zero value: {Guest: Room:0 Nights:0 SeaView:false RatePaid:0}
booking: {Guest:Selvi Room:12 Nights:3 SeaView:true RatePaid:2500}
bill: 7500
rooms: 12 14
sizes: 24 16
```

1. The zero value prints every field as empty text or 0 or `false` with the field names shown.
2. Fields are set one by one with dot notation and `%+v` prints names with values.
3. `bill` receives a copy and reads two fields to compute 7500.
4. Changing `copyB.Room` leaves `b.Room` at 12.
5. The same three fields take 24 or 16 bytes depending on their order.

Try these changes yourself.

- Add a `Phone string` field and print the zero value again.
- Change `bill` to set `b.Nights = 0` and check main is not affected.
- Reorder the fields of `loose` yourself and predict the size first.

---

## 6. Common Mistakes

Struct mistakes often come from habits carried over from Java or Python or C++.

- Expecting a function to change the caller's struct when it got a copy.
- Using lowercase field names and then wondering why JSON or other packages cannot see them.
- Writing a constructor for every struct when the zero value is already useful.
- Ignoring field order in structs that are stored by the million.

> **Golden Rule**
> 
> A struct is a value. Assigning or passing it copies every field.

---

## 7. Interview Questions

Struct basics appear early in Go interviews.

| Question | Short answer |
|---|---|
| Does Go have classes? | No. It uses structs with methods |
| What is the zero value of a struct? | Every field set to its own zero value |
| Does assigning a struct copy it? | Yes. All fields are copied |
| How do you export a field? | Start its name with a capital letter |
| Why can field order change struct size? | Padding is added to align fields |

---

## 8. Quick Revision

Five struct basics.

- type Name struct declares a new type with named fields.
- Access fields with a dot for both reading and writing.
- The zero value of a struct is usable right away.
- Structs are copied on assignment and when passed to functions.
- Capital field names are exported and field order affects padding.

The next lesson **Struct Literals** shows the short ways to create a struct with values in one expression.

