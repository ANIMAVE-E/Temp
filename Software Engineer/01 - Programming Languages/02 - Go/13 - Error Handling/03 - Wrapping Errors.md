# Wrapping Errors

*Go › Error Handling*

Source: https://algorithmxlr8.io/languages/go/module-13-error-handling/go-wrapping-errors

An error that only says no stock is not much help when your service has twenty places that check stock. You want to know which order and which item hit the problem. Wrapping lets each layer add its own context while the original error stays inside, untouched and still checkable.

![The root error ErrNoStock is wrapped by placeOrder and then by handle so the final message reads order 7 reserve 50 hoodie no stock](../images/go-wrapping-errors/overview.png)

*Each layer wraps the error with its own context*

This lesson covers the `%w` verb in `fmt.Errorf` and the `errors.Unwrap` function. You will see how a chain of wrapped errors looks in memory and why `%v` breaks that chain. The demo walks a three level chain one step at a time.

---

## 1. The Problem

Context gets lost when errors travel up through many functions.

### 1.1 A story from Tiruppur

> 💡 **Step by Step**
> 
> - Senthil runs a garment export unit in Tiruppur that ships T shirts and hoodies to buyers abroad.
> - His developer Kavya saw a log line that said only no stock with nothing else around it.
> - She spent an hour searching which of forty orders had failed and for which item.
> - Kavya made each function wrap the error with its own detail and the next failure named the order and the item at once.

> 💡 **Think of It Like This**
> 
> Think of a courier parcel sent from a village post office to a city. The first office seals the letter in an envelope and writes its own note on top. The district office puts that envelope in a bigger one with another note.
> 
> **The letter is the root error. Each envelope is a wrap with %w. The notes on the envelopes are the context. Opening one envelope at a time is errors.Unwrap and the letter inside is never changed.**

---

## 2. Wrapping with %w

The `%w` verb in `fmt.Errorf` does two jobs at once.

```go
return fmt.Errorf("reserve %d %s: %w", qty, item, err)
```

1. It prints the inner error text into the message like `%v` would.
2. It also stores the inner error inside the new one so code can get it back later.

The usual message style puts your context first and then a colon and then the inner error. Reading the final message left to right walks from the outer layer down to the root cause.

| Verb | Message text | Original kept inside |
|---|---|---|
| %w | Includes the inner message | Yes |
| %v | Shows the inner text | No |
| %s | Same text as %v | No |

---

## 3. Unwrapping

The `errors` package can open one layer at a time.

### 3.1 errors.Unwrap

`errors.Unwrap(err)` calls the `Unwrap` method of the error if it has one and returns the inner error. When the error has no inner error it returns nil. Calling it again and again walks the chain down to the root.

### 3.2 How the chain looks

Each `%w` creates a small value that holds the message and a pointer to the error it wrapped.

![Two wrap layers each point to the next with Unwrap and end at ErrNoStock while an error built with %v holds text only and unwraps to nil](../images/go-wrapping-errors/chain.png)

*A wrapped chain compared with a flat error built with %v*

1. The outer value holds the text for order 7 and points to the middle value.
2. The middle value holds the reserve text and points to `ErrNoStock`.
3. `ErrNoStock` is the last link so unwrapping it returns nil.
4. An error built with `%v` has the same words but no pointer so the root is gone for good.

### 3.3 Several errors at once

Since Go 1.20 a single `fmt.Errorf` may use `%w` more than once. `errors.Join` also combines several errors into one. Those values have an `Unwrap` method that returns a slice so plain `errors.Unwrap` returns nil for them. The next lesson shows the functions that search such trees properly.

---

## 4. Full Demo Program

This program fails a hoodie order and then walks the chain by hand. Any recent Go version works.

```go
package main

import (
	"errors"
	"fmt"
)

var ErrNoStock = errors.New("no stock")

var stock = map[string]int{"tshirt": 120, "hoodie": 0}

func reserve(item string, qty int) error {
	if stock[item] < qty {
		return ErrNoStock
	}
	stock[item] -= qty
	return nil
}

func placeOrder(item string, qty int) error {
	if err := reserve(item, qty); err != nil {
		return fmt.Errorf("reserve %d %s: %w", qty, item, err)
	}
	return nil
}

func handle(id int, item string, qty int) error {
	if err := placeOrder(item, qty); err != nil {
		return fmt.Errorf("order %d: %w", id, err)
	}
	return nil
}

func main() {
	err := handle(7, "hoodie", 50)
	fmt.Println("full message:", err)

	inner := errors.Unwrap(err)
	fmt.Println("one level in:", inner)

	root := errors.Unwrap(inner)
	fmt.Println("root:", root)
	fmt.Println("root is sentinel:", root == ErrNoStock)
	fmt.Println("below root:", errors.Unwrap(root))

	flat := fmt.Errorf("order %d: %v", 8, ErrNoStock)
	fmt.Println("flat unwraps to:", errors.Unwrap(flat))

	fmt.Println("tshirt order:", handle(9, "tshirt", 100))
}
```

Save it as wrap.go and run `go run wrap.go` to see the output.

```plaintext
full message: order 7: reserve 50 hoodie: no stock
one level in: reserve 50 hoodie: no stock
root: no stock
root is sentinel: true
below root: <nil>
flat unwraps to: <nil>
tshirt order: <nil>
```

1. `reserve` returns the bare sentinel because stock of hoodies is zero.
2. `placeOrder` wraps it with the quantity and item.
3. `handle` wraps it again with the order id so the full message has three parts.
4. Two calls to `errors.Unwrap` peel the layers until the root equals the sentinel.
5. Unwrapping the root gives nil because it is the end of the chain.
6. The error made with `%v` prints the same way but unwraps to nil.
7. The T shirt order succeeds so its error is nil.

Try these changes yourself.

- Change the `%w` in `handle` to `%v` and watch the second unwrap return nil.
- Add a fourth layer called `api` that wraps with the customer name.
- Wrap two errors in one call with two `%w` verbs and print the result.

---

## 5. Common Mistakes

Wrapping is easy to overdo or to break by accident.

- Using `%v` when callers need to check the root error later.
- Repeating the same words at every level such as failed to so the message becomes a long stutter.
- Wrapping an error that is nil which turns success into a strange failure.
- Exposing internal errors from a library through `%w` when they should stay private details.

> **Golden Rule**
> 
> Wrap with %w and short context at each layer that adds new information. Use %v only when you mean to hide the inner error.

---

## 6. Interview Questions

Expect these when error handling comes up in a Go interview.

| Question | Short answer |
|---|---|
| How do you wrap an error in Go? | Use fmt.Errorf with the %w verb |
| What is the difference between %w and %v here? | Both print the text but only %w keeps the inner error for unwrapping |
| What does errors.Unwrap return at the root? | nil because the root has no inner error |
| Can one error wrap several errors? | Yes since Go 1.20 with several %w verbs or errors.Join |
| Why wrap instead of making a new error? | Callers get context and can still check the original cause |

---

## 7. Quick Revision

Lock these in before the next lesson.

- `%w` prints the inner message and keeps the inner error.
- `errors.Unwrap` peels one layer and returns nil at the end.
- Write context first then a colon then the wrapped error.
- `%v` produces the same text but cuts the chain.
- Go 1.20 added wrapping of several errors at once.

The next lesson **errors.Is and errors.As** searches a whole chain for a sentinel or a type in one call.

