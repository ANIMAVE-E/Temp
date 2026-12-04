# The Stringer Interface

*Go › Interfaces*

Source: https://algorithmxlr8.io/languages/go/module-12-interfaces/go-the-stringer-interface

The `fmt` package checks whether a value knows how to describe itself. If the type has a method `String() string` then fmt calls it whenever it prints the value. That one method is the `fmt.Stringer` interface and it is the most common interface you will write.

![fmt.Println checks whether the value has a String method and calls it to print Jacquard 60x90 or falls back to the default format with braces](../images/go-the-stringer-interface/overview.png)

*fmt uses String when a type has it*

This lesson shows how to give a type a readable text form. You will use it for status codes and for structs. You will also learn the pointer receiver trap and the infinite recursion trap that catch many developers.

---

## 1. Why Stringer

Default printing shows raw fields and numbers that mean little to people.

### 1.1 A story from Solapur

> 💡 **Step by Step**
> 
> - Nitin runs a Solapuri chaddar weaving unit and logs every order status.
> - His logs showed lines like status 1 and status 2 that nobody on the floor understood.
> - Vaishali added a String method to the Status type.
> - Every log line and every printed report now shows packed or shipped without any change to the printing code.

### 1.2 A name card on a desk

> 💡 **Think of It Like This**
> 
> At a trade fair each stall puts a name card on its desk. Visitors read the card instead of guessing from the products on the table. Stalls without a card get described by whatever the visitor sees.
> 
> **The name card is the String method. The visitor is fmt. Reading the card is fmt calling the method for you. A stall without a card is printed with the default format that lists raw fields.**

---

## 2. Writing a String Method

The interface has a single method.

```go
type Stringer interface {
	String() string
}
```

Any type with that method satisfies it implicitly. fmt uses it for the `%v` and `%s` verbs and for Println and Print. The `%d` verb still prints the number for an integer type so you can see both forms.

| Verb or call | Uses String |
|---|---|
| `fmt.Println(x)` | Yes |
| `%v` and `%s` | Yes |
| `%d` on an int type | No. Prints the number |
| `%+v` on a struct with String | Yes. String wins |
| Elements inside a slice | Yes for each element |

Status types built with `iota` are the classic use. Numbers are cheap to store and compare while words are what people want to read. A switch inside String maps each constant to a word and a fallback handles unknown numbers.

---

## 3. The Pointer Receiver Trap

The receiver kind decides which values print nicely.

![String declared on *Bale means a Bale value has no String method and prints braces while &b has the method and prints bale of 40](../images/go-the-stringer-interface/pointer.png)

*Pointer receiver String only works on pointers*

If String has a pointer receiver only `*Bale` satisfies Stringer. Printing a plain Bale value falls back to the default format. Use a value receiver for String unless the type is large or must not be copied. Then always print the pointer.

---

## 4. The Recursion Trap

Calling fmt on the receiver itself inside String loops forever.

```go
func (c Chaddar) String() string {
	return fmt.Sprintf("%v", c)
}
```

fmt sees that c has String and calls it again and again until the stack overflows. Format the fields instead as the demo does. go vet warns about this exact mistake so make it part of every build and every code review on your team. For an integer type convert first as in `int(s)` before formatting it.

---

## 5. Full Demo Program

This program prints chaddar orders. It runs on any recent Go version.

```go
package main

import "fmt"

type Status int

const (
	Woven Status = iota
	Packed
	Shipped
)

func (s Status) String() string {
	switch s {
	case Woven:
		return "woven"
	case Packed:
		return "packed"
	case Shipped:
		return "shipped"
	}
	return fmt.Sprintf("Status(%d)", int(s))
}

type Chaddar struct {
	Design string
	Size   int
	State  Status
}

func (c Chaddar) String() string {
	return fmt.Sprintf("%s %dx%d [%v]", c.Design, c.Size, c.Size+30, c.State)
}

type Bale struct{ Count int }

func (b *Bale) String() string { return fmt.Sprintf("bale of %d", b.Count) }

func main() {
	c := Chaddar{Design: "Jacquard", Size: 60, State: Packed}
	fmt.Println(c)
	fmt.Printf("%v | %s | %d\n", c.State, c.State, c.State)
	fmt.Println(Status(7))

	var s fmt.Stringer = c
	fmt.Println("via interface:", s.String())

	b := Bale{Count: 40}
	fmt.Println("value:", b)
	fmt.Println("pointer:", &b)

	list := []Chaddar{c, {Design: "Plain", Size: 54, State: Shipped}}
	fmt.Println(list)
}
```

Save it as chaddar.go and run `go run chaddar.go` to see this output.

```plaintext
Jacquard 60x90 [packed]
packed | packed | 1
Status(7)
via interface: Jacquard 60x90 [packed]
value: {40}
pointer: bale of 40
[Jacquard 60x90 [packed] Plain 54x84 [shipped]]
```

1. Println uses Chaddar.String which in turn uses Status.String for the state.
2. `%v` and `%s` print packed while `%d` prints 1.
3. An unknown status prints the fallback text Status(7).
4. A Chaddar stored in a `fmt.Stringer` variable calls the same method.
5. The Bale value prints raw braces and only the pointer prints the nice text.

Try these changes yourself.

- Change Bale.String to a value receiver and print b again.
- Write the recursive String shown above and run `go vet`.
- Add a Dispatched status and print it before and after adding it to the `String` method.

---

## 6. Common Mistakes

Stringer bugs are usually small and very visible.

- Declaring String with a pointer receiver and printing values.
- Calling Sprintf with %v on the receiver inside the method.
- Forgetting a fallback for unknown enum values.
- Putting heavy work such as database calls inside a print method.

> **Golden Rule**
> 
> Give types a cheap String method with a value receiver. Format fields inside it and never the receiver itself.

---

## 7. Interview Questions

Stringer comes up whenever logging or enums are discussed.

| Question | Short answer |
|---|---|
| What is fmt.Stringer? | An interface with String() string |
| Why does a value not use a pointer receiver String? | Only *T has that method |
| Why can String cause a stack overflow? | Formatting the receiver with %v calls String again |
| Which verb skips String on an int type? | %d |
| Where is Stringer used most? | Status codes and log output |

---

## 8. Quick Revision

Five Stringer facts.

- A `String() string` method makes a type print itself.
- fmt uses it for Println and %v and %s.
- Pointer receiver String works only when printing pointers.
- Never format the receiver itself inside its own print method.
- Enum types with iota pair well with a switch inside the method body.

The next lesson **Interface Embedding** builds bigger interfaces from small ones.

