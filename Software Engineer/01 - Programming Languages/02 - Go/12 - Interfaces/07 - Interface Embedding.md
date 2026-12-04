# Interface Embedding

*Go › Interfaces*

Source: https://algorithmxlr8.io/languages/go/module-12-interfaces/go-interface-embedding

Go builds bigger interfaces by listing smaller ones inside them. This is interface embedding. The new interface has every method of the embedded ones. It lets you keep each interface tiny and still name the full set of behaviour a function needs.

![Reader and Writer are embedded in Store which *MemStore satisfies with both methods and the same value also fits Reader alone](../images/go-interface-embedding/overview.png)

*Small interfaces combine into larger ones*

This lesson shows how to embed interfaces in interfaces the way the standard library does. You will also embed an interface inside a struct to wrap an existing value and change one method. The demo tracks bicycle stock in a Sonipat warehouse.

---

## 1. Why Embed Interfaces

Functions often need different slices of the same behaviour.

### 1.1 A story from Sonipat

> 💡 **Step by Step**
> 
> - Deepak runs a bicycle parts warehouse in Sonipat with a stock service.
> - His report function only read stock but took a big interface with six methods.
> - Tests needed fake stores with all six methods even for a simple report.
> - Ritu split the big one into Reader and Writer and built Store by embedding both.

### 1.2 A combined licence

> 💡 **Think of It Like This**
> 
> A driving licence can list several classes such as two wheeler and light motor vehicle. Each class is a separate permission. A combined licence simply lists the classes it includes. A parking attendant who only checks two wheelers looks at one class and ignores the rest.
> 
> **Each licence class is a small interface type. The combined licence is the embedding interface type. The attendant is a function that asks only for the small interface it needs and nothing more.**

---

## 2. Embedding in an Interface

List the interface names inside the new one.

```go
type Store interface {
	Reader
	Writer
}
```

Store now requires Read and Write. A type satisfies Store only if it has both. You never repeat the method signatures so a change to Reader flows into Store automatically. The same value still satisfies Reader and Writer on their own so you can pass it to narrower functions.

| Standard library interface | Embeds |
|---|---|
| `io.ReadWriter` | Reader and Writer |
| `io.ReadCloser` | Reader and Closer |
| `io.ReadWriteCloser` | Reader and Writer and Closer |
| `io.ReadSeeker` | Reader and Seeker |

Since Go 1.14 two embedded interfaces may share a method as long as the signatures are identical. You may also mix embedded names with extra methods in one interface type. A file handle in the os package satisfies all of these at once because it has every method they list.

---

## 3. Embedding an Interface in a Struct

A struct can embed an interface field too.

![LoggedStore embeds a Store so its own Write logs then forwards while Read is promoted from the inner store and a nil inner store panics on forwarded calls](../images/go-interface-embedding/wrap.png)

*A struct wrapper overrides one method and forwards the rest*

- The struct gets every method of the interface through promotion.
- Declaring a method with the same name on the struct overrides the promoted one.
- Inside the override call `l.Store.Write` to reach the wrapped value.
- If the embedded field is left nil any forwarded call panics.

This pattern is common for logging and metrics and caching wrappers. You change one method and get the rest for free. It also helps in tests where a fake only needs to override the single method under test.

---

## 4. Full Demo Program

This program manages bicycle stock. It runs on Go 1.22 or newer.

```go
package main

import "fmt"

type Reader interface {
	Read(id string) (int, bool)
}

type Writer interface {
	Write(id string, qty int)
}

type Store interface {
	Reader
	Writer
}

type MemStore struct {
	stock map[string]int
}

func (m *MemStore) Read(id string) (int, bool) {
	q, ok := m.stock[id]
	return q, ok
}

func (m *MemStore) Write(id string, qty int) {
	m.stock[id] = qty
}

type LoggedStore struct {
	Store
	Writes int
}

func (l *LoggedStore) Write(id string, qty int) {
	l.Writes++
	fmt.Printf("log: write %s=%d\n", id, qty)
	l.Store.Write(id, qty)
}

func restock(s Store, id string, add int) {
	q, _ := s.Read(id)
	s.Write(id, q+add)
}

func report(r Reader, id string) {
	q, ok := r.Read(id)
	fmt.Println("report:", id, q, ok)
}

func main() {
	base := &MemStore{stock: map[string]int{"CITY-26": 12}}
	restock(base, "CITY-26", 8)
	report(base, "CITY-26")

	logged := &LoggedStore{Store: base}
	restock(logged, "KIDS-16", 5)
	report(logged, "KIDS-16")
	fmt.Println("writes logged:", logged.Writes)

	var broken LoggedStore
	defer func() {
		fmt.Println("recovered:", recover())
	}()
	report(&broken, "X")
}
```

Save it as cycles.go and run `go run cycles.go` to see this output.

```plaintext
report: CITY-26 20 true
log: write KIDS-16=5
report: KIDS-16 5 true
writes logged: 1
recovered: runtime error: invalid memory address or nil pointer dereference
```

1. `restock` takes a Store and `report` takes only a Reader.
2. MemStore satisfies both because it has Read and Write.
3. LoggedStore overrides Write to log and count and then forwards to the inner store.
4. Read on LoggedStore is promoted from the embedded Store with no extra code.
5. A LoggedStore with a nil inner Store panics as soon as Read is forwarded.

Try these changes yourself.

- Add a Closer interface with Close and embed it in Store.
- Override Read in LoggedStore to count reads as well.
- Pass a LoggedStore to `report` and confirm it fits Reader.

---

## 5. Common Mistakes

These show up when interfaces grow over time.

- Adding methods to one big interface instead of composing small ones.
- Asking for Store in a function that only reads.
- Leaving the embedded interface field nil in a wrapper struct.
- Forgetting that an override must call the inner value to keep the old behaviour.

> **Golden Rule**
> 
> Write small interfaces and combine them by embedding. Ask each function for the smallest interface it needs.

---

## 6. Interview Questions

Embedding questions test design sense.

| Question | Short answer |
|---|---|
| What does embedding Reader in Store do? | Adds all Reader methods to Store |
| Name an embedded interface from io | io.ReadWriter |
| Can two embedded interfaces share a method? | Yes since Go 1.14 if signatures match |
| Why embed an interface in a struct? | To wrap a value and override some methods |
| What if the embedded field is nil? | Forwarded calls panic |

---

## 7. Quick Revision

Five embedding facts.

- An interface can list other interfaces to include their methods.
- The result needs every method from every embedded interface type.
- io.ReadWriter and io.ReadCloser are built this way.
- A struct can embed an interface to wrap and override.
- Ask for the smallest interface a function really uses.

This completes Module 12. The next lesson **The error Type** starts Module 13 with the interface Go uses for every error.

