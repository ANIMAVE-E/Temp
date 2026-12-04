# Type Switches

*Go › Interfaces*

Source: https://algorithmxlr8.io/languages/go/module-12-interfaces/go-type-switches

A type switch is a switch statement that branches on the dynamic type stored in an interface value. It replaces a long chain of type assertions with one clean block. Inside each branch the variable already has the matching concrete type.

![A type switch reads the dynamic type of v and runs the int branch or the string branch or the Grader branch or the default branch for anything else](../images/go-type-switches/overview.png)

*One switch picks the branch for the stored type*

This lesson covers the syntax of a type switch and the type of the variable in each branch. You will see how to match nil and interface types and several types at once. The demo reads tea weights that arrive in many formats.

---

## 1. Why Type Switches

Chains of comma ok assertions grow messy fast.

### 1.1 A story from Siliguri

> 💡 **Step by Step**
> 
> - Sourav runs a tea auction warehouse in Siliguri that receives lot weights from many gardens.
> - Some gardens sent numbers and some sent text and some sent whole lot records.
> - His code checked each format with a separate assertion and forgot to handle an empty weight.
> - Puja rewrote it as one type switch with a branch per format and a nil branch.

### 1.2 A parcel sorting counter

> 💡 **Think of It Like This**
> 
> At a post office counter the clerk looks at each parcel and sends it to a window. Letters go to one window and boxes to another and registered post to a third. Anything odd goes to the enquiry desk.
> 
> **The clerk plays the part of a type switch statement. Each window is a branch for one type. The enquiry desk is the default branch. Looking at the parcel once and choosing a window is much faster than walking it to every window in turn.**

---

## 2. Syntax

Use the special form `v.(type)` after the switch keyword.

```go
switch x := v.(type) {
case nil:
	return 0, fmt.Errorf("missing weight")
case int:
	return x, nil
case string:
	return strconv.Atoi(x)
default:
	return 0, fmt.Errorf("unsupported %T", x)
}
```

The form `.(type)` is only allowed inside a switch statement. The variable `x` is declared fresh in each branch with that branch's type. If you do not need the value write `switch v.(type)` without a variable.

| Branch | Type of x inside it |
|---|---|
| A single concrete type | That type |
| A single interface type | That interface type |
| Several types in one branch | The interface type of v |
| The nil branch | Same as v |
| The `default` branch | Same as v |

---

## 3. Matching Rules

Branches are tried from top to bottom and the first match wins.

![A Lot value is checked against cases from top to bottom and the Grader case matches first so later cases are skipped while a case listing int and int64 keeps x as any](../images/go-type-switches/order.png)

*First match wins and listed types keep the interface type*

- An interface branch matches every type that has its methods so put specific types above it.
- The nil branch matches only when the interface itself is nil.
- Listing `int, int64` in one branch matches either but x keeps the type any.
- Fallthrough is not allowed in a type switch statement.

---

## 4. Full Demo Program

This program converts tea lot weights from many formats. It runs on Go 1.22 or newer.

```go
package main

import (
	"fmt"
	"strconv"
)

type Grader interface {
	Grade() string
}

type Lot struct {
	Garden string
	Kg     int
}

func (l Lot) Grade() string {
	if l.Kg >= 500 {
		return "bulk"
	}
	return "retail"
}

func toKg(v any) (int, error) {
	switch x := v.(type) {
	case nil:
		return 0, fmt.Errorf("missing weight")
	case int:
		return x, nil
	case float64:
		return int(x), nil
	case string:
		return strconv.Atoi(x)
	case Grader:
		return 0, fmt.Errorf("got a lot graded %s", x.Grade())
	default:
		return 0, fmt.Errorf("unsupported %T", x)
	}
}

func label(v any) string {
	switch v.(type) {
	case int, int64:
		return "whole number"
	case Grader:
		return "lot"
	}
	return "other"
}

func main() {
	inputs := []any{120, 45.8, "300", "3OO", nil, Lot{"Kurseong Hills", 650}, []int{1}}
	for _, in := range inputs {
		kg, err := toKg(in)
		if err != nil {
			fmt.Println("error:", err)
			continue
		}
		fmt.Println("kg:", kg)
	}
	fmt.Println(label(int64(9)), "|", label(Lot{}), "|", label(2.5))
}
```

Save it as tea.go and run `go run tea.go` to see this output.

```plaintext
kg: 120
kg: 45
kg: 300
error: strconv.Atoi: parsing "3OO": invalid syntax
error: missing weight
error: got a lot graded bulk
error: unsupported []int
whole number | lot | other
```

1. An int is returned as it is and a float64 is cut down to 45.
2. The text 300 parses but the text with letter O fails with an Atoi error.
3. A nil input hits the nil branch with a missing weight error.
4. A Lot matches the Grader branch because Lot has a Grade method.
5. A slice falls to the default branch and label shows a branch with two types.

Try these changes yourself.

- Move the Grader branch above int and check nothing changes for numbers.
- Add a `case Lot:` branch below Grader and see that it never runs.
- Add a `case bool:` branch that returns an error for true or false input.

---

## 5. Type Switch or Interface Method

A type switch is not always the best tool.

If every type you handle is your own type a method on a small interface is usually cleaner. Each type then decides its own behaviour and adding a new type needs no edit to any switch statement. Type switches shine at the edges of a program where data arrives as any from JSON or config or user input.

---

## 6. Common Mistakes

Type switch bugs mostly come from ordering.

- Putting a broad interface branch above a specific type that it shadows.
- Expecting x to have a concrete type in a branch that lists several types.
- Forgetting the nil branch so nil falls into default with a confusing message.
- Using a big type switch on your own types where a method would be simpler.

> **Golden Rule**
> 
> Order branches from specific to general and always handle nil and the `default` branch.

---

## 7. Interview Questions

Type switch questions often include a snippet to trace.

| Question | Short answer |
|---|---|
| Where can v.(type) be used? | Only in a switch statement |
| What is the type of x in a branch with one type? | That exact type |
| What about a branch listing two types? | The interface type of v |
| Which branch wins when two match? | The first one from the top |
| Is fallthrough allowed? | No |

---

## 8. Quick Revision

Five type switch rules.

- switch x := v.(type) branches on the dynamic type.
- Single type branches give x that exact type.
- Multi type and nil and default branches keep the interface type.
- The first matching branch from the top wins.
- Prefer methods for your own types and switches for unknown data.

The next lesson **The Stringer Interface** teaches your types how to print themselves.

