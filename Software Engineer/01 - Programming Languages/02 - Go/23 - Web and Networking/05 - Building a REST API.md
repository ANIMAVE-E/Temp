# Building a REST API

*Go › Web and Networking*

Source: https://algorithmxlr8.io/languages/go/module-23-web-and-networking/go-building-a-rest-api

A REST API exposes resources at URLs and uses HTTP methods to act on them. GET reads and POST creates and DELETE removes. Go's standard library has everything needed to build one. You use the ServeMux for routes and `encoding/json` for bodies and a mutex to keep shared data safe.

![A client sends JSON to the ServeMux which routes by method and path to store methods that lock the lots map and a reply with a status and JSON goes back](../images/go-building-a-rest-api/overview.png)

*The parts of a small REST API in Go*

This lesson builds a complete small API for arecanut lots. You will design the routes and pick the right status code for each outcome. You will also write JSON helpers and validate input and keep the data safe across concurrent requests.

---

## 1. From Spreadsheet to API

Many small businesses share data through spreadsheets until the copies disagree.

### 1.1 A story from Shivamogga

> 💡 **Step by Step**
> 
> - Manjunath runs an arecanut trading firm in Shivamogga that buys lots of rashi and bette grade nuts from farmers.
> - Each of his three buyers kept a separate spreadsheet of lots and totals never matched at the end of a week.
> - His developer Shwetha built a small Go API so every buyer's phone app reads and writes the same list.
> - She made sure a bad entry got a clear error instead of a silent zero.
> - The weekly totals now match because there is only one source of truth.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of the token counter at a vegetable mandi. Farmers bring a lot and the clerk writes it in the register and hands back a token number. Anyone can ask about a token later and the clerk can strike out a lot that was sold.
> 
> **The register is the store. The token number is the ID in the Location header. Writing a new lot is POST. Asking about a token is GET. Striking out a lot is DELETE. A wrong token gets a polite not found.**

---

## 2. Designing the Routes

Name resources with plural nouns and let the method say what happens.

| Route | Action | Success status |
|---|---|---|
| `GET /lots` | List every lot | 200 OK |
| `GET /lots/{id}` | Read one lot | 200 OK |
| `POST /lots` | Create a lot | 201 Created with Location |
| `DELETE /lots/{id}` | Remove a lot | 204 No Content |

Errors also have their own codes. 400 means the request could not be read. 422 means it was readable but failed a rule. 404 means the resource does not exist.

---

## 3. JSON Helpers and Validation

Two tiny helpers keep every handler short and every response consistent.

- `writeJSON` sets the content type and the status and encodes the value.
- `writeError` wraps a message in an object with an error key.
- Set headers before calling `WriteHeader` because headers sent later are ignored.
- Use a Decoder with `DisallowUnknownFields` so typos in field names are rejected.

![A POST body that is not valid JSON gets 400 and one missing grade or quintal gets 422 while a good body is saved under lock and gets 201 with a Location header](../images/go-building-a-rest-api/create.png)

*How the create handler checks input*

---

## 4. Keeping Data Safe

Every request runs in its own goroutine so the store is shared. A `sync.Mutex` guards the map and the next ID counter together.

- Hold the lock only while touching the map.
- Copy what you need and release the lock before encoding JSON.
- Sort the list before sending because map order changes on every run.

In a real service the map becomes a database table. The handlers and status codes stay the same.

---

## 5. Full Example

The program wires the store to a mux and sends nine requests through `httptest` so no port is opened. It needs Go 1.22 or newer.

```go
package main

import (
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"slices"
	"strconv"
	"strings"
	"sync"
)

type Lot struct {
	ID      int    `json:"id"`
	Grade   string `json:"grade"`
	Quintal int    `json:"quintal"`
}

type Store struct {
	mu     sync.Mutex
	lots   map[int]Lot
	nextID int
}

func NewStore() *Store {
	return &Store{lots: map[int]Lot{}, nextID: 1}
}

func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(v)
}

func writeError(w http.ResponseWriter, status int, msg string) {
	writeJSON(w, status, map[string]string{"error": msg})
}

func (s *Store) list(w http.ResponseWriter, r *http.Request) {
	s.mu.Lock()
	out := make([]Lot, 0, len(s.lots))
	for _, l := range s.lots {
		out = append(out, l)
	}
	s.mu.Unlock()
	slices.SortFunc(out, func(a, b Lot) int { return a.ID - b.ID })
	writeJSON(w, http.StatusOK, out)
}

func (s *Store) get(w http.ResponseWriter, r *http.Request) {
	id, err := strconv.Atoi(r.PathValue("id"))
	if err != nil {
		writeError(w, http.StatusBadRequest, "id must be a number")
		return
	}
	s.mu.Lock()
	l, ok := s.lots[id]
	s.mu.Unlock()
	if !ok {
		writeError(w, http.StatusNotFound, "lot not found")
		return
	}
	writeJSON(w, http.StatusOK, l)
}

func (s *Store) create(w http.ResponseWriter, r *http.Request) {
	var in Lot
	dec := json.NewDecoder(r.Body)
	dec.DisallowUnknownFields()
	if err := dec.Decode(&in); err != nil {
		writeError(w, http.StatusBadRequest, "invalid JSON body")
		return
	}
	if in.Grade == "" || in.Quintal <= 0 {
		writeError(w, http.StatusUnprocessableEntity, "grade and quintal are required")
		return
	}
	s.mu.Lock()
	in.ID = s.nextID
	s.nextID++
	s.lots[in.ID] = in
	s.mu.Unlock()
	w.Header().Set("Location", "/lots/"+strconv.Itoa(in.ID))
	writeJSON(w, http.StatusCreated, in)
}

func (s *Store) remove(w http.ResponseWriter, r *http.Request) {
	id, _ := strconv.Atoi(r.PathValue("id"))
	s.mu.Lock()
	_, ok := s.lots[id]
	delete(s.lots, id)
	s.mu.Unlock()
	if !ok {
		writeError(w, http.StatusNotFound, "lot not found")
		return
	}
	w.WriteHeader(http.StatusNoContent)
}

func routes(s *Store) http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /lots", s.list)
	mux.HandleFunc("GET /lots/{id}", s.get)
	mux.HandleFunc("POST /lots", s.create)
	mux.HandleFunc("DELETE /lots/{id}", s.remove)
	return mux
}

func main() {
	api := routes(NewStore())
	call := func(method, path, body string) {
		req := httptest.NewRequest(method, path, strings.NewReader(body))
		rec := httptest.NewRecorder()
		api.ServeHTTP(rec, req)
		loc := rec.Header().Get("Location")
		if loc != "" {
			loc = " Location=" + loc
		}
		fmt.Printf("%-6s %-8s -> %d%s %s", method, path, rec.Code, loc, rec.Body.String())
		if rec.Body.Len() == 0 {
			fmt.Println()
		}
	}
	call("POST", "/lots", `{"grade":"rashi","quintal":12}`)
	call("POST", "/lots", `{"grade":"bette","quintal":5}`)
	call("POST", "/lots", `{"grade":""}`)
	call("POST", "/lots", `{"grade":"api","qty":3}`)
	call("GET", "/lots", "")
	call("GET", "/lots/2", "")
	call("DELETE", "/lots/1", "")
	call("GET", "/lots/1", "")
	call("GET", "/lots/abc", "")
}
```

Save it as lots.go and run `go run -race lots.go` for this output.

```plaintext
POST   /lots    -> 201 Location=/lots/1 {"id":1,"grade":"rashi","quintal":12}
POST   /lots    -> 201 Location=/lots/2 {"id":2,"grade":"bette","quintal":5}
POST   /lots    -> 422 {"error":"grade and quintal are required"}
POST   /lots    -> 400 {"error":"invalid JSON body"}
GET    /lots    -> 200 [{"id":1,"grade":"rashi","quintal":12},{"id":2,"grade":"bette","quintal":5}]
GET    /lots/2  -> 200 {"id":2,"grade":"bette","quintal":5}
DELETE /lots/1  -> 204 
GET    /lots/1  -> 404 {"error":"lot not found"}
GET    /lots/abc -> 400 {"error":"id must be a number"}
```

1. Two good POSTs get IDs 1 and 2 and a Location header for each.
2. A body with an empty grade gets 422 because it fails a rule.
3. A body with an unknown field qty gets 400 from the strict decoder.
4. The list is sorted by ID so the output never changes.
5. DELETE returns 204 with no body and the next GET for that ID gets 404.
6. A non numeric ID gets 400 before the store is touched.

Try these changes yourself.

- Add `PUT /lots/{id}` that replaces a lot and returns 200.
- Add a query parameter `?grade=rashi` to filter the list.
- Wrap the mux with the logging middleware from the previous lesson.

---

## 6. Common Mistakes

Small APIs grow and these early choices become painful.

- Returning 200 for every response and putting errors in the body.
- Calling `WriteHeader` before setting the content type.
- Holding the mutex while encoding a large JSON response.
- Returning map iteration order and getting a different list each time.

> **Golden Rule**
> 
> Pick the status code first and the body second. Clients and monitoring tools read the code before they read the body.

---

## 7. Interview Questions

REST design questions are common in backend rounds.

| Question | Short answer |
|---|---|
| Which status for a successful create? | 201 Created with a Location header |
| 400 versus 422? | 400 for unreadable input and 422 for input that breaks a rule |
| Which status for a delete with no body? | 204 No Content |
| Why lock the store? | Each request runs in its own goroutine |
| Why set headers before WriteHeader? | Headers added after it are not sent |

---

## 8. Quick Revision

Five lines to keep.

- Use plural nouns for resources and methods for actions.
- Return 200 and 201 and 204 for success and 400 and 404 and 422 for errors.
- Small JSON helpers keep handlers short and consistent.
- Guard shared data with a mutex and sort lists before sending.
- Validate input and reject unknown fields.

The next lesson **Graceful Shutdown** shows how to stop this server without dropping requests that are still running.

