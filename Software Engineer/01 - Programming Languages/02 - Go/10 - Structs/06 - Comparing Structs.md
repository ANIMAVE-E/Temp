# Comparing Structs

*Go › Structs*

Source: https://algorithmxlr8.io/languages/go/module-10-structs/go-comparing-structs

Two struct values can be compared with `==` when every field can be compared. Go checks the fields one by one and returns true only if all of them match. When a struct holds a slice or a map the operator is not allowed and you must compare in another way.

![Comparing two Slot values checks Day first and then Hour and returns true only when both match](../images/go-comparing-structs/overview.png)

*Struct equality checks each field in order*

This lesson shows when struct equality works and when it does not compile. You will use comparable structs as map keys. You will also handle slice fields with a custom function or with the reflect package.

---

## 1. Why Equality Matters

Many business rules boil down to asking whether two records are the same.

### 1.1 A story from Rampur

> 💡 **Step by Step**
> 
> - Asif runs a jaggery wholesale shop in Rampur with delivery slots for each day.
> - He wanted to stop two customers from booking the same day and hour.
> - His first version compared day strings and hour numbers by hand in several places.
> - Farah made a `Slot` struct and used it as a map key so a clash check became one lookup.

### 1.2 Matching two bills

> 💡 **Think of It Like This**
> 
> An accountant matches two printed bills line by line. If the date and the amount and the name all match the bills are the same. But if a bill has a stapled sheet of items the accountant cannot match it at a glance. She has to go through the stapled sheet separately.
> 
> **Each printed line is a comparable field. Matching every line is the double equals check. The stapled sheet is a slice field that makes a quick check impossible. Going through it separately is a custom equal function.**

---

## 2. When == Works

A struct is comparable when all its fields are comparable.

| Field type | Comparable |
|---|---|
| Numbers and strings and bools | Yes |
| Pointers and channels | Yes by address |
| Arrays of comparable elements | Yes |
| Nested structs with comparable fields | Yes |
| Slices and maps and functions | No |

Only values of the same struct type can be compared. Comparing a `Slot` with some other type is a compile error even if the fields look the same. Two pointers to structs compare addresses and not contents. Use `*pa == *pb` to compare the values they point to.

---

## 3. Structs as Map Keys

Any comparable struct can be a map key.

```go
booked := map[Slot]string{
	{"Mon", 10}: "Asif",
}
fmt.Println(booked[Slot{"Mon", 10}])
```

This replaces string keys built by gluing fields together. It is cleaner and avoids bugs where two different records produce the same joined text.

---

## 4. Structs with Slice Fields

Once a struct has a slice or map field the operator stops working. The compiler refuses the comparison instead of guessing what equal should mean.

![If every field is comparable use == and map keys while a struct with a slice or map field needs an Equal helper or the DeepEqual function](../images/go-comparing-structs/choose.png)

*Choosing how to compare a struct*

- Write a small function that compares plain fields with `==` and slice fields with `slices.Equal`.
- `reflect.DeepEqual` compares any two values deeply but it is slower and treats a nil slice and an empty slice as different.
- Test helpers often use DeepEqual while production code prefers an explicit function.

---

## 5. Full Demo Program

This program checks delivery slots and orders for a jaggery shop. It needs Go 1.21 or newer for the slices package.

```go
package main

import (
	"fmt"
	"reflect"
	"slices"
)

type Slot struct {
	Day  string
	Hour int
}

type Order struct {
	ID    int
	Slot  Slot
	Items []string
}

func sameOrder(a, b Order) bool {
	return a.ID == b.ID && a.Slot == b.Slot && slices.Equal(a.Items, b.Items)
}

func main() {
	a := Slot{"Mon", 10}
	b := Slot{"Mon", 10}
	c := Slot{"Tue", 10}
	fmt.Println("a == b:", a == b, "a == c:", a == c)

	booked := map[Slot]string{a: "Asif"}
	fmt.Println("slot taken by:", booked[Slot{"Mon", 10}])

	pa, pb := &a, &b
	fmt.Println("pointers equal:", pa == pb, "values equal:", *pa == *pb)

	o1 := Order{1, a, []string{"sugar", "jaggery"}}
	o2 := Order{1, b, []string{"sugar", "jaggery"}}
	fmt.Println("sameOrder:", sameOrder(o1, o2))
	fmt.Println("DeepEqual:", reflect.DeepEqual(o1, o2))

	o2.Items[1] = "molasses"
	fmt.Println("after change:", sameOrder(o1, o2))
}
```

Save it as slots.go and run `go run slots.go` to see this output.

```plaintext
a == b: true a == c: false
slot taken by: Asif
pointers equal: false values equal: true
sameOrder: true
DeepEqual: true
after change: false
```

1. Two Monday 10 slots are equal and a Tuesday slot is not.
2. A Slot works as a map key so the booking lookup finds Asif.
3. Two pointers to equal values are different addresses but the values compare equal.
4. `sameOrder` and DeepEqual both report the two orders as the same.
5. Changing one item makes `sameOrder` report `false`.

Try these changes yourself.

- Write `o1 == o2` and read the compile error about the slice field.
- Set one order's Items to nil and the other to an empty slice and compare with DeepEqual.
- Add a Price float64 field to Slot and check it still works as a key.

---

## 6. Common Mistakes

Equality bugs hide in pointer and slice fields.

- Comparing two struct pointers and expecting their contents to be compared.
- Adding a slice field to a struct used as a map key and breaking the build.
- Relying on DeepEqual in hot code paths.
- Forgetting that DeepEqual treats nil and empty slices as different.

> **Golden Rule**
> 
> Keep key structs small and fully comparable. Write an explicit Equal function when a struct must hold slices.

---

## 7. Interview Questions

These test precise knowledge of comparability.

| Question | Short answer |
|---|---|
| When can two structs be compared with ==? | When they share a type and every field is comparable |
| Can a struct with a slice field be a map key? | No. It is not comparable |
| What does == on two struct pointers check? | Whether they hold the same address |
| How do you compare records with slice fields? | Write an Equal helper or call reflect.DeepEqual |
| Does field order matter for equality? | Fields are compared in order but all must match |

---

## 8. Quick Revision

Five comparison rules.

- == on structs compares every field in order.
- All fields must be comparable or the code does not compile.
- Comparable structs make clean map keys.
- Pointer comparison checks addresses and not contents.
- Use slices.Equal in a custom function or reflect.DeepEqual for slice fields.

This completes Module 10. The next lesson **Pointers Basics** starts Module 11 with addresses and the values they point to.

