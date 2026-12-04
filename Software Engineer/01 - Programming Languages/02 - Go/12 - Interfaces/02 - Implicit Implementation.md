# Implicit Implementation

*Go › Interfaces*

Source: https://algorithmxlr8.io/languages/go/module-12-interfaces/go-implicit-implementation

In Go a type satisfies an interface just by having the right methods. There is no implements keyword and no list of interfaces on the type. The compiler checks the methods wherever a value is used as that interface type. This one rule shapes how Go programs are designed.

![An SMS value passed to dispatch is checked by comparing method sets and is accepted if every method is present or rejected with an error naming the missing method](../images/go-implicit-implementation/overview.png)

*The compiler checks methods at the point of use*

This lesson explains how implicit satisfaction works and why it helps. You will learn the method set rule for pointer receivers. You will also see a one line trick that asks the compiler to confirm that a type fits.

---

## 1. Why Implicit

Explicit declarations tie types to interfaces they may never need.

### 1.1 A story from Satna

> 💡 **Step by Step**
> 
> - Alok tracks cement dispatch at a plant in Satna and sends alerts when trucks leave.
> - Alerts went out by SMS and also had to be written into an internal ledger.
> - Shalini wrote a small Notifier with one method in the dispatch package.
> - The SMS type from another team already had that method so it fitted without any change to its code.

### 1.2 A job fair

> 💡 **Think of It Like This**
> 
> At a job fair the recruiter asks one thing. Can you drive a forklift? Anyone who can do it gets the job. Nobody has to wear a badge that says forklift driver before they arrive.
> 
> **The job requirement is the interface type. The skill is the method. Each candidate is a concrete type. Not needing a badge is implicit satisfaction where a type never declares what it fits.**

---

## 2. How the Check Works

The compiler compares method sets whenever a value meets an interface type.

- Passing a value to a parameter of interface type triggers the check.
- Assigning a value to an interface variable triggers it too.
- Names and parameter types and result types must match exactly.
- Extra methods on the type are fine and are simply ignored.

Because the check is structural you can define an interface after the types already exist. You can even define one for types in packages you do not own. `io.Writer` is satisfied by files and buffers and network connections that never mention it.

---

## 3. Method Sets and Pointer Receivers

The receiver kind decides which type has the method.

![A Ledger value has only value receiver methods so it does not satisfy Notifier while *Ledger also has the pointer receiver Notify and does satisfy it](../images/go-implicit-implementation/methodset.png)

*Pointer receiver methods belong to the pointer type*

| Type | Methods in its set |
|---|---|
| `T` | Methods with value receivers |
| `*T` | Methods with value receivers and pointer receivers |

Ledger declares Notify with a pointer receiver. So only `*Ledger` fits Notifier. Passing `Ledger{}` fails with a message that Notify has a pointer receiver. Pass `&Ledger{}` instead.

---

## 4. Compile Time Assertions

Sometimes you want the compiler to confirm a fit even before any use.

```go
var _ Notifier = SMS{}
var _ Notifier = (*Ledger)(nil)
```

Each line assigns a value to a blank variable of the interface type. Nothing is stored at run time. If a method is renamed later the build breaks right here with a clear message. Many libraries add such lines next to their types.

---

## 5. Full Demo Program

This program sends dispatch alerts for a cement plant. It runs on any recent Go version.

```go
package main

import (
	"fmt"
	"io"
	"os"
	"strings"
)

type Notifier interface {
	Notify(msg string) string
}

type SMS struct{ Phone string }

func (s SMS) Notify(msg string) string { return "sms to " + s.Phone + ": " + msg }

type Ledger struct{ Lines []string }

func (l *Ledger) Notify(msg string) string {
	l.Lines = append(l.Lines, msg)
	return fmt.Sprintf("ledger line %d: %s", len(l.Lines), msg)
}

var _ Notifier = SMS{}
var _ Notifier = (*Ledger)(nil)

func dispatch(n Notifier, msg string) {
	fmt.Println(n.Notify(msg))
}

func report(w io.Writer, bags int) {
	fmt.Fprintf(w, "dispatched %d bags\n", bags)
}

func main() {
	dispatch(SMS{Phone: "94250 12345"}, "truck left Satna")

	book := &Ledger{}
	dispatch(book, "200 bags OPC")
	dispatch(book, "150 bags PPC")
	fmt.Println("ledger size:", len(book.Lines))

	report(os.Stdout, 350)

	var sb strings.Builder
	report(&sb, 120)
	fmt.Print("builder got: ", sb.String())
}
```

Save it as cement.go and run `go run cement.go` to see this output.

```plaintext
sms to 94250 12345: truck left Satna
ledger line 1: 200 bags OPC
ledger line 2: 150 bags PPC
ledger size: 2
dispatched 350 bags
builder got: dispatched 120 bags
```

1. SMS has a value receiver Notify so an SMS value fits Notifier.
2. Ledger needs a pointer so `book` is created with an ampersand.
3. The ledger keeps two lines because the pointer receiver changes the real struct.
4. `report` takes an `io.Writer` so both os.Stdout and a Builder work.
5. The blank assignments confirm both types fit Notifier at compile time.

Try these changes yourself.

- Call `dispatch(Ledger{}, "test")` and read the error about pointer receivers.
- Rename Notify on SMS to Send and see which line fails first.
- Write a Console type with Notify and pass it to dispatch.

---

## 6. Common Mistakes

Implicit satisfaction surprises people from Java and C#.

- Looking for an implements keyword and adding comments that pretend to be one.
- Passing a value when the methods use pointer receivers.
- Misspelling a method name and getting a confusing error far from the type.
- Defining a big interface in the provider package before any consumer needs it.

> **Golden Rule**
> 
> A type fits an interface when its method set has every method. Add a blank assignment line when you want the compiler to guard that fit.

---

## 7. Interview Questions

Interviewers like to contrast Go with Java here.

| Question | Short answer |
|---|---|
| How does a Go type declare it fits an interface? | It does not. Having the methods is enough |
| Why might T not satisfy an interface while *T does? | The methods have pointer receivers |
| What does var _ I = (*T)(nil) do? | Checks at compile time that *T fits I |
| Can you define an interface for a type you do not own? | Yes. Satisfaction is structural |
| Are extra methods on a type a problem? | No. They are ignored |

---

## 8. Quick Revision

Five facts about implicit satisfaction.

- Go has no implements keyword.
- The compiler compares method sets at each use.
- Pointer receiver methods belong only to the pointer type.
- Blank assignments assert a fit at compile time.
- Interfaces can be added later for existing types.

The next lesson **The Empty Interface and any** looks at the interface with no methods that every type satisfies.

