# Reflection

*Go › Advanced Go*

Source: https://algorithmxlr8.io/languages/go/module-25-advanced-go/go-reflection

Reflection lets a Go program look at the type and value of a variable while it runs. The `reflect` package can list the fields of a struct and read their tags and even change their values. This is how `encoding/json` and `fmt` work with types they have never seen before.

![Any value passed as any goes into reflect.TypeOf to learn its name kind fields and tags and into reflect.ValueOf to read fields and set them through a pointer](../images/go-reflection/overview.png)

*Type and Value are the two doors into reflection*

This lesson covers `reflect.Type` and `reflect.Value` and the difference between a type and a kind. You will read struct tags to build a tiny validator and learn the rules for setting values. You will also see why reflection should be a last resort.

---

## 1. Code That Works on Any Struct

Sometimes one function must handle many types that it does not know in advance.

### 1.1 A story from Tumkur

> 💡 **Step by Step**
> 
> - Shivakumar runs a coconut oil wholesale business in Tumkur that takes orders through twelve different forms.
> - His developer Pallavi wrote a separate check function for each order struct.
> - Every new form meant another hand written validator and the rules began to drift.
> - She added tags like `check:"required"` to the struct fields and wrote one validator with reflection.
> - Now a new form only needs tags on its struct and the same validator checks it.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a customs officer at a port who opens any crate without knowing in advance what is inside. He reads the labels on each box and checks them against the rules and can repack a box if allowed.
> 
> **The crate is a value passed as `any`. Opening it is `reflect.ValueOf`. The labels are struct tags. Checking the manifest is `reflect.TypeOf`. Repacking is setting a field which needs the right permission.**

---

## 2. Type and Value

Everything in reflection starts from two functions.

| Call | Returns | Use it for |
|---|---|---|
| `reflect.TypeOf(x)` | `reflect.Type` | Name and kind and fields and methods |
| `reflect.ValueOf(x)` | `reflect.Value` | Reading and setting the data |
| `t.Field(i).Tag.Get("check")` | string | Reading a struct tag |
| `v.Field(i).IsZero()` | bool | Checking for an empty value |

### 2.1 Type versus Kind

A type is the exact name like `main.Order` or `time.Duration`. A kind is the underlying category like `struct` or `int64` or `slice`. Generic reflection code usually switches on the kind because there are only a few of them.

---

## 3. Setting Values

Reading is easy. Setting has two rules.

![reflect.ValueOf of o is a copy that cannot be set while ValueOf of a pointer then Elem points at o and exported fields can be set but unexported ones panic](../images/go-reflection/set.png)

*The two rules for setting a field*

1. Pass a pointer and call `Elem()` so the Value refers to the real variable and not a copy.
2. Only exported fields can change. `CanSet()` tells you in advance.

Breaking either rule causes a panic at run time instead of a compile error. That is the main risk of reflection.

---

## 4. Full Example

The program inspects an order struct and validates it with tags and fixes it through a pointer. It needs Go 1.22 or newer for range over an integer.

```go
package main

import (
	"fmt"
	"reflect"
	"strconv"
	"strings"
)

type Order struct {
	Customer string `check:"required"`
	Tins     int    `check:"min=1"`
	Village  string
	price    int
}

func validate(v any) []string {
	var problems []string
	rv := reflect.ValueOf(v)
	rt := rv.Type()
	for i := range rt.NumField() {
		field := rt.Field(i)
		rule := field.Tag.Get("check")
		value := rv.Field(i)
		switch {
		case rule == "required" && value.IsZero():
			problems = append(problems, field.Name+" is required")
		case strings.HasPrefix(rule, "min="):
			least, _ := strconv.Atoi(strings.TrimPrefix(rule, "min="))
			if value.Int() < int64(least) {
				problems = append(problems, fmt.Sprintf("%s must be at least %d", field.Name, least))
			}
		}
	}
	return problems
}

func main() {
	o := Order{Customer: "", Tins: 0, Village: "Gubbi", price: 450}

	t := reflect.TypeOf(o)
	fmt.Println("type:", t.Name(), "kind:", t.Kind(), "fields:", t.NumField())
	for i := range t.NumField() {
		f := t.Field(i)
		fmt.Printf("  %-8s %-6s exported=%-5v tag=%q\n", f.Name, f.Type, f.IsExported(), f.Tag.Get("check"))
	}

	fmt.Println("problems:", validate(o))

	v := reflect.ValueOf(&o).Elem()
	fmt.Println("can set Tins:", v.FieldByName("Tins").CanSet())
	fmt.Println("can set price:", v.FieldByName("price").CanSet())
	v.FieldByName("Tins").SetInt(12)
	v.FieldByName("Customer").SetString("Siddaganga Stores")
	fmt.Println("problems after fix:", validate(o))
	fmt.Println("order now:", o.Customer, o.Tins)

	for _, x := range []any{42, "coconut oil", 3.5, []int{1, 2}, o} {
		fmt.Printf("%v has kind %s\n", reflect.TypeOf(x), reflect.TypeOf(x).Kind())
	}
}
```

Save it as validate.go and run `go run validate.go` for this output.

```plaintext
type: Order kind: struct fields: 4
  Customer string exported=true  tag="required"
  Tins     int    exported=true  tag="min=1"
  Village  string exported=true  tag=""
  price    int    exported=false tag=""
problems: [Customer is required Tins must be at least 1]
can set Tins: true
can set price: false
problems after fix: []
order now: Siddaganga Stores 12
int has kind int
string has kind string
float64 has kind float64
[]int has kind slice
main.Order has kind struct
```

1. TypeOf lists four fields with their types and tags in declaration order.
2. The lower case price field is marked as not exported.
3. The validator reads each tag and reports an empty customer and zero tins.
4. Through a pointer Tins can be set but price cannot.
5. After setting two fields the validator finds no problems.
6. The last loop shows that a named struct type has the kind struct.

Try these changes yourself.

- Add a `max=50` rule and check Tins against it.
- Call `SetInt` on the price field and read the panic message.
- Pass a pointer to `validate` and fix it with `reflect.Indirect`.

---

## 5. Who Uses Reflection

You use reflection every day through the standard library even if you never import it.

![The reflect package is used by encoding/json to read tags and by fmt to print any value and by database/sql to scan rows](../images/go-reflection/users.png)

*Standard packages built on reflect*

These packages hide reflection behind simple APIs. Your own code should do the same and keep reflection in one small well tested place.

---

## 6. Common Mistakes

Reflection trades compile time safety for flexibility.

- Calling Set on a Value made from a copy and getting a panic.
- Using reflection where an interface or generics would be clearer and faster.
- Forgetting that reflective calls are much slower than direct field access.
- Ignoring unexported fields and wondering why they are skipped.

> **Golden Rule**
> 
> Prefer interfaces and generics. Reach for reflection only when the type is truly unknown until run time.

---

## 7. Interview Questions

Reflection questions test whether you know its limits.

| Question | Short answer |
|---|---|
| Type versus Kind? | Type is the exact named type and Kind is the base category |
| How do you read a struct tag? | Field(i).Tag.Get with the key |
| Why pass a pointer to set a field? | ValueOf a plain value is a copy that cannot be set |
| Can reflection set unexported fields? | No. CanSet is false and Set panics |
| Name a standard package built on reflect | encoding/json or fmt or database/sql |

---

## 8. Quick Revision

Five lines to remember.

- TypeOf describes a value and ValueOf holds it.
- Kind is the base category and Type is the exact name.
- Struct tags are read through the Type.
- Set needs a pointer and an exported field.
- Use reflection sparingly and hide it behind simple functions.

The next lesson **The unsafe Package** goes one step further and shows how Go lets you step around the type system entirely.

