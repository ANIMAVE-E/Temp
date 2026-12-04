# Graceful Shutdown

*Go › Web and Networking*

Source: https://algorithmxlr8.io/languages/go/module-23-web-and-networking/go-graceful-shutdown

Graceful shutdown means stopping a server without cutting off the requests it is still serving. When a deploy or a scale down sends a stop signal the server stops accepting new connections and waits for the running requests to finish. Only then does the process exit.

![A deploy tool sends SIGTERM which signal.NotifyContext turns into a done context and srv.Shutdown stops listening and waits for requests in flight before the process exits](../images/go-graceful-shutdown/overview.png)

*How a Go server shuts down gracefully*

This lesson shows how to catch the stop signal with `signal.NotifyContext` and how `http.Server.Shutdown` drains connections. You will see why Shutdown needs a deadline and what `http.ErrServerClosed` means. A full program sends itself a real SIGTERM in the middle of a request.

---

## 1. Deploys That Drop Requests

Every deploy stops the old version of a service. If it stops too fast some users see errors.

### 1.1 A story from Sikar

> 💡 **Step by Step**
> 
> - Rajendra runs an onion trading business in Sikar that sends daily price reports to wholesale buyers.
> - His developer Kavya deployed the Go report service several times a day on Kubernetes.
> - Each deploy killed the old pods at once and any report being built at that moment failed.
> - Buyers complained of random errors that always matched the deploy times.
> - Kavya added graceful shutdown and deploys became invisible to users.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a sweet shop closing for the night. The owner pulls the shutter half down so no new customers walk in. The people already inside finish buying and leave. Then the shutter goes all the way down.
> 
> **Pulling the shutter half down is closing the listener. Customers inside are requests in flight. Waiting for them is Shutdown draining connections. A closing time after which the owner stops waiting is the shutdown deadline.**

---

## 2. Hard Stop Versus Graceful Stop

The difference is what happens to requests that are halfway done.

![A hard stop kills the process at once and resets half done requests while a graceful stop closes the listener first and lets running requests finish](../images/go-graceful-shutdown/compare.png)

*Hard stop and graceful stop compared*

| Step | Code |
|---|---|
| Catch SIGINT and SIGTERM | `signal.NotifyContext(ctx, os.Interrupt, syscall.SIGTERM)` |
| Run the server in a goroutine | `go srv.Serve(ln)` or `go srv.ListenAndServe()` |
| Wait for the signal | `<-ctx.Done()` |
| Drain with a limit | `srv.Shutdown(ctxWithTimeout)` |

---

## 3. What Shutdown Does

`Shutdown` works in a fixed order.

1. It closes every listener so no new connections are accepted.
2. It closes idle keep alive connections right away.
3. It waits for active connections to finish their current request.
4. It returns nil when all are done or the context error if the deadline passes first.

At the same moment the blocked `Serve` call returns `http.ErrServerClosed`. That error is expected. Treat any other error from Serve as a real failure.

### 3.1 Pick a deadline

Without a deadline one stuck request can hold the process forever. Choose a limit shorter than the grace period of your platform. Kubernetes waits 30 seconds by default before it kills a pod for good so 20 or 25 seconds is a common choice.

---

## 4. Full Example

The program starts a request to a slow report handler and then sends SIGTERM to its own process. It listens on port 0 and never prints the address. It needs Go 1.22 or newer and a Unix system such as Linux or macOS for `syscall.Kill`.

```go
package main

import (
	"context"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"
)

func main() {
	started := make(chan struct{})
	mux := http.NewServeMux()
	mux.HandleFunc("GET /report", func(w http.ResponseWriter, r *http.Request) {
		close(started)
		time.Sleep(300 * time.Millisecond)
		fmt.Fprint(w, "onion prices report ready")
	})

	srv := &http.Server{Handler: mux, ReadHeaderTimeout: 5 * time.Second}
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		panic(err)
	}
	base := "http://" + ln.Addr().String()

	serveErr := make(chan error, 1)
	go func() { serveErr <- srv.Serve(ln) }()

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	result := make(chan string, 1)
	go func() {
		resp, err := http.Get(base + "/report")
		if err != nil {
			result <- "error: " + err.Error()
			return
		}
		defer resp.Body.Close()
		body, _ := io.ReadAll(resp.Body)
		result <- fmt.Sprintf("%d %s", resp.StatusCode, body)
	}()

	<-started
	syscall.Kill(os.Getpid(), syscall.SIGTERM)

	<-ctx.Done()
	fmt.Println("signal received, shutting down")

	shutdownCtx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	if err := srv.Shutdown(shutdownCtx); err != nil {
		fmt.Println("forced shutdown:", err)
	}
	fmt.Println("in flight request finished with:", <-result)

	err = <-serveErr
	fmt.Println("Serve returned ErrServerClosed:", errors.Is(err, http.ErrServerClosed))

	_, err = http.Get(base + "/report")
	fmt.Println("new request after shutdown fails:", err != nil)
}
```

Save it as drain.go and run `go run drain.go` to get this output.

```plaintext
signal received, shutting down
in flight request finished with: 200 onion prices report ready
Serve returned ErrServerClosed: true
new request after shutdown fails: true
```

![A report request starts then SIGTERM arrives and Shutdown waits for the handler which writes 200 then Serve returns ErrServerClosed and new requests are refused](../images/go-graceful-shutdown/timeline.png)

*The order of events in the demo*

1. The handler closes `started` so main knows a request is in flight.
2. Main sends SIGTERM to itself and NotifyContext marks the context done.
3. Shutdown closes the listener and waits for the slow handler.
4. The client still gets 200 and the full report text.
5. Serve returns `ErrServerClosed` and a fresh request fails because nothing is listening.

Try these changes yourself.

- Set the shutdown timeout to 100 ms and see the forced shutdown message.
- Replace `Shutdown` with `srv.Close()` and see the in flight request fail.
- Use `srv.RegisterOnShutdown` to print a line when draining starts.

---

## 5. Common Mistakes

These undo the benefit of graceful shutdown.

- Calling `log.Fatal(srv.ListenAndServe())` which exits on ErrServerClosed before draining ends.
- Using a Shutdown context with no deadline.
- Forgetting background goroutines like queue consumers which also need a stop signal.
- Not catching SIGTERM so the platform kills the process after its grace period.

> **Golden Rule**
> 
> Catch SIGTERM and call Shutdown with a deadline shorter than your platform's grace period. Treat ErrServerClosed as a normal exit.

---

## 6. Interview Questions

Reliability rounds often include these.

| Question | Short answer |
|---|---|
| What does Shutdown do first? | Closes listeners so no new connections arrive |
| What does Serve return after Shutdown? | http.ErrServerClosed |
| Shutdown versus Close? | Shutdown waits for active requests while Close cuts them off |
| Why give Shutdown a deadline? | So a stuck request cannot block the exit forever |
| Which signal do Kubernetes and Docker send? | SIGTERM followed by SIGKILL after the grace period |

---

## 7. Quick Revision

Five lines to keep.

- Graceful shutdown lets running requests finish before exit.
- signal.NotifyContext turns SIGTERM into a done context.
- Shutdown closes listeners then waits for active connections.
- Always pass a context with a deadline.
- ErrServerClosed from Serve is the normal result.

This completes Module 23. The next lesson **Stack and Heap in Go** starts Module 24 and looks at where Go keeps your values in memory.

