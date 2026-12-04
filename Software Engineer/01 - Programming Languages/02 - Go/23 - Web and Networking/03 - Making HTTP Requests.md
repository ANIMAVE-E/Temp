# Making HTTP Requests

*Go › Web and Networking*

Source: https://algorithmxlr8.io/languages/go/module-23-web-and-networking/go-making-http-requests

Go programs often call other servers. A payment gateway or a weather service or another team's API all speak HTTP. The `net/http` package has a client for the job. You build a request and send it with an `http.Client` and read the response body.

![Your program builds a request with NewRequestWithContext and http.Client Do sends it to a partner API and the response comes back to be checked and decoded and closed](../images/go-making-http-requests/overview.png)

*The life of one outgoing request*

This lesson shows how to send GET and POST requests with headers and JSON. You will learn why every client needs a timeout and why every response body must be closed. You will also see why a 404 is not an error in Go and how to check for it.

---

## 1. Calling Other Services Safely

A call to another server can be slow or can fail in many ways. Good client code expects all of them.

### 1.1 A story from Rishikesh

> 💡 **Step by Step**
> 
> - Gaurav runs a river rafting camp in Rishikesh that books slots through a partner booking API.
> - His developer Tanvi first used `http.Get` with the default client.
> - During monsoon the partner API sometimes hung and the camp's own booking page froze with it.
> - She also found the app treated a 401 reply as success and showed an empty slot list.
> - Tanvi added a client timeout and a status check and the page now shows a clear message when the partner is down.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of calling a hotel to book a room. You dial and wait a fair time and if nobody picks up you hang up. If someone answers and says no rooms you still got an answer but not the one you wanted.
> 
> **Dialling is `client.Do`. Hanging up after a while is the timeout. Nobody answering is a non nil error. Someone saying no rooms is a response with a 4xx status and a nil error.**

---

## 2. Building and Sending a Request

Shortcuts like `http.Get` are fine for scripts. Real code builds a request so it can add headers and a context.

| Step | Code |
|---|---|
| Make a client once | `&http.Client{Timeout: 5 * time.Second}` |
| Build a request | `http.NewRequestWithContext(ctx, "GET", url, nil)` |
| Add headers | `req.Header.Set("X-Api-Key", key)` |
| Send it | `resp, err := client.Do(req)` |
| Always close | `defer resp.Body.Close()` |

For a POST pass a body reader such as `bytes.NewReader(jsonBytes)` and set the content type. `client.Post` is a shortcut that does both.

---

## 3. Reuse the Client and Close the Body

An http.Client keeps a pool of open connections inside its Transport. Reusing them saves a TCP and TLS handshake on every call.

![An open body or a new Client per call makes sockets pile up while one shared Client reuses connections from a pool](../images/go-making-http-requests/pool.png)

*Share one client and close every body*

- Create one client and share it. It is safe for many goroutines.
- Close every response body or its connection cannot go back to the pool.
- Read the body to the end before closing if you want the connection reused.

---

## 4. Two Kinds of Failure

Go separates failures to talk from answers you did not like.

![If client.Do returns an error it is a network failure like a timeout and if not the status is checked and anything outside the 200 range is the server saying no](../images/go-making-http-requests/errors.png)

*Network errors and bad statuses are checked separately*

A 401 or 500 reply comes back with a nil error because the HTTP exchange worked. Your code must check `resp.StatusCode` and turn bad statuses into errors itself.

---

## 5. Full Example

The program starts a fake partner API with `httptest.NewServer` on a random local port and calls it three times. It never prints the address. It needs Go 1.22 or newer for the method patterns.

```go
package main

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"time"
)

type Slot struct {
	Time  string `json:"time"`
	Seats int    `json:"seats"`
}

type Booking struct {
	Slot   string `json:"slot"`
	People int    `json:"people"`
}

func partnerAPI() *httptest.Server {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /slots", func(w http.ResponseWriter, r *http.Request) {
		if r.Header.Get("X-Api-Key") != "camp-42" {
			http.Error(w, "missing key", http.StatusUnauthorized)
			return
		}
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode([]Slot{{"08:00", 6}, {"11:00", 2}})
	})
	mux.HandleFunc("POST /bookings", func(w http.ResponseWriter, r *http.Request) {
		var b Booking
		if err := json.NewDecoder(r.Body).Decode(&b); err != nil {
			http.Error(w, "bad json", http.StatusBadRequest)
			return
		}
		w.WriteHeader(http.StatusCreated)
		fmt.Fprintf(w, "booked %d people at %s\n", b.People, b.Slot)
	})
	return httptest.NewServer(mux)
}

func getSlots(ctx context.Context, c *http.Client, base, key string) ([]Slot, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, base+"/slots", nil)
	if err != nil {
		return nil, err
	}
	req.Header.Set("X-Api-Key", key)
	resp, err := c.Do(req)
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("slots: unexpected status %s", resp.Status)
	}
	var slots []Slot
	if err := json.NewDecoder(resp.Body).Decode(&slots); err != nil {
		return nil, err
	}
	return slots, nil
}

func main() {
	srv := partnerAPI()
	defer srv.Close()

	client := &http.Client{Timeout: 5 * time.Second}
	ctx := context.Background()

	slots, err := getSlots(ctx, client, srv.URL, "camp-42")
	if err != nil {
		panic(err)
	}
	for _, s := range slots {
		fmt.Printf("slot %s has %d seats\n", s.Time, s.Seats)
	}

	_, err = getSlots(ctx, client, srv.URL, "wrong")
	fmt.Println("with a bad key:", err)

	body, _ := json.Marshal(Booking{Slot: "08:00", People: 4})
	resp, err := client.Post(srv.URL+"/bookings", "application/json", bytes.NewReader(body))
	if err != nil {
		panic(err)
	}
	defer resp.Body.Close()
	msg, _ := io.ReadAll(resp.Body)
	fmt.Printf("POST status %d: %s", resp.StatusCode, msg)
}
```

Save it as rafting.go and run `go run rafting.go` to see this output.

```plaintext
slot 08:00 has 6 seats
slot 11:00 has 2 seats
with a bad key: slots: unexpected status 401 Unauthorized
POST status 201: booked 4 people at 08:00
```

1. `getSlots` builds a request with a context and an API key header.
2. It checks the status before decoding so a bad reply never looks like an empty list.
3. The JSON array decodes straight into a slice of Slot.
4. With a wrong key the server replies 401 and the function returns a clear error.
5. `client.Post` sends JSON and gets 201 with a confirmation line.

Try these changes yourself.

- Make the slots handler sleep for two seconds and set the client timeout to one second.
- Cancel the context before the call and print the error.
- Add a query string with `url.Values` and read it on the server side.

---

## 6. Common Mistakes

These bugs reach production more often than any other HTTP mistake.

- Using the default client which has no timeout at all.
- Forgetting `resp.Body.Close()` and leaking connections.
- Treating a nil error as success without checking the status code.
- Creating a new client for every request and losing connection reuse.

> **Golden Rule**
> 
> One shared client with a timeout. Check err then check the status then decode then close.

---

## 7. Interview Questions

These test practical HTTP client knowledge.

| Question | Short answer |
|---|---|
| Does a 500 reply give a non nil error? | No. Only network level failures do |
| Why close the response body? | So the connection returns to the pool and is not leaked |
| What timeout does the default client use? | None. It can wait forever |
| Why reuse one client? | Its Transport keeps a pool of reusable connections |
| How do you cancel a request? | Build it with a context and cancel that context |

---

## 8. Quick Revision

Five points to remember.

- Build requests with NewRequestWithContext and send with client.Do.
- Give the client a timeout and share it.
- Always close the response body.
- Check the status code because HTTP errors are not Go errors.
- Use httptest.NewServer to test client code without the internet.

The next lesson **Writing Middleware** shows how to wrap handlers with shared logic like logging and auth.

