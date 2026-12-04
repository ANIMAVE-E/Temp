# Anonymous Structs

*Go › Structs*

Source: https://algorithmxlr8.io/languages/go/module-10-structs/go-anonymous-structs

Sometimes you need a struct shape for just one job. Declaring a named type for it adds noise to the package. Go lets you write the struct type inline right where you use it. This is an anonymous struct.

![If a shape is used in one place and no other code reuses it you write the struct type inline for a config value or a test table or a reply](../images/go-anonymous-structs/overview.png)

*When an anonymous struct is the right choice*

This lesson shows how to declare and fill anonymous structs. You will use them for one off settings and for table driven tests and for decoding JSON replies. You will also learn when an anonymous struct can be assigned to a named type.

---

## 1. Why Skip the Name

Not every group of fields deserves a type name.

### 1.1 A story from Raichur

> 💡 **Step by Step**
> 
> - Basavaraj runs a cotton ginning mill near Raichur and wrote a function that grades lots by moisture.
> - His tests declared a named type called gradeCase that nothing else ever used.
> - Later he added a named type for a single broker reply that was read in one function.
> - Geetha replaced both with anonymous structs and the package lost two types nobody needed.

### 1.2 A sticky note

> 💡 **Think of It Like This**
> 
> When the mill manager needs to note down two numbers for one meeting he grabs a sticky note. He does not design a printed form for it. A printed form makes sense only when many people fill the same thing every day.
> 
> **The sticky note is an anonymous struct. The printed form is a named type. Use the sticky note for one meeting and print a form when the shape repeats across the package.**

---

## 2. Declaring Anonymous Structs

Write `struct { ... }` wherever a type is expected.

```go
config := struct {
	Mill     string
	Capacity int
}{
	Mill:     "Geetha Ginning",
	Capacity: 400,
}
```

The first braces describe the fields. The second braces are the literal that fills them. You can also declare a zero value with `var reply struct { Lot string; Price int }`. Fields are read with the usual dot syntax.

| Use | Why it fits |
|---|---|
| One off configuration | Groups settings without a new type |
| Table driven tests | Each case shape is local to one test |
| Decoding a JSON reply | Read only the fields one function needs |
| Grouping values for a template | Shape exists only for that render |

---

## 3. Table Driven Tests

The most common anonymous struct in Go code is a slice of test cases.

![A slice of anonymous structs holds cases and each one is ranged over to call grade and compare got with want](../images/go-anonymous-structs/tests.png)

*A test table built from anonymous structs*

```go
cases := []struct {
	moisture float64
	want     string
}{
	{6.5, "A"},
	{10, "B"},
}
```

Each element uses a short positional literal. That is fine here because the type lives inside one function and nobody else builds it. Adding a case is one new line.

---

## 4. Assignability

Two struct types with identical fields in the same order are close relatives.

An anonymous struct value can be assigned to a named type when the field names and types and order match exactly. The demo assigns an anonymous value to a variable of type `Lot`. Two different named types with the same fields still need an explicit conversion. The rule exists so that a named type keeps its own identity while a nameless shape can flow into any type that matches it.

---

## 5. Full Demo Program

This program grades cotton lots and reads a broker reply. It runs on any recent Go version.

```go
package main

import (
	"encoding/json"
	"fmt"
)

type Lot struct {
	ID    string
	Bales int
}

func grade(moisture float64) string {
	switch {
	case moisture <= 8:
		return "A"
	case moisture <= 12:
		return "B"
	default:
		return "reject"
	}
}

func main() {
	config := struct {
		Mill     string
		Capacity int
	}{
		Mill:     "Geetha Ginning",
		Capacity: 400,
	}
	fmt.Printf("%+v\n", config)

	cases := []struct {
		moisture float64
		want     string
	}{
		{6.5, "A"},
		{10, "B"},
		{14.2, "reject"},
	}
	for _, c := range cases {
		got := grade(c.moisture)
		fmt.Println(c.moisture, got, got == c.want)
	}

	var reply struct {
		Lot   string
		Price int
	}
	body := []byte(`{"lot":"RCR-77","price":7350,"broker":"Basavaraj"}`)
	if err := json.Unmarshal(body, &reply); err != nil {
		fmt.Println("error:", err)
	}
	fmt.Println("reply:", reply.Lot, reply.Price)

	anon := struct {
		ID    string
		Bales int
	}{"RCR-12", 40}
	var named Lot = anon
	fmt.Println("assigned to named:", named.ID, named.Bales)
}
```

Save it as cotton.go and run `go run cotton.go` to see this output.

```plaintext
{Mill:Geetha Ginning Capacity:400}
6.5 A true
10 B true
14.2 reject true
reply: RCR-77 7350
assigned to named: RCR-12 40
```

1. `config` groups two settings without a named type.
2. The test table checks three moisture readings and every case prints `true`.
3. `reply` reads only lot and price and ignores the broker field.
4. JSON keys match field names without regard to case so no extra setup is needed.
5. The anonymous value with ID and Bales is assigned straight to a `Lot` variable.

Try these changes yourself.

- Add a test case with moisture 12 and predict the grade.
- Rename the Bales field in the anonymous value and read the compile error.
- Add a Broker field to `reply` and print it.

---

## 6. Common Mistakes

Anonymous structs are handy but easy to overuse.

- Repeating the same anonymous shape in many functions instead of naming it.
- Returning an anonymous struct from an exported function where callers cannot name its type.
- Forgetting the second set of braces that holds the values.
- Expecting two different named types with the same fields to assign freely.

> **Golden Rule**
> 
> Use an anonymous struct when the shape lives in one place. Name the type as soon as a second place needs it.

---

## 7. Interview Questions

These show up in code review discussions.

| Question | Short answer |
|---|---|
| What is an anonymous struct? | A struct type written inline without a name |
| Where are they used most? | Table driven tests and one off data shapes |
| Can one be assigned to a named type? | Yes when fields match exactly in name and type and order |
| When should you give the type a name? | When more than one place uses the same shape |
| Can JSON decode into an anonymous struct? | Yes. Pass a pointer to it |

---

## 8. Quick Revision

Five things to keep in mind.

- Write struct { ... }{ ... } to define and fill an anonymous struct.
- Use them for one off config and test tables and JSON replies.
- Short positional literals are fine inside a local test table.
- Identical field lists allow assignment to a named type.
- Name the type once the shape is reused.

The next lesson **Embedded Structs** shows how one struct can include another and reuse its fields.

