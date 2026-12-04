# Type Assertions

*Go › Interfaces*

Source: https://algorithmxlr8.io/languages/go/module-12-interfaces/go-type-assertions

An interface value hides the concrete type it holds. A type assertion asks the interface a direct question: are you holding this type? If the answer is yes you get the concrete value back. If the answer is no you either get a panic or a polite false depending on the form you use.

![Asserting ev to Booking checks the dynamic type and returns the value if it matches or panics in the plain version or returns zero and false in the checked version](../images/go-type-assertions/overview.png)

*A type assertion checks the dynamic type*

This lesson covers the single result form and the comma ok form. You will also assert to an interface type to check for a method. The demo processes hotel events that arrive as values of type any.

---

## 1. Why Assertions

Values come out of any and interfaces with their type hidden.

### 1.1 A story from Shimla

> 💡 **Step by Step**
> 
> - Rajesh runs a hotel on the Mall Road in Shimla and receives booking events from a channel of type any.
> - He needed the room number from booking events but the compiler would not let him read fields from any.
> - His first fix asserted every event to Booking and the service crashed on the first refund event.
> - Anita switched to the two value version and each event type is now handled safely.

### 1.2 A sealed parcel

> 💡 **Think of It Like This**
> 
> A courier hands you a sealed parcel. You think it holds a woollen shawl. If you rip it open expecting a shawl and find a kettle you are upset. A careful person first checks the label and then opens it.
> 
> **The sealed parcel is the interface value. Ripping it open is the one value assertion that panics on surprise. Checking the label first is the comma ok form that returns false instead of a shock.**

---

## 2. The Two Forms

Both forms use a dot followed by a type in brackets.

```go
b := ev.(Booking)
r, ok := ev.(Refund)
```

| Form | On match | On mismatch |
|---|---|---|
| `v := x.(T)` | v is the value | Panic with interface conversion |
| `v, ok := x.(T)` | v is the value and ok is true | v is the zero value and ok is false |

Use the one value form only when a mismatch is a real bug that should stop the program. Use comma ok in all other places. Asserting on a nil interface fails in both forms because there is no dynamic type to match.

---

## 3. Asserting to an Interface

T in `x.(T)` may also be an interface type.

![Asserting e to Describer checks whether the stored type has a Describe method so a Refund passes and a Booking returns ok false](../images/go-type-assertions/iface.png)

*Asserting to an interface checks for methods*

Then the check asks whether the stored type has the methods of T. The result is a new interface value of type T that you can call methods on. This is how code discovers optional behaviour at run time. The standard library uses it often. For example fmt checks whether a value has a String method before printing it.

---

## 4. Assertion versus Conversion

The two look similar but do different jobs.

- A conversion such as `float64(n)` changes a value from one type to another at compile time.
- An assertion such as `x.(int)` only works on interface values and checks the type at run time.
- You cannot assert on a variable that is not an interface type.
- An assertion never changes the stored value. It only reveals it.

---

## 5. Full Demo Program

This program processes hotel events. It runs on Go 1.22 or newer.

```go
package main

import "fmt"

type Booking struct {
	Room   int
	Nights int
}

type Refund struct {
	Amount int
}

func (r Refund) Describe() string { return fmt.Sprintf("refund of Rs %d", r.Amount) }

type Describer interface {
	Describe() string
}

func main() {
	var ev any = Booking{Room: 204, Nights: 3}

	b := ev.(Booking)
	fmt.Println("room:", b.Room, "nights:", b.Nights)

	if r, ok := ev.(Refund); ok {
		fmt.Println("refund:", r.Amount)
	} else {
		fmt.Println("not a refund, zero value:", r.Amount)
	}

	events := []any{Booking{101, 2}, Refund{1500}, "late checkout", 7}
	for _, e := range events {
		if d, ok := e.(Describer); ok {
			fmt.Println("describer:", d.Describe())
			continue
		}
		if s, ok := e.(string); ok {
			fmt.Println("note:", s)
			continue
		}
		fmt.Printf("skipped %v of type %T\n", e, e)
	}

	var empty any
	_, ok := empty.(Booking)
	fmt.Println("nil interface ok:", ok)

	defer func() {
		fmt.Println("recovered:", recover())
	}()
	n := ev.(int)
	fmt.Println(n)
}
```

Save it as hotel.go and run `go run hotel.go` to see this output.

```plaintext
room: 204 nights: 3
not a refund, zero value: 0
skipped {101 2} of type main.Booking
describer: refund of Rs 1500
note: late checkout
skipped 7 of type int
nil interface ok: false
recovered: interface conversion: interface {} is main.Booking, not int
```

1. The plain assertion returns the Booking and its fields become readable.
2. Asserting the booking to Refund with comma ok gives a zero Refund and ok reports `false`.
3. The loop asserts to Describer first so only the refund prints a description.
4. The string note is caught by a second assertion and other values are skipped.
5. A nil interface gives ok false and a wrong one value assertion panics with a clear message.

Try these changes yourself.

- Add a Describe method to Booking and run the loop again.
- Remove the ok check in the refund branch and watch the panic.
- Try `b.(Booking)` on the concrete variable b and read the compile error.

---

## 6. Common Mistakes

Assertion bugs crash services at the worst time.

- Using a plain assertion on data from outside the program.
- Reading the value when ok is false and treating the zero value as real data.
- Writing long chains of assertions where a type switch would be clearer.
- Confusing an assertion with a conversion.

> **Golden Rule**
> 
> Prefer comma ok assertions. Panic only when a wrong type means your own code has a bug.

---

## 7. Interview Questions

Assertion questions often include a tricky snippet.

| Question | Short answer |
|---|---|
| What does x.(T) do on a mismatch? | It panics |
| How do you assert safely? | Use v, ok := x.(T) |
| Can T be an interface type? | Yes. It checks for the methods |
| What happens on a nil interface? | The assertion fails |
| Assertion or conversion for float64(n)? | Conversion |

---

## 8. Quick Revision

Five assertion rules.

- x.(T) returns the concrete value or panics.
- v, ok := x.(T) returns false instead of panicking.
- Asserting to an interface type checks for its methods.
- Assertions only work on interface values.
- A failed comma ok assertion gives the zero value of T.

The next lesson **Type Switches** handles many possible types in one clean statement.

