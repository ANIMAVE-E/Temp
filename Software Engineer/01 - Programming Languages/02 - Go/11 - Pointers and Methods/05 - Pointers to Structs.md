# Pointers to Structs

*Go › Pointers and Methods*

Source: https://algorithmxlr8.io/languages/go/module-11-pointers-and-methods/go-pointers-to-structs

Most pointers in real Go code point to structs. You pass a pointer so a function can update a record or so a large struct is not copied on every call. Go makes this easy because you use the same dot syntax through a pointer as on a value.

![NewLoom returns the address of a Loom and finish adds three sarees through that pointer so a.Sarees reads the same single Loom value](../images/go-pointers-to-structs/overview.png)

*One struct reached through a pointer*

This lesson shows how to create struct pointers and use their fields. You will learn the constructor pattern and the range loop trap with slices of structs. You will also see that a method with a pointer receiver can safely handle a nil pointer.

---

## 1. Why Point to Structs

Records change over time and big records are costly to copy.

### 1.1 A story from Sambalpur

> 💡 **Step by Step**
> 
> - Bikash runs a cooperative of Sambalpuri saree weavers with one record per loom.
> - His monthly report looped over a slice of looms and added finished sarees.
> - Every total stayed the same because the loop changed copies of each loom.
> - Smita switched to a slice of pointers and the totals updated correctly.

### 1.2 A token for a locker

> 💡 **Think of It Like This**
> 
> At the weavers hall each loom has a locker for its finished sarees. Every weaver carries a token with the locker number. Anyone holding the token can open the locker and add sarees. Two tokens with the same number open the same locker.
> 
> **The locker is the struct. The token is a pointer to it. Opening the locker with the token is using a field through the pointer. A token with no number is a nil pointer.**

---

## 2. Fields Through a Pointer

Go dereferences struct pointers for you when you use a dot.

```go
a := &Loom{Weaver: "Bikash"}
a.Sarees += 3
fmt.Println((*a).Sarees)
```

`a.Sarees` and `(*a).Sarees` mean the same thing. Go has no arrow operator like C. The short form is what everyone writes.

| Expression | Meaning |
|---|---|
| `&Loom{...}` | Create a Loom and get its address |
| `p.Field` | Read or write a field through the pointer |
| `*p` | Copy of the whole struct |
| `p == q` | True when both point to the same struct |

---

## 3. Constructors and Functions

Go code often wraps creation in a function named New followed by the type.

```go
func NewLoom(weaver string) *Loom {
	return &Loom{Weaver: weaver}
}
```

Returning a pointer is safe because escape analysis places the struct on the heap. Functions that change a record take a pointer parameter such as `func finish(l *Loom, n int)`. Functions that only read a small struct can take a value. Large structs are usually passed by pointer even for reading because a pointer is only eight bytes on a 64 bit machine.

---

## 4. The Range Loop Trap

Ranging over a slice of struct values gives you copies. This trap catches even experienced Go developers when they are in a hurry.

![A range loop over Loom values gives copies so changes are lost while a loop over Loom pointers changes each Loom](../images/go-pointers-to-structs/range.png)

*Values in range are copies but pointers reach the originals*

- `for _, l := range values` copies each struct into l so changes vanish.
- `for i := range values` with `values[i].Sarees++` changes the real element.
- A `[]*Loom` slice gives pointers in the loop so changes stick.
- A method with a pointer receiver can check `l == nil` and still return something useful.

---

## 5. Full Demo Program

This program tracks sarees for a weavers cooperative. It runs on Go 1.22 or newer.

```go
package main

import "fmt"

type Loom struct {
	Weaver string
	Sarees int
}

func NewLoom(weaver string) *Loom {
	return &Loom{Weaver: weaver}
}

func finish(l *Loom, n int) {
	l.Sarees += n
}

func (l *Loom) Label() string {
	if l == nil {
		return "no loom"
	}
	return fmt.Sprintf("%s:%d", l.Weaver, l.Sarees)
}

func main() {
	a := NewLoom("Bikash")
	finish(a, 3)
	fmt.Println("after finish:", a.Label(), (*a).Sarees)

	values := []Loom{{"Smita", 1}, {"Pradeep", 2}}
	for _, l := range values {
		l.Sarees += 10
	}
	fmt.Println("range copy:", values[0].Sarees, values[1].Sarees)

	for i := range values {
		values[i].Sarees += 10
	}
	fmt.Println("by index:", values[0].Sarees, values[1].Sarees)

	ptrs := []*Loom{NewLoom("Smita"), NewLoom("Pradeep")}
	for _, l := range ptrs {
		l.Sarees += 5
	}
	fmt.Println("slice of pointers:", ptrs[0].Label(), ptrs[1].Label())

	b := a
	b.Sarees = 0
	fmt.Println("shared:", a.Label(), a == b)

	var missing *Loom
	fmt.Println("nil receiver:", missing.Label())
}
```

Save it as looms.go and run `go run looms.go` to see this output.

```plaintext
after finish: Bikash:3 3
range copy: 1 2
by index: 11 12
slice of pointers: Smita:5 Pradeep:5
shared: Bikash:0 true
nil receiver: no loom
```

1. `NewLoom` returns a pointer and `finish` adds 3 through it.
2. The value range loop changes copies so the counts stay 1 and 2.
3. The index loop changes the real elements to 11 and 12.
4. The pointer slice loop changes both looms to 5.
5. Copying a pointer shares the struct and a nil receiver returns no loom.

Try these changes yourself.

- Remove the nil check in Label and call it on `missing`.
- Change `finish` to take a Loom value and see the count stay 0.
- Append a new loom to `ptrs` with `NewLoom` and print all labels.

---

## 6. Common Mistakes

Struct pointer bugs are common in loops and constructors.

- Changing the range variable of a value slice and expecting the slice to change.
- Returning a struct value from a constructor when callers need to share it.
- Forgetting that two pointers to one struct see each other's changes.
- Using fields through a pointer that might be nil without a check.

> **Golden Rule**
> 
> Use a pointer when a struct must be shared or changed. In loops change elements through the index or through a slice of pointers.

---

## 7. Interview Questions

These questions test practical pointer use.

| Question | Short answer |
|---|---|
| Does Go have an arrow operator? | No. The dot works through pointers |
| Why does a range loop over structs not change them? | The loop variable is a copy |
| What does a NewT function usually return? | A pointer to a new T |
| Can a pointer method be called on a nil pointer? | Yes and it can check for nil itself |
| When are two struct pointers equal? | When they point to the same struct |

---

## 8. Quick Revision

Five facts about struct pointers.

- &T{...} creates a struct and returns its address.
- p.Field works directly through a pointer.
- Constructors named NewT usually return *T.
- Range over values gives copies so use the index or pointers.
- Pointer receivers can guard against nil.

This completes Module 11. The next lesson **Defining Interfaces** starts Module 12 with Go's way of describing behaviour.

