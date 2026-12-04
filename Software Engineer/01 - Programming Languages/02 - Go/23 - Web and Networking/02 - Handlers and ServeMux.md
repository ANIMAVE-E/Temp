# Handlers and ServeMux

*Go › Web and Networking*

Source: https://algorithmxlr8.io/languages/go/module-23-web-and-networking/go-handlers-and-servemux

A handler is the code that answers one kind of request. A `ServeMux` is the router that looks at each request and picks the right handler. Since Go 1.22 the standard ServeMux understands HTTP methods and path variables so most services no longer need a third party router.

![A GET request for room 102 reaches ServeMux which checks method and path against the registered patterns and the best match getRoom sees id 102](../images/go-handlers-and-servemux/overview.png)

*ServeMux picks a handler by method and path*

This lesson shows the two ways to write a handler and the pattern syntax of the modern ServeMux. You will learn how path variables work and how the mux picks between two patterns that both match. You will also see the automatic 404 and 405 replies.

---

## 1. Routing Without a Framework

Before Go 1.22 the standard mux matched only paths. Teams added routers just to read an ID from the URL or to limit a route to POST.

### 1.1 A story from Rewa

> 💡 **Step by Step**
> 
> - Vivek runs a lodge near the waterfalls outside Rewa with twelve rooms and a small suite.
> - His developer Aditi built the booking API with a popular third party router.
> - A security update to that router broke two routes and took an afternoon to fix.
> - After moving to Go 1.22 she rewrote every route with the standard ServeMux in under an hour.
> - The service now has no routing dependency and method checks come for free.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of the reception desk at the lodge. A guest says what they want and the receptionist sends them to the right person. Room queries go to the front office and bookings go to the manager.
> 
> **The receptionist is the ServeMux. Each request type is a pattern like GET /rooms/{id}. The front office and the manager are handlers. A guest asking for something the lodge does not offer gets a polite not found.**

---

## 2. Two Ways to Write a Handler

Anything with a `ServeHTTP(w, r)` method is an `http.Handler`.

![A roomList struct with ServeHTTP and a getRoom function wrapped as HandlerFunc both satisfy http.Handler and are registered on the ServeMux](../images/go-handlers-and-servemux/handler.png)

*Structs and functions can both be handlers*

- A struct type with a ServeHTTP method can carry its own data such as a list or a database handle.
- A plain function with the same signature becomes a handler through `http.HandlerFunc`.
- `mux.Handle` takes a Handler and `mux.HandleFunc` takes a function.

---

## 3. Pattern Syntax

A pattern can have a method and a host and a path. Most services use method plus path.

| Pattern | Matches |
|---|---|
| `GET /rooms` | GET and HEAD on exactly /rooms |
| `GET /rooms/{id}` | One path segment read with `r.PathValue("id")` |
| `GET /files/{path...}` | The rest of the path including slashes |
| `/static/` | Every path under /static for any method |
| `GET /{$}` | Only the root path and nothing below it |

A GET pattern also answers HEAD requests. When a path matches but the method does not the mux replies 405 and sets an Allow header that lists the right methods.

---

## 4. When Two Patterns Match

The rule is simple. The most specific pattern wins.

![GET rooms suite matches both the id pattern and the suite pattern and the more specific suite pattern wins](../images/go-handlers-and-servemux/match.png)

*The more specific pattern wins*

A literal segment like suite is more specific than a wildcard like {id}. If two patterns are equally specific but overlap the mux panics at registration time so you find the conflict when the program starts and not in production.

---

## 5. Full Example

The program registers five routes and sends seven requests straight to the mux with `httptest.NewRecorder`. No network or port is used. It needs Go 1.22 or newer.

```go
package main

import (
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
)

type roomList struct {
	rooms []string
}

func (h roomList) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	fmt.Fprintln(w, "rooms:", strings.Join(h.rooms, ", "))
}

func getRoom(w http.ResponseWriter, r *http.Request) {
	fmt.Fprintln(w, "room", r.PathValue("id"), "is free")
}

func bookRoom(w http.ResponseWriter, r *http.Request) {
	w.WriteHeader(http.StatusCreated)
	fmt.Fprintln(w, "booked room", r.PathValue("id"))
}

func main() {
	mux := http.NewServeMux()
	mux.Handle("GET /rooms", roomList{rooms: []string{"101", "102", "201"}})
	mux.HandleFunc("GET /rooms/{id}", getRoom)
	mux.HandleFunc("POST /rooms/{id}/book", bookRoom)
	mux.HandleFunc("GET /rooms/suite", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintln(w, "the suite has a view of the waterfall")
	})
	mux.HandleFunc("GET /{$}", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintln(w, "welcome to the lodge")
	})

	requests := []struct{ method, path string }{
		{"GET", "/"},
		{"GET", "/rooms"},
		{"GET", "/rooms/102"},
		{"GET", "/rooms/suite"},
		{"POST", "/rooms/201/book"},
		{"DELETE", "/rooms/102"},
		{"GET", "/menu"},
	}
	for _, rq := range requests {
		rec := httptest.NewRecorder()
		mux.ServeHTTP(rec, httptest.NewRequest(rq.method, rq.path, nil))
		fmt.Printf("%s %s -> %d %s", rq.method, rq.path, rec.Code, rec.Body.String())
	}
}
```

Save it as rooms.go and run `go run rooms.go` for this output.

```plaintext
GET / -> 200 welcome to the lodge
GET /rooms -> 200 rooms: 101, 102, 201
GET /rooms/102 -> 200 room 102 is free
GET /rooms/suite -> 200 the suite has a view of the waterfall
POST /rooms/201/book -> 201 booked room 201
DELETE /rooms/102 -> 405 Method Not Allowed
GET /menu -> 404 404 page not found
```

1. `GET /{$}` answers only the root path.
2. The roomList struct handler prints its own stored list.
3. `r.PathValue("id")` reads 102 from the path.
4. The suite route beats the wildcard because it is more specific.
5. POST to the book route returns 201 from `WriteHeader`.
6. DELETE on a room path gets 405 and an unknown path gets 404.

Try these changes yourself.

- Print `rec.Header().Get("Allow")` for the DELETE request.
- Add `GET /files/{path...}` and request a nested path.
- Register `GET /rooms/{name}` as well and see the conflict panic at startup.

---

## 6. Common Mistakes

Routing bugs are easy to spot once you know the rules.

- Forgetting that a pattern ending in a slash matches everything below it.
- Using `"/"` as a catch all and serving the home page for every typo.
- Reading IDs by splitting `r.URL.Path` by hand instead of PathValue.
- Setting a Go version below 1.22 in go.mod so the new patterns are not enabled.

> **Golden Rule**
> 
> Put the method in every pattern and use `{$}` for the root. Let the mux send 404 and 405 for you.

---

## 7. Interview Questions

These come up whenever a Go web role is discussed.

| Question | Short answer |
|---|---|
| What makes a type an http.Handler? | A ServeHTTP method with the right signature |
| What does http.HandlerFunc do? | Turns a plain function into a Handler |
| How do you read {id} from a path? | r.PathValue with the name |
| Two patterns match. Which wins? | The most specific one |
| What does the mux send for a wrong method? | 405 with an Allow header |

---

## 8. Quick Revision

Five lines to keep.

- Handlers are structs or functions with the ServeHTTP shape.
- Patterns can include a method and wildcards like {id}.
- PathValue reads a wildcard and {$} pins an exact root.
- The most specific matching pattern wins.
- Wrong methods get 405 and unknown paths get 404.

The next lesson **Making HTTP Requests** switches sides and shows how a Go program calls other servers.

