# Creating Errors

*Go › Error Handling*

Source: https://algorithmxlr8.io/languages/go/module-13-error-handling/go-creating-errors

The last lesson showed how to receive an error from the standard library. Your own functions need to fail too. Go gives you two small tools for making error values and one pattern for naming the errors callers care about.

![errors.New and fmt.Errorf and package level sentinel variables all produce an error value that the caller checks](../images/go-creating-errors/overview.png)

*Three common ways to create an error in Go*

This lesson covers `errors.New` for fixed messages and `fmt.Errorf` for messages with values. It then shows sentinel errors stored in package variables and why two errors with the same text are still different. A token booking demo puts all three together.

---

## 1. The Problem

A function that fails should tell its caller exactly what went wrong.

### 1.1 A story from Tirupati

> 💡 **Step by Step**
> 
> - Venkatesh runs a small guest house in Tirupati that books darshan helper tokens for its guests.
> - His developer Padma wrote a booking function that printed a message and returned minus one on any failure.
> - The caller could not tell a sold out day from a typo in the quantity so guests got the wrong reply.
> - Padma changed the function to return clear error values and the front desk now shows the right message every time.

> 💡 **Think of It Like This**
> 
> Think of the rubber stamps at a post office counter. Some stamps say one fixed thing like RETURN TO SENDER. Others have blank spaces where the clerk writes the date and the amount.
> 
> **errors.New is the fixed stamp. fmt.Errorf is the stamp with blanks you fill in. A sentinel error is the one official stamp kept on the counter that everybody recognises by sight.**

---

## 2. errors.New

The `errors` package has a function that takes a string and returns an error.

```go
err := errors.New("tokens sold out")
fmt.Println(err)
```

It is the simplest choice when the message never changes. Each call allocates a fresh value that holds a pointer to the text.

---

## 3. fmt.Errorf

Most real messages need details like an id or an amount.

`fmt.Errorf` works like `fmt.Sprintf` but returns an error instead of a string. You can use every verb you already know such as `%d` and `%s` and `%q`. Good messages name the thing that failed and the value that caused it.

```go
return 0, fmt.Errorf("invalid quantity %d for %s", qty, name)
```

| Tool | Use it when |
|---|---|
| errors.New | The message is fixed text |
| fmt.Errorf | The message includes values from the call |
| Sentinel variable | Callers must recognise this exact failure |
| Return nil | The operation succeeded |

---

## 4. Sentinel Errors

Sometimes a caller must react to one specific failure in its own way.

### 4.1 Declaring a sentinel

Create the error once at package level and give it a name that starts with Err. Exported sentinels like `io.EOF` are part of a package API.

```go
var ErrSoldOut = errors.New("tokens sold out")
```

### 4.2 Why the same text is not the same error

Every call to `errors.New` returns a new pointer. Comparing two errors with `==` compares those pointers and not the text.

![Returning the package level ErrSoldOut gives the same pointer so == is true while a second errors.New with the same text gives a new pointer so == is false](../images/go-creating-errors/identity.png)

*Sentinels match by identity and not by message text*

1. `ErrSoldOut` is created once when the package starts.
2. Returning that variable hands the caller the very same pointer.
3. A new `errors.New` call with identical text creates a different pointer.
4. So `==` matches only the original sentinel and never a lookalike.

Comparing with `==` works here because the error is returned as it is. The lesson on errors.Is shows the safer check that also works after an error has been wrapped.

---

## 5. Full Demo Program

This program books tokens from a counter that starts with five. It works on any recent Go version.

```go
package main

import (
	"errors"
	"fmt"
)

var ErrSoldOut = errors.New("tokens sold out")

type counter struct {
	left int
}

func (c *counter) book(name string, qty int) (int, error) {
	if qty <= 0 {
		return 0, fmt.Errorf("invalid quantity %d for %s", qty, name)
	}
	if c.left == 0 {
		return 0, ErrSoldOut
	}
	if qty > c.left {
		return 0, fmt.Errorf("only %d tokens left, %s asked for %d", c.left, name, qty)
	}
	c.left -= qty
	return c.left, nil
}

func main() {
	c := &counter{left: 5}
	requests := []struct {
		name string
		qty  int
	}{
		{"Ravi", 3},
		{"Usha", 0},
		{"Gopal", 4},
		{"Meera", 2},
		{"Kumar", 1},
	}
	for _, r := range requests {
		left, err := c.book(r.name, r.qty)
		if err == ErrSoldOut {
			fmt.Println(r.name, "-> closed for today")
			continue
		}
		if err != nil {
			fmt.Println(r.name, "-> error:", err)
			continue
		}
		fmt.Println(r.name, "-> booked, left:", left)
	}

	a := errors.New("tokens sold out")
	fmt.Println("same text, same error?", a == ErrSoldOut)
}
```

Save it as tokens.go and run `go run tokens.go` to get this output.

```plaintext
Ravi -> booked, left: 2
Usha -> error: invalid quantity 0 for Usha
Gopal -> error: only 2 tokens left, Gopal asked for 4
Meera -> booked, left: 0
Kumar -> closed for today
same text, same error? false
```

1. Ravi books three tokens and two remain.
2. Usha asks for zero so `fmt.Errorf` builds a message with her name and the bad value.
3. Gopal asks for four when only two are left and gets a message with both numbers.
4. Meera takes the last two and the counter reaches zero.
5. Kumar gets `ErrSoldOut` and the caller matches it with `==` to print a friendly line.
6. The last line proves that a second error with the same text is not equal to the sentinel.

Try these changes yourself.

- Add a sentinel `ErrClosed` for bookings after closing time and handle it in main.
- Change one `fmt.Errorf` verb from `%s` to `%q` and see the quotes appear.
- Print `%T` of each error to see the concrete types behind them.

---

## 6. Common Mistakes

Small habits make errors far more useful to the people reading logs.

- Creating a sentinel inside a function so every call makes a new value that never matches.
- Matching on message text with string comparison which breaks the day someone edits the wording.
- Starting messages with a capital letter or ending them with punctuation.
- Writing vague messages like failed without saying what failed and with which value.
- Exporting dozens of sentinels when callers only need to react to one or two.

> **Golden Rule**
> 
> Use fmt.Errorf to give context and keep a named sentinel only for failures that callers must tell apart.

---

## 7. Interview Questions

Interviewers like to check whether you know how error identity works.

| Question | Short answer |
|---|---|
| How do you create a simple error? | Call errors.New with a message string |
| How do you add values to an error message? | Use fmt.Errorf with format verbs |
| What is a sentinel error? | A package level error variable callers compare against |
| Are two errors.New values with equal text equal? | No. Each call returns a distinct pointer |
| Give a sentinel from the standard library. | io.EOF which signals the end of input |

---

## 8. Quick Revision

Remember these before moving on.

- `errors.New` makes an error from fixed text.
- `fmt.Errorf` formats values into the message like Sprintf.
- Sentinel errors are package level variables named with an Err prefix.
- Errors compare by identity so equal text does not mean equal errors.
- Good messages are lower case and say what failed and why.

The next lesson **Wrapping Errors** adds context to an error while keeping the original one inside it.

