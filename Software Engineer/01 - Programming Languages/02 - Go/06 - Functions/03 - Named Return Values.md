# Named Return Values

*Go › Functions*

Source: https://algorithmxlr8.io/languages/go/module-6-functions/go-named-return-values

Go lets you give names to the results of a function just like parameters. Named results are real variables that start at their zero values when the function begins. A `return` with nothing after it then hands back whatever those variables hold.

![The function pack declares named results crates loose and err which start as zero and zero and nil then the body assigns them and a bare return hands back all three](../images/go-named-return-values/overview.png)

*Named results are variables that start at zero*

This lesson covers how to declare named results and when the bare return helps. You will also see the shadowing trap that the compiler catches and learn when to avoid named results.

---

## 1. Why Name the Results

A signature like `(int, int, error)` does not tell a reader which int is which. Names fix that.

### 1.1 A story from Jalgaon

> 💡 **Step by Step**
> 
> - Nitin ships bananas from Jalgaon to markets in Mumbai in crates of fixed weight.
> - His packing function returned two ints and an error and callers kept mixing up crates and loose kilos.
> - One week the loose kilos were billed as crates and a buyer was charged for 10 crates that never existed.
> - His developer Swati named the results crates and loose and the mix up has not happened since.

### 1.2 Labelled trays

> 💡 **Think of It Like This**
> 
> Think of a packing table with labelled trays for full crates and loose fruit and rejects. At the start of the shift every tray is empty. Workers fill them during the day and at closing the supervisor carries all the trays out together.
> 
> **Named results are the labelled trays. They start empty with zero values. The body fills them. A bare return is the supervisor carrying out all the trays as they are.**

---

## 2. Declaring Named Results

Put names and types inside the result brackets.

```go
func pack(kilos, perCrate int) (crates, loose int, err error) {
	crates = kilos / perCrate
	loose = kilos % perCrate
	return
}
```

- Named results are declared and set to their zero values as the call begins.
- Use plain `=` to assign them. Writing := would declare new variables.
- Neighbouring results can share a type as in `crates, loose int`.
- If one result is named every result must be named.
- Names appear in go doc output so they document the function.

---

## 3. The Bare Return

A `return` with no values returns the current value of every named result.

![On the early exit path err is set and a bare return runs while on the normal path crates and loose are set and a bare return runs and the caller gets the current values either way](../images/go-named-return-values/bare.png)

*Two paths that end in a bare return*

- It is handy for early exits in short functions.
- You can still write explicit values such as `return cost`. They are stored into the named results first.
- In long functions bare returns make the reader hunt for the last assignment. Prefer explicit values there.

---

## 4. The Shadowing Trap

Declaring a variable with the same name as a result inside an inner block hides the result. A bare return in that block would return the outer value by mistake so Go refuses to compile it.

![Inside an inner if block n and err are declared again with colon equals which hides the named err so a bare return there fails with result parameter err not in scope at return](../images/go-named-return-values/shadow.png)

*Why Go rejects a bare return under a shadowed result*

```plaintext
./main.go:9:3: result parameter err not in scope at return
	./main.go:7:6: inner declaration of var err error
```

Fix it by assigning with = or by returning explicit values.

---

## 5. A Banana Packing Program

Swati's program uses named results with bare and explicit returns. Any recent Go release can run it.

```go
package main

import (
	"errors"
	"fmt"
)

func pack(kilos, perCrate int) (crates, loose int, err error) {
	if perCrate <= 0 {
		err = errors.New("crate size must be positive")
		return
	}
	crates = kilos / perCrate
	loose = kilos % perCrate
	return
}

func freight(crates int) (cost int) {
	cost = crates * 45
	if crates > 100 {
		cost -= cost / 10
	}
	return cost
}

func blank() (count int, name string, ripe bool) {
	return
}

func main() {
	c, l, err := pack(1310, 13)
	fmt.Println("crates:", c, "loose kg:", l, "err:", err)

	c, l, err = pack(500, 0)
	fmt.Println("crates:", c, "loose kg:", l, "err:", err)

	fmt.Println("freight for 80:", freight(80))
	fmt.Println("freight for 120:", freight(120))

	n, s, r := blank()
	fmt.Printf("zero results: %d %q %t\n", n, s, r)
}
```

Save it as bananas.go and run `go run bananas.go` to see this output.

```plaintext
crates: 100 loose kg: 10 err: <nil>
crates: 0 loose kg: 0 err: crate size must be positive
freight for 80: 3600
freight for 120: 4860
zero results: 0 "" false
```

1. 1310 kilos in crates of 13 make 100 crates with 10 kilos loose and err stays nil.
2. A crate size of 0 sets err and the bare return leaves crates and loose at 0.
3. `freight` names its result cost and returns it explicitly.
4. Over 100 crates get a ten percent discount so 120 crates cost 4860.
5. `blank` returns at once and the caller sees three zero values.

Try these changes yourself.

- Change `crates = kilos / perCrate` to use := and read the error.
- Remove the names from pack and update every return to list three values.
- Add a named result `trucks int` that counts trucks of 250 crates.

---

## 6. Common Mistakes

These cause confusion in reviews.

- Using bare returns in long functions where the reader cannot see what is returned.
- Shadowing a named result with := in an inner block.
- Naming results only to save typing when the names add no meaning.
- Forgetting that named results already hold zero values and returning them by accident.

> **Golden Rule**
> 
> Name results when the names explain the meaning. Use bare returns only in short functions where every path fits on one screen.

---

## 7. Interview Questions

Named results show up in style and trick questions.

| Question | Short answer |
|---|---|
| What value does a named result start with? | The zero value of its type |
| What does a bare return do? | Returns the current values of all named results |
| Can you mix named and unnamed results? | No. All results are named or none are |
| Why does Go reject some bare returns? | A named result is shadowed in that scope |
| When should you avoid bare returns? | In long functions where they hurt readability |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- Named results are variables declared in the signature.
- Each one starts out holding its zero value.
- A bare return hands back their current values.
- Shadowing a result and then using a bare return fails to compile.
- Use names for clarity and bare returns only in short functions.

The next lesson **Variadic Functions** shows how one function can accept any number of arguments.

