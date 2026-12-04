# Generic Types

*Go › Generics*

Source: https://algorithmxlr8.io/languages/go/module-15-generics/go-generic-types

Generic functions are useful but many reusable ideas are data structures. A queue or a stack or a pair of values works the same way whatever it holds. Go lets you put type parameters on a type declaration so you write the structure once and use it for trucks and numbers and names alike.

![One generic Queue definition becomes a queue of trucks and a queue of ints and a queue of strings and each is its own concrete type](../images/go-generic-types/overview.png)

*One generic type gives many concrete types*

This lesson shows how to declare a generic struct and write methods on it. You will learn how to instantiate it and how the type name appears at run time. You will also meet generic methods which arrived in Go 1.27. The demo builds a queue for sugarcane trucks at a mill gate.

---

## 1. The Problem

Without generic types every container is copied per element type or loses type safety.

### 1.1 A story from Baramati

> 💡 **Step by Step**
> 
> - Sachin manages the weighbridge at a cooperative sugar mill near Baramati.
> - Trucks queue at the gate and the software also queues token numbers and driver names.
> - His developer Madhuri first stored everything in a queue of `interface{}` and cast values on the way out.
> - One wrong cast crashed the gate screen during the busiest week of the crushing season.
> - Madhuri rewrote it as `Queue[T]` so a truck queue can only ever hold trucks and every mistake is caught at compile time.

> 💡 **Think of It Like This**
> 
> Think of a rack of labelled bins in the mill store. Every bin has the same shape and the same lid. One bin is labelled bolts and another is labelled bearings. A worker never drops a bearing in the bolts bin because the label tells him.
> 
> **The bin design is the generic type. Each label is a type argument. A labelled bin is an instantiated type like Queue of truck. The worker reading the label is the compiler checking every Push.**

---

## 2. Declaring a Generic Type

Type parameters go in square brackets right after the type name.

```go
type Queue[T any] struct {
	items []T
}

type Pair[A, B any] struct {
	First  A
	Second B
}
```

| Piece | Meaning |
|---|---|
| Queue[T any] | A generic struct with one type parameter |
| Pair[A, B any] | Two type parameters |
| Queue[truck] | An instantiated type you can use for variables |
| var gate Queue[truck] | A ready to use zero value |
| Queue[int]{} | A composite literal of the instantiated type |

Unlike generic functions the type argument of a generic type is never inferred from a declaration. You always write `Queue[int]` when you name the type.

---

## 3. Methods on Generic Types

The receiver repeats the type parameter names so the method body can use them.

```go
func (q *Queue[T]) Push(v T) {
	q.items = append(q.items, v)
}
```

1. The receiver is written `*Queue[T]` and not just `*Queue`.
2. T inside the method means the same T the value was created with.
3. The method is checked once against the constraint and then works for every instantiation.

### 3.1 Generic methods in Go 1.27

Since Go 1.27 a method may also declare its own extra type parameters. `Map[U any]` on `Queue[T]` turns a queue of T into a slice of U. The module go.mod must say go 1.27 or newer or the compiler reports that generic methods need that version. Interface methods still cannot declare type parameters.

---

## 4. How the Queue Works

The queue is a thin wrapper around a slice of T.

![Push appends a truck at the end of the items slice and Pop takes the truck at index 0 and sends it to the weighbridge](../images/go-generic-types/queue.png)

*Push adds at the back and Pop removes from the front*

1. Push appends to the end so trucks keep their arrival order.
2. Pop reads index 0 and reslices to drop it.
3. On an empty queue Pop returns the zero value of T with ok set to false as well.

---

## 5. Full Demo Program

The program uses a generic method so it needs Go 1.27 or newer. Remove `Map` and the rest runs on Go 1.18 or newer.

```go
package main

import "fmt"

type Queue[T any] struct {
	items []T
}

func (q *Queue[T]) Push(v T) {
	q.items = append(q.items, v)
}

func (q *Queue[T]) Pop() (T, bool) {
	var zero T
	if len(q.items) == 0 {
		return zero, false
	}
	v := q.items[0]
	q.items = q.items[1:]
	return v, true
}

func (q *Queue[T]) Len() int {
	return len(q.items)
}

func (q *Queue[T]) Map[U any](f func(T) U) []U {
	out := make([]U, 0, len(q.items))
	for _, v := range q.items {
		out = append(out, f(v))
	}
	return out
}

type Pair[A, B any] struct {
	First  A
	Second B
}

type truck struct {
	number string
	tonnes int
}

func main() {
	var gate Queue[truck]
	gate.Push(truck{"MH42 1180", 12})
	gate.Push(truck{"MH42 7731", 9})
	gate.Push(truck{"MH12 4402", 14})
	fmt.Println("waiting:", gate.Len())
	loads := gate.Map(func(t truck) int { return t.tonnes })
	fmt.Println("loads:", loads)

	first, _ := gate.Pop()
	fmt.Println("weigh first:", first.number, first.tonnes)

	tokens := Queue[int]{}
	tokens.Push(101)
	tokens.Push(102)
	t, ok := tokens.Pop()
	fmt.Println("token:", t, ok, "left:", tokens.Len())

	var empty Queue[string]
	s, ok := empty.Pop()
	fmt.Printf("empty pop: %q %v\n", s, ok)

	slip := Pair[string, int]{"MH42 7731", 9}
	fmt.Printf("slip: %+v\n", slip)
	fmt.Printf("type: %T\n", slip)
}
```

Save it as mill.go and run `go run mill.go` to see the output below.

```plaintext
waiting: 3
loads: [12 9 14]
weigh first: MH42 1180 12
token: 101 true left: 1
empty pop: "" false
slip: {First:MH42 7731 Second:9}
type: main.Pair[string,int]
```

1. `gate` is a `Queue[truck]` declared with its zero value and three trucks are pushed.
2. The generic method `Map` infers U as int and returns the three loads in order.
3. Pop returns the first truck that arrived which is MH42 1180 with 12 tonnes.
4. A second instantiation `Queue[int]` holds token numbers with the same code.
5. Popping an empty string queue gives empty text with ok set to false as well.
6. `%T` shows the instantiated name `main.Pair[string,int]`.

Try these changes yourself.

- Add a `Peek` method that returns the front item without removing it.
- Write `Stack[T any]` with Push and Pop that work from the end.
- Try to push a string into `gate` and read the compile error.

---

## 6. Common Mistakes

These show up in the first week of using generic types.

- Writing the receiver as `*Queue` without the type parameter list.
- Expecting `var q Queue` to work without a type argument.
- Using a generic method in a module whose go.mod says a version older than 1.27.
- Making a type generic when it is only ever used with one element type.

> **Golden Rule**
> 
> Make a type generic when its logic does not depend on what it holds. Containers like queues and caches and pairs are the classic fit.

---

## 7. Interview Questions

Expect these after the basic generics questions.

| Question | Short answer |
|---|---|
| How do you declare a generic struct? | Add a bracketed type parameter list to the type declaration |
| How is the receiver written for a method? | With the type parameters such as *Queue[T] |
| Is the type argument of a generic type inferred? | No. You write it when naming the type |
| Can methods declare their own type parameters? | Yes since Go 1.27 on concrete types but not in interfaces |
| What does %T print for Pair of string and int? | main.Pair[string,int] |

---

## 8. Quick Revision

Five points to remember.

- Generic types take type parameters right after the type name.
- Each instantiation such as Queue of int is its own concrete type.
- Method receivers repeat the type parameters.
- Go 1.27 added generic methods with their own type parameters.
- Containers are the best use of generic types.

The next lesson **The comparable and any Constraints** explains the two built in constraints and when each one fits.

