# Writing Middleware

*Go › Web and Networking*

Source: https://algorithmxlr8.io/languages/go/module-23-web-and-networking/go-writing-middleware

Middleware is code that runs before and after every handler. Logging and authentication and panic recovery and request IDs all belong here. In Go a middleware is just a function that takes an `http.Handler` and returns a new one that wraps it. No framework is needed.

![A request passes through logging then recoverer then requireKey which either sends it to the ServeMux and handler or answers 401 and skips the handler](../images/go-writing-middleware/overview.png)

*A request passes through three middleware layers*

This lesson shows the standard middleware shape and how to chain several of them. You will learn why the order matters and how to capture the status code a handler writes. A full program runs a stock API through logging and recovery and an API key check.

---

## 1. Copy Paste in Every Handler

Without middleware every handler repeats the same checks. Sooner or later one handler forgets.

### 1.1 A story from Sagar

> 💡 **Step by Step**
> 
> - Pranav runs a beedi leaf trading firm in Sagar that shares stock levels with ten partner shops.
> - His developer Ishani wrote an API key check at the top of each of the eight handlers.
> - A new report handler was added in a hurry and nobody copied the check into it.
> - For two weeks anyone with the URL could read the stock report.
> - Ishani moved the check into one middleware that wraps the whole mux so no handler can skip it now.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of the security at a railway station. You pass the ticket gate and then the bag scanner before reaching the platform. On the way out you pass them again in reverse order.
> 
> **Each checkpoint is a middleware. The platform is your handler. Walking in is code before `next.ServeHTTP`. Walking out is code after it. A guard can stop you at the gate and you never reach the platform.**

---

## 2. The Middleware Shape

Every middleware has the same signature.

```go
func logging(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		next.ServeHTTP(w, r)
	})
}
```

![A middleware takes next and returns a wrapped handler that runs code before calling next.ServeHTTP and code after it returns](../images/go-writing-middleware/shape.png)

*The shape every middleware follows*

- Code before `next.ServeHTTP` runs on the way in.
- Code after it runs on the way out once the handler returns.
- Not calling next at all stops the request. That is how auth rejects a caller.
- Extra settings come from an outer function that returns the middleware.

---

## 3. Chaining and Order

Wrapping one handler in another builds layers like an onion. The first middleware in the list is the outermost layer.

![The handler sits inside requireKey inside recoverer inside logging and the request passes through every layer in and out](../images/go-writing-middleware/onion.png)

*Middleware wraps the handler in layers*

| Order choice | Reason |
|---|---|
| Logging outermost | It sees every request including rejected ones |
| Recovery near the outside | It catches panics from everything inside it |
| Auth before the handler | Rejected calls never reach business code |

A small `chain` helper loops over the list backwards so that the list reads in the order requests flow.

---

## 4. Capturing the Status Code

A logging middleware wants to know which status the handler sent. The ResponseWriter does not expose it. The fix is a small wrapper type that embeds the writer and records the code when `WriteHeader` is called. Start it at 200 because a handler that only writes a body never calls WriteHeader.

---

## 5. Full Example

The program wraps a mux with three middleware and sends three requests through `httptest`. No port is opened. It needs Go 1.22 or newer.

```go
package main

import (
	"fmt"
	"net/http"
	"net/http/httptest"
)

type statusRecorder struct {
	http.ResponseWriter
	status int
}

func (s *statusRecorder) WriteHeader(code int) {
	s.status = code
	s.ResponseWriter.WriteHeader(code)
}

func logging(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		fmt.Println("  log: start", r.Method, r.URL.Path)
		rec := &statusRecorder{ResponseWriter: w, status: http.StatusOK}
		next.ServeHTTP(rec, r)
		fmt.Println("  log: end with", rec.status)
	})
}

func recoverer(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		defer func() {
			if v := recover(); v != nil {
				fmt.Println("  recover: caught", v)
				http.Error(w, "internal error", http.StatusInternalServerError)
			}
		}()
		next.ServeHTTP(w, r)
	})
}

func requireKey(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Header.Get("X-Shop-Key") != "sagar-7" {
			fmt.Println("  auth: rejected")
			http.Error(w, "unauthorized", http.StatusUnauthorized)
			return
		}
		fmt.Println("  auth: ok")
		next.ServeHTTP(w, r)
	})
}

func chain(h http.Handler, mws ...func(http.Handler) http.Handler) http.Handler {
	for i := len(mws) - 1; i >= 0; i-- {
		h = mws[i](h)
	}
	return h
}

func main() {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /stock", func(w http.ResponseWriter, r *http.Request) {
		fmt.Println("  handler: stock")
		fmt.Fprintln(w, "beedi leaves 400 bundles")
	})
	mux.HandleFunc("GET /crash", func(w http.ResponseWriter, r *http.Request) {
		panic("nil price map")
	})
	app := chain(mux, logging, recoverer, requireKey)

	try := func(path, key string) {
		fmt.Println("request", path)
		req := httptest.NewRequest("GET", path, nil)
		if key != "" {
			req.Header.Set("X-Shop-Key", key)
		}
		rec := httptest.NewRecorder()
		app.ServeHTTP(rec, req)
		fmt.Printf("  client got %d %s", rec.Code, rec.Body.String())
	}
	try("/stock", "sagar-7")
	try("/stock", "")
	try("/crash", "sagar-7")
}
```

Save it as chain.go and run `go run chain.go` to see this output.

```plaintext
request /stock
  log: start GET /stock
  auth: ok
  handler: stock
  log: end with 200
  client got 200 beedi leaves 400 bundles
request /stock
  log: start GET /stock
  auth: rejected
  log: end with 401
  client got 401 unauthorized
request /crash
  log: start GET /crash
  auth: ok
  recover: caught nil price map
  log: end with 500
  client got 500 internal error
```

1. The first request passes every layer and the log ends with 200.
2. The second has no key so auth replies 401 and the handler never runs.
3. Logging still records the 401 because it is the outermost layer.
4. The crash handler panics and the recoverer turns it into a 500.
5. The status wrapper lets logging print the real code each time.

Try these changes yourself.

- Swap logging and requireKey in the chain and see rejected requests vanish from the log.
- Add a middleware that sets a request ID header on every response.
- Move recoverer inside requireKey and think about which panics it would miss.

---

## 6. Common Mistakes

Middleware bugs usually come from order or from forgetting next.

- Forgetting to call `next.ServeHTTP` so every request hangs with an empty reply.
- Writing a response and then calling next so the handler writes a second response.
- Putting recovery inside auth so a panic in auth crashes the connection.
- Doing slow work like database calls in middleware that runs on every request.

> **Golden Rule**
> 
> Every middleware either calls next exactly once or writes a full response and returns. Never both.

---

## 7. Interview Questions

Middleware questions show up in most Go web interviews.

| Question | Short answer |
|---|---|
| What is the signature of Go middleware? | A func that takes an http.Handler and returns one |
| How does middleware stop a request? | It writes a response and does not call next |
| Which layer should log? | The outermost so it sees every request |
| How do you read the status a handler wrote? | Wrap ResponseWriter and record WriteHeader |
| Where should panic recovery go? | Near the outside so it covers the inner layers |

---

## 8. Quick Revision

Five lines to remember.

- Middleware wraps a handler and returns a new handler.
- Code before next runs on the way in and code after runs on the way out.
- The first middleware in a chain is the outermost layer.
- Skip next to reject a request.
- Wrap the ResponseWriter to capture the status code.

The next lesson **Building a REST API** puts handlers and routing and middleware together into a small service.

