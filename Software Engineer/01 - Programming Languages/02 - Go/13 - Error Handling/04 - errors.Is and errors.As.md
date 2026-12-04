# errors.Is and errors.As

*Go › Error Handling*

Source: https://algorithmxlr8.io/languages/go/module-13-error-handling/go-errors-is-and-errors-as

Once errors are wrapped a plain `==` check stops working. The sentinel you care about is now hidden one or two layers deep. Go gives you two functions in the `errors` package that search the whole chain for you.

![A wrapped error goes to errors.Is which answers true or false for a value and to errors.As which fills a typed variable](../images/go-errors-is-and-errors-as/overview.png)

*errors.Is looks for a value and errors.As looks for a type*

This lesson shows `errors.Is` for matching a sentinel value and `errors.As` for pulling out an error of a given type with its fields. You will see how both walk the chain and how they handle joined errors. The demo uses only errors from the standard library.

---

## 1. The Problem

Wrapping adds context but it also hides the original error from simple comparison.

### 1.1 A story from Udaipur

> 💡 **Step by Step**
> 
> - Rajveer runs boat rides on Lake Pichola in Udaipur and sells tickets through a small booking service.
> - His developer Gauri wrapped every error with context as the previous lesson taught.
> - The next morning the lake closed for maintenance but customers saw a generic failure page.
> - The code still compared with `==` against the sentinel and that check now always failed.
> - Gauri switched to `errors.Is` and the closed lake message came back.

> 💡 **Think of It Like This**
> 
> Think of a lost luggage desk at a railway station. You can ask the clerk two kinds of question. Is my blue suitcase with tag 42 here? Or do you have any suitcase at all so I can look at its tag?
> 
> **The first question is errors.Is because you look for one exact item. The second is errors.As because you look for any item of a kind and then read its details. The clerk opens every bag in the pile which is the chain walk.**

---

## 2. errors.Is

`errors.Is(err, target)` reports whether any error in the chain matches the target.

```go
if errors.Is(err, ErrLakeClosed) {
	showClosedPage()
}
```

It compares each link with `==` and follows `Unwrap` until it finds a match or reaches the end. An error type may also define its own `Is` method to say which targets it matches. The standard library uses that trick so a missing file matches `fs.ErrNotExist` on every operating system.

---

## 3. errors.As

Sometimes you need the details stored inside a specific error type.

```go
var pathErr *fs.PathError
if errors.As(err, &pathErr) {
	fmt.Println(pathErr.Path)
}
```

1. Declare a variable of the error type you want, usually a pointer type.
2. Pass a pointer to that variable as the second argument.
3. When a link of that type is found `errors.As` stores it in your variable and reports success.
4. If nothing in the chain has that type it returns false and leaves the variable alone.

| Function | Looks for | Gives you |
|---|---|---|
| errors.Is | A specific value like a sentinel | true or false |
| errors.As | Any error of a type | true or false plus the typed value |
| errors.Unwrap | One layer down | The inner error or nil |
| == | Only the outer error | Breaks once wrapped |

---

## 4. How the Walk Works

Both functions follow the same path through the chain.

![errors.Is follows Unwrap from the load schedule wrapper to the PathError to the system error and finds that the last link matches fs.ErrNotExist](../images/go-errors-is-and-errors-as/walk.png)

*errors.Is checks each link until one matches*

1. The outer link is the wrapper added by `loadSchedule` and it does not match.
2. The next link is a `*fs.PathError` that records the operation and the path.
3. The last link is the system error for a missing file and it reports a match for `fs.ErrNotExist`.
4. For joined errors the walk visits every branch so a match anywhere counts.

---

## 5. Full Demo Program

This program books a boat ride and loads a schedule file that does not exist. It needs Go 1.20 or newer for `errors.Join`.

```go
package main

import (
	"errors"
	"fmt"
	"io/fs"
	"os"
	"strconv"
)

var ErrLakeClosed = errors.New("lake closed")

func loadSchedule(path string) error {
	f, err := os.Open(path)
	if err != nil {
		return fmt.Errorf("load schedule: %w", err)
	}
	return f.Close()
}

func parseFare(s string) (int, error) {
	n, err := strconv.Atoi(s)
	if err != nil {
		return 0, fmt.Errorf("parse fare: %w", err)
	}
	return n, nil
}

func book(trip string) error {
	if trip == "sunset" {
		return fmt.Errorf("book %s: %w", trip, ErrLakeClosed)
	}
	return nil
}

func main() {
	err := book("sunset")
	fmt.Println(err)
	fmt.Println("== match:", err == ErrLakeClosed)
	fmt.Println("Is match:", errors.Is(err, ErrLakeClosed))

	err = loadSchedule("no-such-boats.csv")
	fmt.Println("missing file:", errors.Is(err, fs.ErrNotExist))

	var pathErr *fs.PathError
	if errors.As(err, &pathErr) {
		fmt.Println("op:", pathErr.Op, "path:", pathErr.Path)
	}

	_, err = parseFare("4OO")
	var numErr *strconv.NumError
	if errors.As(err, &numErr) {
		fmt.Printf("bad input %q in %s\n", numErr.Num, numErr.Func)
	}
	fmt.Println("is path error:", errors.As(err, &pathErr))

	both := errors.Join(ErrLakeClosed, err)
	fmt.Println("joined has closed:", errors.Is(both, ErrLakeClosed))
	fmt.Println("joined has syntax:", errors.Is(both, strconv.ErrSyntax))
}
```

Save it as boats.go and run `go run boats.go` in an empty folder so the schedule file is missing.

```plaintext
book sunset: lake closed
== match: false
Is match: true
missing file: true
op: open path: no-such-boats.csv
bad input "4OO" in Atoi
is path error: false
joined has closed: true
joined has syntax: true
```

1. The sunset booking wraps `ErrLakeClosed` so `==` fails while `errors.Is` succeeds.
2. Opening a missing file gives an error that matches `fs.ErrNotExist` through the wrapper.
3. `errors.As` pulls out the `*fs.PathError` and prints its operation and path.
4. The bad fare 4OO uses capital letter O so Atoi fails and `errors.As` finds the `*strconv.NumError`.
5. Asking that fare error for a path error returns false because no link has that type.
6. The joined error matches both the sentinel and `strconv.ErrSyntax` from deep in the second branch.

Try these changes yourself.

- Create the schedule file and run again to see the missing file check fail.
- Wrap the sunset error twice more and confirm `errors.Is` still finds it.
- Pass `pathErr` instead of `&pathErr` to errors.As and read the panic message.

---

## 6. Common Mistakes

These show up in code reviews again and again.

- Using `==` on errors that may be wrapped somewhere below you.
- Passing the variable itself to `errors.As` instead of a pointer to it.
- Declaring the target as a value type when the error is returned as a pointer type.
- Calling `errors.As` with a sentinel when you only need `errors.Is`.

> **Golden Rule**
> 
> Compare errors with errors.Is and extract typed errors with errors.As. Keep == for code that you are sure never sees a wrapped error.

---

## 7. Interview Questions

These are standard Go error handling questions.

| Question | Short answer |
|---|---|
| Why use errors.Is instead of ==? | It finds the target anywhere in a wrapped chain |
| What does errors.As need as its second argument? | A non nil pointer to a variable of the wanted error type |
| When do you pick errors.As over errors.Is? | When you need fields of a specific error type |
| Do these work with errors.Join? | Yes. They search every joined branch |
| How does a missing file match fs.ErrNotExist? | The system error defines an Is method that reports the match |

---

## 8. Quick Revision

Review these quickly before moving on.

- `errors.Is` asks whether a specific value is anywhere in the chain.
- `errors.As` finds the first error of a type and copies it into your variable.
- Both follow Unwrap step by step and visit every branch of joined errors.
- Pass a pointer to the target variable to `errors.As`.
- A plain `==` check fails as soon as an error is wrapped.

The next lesson **Custom Error Types** builds your own error types with fields that errors.As can extract.

