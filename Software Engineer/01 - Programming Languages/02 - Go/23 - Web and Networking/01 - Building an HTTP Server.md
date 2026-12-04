# Building an HTTP Server

*Go › Web and Networking*

Source: https://algorithmxlr8.io/languages/go/module-23-web-and-networking/go-building-an-http-server

Go can serve HTTP with nothing but the standard library. The `net/http` package has a production ready server that powers many large services. You create an `http.Server` and give it a handler and it accepts connections and runs your code for every request.

![A browser sends GET menu over TCP to a net.Listener then http.Server parses it and ServeMux finds the menu handler which writes 200 OK back](../images/go-building-an-http-server/overview.png)

*The path of one request through a Go server*

This lesson builds a small server and shows what happens between the network and your handler. You will learn why each connection gets its own goroutine and why the timeouts on `http.Server` matter. You will also see how to stop the server cleanly.

---

## 1. A Server in a Few Lines

Many languages need a framework and an app server. Go needs one import.

### 1.1 A story from Ranchi

> 💡 **Step by Step**
> 
> - Abhishek runs a litti chokha stall chain with four outlets in Ranchi.
> - His developer Sneha needed a small API so delivery apps could read the menu and prices.
> - She expected to install a framework and a separate web server like in her college projects.
> - Instead she wrote one Go file with `net/http` and built it into a single binary.
> - The service now runs on a tiny cloud machine and handles the lunch rush without a reverse proxy in front.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a busy dhaba with one man at the gate and many waiters. The gate man greets each family and hands them to a free waiter. Each waiter takes that table's order and serves it.
> 
> **The gate man is the listener and accept loop. Each waiter is a goroutine for one connection. The menu card that says which cook makes which dish is the ServeMux. The cook is your handler.**

---

## 2. The Building Blocks

Four types do almost all the work.

| Type | Role |
|---|---|
| `http.Handler` | Anything with `ServeHTTP(w, r)` |
| `http.ServeMux` | A router that maps paths to handlers |
| `http.Server` | Holds the address and handler and timeouts |
| `http.ResponseWriter` | Where your handler writes headers and body |

`http.ListenAndServe(addr, handler)` is a shortcut that makes a Server with no timeouts. It is fine for a demo but a real service should build its own `http.Server`.

---

## 3. One Goroutine per Connection

`srv.Serve(ln)` runs an accept loop. For each new connection it starts a goroutine that reads requests and calls your handler.

![The accept loop in Serve starts one goroutine per connection for customers A and B and C and each sends its response back on its own connection](../images/go-building-an-http-server/goroutines.png)

*Each connection is served by its own goroutine*

- Slow requests do not block fast ones because each has its own goroutine.
- Your handler can be called by many goroutines at once so shared data needs a lock.
- A panic inside a handler is recovered by the server and only that connection is closed.

---

## 4. Timeouts You Should Always Set

A server without limits lets a slow or hostile client hold a connection open forever.

![A request must send headers within ReadHeaderTimeout and the body within ReadTimeout then the handler runs under WriteTimeout and IdleTimeout covers keep alive](../images/go-building-an-http-server/timeouts.png)

*Where each server timeout applies*

| Field | Limits |
|---|---|
| `ReadHeaderTimeout` | Time to read request headers |
| `ReadTimeout` | Time to read the whole request |
| `WriteTimeout` | Time from end of headers to end of the response |
| `IdleTimeout` | How long a keep alive connection may wait for the next request |

---

## 5. Full Example

The server listens on port 0 so the operating system picks a free port. The program then calls itself three times and shuts down. It runs on any recent Go version.

```go
package main

import (
	"context"
	"fmt"
	"io"
	"net"
	"net/http"
	"time"
)

func menu(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "text/plain; charset=utf-8")
	fmt.Fprintln(w, "litti chokha 60")
	fmt.Fprintln(w, "dhuska 40")
}

func health(w http.ResponseWriter, r *http.Request) {
	w.WriteHeader(http.StatusNoContent)
}

func main() {
	mux := http.NewServeMux()
	mux.HandleFunc("/menu", menu)
	mux.HandleFunc("/health", health)

	srv := &http.Server{
		Handler:           mux,
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       10 * time.Second,
		WriteTimeout:      10 * time.Second,
		IdleTimeout:       60 * time.Second,
	}

	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		panic(err)
	}
	go srv.Serve(ln)
	base := "http://" + ln.Addr().String()

	for _, path := range []string{"/menu", "/health", "/orders"} {
		resp, err := http.Get(base + path)
		if err != nil {
			panic(err)
		}
		body, _ := io.ReadAll(resp.Body)
		resp.Body.Close()
		fmt.Printf("GET %s -> %s\n", path, resp.Status)
		if len(body) > 0 {
			fmt.Print(string(body))
		}
	}

	if err := srv.Shutdown(context.Background()); err != nil {
		panic(err)
	}
	fmt.Println("server stopped")
}
```

Save it as litti.go and run `go run litti.go` to see this output.

```plaintext
GET /menu -> 200 OK
litti chokha 60
dhuska 40
GET /health -> 204 No Content
GET /orders -> 404 Not Found
404 page not found
server stopped
```

1. `net.Listen` with port 0 gets a free port and the code never prints it.
2. `go srv.Serve(ln)` starts the accept loop in the background.
3. The menu handler sets a content type and writes two lines with a 200 status.
4. The health handler sends 204 with no body.
5. An unknown path gets the mux's built in 404 page.
6. `Shutdown` stops the listener and waits for active requests to finish.

Try these changes yourself.

- Replace the listener with `srv.Addr = ":8080"` and `srv.ListenAndServe()` and open it in a browser.
- Add a handler that panics and see that the next request still works.
- Print `r.Method` and `r.URL.Path` inside the menu handler.

---

## 6. Common Mistakes

These show up in many first Go services.

- Using `http.ListenAndServe` in production with no timeouts.
- Writing the body before calling `WriteHeader` and getting a 200 you did not want.
- Sharing a map between handlers with no lock.
- Ignoring the error from `ListenAndServe` which returns when the port is taken.

> **Golden Rule**
> 
> Build your own `http.Server` with every timeout filled in. Never rely on the default server in production.

---

## 7. Interview Questions

These are standard Go web questions.

| Question | Short answer |
|---|---|
| What interface does every handler satisfy? | http.Handler with ServeHTTP |
| How are concurrent requests handled? | Each connection runs in its own goroutine |
| Why avoid http.ListenAndServe in production? | Its server never times out slow clients |
| What happens if a handler panics? | The server recovers and closes that connection |
| How do you get a free port in tests? | Listen on port 0 or use httptest |

---

## 8. Quick Revision

Five things to carry forward.

- net/http has a full server in the standard library.
- http.Server holds the handler and the timeouts.
- Each connection gets its own goroutine.
- Set ReadHeaderTimeout and ReadTimeout and WriteTimeout and IdleTimeout.
- Shutdown stops the server and waits for active requests.

The next lesson **Handlers and ServeMux** looks closely at routing with methods and path patterns.

