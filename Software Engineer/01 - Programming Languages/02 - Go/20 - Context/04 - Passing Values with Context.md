# Passing Values with Context

*Go › Context*

Source: https://algorithmxlr8.io/languages/go/module-20-context/go-passing-values-with-context

A context can carry small pieces of data that belong to one request such as a request ID or the logged in user. You attach them with `context.WithValue` and read them with `ctx.Value(key)`. Because the context already flows through every call the value reaches deep functions without changing their signatures.

![Middleware sets a request ID with WithValue and the ctx flows through the handler to saveOrder which writes a log line with that ID](../images/go-passing-values-with-context/overview.png)

*A request ID travels with the context*

This lesson shows how to store and read values safely with an unexported key type and typed helper functions. You will see how lookup walks up the context chain and why a child value hides a parent one. You will also learn what does not belong in a context.

---

## 1. Data That Belongs to One Request

Some data describes the request itself rather than the work. Every layer may need it but none of them owns it.

### 1.1 A story from Mirzapur

> 💡 **Step by Step**
> 
> - Alok runs a carpet export business in Mirzapur that takes bulk orders from hotels.
> - His developer Nazia added a request ID to every log line so support could trace a single order.
> - At first she added an `id string` parameter to every function from the handler down to the database layer.
> - The change touched forty functions and every new function needed the same extra argument.
> - Nazia moved the ID into the request context and only the logging helper reads it now.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of the token slip stapled to a file in a government office. The file moves from desk to desk. Each clerk works on the papers inside but anyone can read the token number on top when they write in the register.
> 
> **The file is the context passed along. The token slip is the value stored with WithValue. Reading the number at any desk is `ctx.Value`. Clerks never need a separate note telling them the token.**

---

## 2. Storing and Reading a Value

`context.WithValue(parent, key, val)` returns a new child context. The parent is never changed.

| Step | Code | Note |
|---|---|---|
| Define a private key type | `type ctxKey int` | Unexported so no other package can make the same key |
| Store | `context.WithValue(ctx, requestIDKey, id)` | Returns a child context |
| Read | `ctx.Value(requestIDKey)` | Returns `any` or nil if missing |
| Convert | `v, ok := x.(string)` | Type assert with ok to avoid a panic |

### 2.1 Why the key needs its own type

Keys are compared with `==` including their type. If two packages both used the plain string "id" they would overwrite each other. A key of your own unexported type can never clash with a key from another package even if the underlying value is the same.

### 2.2 Wrap access in helpers

Export small functions like `WithRequestID` and `RequestID` and keep the key hidden inside the package. Callers get type safety and the package controls the default when the value is missing.

---

## 3. How Lookup Works

Each `WithValue` call adds one link to a chain. `Value` walks up that chain from the child toward the root.

![A chain from Background holds a request ID then a buyer then a retry request ID and a lookup on the retry context stops at the first match](../images/go-passing-values-with-context/chain.png)

*Lookup walks up the chain and stops at the first match*

1. The lookup checks the newest link first.
2. If the key matches it returns that value at once.
3. If not it asks the parent and so on up to the root.
4. The root returns nil when no link holds the key.

So a child can hide a parent value by storing the same key again. The parent still sees its own value. Lookup cost grows with chain length so keep the number of values small.

---

## 4. Full Example

A carpet order carries a request ID and a buyer name. A retry gets its own ID without touching the original. It runs on any recent Go version.

```go
package main

import (
	"context"
	"fmt"
)

type ctxKey int

const (
	requestIDKey ctxKey = iota
	buyerKey
)

func WithRequestID(ctx context.Context, id string) context.Context {
	return context.WithValue(ctx, requestIDKey, id)
}

func RequestID(ctx context.Context) string {
	id, ok := ctx.Value(requestIDKey).(string)
	if !ok {
		return "unknown"
	}
	return id
}

func WithBuyer(ctx context.Context, name string) context.Context {
	return context.WithValue(ctx, buyerKey, name)
}

func Buyer(ctx context.Context) (string, bool) {
	name, ok := ctx.Value(buyerKey).(string)
	return name, ok
}

func saveOrder(ctx context.Context, carpets int) {
	buyer, _ := Buyer(ctx)
	fmt.Printf("[%s] saved %d carpets for %s\n", RequestID(ctx), carpets, buyer)
}

func main() {
	base := context.Background()
	fmt.Println("no id yet:", RequestID(base))

	ctx := WithRequestID(base, "req-7781")
	ctx = WithBuyer(ctx, "Hotel Ganga View")
	saveOrder(ctx, 3)

	retry := WithRequestID(ctx, "req-7781-retry")
	saveOrder(retry, 3)
	fmt.Println("parent still has:", RequestID(ctx))

	_, ok := Buyer(base)
	fmt.Println("buyer on base context:", ok)

	fmt.Println("plain int key 0 finds it:", ctx.Value(0) != nil)
}
```

Save it as trace.go and run `go run trace.go` to get this output.

```plaintext
no id yet: unknown
[req-7781] saved 3 carpets for Hotel Ganga View
[req-7781-retry] saved 3 carpets for Hotel Ganga View
parent still has: req-7781
buyer on base context: false
plain int key 0 finds it: false
```

1. The base context has no ID so the helper returns `unknown`.
2. `saveOrder` reads both values without any extra parameters.
3. The retry context hides the old ID with a new one for its own calls.
4. The parent context still returns the original ID.
5. The plain int key 0 finds nothing because its type is `int` and not `ctxKey`.

Try these changes yourself.

- Add a third helper that stores a city and print it inside `saveOrder`.
- Change the key type to plain `string` and think about what a clash would look like.
- Read the buyer with a type assertion to `int` and see the ok value turn `false`.

---

## 5. What Belongs in Context Values

The Go docs say values are for request scoped data that crosses API boundaries. They are not a way to pass optional arguments.

![If a function can work without the value it may live in context like a request ID while required things like a database pool are parameters](../images/go-passing-values-with-context/belongs.png)

*What goes in a context and what does not*

A simple test helps. If a function cannot do its job without the value then it should be a real parameter. If the value only describes the request for logs or tracing then context is fine.

---

## 6. Common Mistakes

Context values are easy to overuse.

- Using a built in type like string as the key and clashing with another package.
- Type asserting without ok and panicking when the value is missing.
- Hiding required dependencies like a database pool inside the context.
- Storing large or changing data. Values should be small and read only.

> **Golden Rule**
> 
> Use an unexported key type and typed helper functions. Store only request scoped data that a function could live without.

---

## 7. Interview Questions

These test judgement more than syntax.

| Question | Short answer |
|---|---|
| Why not use a string as a context key? | Another package could use the same string and clash |
| What does Value return when the key is missing? | nil after walking up to the root |
| Does WithValue change the parent? | No. It returns a new child |
| Should a database handle go in context? | No. Pass required dependencies as parameters |
| How does a child override a value? | It stores the same key and lookup stops at the child first |

---

## 8. Quick Revision

Remember these points.

- WithValue adds a key and value and returns a child context.
- Give keys their own hidden type to avoid clashes.
- Read with a type assertion that checks ok.
- Lookup walks from child to root and the nearest match wins.
- Keep values small and limited to request scoped data.

This completes Module 20. The next lesson **Reading Files** starts Module 21 on file handling and I/O.

