# Custom Error Types

*Go › Error Handling*

Source: https://algorithmxlr8.io/languages/go/module-13-error-handling/go-custom-error-types

A sentinel error can say what happened but it cannot carry details like which field was wrong or which room was full. When callers need that data you define your own error type. It is just a normal type with an `Error` method and it plugs straight into errors.As and errors.Is.

![A FieldError style type with fields and Error and Unwrap methods is returned as an error and the caller reads its fields with errors.As and matches ErrFull with errors.Is](../images/go-custom-error-types/overview.png)

*A custom error type carries data and still works with the errors package*

This lesson shows how to write a struct error type and why pointer receivers are the usual choice. You will add an `Unwrap` method so the type can wrap a cause. You will also meet a nil pointer gotcha that catches many Go developers in their first year.

---

## 1. The Problem

Plain text errors force callers to guess or to parse strings.

### 1.1 A story from Ujjain

> 💡 **Step by Step**
> 
> - Mahesh runs a pilgrim lodge near the Mahakaleshwar temple in Ujjain with an online booking form.
> - His developer Shalini returned messages like bad guests from the booking code.
> - The web page needed to highlight the wrong field but the only way was to search inside the message text.
> - Shalini created a FieldError type with Field and Value so the page now reads them directly.

> 💡 **Think of It Like This**
> 
> Think of a hospital lab report. A message saying test failed is useless to the doctor. A real report has fixed boxes for the test name and the value and the normal range.
> 
> **The report form is your error type. Its boxes are the struct fields. The summary line at the top is the Error method. The doctor who reads a box directly is the caller using errors.As.**

---

## 2. Writing an Error Type

Any type with the method `Error() string` is an error.

```go
type FieldError struct {
	Field string
	Value int
}

func (e *FieldError) Error() string {
	return fmt.Sprintf("field %s: bad value %d", e.Field, e.Value)
}
```

1. Name the type with an Error suffix so readers know its purpose.
2. Export the fields callers need to read.
3. Use a pointer receiver so only `*FieldError` is an error and every return site uses `&FieldError{...}`.
4. Return it as a plain `error` from your functions and never as the concrete type.

| Choice | Why |
|---|---|
| Struct with fields | Callers read structured data instead of parsing text |
| Pointer receiver | One clear form to match with errors.As |
| Unwrap method | Keeps a cause visible to errors.Is |
| Return type error | Avoids a nil pointer surprise |

---

## 3. Wrapping a Cause

A custom type can hold another error the same way `%w` does.

```go
type RoomError struct {
	Room int
	Err  error
}

func (e *RoomError) Unwrap() error { return e.Err }
```

With that one method `errors.Is(err, ErrFull)` looks inside the room error. You get the room number through errors.As and the cause through errors.Is from the same value.

---

## 4. The Typed Nil Trap

This is the most famous gotcha in Go error handling.

![Returning a nil FieldError pointer as error fills the type word so err == nil is false while returning plain nil leaves both words empty so the check is true](../images/go-custom-error-types/typednil.png)

*A nil pointer inside an error interface is not a nil error*

1. A function declares `var fe *FieldError` and returns it when nothing went wrong.
2. The pointer is nil but the interface now records the type `*FieldError`.
3. An interface is nil only when both its type word and its data word are empty.
4. So the caller sees a non nil error and treats a success as a failure.

The fix is simple. Return the literal `nil` on success and keep the return type as `error`.

---

## 5. Full Demo Program

This program books lodge rooms and reacts to each error type in its own way. Any recent Go version works.

```go
package main

import (
	"errors"
	"fmt"
)

var ErrFull = errors.New("room full")

type FieldError struct {
	Field string
	Value int
}

func (e *FieldError) Error() string {
	return fmt.Sprintf("field %s: bad value %d", e.Field, e.Value)
}

type RoomError struct {
	Room int
	Err  error
}

func (e *RoomError) Error() string {
	return fmt.Sprintf("room %d: %v", e.Room, e.Err)
}

func (e *RoomError) Unwrap() error {
	return e.Err
}

var beds = map[int]int{101: 2, 102: 0}

func book(room, guests int) error {
	if guests < 1 || guests > 4 {
		return &FieldError{Field: "guests", Value: guests}
	}
	if beds[room] < guests {
		return &RoomError{Room: room, Err: ErrFull}
	}
	beds[room] -= guests
	return nil
}

func check(room, guests int) {
	err := book(room, guests)
	var fe *FieldError
	var re *RoomError
	switch {
	case err == nil:
		fmt.Println("booked room", room)
	case errors.As(err, &fe):
		fmt.Println("fix the form:", fe.Field, "=", fe.Value)
	case errors.As(err, &re) && errors.Is(err, ErrFull):
		fmt.Println("try another room than", re.Room, "|", err)
	}
}

func validate(guests int) error {
	var fe *FieldError
	if guests > 4 {
		fe = &FieldError{Field: "guests", Value: guests}
	}
	return fe
}

func main() {
	check(101, 2)
	check(101, 6)
	check(102, 1)

	err := validate(2)
	fmt.Println("typed nil is nil?", err == nil)
	fmt.Printf("dynamic type: %T\n", err)
}
```

Save it as lodge.go and run `go run lodge.go` to get the output below.

```plaintext
booked room 101
fix the form: guests = 6
try another room than 102 | room 102: room full
typed nil is nil? false
dynamic type: *main.FieldError
```

1. Room 101 has two beds so the first booking succeeds.
2. Six guests fail validation and the caller reads `Field` and `Value` from the extracted `FieldError`.
3. Room 102 has no beds so `book` returns a `RoomError` that wraps `ErrFull`.
4. The caller extracts the room number and also confirms the cause with errors.Is through Unwrap.
5. The `validate` function returns a typed nil so the comparison with nil fails.
6. Printing `%T` shows the interface still holds the type `*main.FieldError`.

Try these changes yourself.

- Fix `validate` to return nil directly and confirm the check now passes.
- Add an `Is` method to `FieldError` that matches any FieldError with the same Field.
- Remove the `Unwrap` method and watch the room full branch stop matching.

---

## 6. Common Mistakes

Custom types give power and also a few sharp edges.

- Returning a nil pointer of the concrete type through an error result.
- Mixing value and pointer receivers so errors.As misses the match.
- Forgetting `Unwrap` on a type that holds a cause.
- Creating a new type for every failure when a sentinel is enough.

> **Golden Rule**
> 
> Return error as the result type and return a literal nil on success. Make a custom type only when callers need its fields.

---

## 7. Interview Questions

These test real understanding of interfaces and errors.

| Question | Short answer |
|---|---|
| How do you define your own error type? | Define a type with an Error method that returns a string |
| Why use a pointer receiver? | So one form is the error and errors.As matches it reliably |
| How can a custom error wrap a cause? | Store it in a field and add an Unwrap method returning it |
| What is the typed nil problem? | A nil pointer stored in an error interface makes the interface non nil |
| Sentinel or custom type? | Sentinel for a fixed condition and a type when callers need data |

---

## 8. Quick Revision

Go over these before the last lesson of the module.

- Any type with `Error() string` is an error.
- Struct fields carry data that callers read with errors.As.
- An `Unwrap` method exposes a wrapped cause to errors.Is.
- A nil pointer inside an error interface is not a nil error.
- Return the literal nil on success and keep the result type as error.

The next lesson **Panic and Recover** covers the rare failures that should stop the program and how to catch them.

