# Embedded Structs

*Go › Structs*

Source: https://algorithmxlr8.io/languages/go/module-10-structs/go-embedded-structs

Go has no inheritance. Instead a struct can embed another struct by listing its type without a field name. The fields and methods of the inner struct are promoted so you can reach them directly on the outer struct. This is composition and it covers most of what inheritance is used for elsewhere.

![A Boat struct embeds Contact and Audit so Phone and CreatedBy are promoted to b.Phone and b.CreatedBy and the Card method also comes from Contact](../images/go-embedded-structs/overview.png)

*Embedding promotes inner fields and methods*

This lesson shows how to embed a struct and how promotion works. You will see what happens when two embedded structs share a field name. You will also learn why embedding is not the same as being a subclass.

---

## 1. Why Embed

Many types share the same small pieces of data.

### 1.1 A story from Rajahmundry

> 💡 **Step by Step**
> 
> - Ramesh runs tourist boats on the Godavari near Rajahmundry.
> - Boats and drivers and agents all needed a name and a phone number.
> - He copied those two fields into each type and every format change meant editing three places.
> - Sirisha moved them into a `Contact` struct and embedded it in each type.

### 1.2 A wallet inside a bag

> 💡 **Think of It Like This**
> 
> A college bag has its own pockets for books and a water bottle. You also drop your wallet inside it. When someone asks for your ID card you reach into the bag and pull it out without saying the word wallet.
> 
> **The bag is the outer struct. The wallet is the embedded struct. The ID card is a promoted field. If the bag also had its own ID pocket you would get that one first and need to say wallet to reach the other.**

---

## 2. How to Embed

List the type name alone inside the struct.

```go
type Boat struct {
	Contact
	Audit
	Seats int
	Name  string
}
```

The embedded field still exists and its name is the type name. So `b.Contact` gives the whole inner struct. In a literal you must name it as `Contact: Contact{...}`.

| Expression | Meaning |
|---|---|
| `b.Phone` | Promoted from Contact |
| `b.Contact.Phone` | The same field reached by its full path |
| `b.Card()` | Method promoted from Contact |
| `b.Name` | Boat's own field wins over embedded ones |
| `b.Audit.Name` | Full path needed for the hidden one |

---

## 3. How Go Finds a Field

Go searches by depth when you write a selector.

![A selector first checks the struct's own fields at depth 0 and then embedded structs at depth 1 where one match is promoted and two matches give an ambiguous selector error](../images/go-embedded-structs/lookup.png)

*The depth rule for promoted fields*

The outer struct's own fields are at depth 0. Fields of embedded structs are at depth 1. The shallowest match wins. If two embedded structs at the same depth both have a field with that name the selector is ambiguous and the code does not compile. In the demo Boat has its own `Name` so `b.Name` is fine even though Contact and Audit both have one.

---

## 4. Embedding Is Not Inheritance

Promotion is a shortcut for writing paths and nothing more.

- A Boat is not a Contact. A function that takes a `Contact` will not accept a `Boat`.
- Pass `b.Contact` when such a function needs the inner value.
- A promoted method still runs on the inner struct and only sees inner fields.
- You may embed a pointer such as `*Contact` when many structs should share one value.

Embedding becomes even more useful with interfaces. A type that embeds another gains its methods and can satisfy the same interfaces. Module 12 covers that in detail.

---

## 5. Full Demo Program

This program models a tourist boat. It runs on any recent Go version. It uses one small method which the methods lesson explains fully.

```go
package main

import "fmt"

type Contact struct {
	Name  string
	Phone string
}

func (c Contact) Card() string {
	return c.Name + " " + c.Phone
}

type Audit struct {
	CreatedBy string
	Name      string
}

type Boat struct {
	Contact
	Audit
	Seats int
	Name  string
}

func main() {
	b := Boat{
		Contact: Contact{Name: "Ramesh", Phone: "98480 11122"},
		Audit:   Audit{CreatedBy: "Sirisha", Name: "audit-7"},
		Seats:   40,
		Name:    "Godavari Queen",
	}

	fmt.Println("phone:", b.Phone)
	fmt.Println("created by:", b.CreatedBy)
	fmt.Println("card:", b.Card())

	fmt.Println("boat name:", b.Name)
	fmt.Println("owner name:", b.Contact.Name)
	fmt.Println("audit name:", b.Audit.Name)

	b.Phone = "98480 55566"
	fmt.Println("updated:", b.Contact.Phone)

	var c Contact = b.Contact
	fmt.Println("inner copy:", c.Card())
}
```

Save it as boats.go and run `go run boats.go` to see this output.

```plaintext
phone: 98480 11122
created by: Sirisha
card: Ramesh 98480 11122
boat name: Godavari Queen
owner name: Ramesh
audit name: audit-7
updated: 98480 55566
inner copy: Ramesh 98480 55566
```

1. `b.Phone` and `b.CreatedBy` are promoted from the two embedded structs.
2. `b.Card()` is a promoted method that builds text from Contact fields.
3. `b.Name` is Boat's own field so it hides both embedded names.
4. Full paths reach the owner name and the audit name.
5. Writing `b.Phone` updates the Contact inside the boat.

Try these changes yourself.

- Remove Boat's own Name field and read the ambiguous selector error.
- Write a function that takes a Contact and pass it `b` to see the type error.
- Change the embedded field to `*Contact` and share one contact between two boats.

---

## 6. Common Mistakes

Developers from Java or C++ often trip on these.

- Treating an embedded struct as a parent class and expecting polymorphism.
- Forgetting that the outer field hides the embedded one with the same name.
- Writing a literal without naming the embedded field.
- Embedding a pointer and forgetting to set it so promoted access panics on nil.

> **Golden Rule**
> 
> Embedding is composition with shortcuts. The outer type has an inner value and it is never a kind of that value.

---

## 7. Interview Questions

Embedding is a classic Go design question.

| Question | Short answer |
|---|---|
| Does Go support inheritance? | No. It uses embedding for composition |
| What is field promotion? | Inner fields reachable directly on the outer struct |
| What if two embedded types have the same field? | Using it unqualified is a compile error |
| Can a Boat be passed where a Contact is expected? | No. Pass b.Contact |
| What is the name of an embedded field? | The name of its type |

---

## 8. Quick Revision

Five rules about embedding.

- Embed by listing a type name with no field name.
- Fields and methods of the inner struct are promoted.
- The shallowest field wins and ties at one depth are errors.
- The full path through the type name always works.
- Embedding is composition and gives no subtype relation.

The next lesson **Struct Tags** attaches metadata to fields for JSON and other encoders.

