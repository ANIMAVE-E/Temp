# Struct Literals

*Go › Structs*

Source: https://algorithmxlr8.io/languages/go/module-10-structs/go-struct-literals

A struct literal creates a struct value and fills its fields in one expression. It is the everyday way to build structs in Go. You can name each field or rely on their order. One of these styles is safe for production code and the other is fragile.

![A Supplier literal with field names lets the compiler fill Name and KgPrice with your values and Grade and From with zero values](../images/go-struct-literals/overview.png)

*A keyed literal fills listed fields and zeroes the rest*

This lesson covers keyed literals and positional literals and pointer literals. You will build nested structs and slices of structs with short literal syntax. The demo lists makhana suppliers for a trader.

---

## 1. Why Literals Matter

Setting fields one line at a time is slow to read and easy to forget.

### 1.1 A story from Purnia

> 💡 **Step by Step**
> 
> - Ajay buys makhana from farmers around Purnia and keeps a list of suppliers.
> - His code created each supplier with `var` and then set five fields on five lines.
> - One day he forgot the price line and a supplier showed a price of 0.
> - Nisha rewrote the setup with keyed literals so each supplier fits in one readable block.

### 1.2 Filling a printed form

> 💡 **Think of It Like This**
> 
> A bank form has labelled boxes. When you fill a box you write next to its label so the clerk never confuses your name with your city. Boxes you skip stay blank. A form without labels would force you to remember the exact order of every box.
> 
> **The labelled form is a keyed literal. Skipped boxes are zero values. The form without labels is a positional literal where one shifted answer puts your city in the name box.**

---

## 2. Keyed Literals

Write the type name and then field names with values inside braces.

```go
a := Supplier{
	Name:    "Ajay Traders",
	Grade:   "6 suta",
	KgPrice: 950,
}
```

Order does not matter. Fields you leave out get zero values. Each line ends with a comma including the last one when the brace sits on its own line. Adding a new field to the type later does not break this code.

---

## 3. Positional Literals

You can also list values in field order without names.

```go
c := Supplier{"Kosi Makhana", "5 suta", 820, Address{"Katihar", "Bihar"}}
```

![A positional literal matches fields by position so adding a field later either puts values in wrong fields or causes a compile error](../images/go-struct-literals/positional.png)

*Positional literals break when the struct changes*

Every field must be given in the exact order. If someone adds or reorders fields the literal breaks or silently fills the wrong fields. `go vet` warns about positional literals of struct types from other packages. Use them only for tiny local types such as a point with X and Y.

| Style | Example | When to use |
|---|---|---|
| Keyed | `Supplier{Name: "A"}` | Almost always |
| Positional | `Address{"Araria", "Bihar"}` | Tiny local types only |
| Empty | `Supplier{}` | Zero value as an expression |
| Pointer | `&Supplier{Name: "A"}` | When you need a pointer at once |

---

## 4. Pointers and Nested Literals

A few shortcuts make literals even shorter.

- `&Supplier{...}` builds the struct and gives you its address in one step.
- A field of struct type takes its own literal as in `From: Address{Town: "Purnia"}`.
- Inside a slice or map literal you may drop the element type and write just the braces.
- Fields reached through a pointer use the same dot syntax as values.

Many packages wrap a literal in a small function named like `NewSupplier`. It returns `&Supplier{...}` with sensible starting values. The caller gets a ready pointer and never has to remember which fields need setting. This is the closest thing Go has to a constructor and it is just an ordinary function.

---

## 5. Full Demo Program

This program lists makhana suppliers. It runs on any recent Go version.

```go
package main

import "fmt"

type Address struct {
	Town  string
	State string
}

type Supplier struct {
	Name    string
	Grade   string
	KgPrice int
	From    Address
}

func main() {
	a := Supplier{
		Name:    "Ajay Traders",
		Grade:   "6 suta",
		KgPrice: 950,
		From:    Address{Town: "Purnia", State: "Bihar"},
	}
	fmt.Printf("%+v\n", a)

	b := Supplier{Name: "Nisha Farms", KgPrice: 880}
	fmt.Printf("partial: %+v\n", b)

	c := Supplier{"Kosi Makhana", "5 suta", 820, Address{"Katihar", "Bihar"}}
	fmt.Println("positional:", c.Name, c.From.Town)

	p := &Supplier{Name: "Ajay Traders", KgPrice: 950}
	p.KgPrice += 20
	fmt.Println("through pointer:", p.KgPrice)

	list := []Supplier{
		{Name: "Ajay Traders", KgPrice: 950},
		{Name: "Nisha Farms", KgPrice: 880},
	}
	byTown := map[string]Address{
		"north": {"Araria", "Bihar"},
	}
	fmt.Println("list:", len(list), list[1].Name, byTown["north"].Town)

	empty := Supplier{}
	fmt.Println("empty name is blank:", empty.Name == "")
}
```

Save it as makhana.go and run `go run makhana.go` to see this output.

```plaintext
{Name:Ajay Traders Grade:6 suta KgPrice:950 From:{Town:Purnia State:Bihar}}
partial: {Name:Nisha Farms Grade: KgPrice:880 From:{Town: State:}}
positional: Kosi Makhana Katihar
through pointer: 970
list: 2 Nisha Farms Araria
empty name is blank: true
```

1. The keyed literal sets every field and a nested Address literal fills From.
2. The partial literal leaves Grade and From at their zero values.
3. The positional literal works because every value is listed in order.
4. The pointer literal lets `p.KgPrice += 20` change the struct directly.
5. The slice and map literals drop the element type inside the braces.

Try these changes yourself.

- Add a `Phone string` field to Supplier and see which literal stops compiling.
- Swap the first two values of the positional literal and print the result.
- Remove the trailing comma after `From` and read the syntax error.

---

## 6. Common Mistakes

Literal bugs usually show up after a struct changes.

- Using positional literals for types that will grow.
- Forgetting the trailing comma in a multi line literal.
- Writing the full element type inside every slice element.
- Assuming a skipped field gets some default other than zero.

> **Golden Rule**
> 
> Prefer keyed literals. They survive new fields and they read like documentation.

---

## 7. Interview Questions

These checks are quick but common.

| Question | Short answer |
|---|---|
| What value does a skipped field get? | The zero value of its type |
| Why avoid positional literals? | Adding or reordering fields breaks them |
| How do you get a pointer to a new struct? | Write &T{...} |
| Can element types be dropped in a slice literal? | Yes. Braces alone are enough |
| Does field order matter in a keyed literal? | No |

---

## 8. Quick Revision

Remember these literal rules.

- Keyed literals name each field and skip the rest.
- Positional literals need every value in exact field order.
- &T{...} returns a pointer to a new struct.
- Nested and slice literals can omit repeated type names.
- Multi line literals need a comma after the last field.

The next lesson **Anonymous Structs** builds one off structs without declaring a named type.

