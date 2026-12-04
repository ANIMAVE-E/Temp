# Value versus Pointer Receivers

*Go › Pointers and Methods*

Source: https://algorithmxlr8.io/languages/go/module-11-pointers-and-methods/go-value-versus-pointer-receivers

Every method chooses its receiver type. A value receiver gets a copy of the value. A pointer receiver gets the address of the value and can change it. Picking the right one decides whether your methods actually update data.

![A value receiver works on a copy so shop stays 0 while a pointer receiver writes through to shop which becomes 1](../images/go-value-versus-pointer-receivers/overview.png)

*Copy versus address for a method receiver*

This lesson compares the two receiver kinds with a single example. You will see when Go takes the address for you and when it cannot. You will also learn the simple rules most Go teams follow to choose a receiver.

---

## 1. Why the Choice Matters

A method that should change data but does not is a silent bug.

### 1.1 A story from Saharanpur

> 💡 **Step by Step**
> 
> - Komal runs a wood carving workshop in Saharanpur and tracks orders in a struct.
> - Her `AddOrder` method ran without errors but the order count stayed at zero.
> - Tarun noticed that the method had a value receiver and was updating a copy.
> - He changed the receiver to `*Workshop` and every order was counted.

### 1.2 A photocopy versus the register

> 💡 **Think of It Like This**
> 
> A clerk is asked to add a new order to the workshop register. If you hand him a photocopy of the register he writes the order on the copy and the real register stays the same. If you tell him which shelf the register sits on he walks over and writes in the real book.
> 
> **The photocopy is a value receiver. The shelf location is a pointer receiver. Reading works with either. Writing only lasts when the clerk has the location.**

---

## 2. The Two Forms

Only the receiver line changes.

```go
func (w Workshop) Summary() string { ... }
func (w *Workshop) AddOrder(piece string) { ... }
```

| Point | Value receiver | Pointer receiver |
|---|---|---|
| What the method gets | A copy of the value | The address of the value |
| Can it change the caller | No | Yes |
| Cost for big structs | Copies every field | Copies one pointer |
| Safe on a nil receiver | Never called on nil | Called with nil unless you check |
| Typical use | Small read only types | Types that change or are large |

---

## 3. Go Takes the Address for You

You rarely write the ampersand yourself.

![Calling AddOrder on a variable or slice item is rewritten to take its address while a map value or literal is not addressable and fails to compile](../images/go-value-versus-pointer-receivers/address.png)

*When Go can and cannot take the address automatically*

When you call a pointer method on an addressable value such as a variable or a slice element Go rewrites `shop.AddOrder()` as `(&shop).AddOrder()`. The reverse also works. A pointer can call a value method and Go dereferences it for you.

Map values and temporary values are not addressable. So `m["main"].AddOrder(...)` on a `map[string]Workshop` does not compile. Store pointers in the map or copy the value out and put it back.

---

## 4. Rules of Thumb

Most Go teams follow a short checklist.

- If any method must change the receiver use a pointer receiver.
- If the struct is large a pointer avoids copying it on every call.
- If the type holds a sync.Mutex or similar it must use pointer receivers.
- Keep all methods of one type consistent. Do not mix kinds without a reason.
- Small immutable types like a Point or a Kg may use value receivers.

The receiver kind also decides which methods count when a type is stored in an interface value. Module 12 explains that rule in detail.

---

## 5. Full Demo Program

This program records orders at a wood carving workshop. It runs on any recent Go version.

```go
package main

import "fmt"

type Workshop struct {
	Name   string
	Orders int
	Pieces []string
}

func (w Workshop) Summary() string {
	return fmt.Sprintf("%s: %d orders, %d pieces", w.Name, w.Orders, len(w.Pieces))
}

func (w Workshop) AddOrderByValue() {
	w.Orders++
}

func (w *Workshop) AddOrder(piece string) {
	w.Orders++
	w.Pieces = append(w.Pieces, piece)
}

func main() {
	shop := Workshop{Name: "Komal Carvings"}

	shop.AddOrderByValue()
	fmt.Println("after value method:", shop.Summary())

	shop.AddOrder("sheesham chair")
	fmt.Println("after pointer method:", shop.Summary())

	p := &shop
	p.AddOrder("jewellery box")
	fmt.Println("through pointer:", p.Summary())

	shops := map[string]*Workshop{"main": &shop}
	shops["main"].AddOrder("wall panel")
	fmt.Println("from map of pointers:", shops["main"].Summary())

	list := []Workshop{{Name: "Tarun Works"}}
	list[0].AddOrder("photo frame")
	fmt.Println("slice element:", list[0].Summary())
}
```

Save it as carving.go and run `go run carving.go` to see this output.

```plaintext
after value method: Komal Carvings: 0 orders, 0 pieces
after pointer method: Komal Carvings: 1 orders, 1 pieces
through pointer: Komal Carvings: 2 orders, 2 pieces
from map of pointers: Komal Carvings: 3 orders, 3 pieces
slice element: Tarun Works: 1 orders, 1 pieces
```

1. `AddOrderByValue` changes a copy so the count stays at 0.
2. `AddOrder` has a pointer receiver so the count and pieces grow.
3. Calling through `p` works the same and Summary still works on a pointer.
4. A map of pointers lets you call the pointer method on a map value.
5. A slice element is addressable so the pointer method works on it directly.

Try these changes yourself.

- Change the map to `map[string]Workshop` and read the compile error.
- Call `Workshop{}.AddOrder("stool")` and see why a literal fails.
- Turn Summary into a pointer method and check every call still works.

---

## 6. Common Mistakes

Receiver bugs compile cleanly which makes them sneaky.

- Writing a setter with a value receiver and losing every change.
- Mixing value and pointer receivers on one type without thinking.
- Calling a pointer method on a map value and fighting the compiler.
- Copying a struct that holds a mutex through a value receiver.

> **Golden Rule**
> 
> If a method changes the receiver or the struct is large pick a pointer and keep that choice for every method of the type.

---

## 7. Interview Questions

Receiver choice is one of the most asked Go topics.

| Question | Short answer |
|---|---|
| When should you use a pointer receiver? | When the method changes the value or the type is large |
| Can you call a pointer method on a variable? | Yes. Go takes its address automatically |
| Why does m[k].PtrMethod() fail? | Map values are not addressable |
| Can a value receiver change the caller? | No. It works on a copy |
| Should a type mix receiver kinds? | Usually no. Keep them consistent |

---

## 8. Quick Revision

Five receiver rules.

- Value receivers get copies and pointer receivers get addresses.
- Only pointer receivers can change the caller's value.
- Go adds the ampersand for addressable values.
- Map values and literals are not addressable.
- Pick one receiver kind per type and stick with it.

The next lesson **new versus make** compares the two built in ways to allocate memory.

