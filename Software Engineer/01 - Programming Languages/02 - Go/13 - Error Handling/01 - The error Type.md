# The error Type

*Go › Error Handling*

Source: https://algorithmxlr8.io/languages/go/module-13-error-handling/go-the-error-type

Go has no exceptions for normal failures. A function that can fail returns an extra value of the built in type `error` and the caller checks it right away. This one small rule shapes almost every Go program you will read.

![A function returns a value and an error and the caller checks whether err is nil before using the value](../images/go-the-error-type/overview.png)

*Every call that can fail hands back a value and an error*

This lesson explains what the error type really is and why Go treats errors as plain values. You will learn the standard return pattern and what nil means. You will also see how the message text is produced and run a program that skips bad input without crashing.

---

## 1. The Problem Errors Solve

Real input is messy and code must decide what to do when something goes wrong.

### 1.1 A story from Tirunelveli

> 💡 **Step by Step**
> 
> - Murugan sells halwa boxes in Tirunelveli and takes bulk orders through a small web form.
> - His developer Lakshmi wrote a service that reads the quantity field as text.
> - One customer typed the word seven instead of the digit 7 and the first version of the service crashed.
> - Lakshmi changed the parser to return an error value so the service skips that order and keeps running.

### 1.2 Why Go chose values over exceptions

In languages with exceptions a failure can jump out of any line. You cannot tell by reading a function which calls might blow up. Go makes failure visible in the signature. If a function returns `error` you know it can fail and you handle it on the next line.

> 💡 **Think of It Like This**
> 
> Think of a railway parcel counter. When you collect a parcel the clerk hands you the parcel along with a slip. If the slip is blank everything is fine. If the slip has a note you read it before you open the box.
> 
> **The parcel is the return value. The slip is the error. A blank slip is nil. Reading the slip before opening the box is the if err != nil check.**

---

## 2. What the error Type Is

The error type is not magic. It is a tiny interface declared in the universe block of the language.

```go
type error interface {
	Error() string
}
```

Any type with an `Error` method that returns a string satisfies it. The standard library ships many such types. The caller usually does not care which concrete type it got and simply reads the message or passes the error up.

| Idea | What it means |
|---|---|
| error is an interface | Any type with an Error method returning a string fits |
| Last return value | By convention the error comes after the real result |
| nil means success | A nil error says the call worked |
| Zero result on failure | Return 0 or empty values next to a failure |
| Error method | Produces the text you print or log |

---

## 3. The Standard Pattern

Almost every Go function that can fail follows the same shape.

### 3.1 Returning an error

Put `error` as the last result. On failure return the zero value for the other results along with the error. On success return the real value along with `nil`.

### 3.2 Checking an error

Call the function and check `err != nil` immediately. Handle the problem or return it to your own caller. Only touch the value after the check passes. The happy path then reads straight down the left edge of the function with no deep nesting.

### 3.3 Reading the message

Printing an error with `fmt.Println` calls its `Error` method for you. You can also call it yourself when you need the text as a string. Messages are lower case and have no full stop at the end because they are often joined with other text.

---

## 4. How It Works Inside

An interface value in Go is two machine words. One word says which concrete type is stored and the other points to the data.

![A non nil error holds a type word and a data word and its Error method builds the message while a nil error has both words empty](../images/go-the-error-type/inside.png)

*What an error value holds and what nil looks like*

1. When `strconv.Atoi` fails it stores a `*strconv.NumError` inside the error value.
2. The type word records that type and the data word points to the details like the bad input.
3. Calling `Error` on the interface runs the method of the stored type and builds the message.
4. A nil error has both words empty so `err == nil` is true only when nothing at all is stored.

---

## 5. Full Demo Program

This program reads three quantity strings and adds up the valid ones. It runs on any recent Go version and uses only the standard library.

```go
package main

import (
	"fmt"
	"strconv"
)

func parseBoxes(s string) (int, error) {
	n, err := strconv.Atoi(s)
	if err != nil {
		return 0, err
	}
	return n, nil
}

func main() {
	inputs := []string{"12", "seven", "40"}
	total := 0
	for _, in := range inputs {
		n, err := parseBoxes(in)
		if err != nil {
			fmt.Println("skip:", err)
			continue
		}
		fmt.Println("ok:", n)
		total += n
	}
	fmt.Println("total boxes:", total)

	var e error
	fmt.Println("zero value is nil:", e == nil)

	_, err := parseBoxes("")
	fmt.Printf("message text: %q\n", err.Error())
}
```

Save it as orders.go and run `go run orders.go` to see the output below.

```plaintext
ok: 12
skip: strconv.Atoi: parsing "seven": invalid syntax
ok: 40
total boxes: 52
zero value is nil: true
message text: "strconv.Atoi: parsing \"\": invalid syntax"
```

1. `parseBoxes` returns an int and an error with the error last.
2. When `strconv.Atoi` fails the function returns 0 and passes the error up unchanged.
3. The loop checks `err` first and skips the bad order with `continue`.
4. The two good orders add up to 52 boxes and the program never crashes.
5. A declared but unset error variable holds nil because nil is the zero value of every interface type.
6. The last line prints the raw message text returned by the `Error` method.

Try these changes yourself.

- Add a negative quantity like minus five to the inputs and watch it pass because Atoi accepts it.
- Print the error with `%v` and then with `%T` to see its concrete type.
- Remove the `if err != nil` check and notice how the bad order now adds zero silently.

---

## 6. Common Mistakes

Most error bugs come from skipping the check or checking it too late.

- Ignoring the error with the blank identifier and then using a zero value as if it were real.
- Using the result before checking the error.
- Writing messages with capital letters and a full stop which look odd when wrapped later.
- Logging the error and also returning it so the same failure appears twice in the logs.
- Comparing message strings to find out what failed instead of the tools taught later in this module.

> **Golden Rule**
> 
> Check every error on the line right after the call. Either handle it fully or return it but never ignore it silently.

---

## 7. Interview Questions

These come up often when interviewers test Go basics.

| Question | Short answer |
|---|---|
| What is the error type in Go? | A built in interface with one method Error that returns a string |
| Where does the error go in a return list? | Last by convention after the real results |
| What does a nil error mean? | The call succeeded and the other results are valid |
| Why does Go avoid exceptions here? | Failures stay visible in signatures and are handled where they happen |
| What is the zero value of an error variable? | nil because error is an interface |

---

## 8. Quick Revision

Keep these points ready before the next lesson.

- error is an interface with a single `Error` method returning a string.
- Functions that can fail return error as their last result.
- A nil error means success and any other error means the other results should not be used.
- Check `err != nil` right after each call and handle or return it.
- Error messages start lower case and have no full stop at the end.

The next lesson **Creating Errors** shows how to make your own error values with errors.New and fmt.Errorf.

