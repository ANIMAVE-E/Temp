# Rate Limiting

*Go › Concurrency Patterns*

Source: https://algorithmxlr8.io/languages/go/module-18-concurrency-patterns/go-rate-limiting

Fast Go code can easily overwhelm a slower service. An SMS gateway or a payment API or a partner server usually allows only a fixed number of requests per second. Rate limiting makes your program respect that limit by spacing requests out over time instead of firing them all at once.

![Five SMS messages pass through a limiter that allows one every 50 ms so the flow into the SMS gateway stays steady and no requests are rejected](../images/go-rate-limiting/overview.png)

*A limiter spaces requests to match what the other side allows*

This lesson builds two limiters from the standard library. The first is a steady ticker that allows one request per interval. The second is a token bucket that allows short bursts. You will also meet the `golang.org/x/time/rate` package that production code often uses. The demo sends order alerts for a market in Imphal.

---

## 1. The Problem

A loop with goroutines can send hundreds of requests in a few milliseconds.

### 1.1 A story from Imphal

> 💡 **Step by Step**
> 
> - Tomba runs a small grocery delivery service in Imphal and sends an SMS for every order.
> - His SMS provider allows twenty messages a second and blocks the account for an hour after that.
> - During a festival sale the app sent three hundred messages in one burst and the account was blocked.
> - His developer Bembem added a limiter so the app now sends at a steady pace with a small burst allowance.

> 💡 **Think of It Like This**
> 
> Think of a toll plaza with one booth. A guard lets one vehicle through each time the light turns green. A short queue of vehicles can roll through quickly if a few green tokens were saved up while the road was empty.
> 
> **The green light is the ticker. Saved green tokens are the bucket. The booth letting one vehicle at a time is the limiter. The highway beyond is the slow service that must never be flooded.**

---

## 2. A Steady Limiter

A `time.Ticker` delivers a value on its channel at a fixed interval. Reading from it before each request spaces the requests out.

```go
tick := time.NewTicker(50 * time.Millisecond)
for _, o := range orders {
	<-tick.C
	send(o)
}
```

This gives exactly one request per tick and never more. It is simple but wastes time when traffic is light because even the first request waits for a tick.

---

## 3. A Bursty Limiter

A token bucket allows a few requests at once and then falls back to the steady rate.

![A ticker adds a token every 50 ms to a buffered channel of capacity 3 and each SMS takes a token so the first three go at once and the rest wait for refills](../images/go-rate-limiting/bucket.png)

*A token bucket built from a buffered channel*

1. A buffered channel of capacity three holds the tokens.
2. It starts full so three requests can go immediately.
3. A refill goroutine adds one token per tick and skips the add when the bucket is already full.
4. Each request takes a token and waits when none are left.

| Approach | Burst | Best for |
|---|---|---|
| Ticker | None | Strict even spacing |
| Token bucket channel | Up to bucket size | Small programs that need bursts |
| `golang.org/x/time/rate` | Configurable | Production services with Wait and Allow and context support |

The `rate.Limiter` type from the extended library implements the same token bucket idea without a background goroutine and its `Wait` method respects a context deadline.

---

## 4. Full Demo Program

This program runs on Go 1.23 or newer and uses only the standard library.

```go
package main

import (
	"fmt"
	"time"
)

func main() {
	orders := []string{"Ima Keithel 1", "Ima Keithel 2", "Ima Keithel 3", "Ima Keithel 4", "Ima Keithel 5"}

	start := time.Now()
	tick := time.NewTicker(50 * time.Millisecond)
	for _, o := range orders {
		<-tick.C
		fmt.Println("sms sent for", o)
	}
	tick.Stop()
	steady := time.Since(start)
	fmt.Println("steady limiter took at least 250 ms:", steady >= 250*time.Millisecond)

	tokens := make(chan struct{}, 3)
	for range 3 {
		tokens <- struct{}{}
	}
	refill := time.NewTicker(50 * time.Millisecond)
	defer refill.Stop()
	go func() {
		for range refill.C {
			select {
			case tokens <- struct{}{}:
			default:
			}
		}
	}()

	start = time.Now()
	var waits []time.Duration
	for range orders {
		<-tokens
		waits = append(waits, time.Since(start))
	}
	fmt.Println("first 3 sent in a burst:", waits[2] < 40*time.Millisecond)
	fmt.Println("4th waited for a refill:", waits[3] >= 40*time.Millisecond)
	fmt.Println("all 5 sent:", len(waits))
}
```

Save it as sms.go and run `go run -race sms.go` to see the output below. The program prints facts about timing instead of raw times so the output is the same on every run.

```plaintext
sms sent for Ima Keithel 1
sms sent for Ima Keithel 2
sms sent for Ima Keithel 3
sms sent for Ima Keithel 4
sms sent for Ima Keithel 5
steady limiter took at least 250 ms: true
first 3 sent in a burst: true
4th waited for a refill: true
all 5 sent: 5
```

1. The steady limiter waits for a tick before each of the five messages.
2. Five ticks of 50 ms mean the loop takes at least 250 ms.
3. The bucket starts with three tokens so the first three messages go out almost at once.
4. The fourth message waits for the first refill tick.
5. All five messages are sent and none exceed the rate.

Try these changes yourself.

- Print `waits` to see the actual times on your machine.
- Change the bucket size to one and see the burst disappear.
- Replace the bucket with `rate.NewLimiter(20, 3)` from the rate package and call `Wait`.

---

## 5. Common Mistakes

Rate limiters fail quietly when they are set up wrong.

- Creating a new limiter inside each request so every request gets a fresh full bucket.
- Using `time.Sleep` per goroutine which does not limit the total rate across goroutines.
- Forgetting to stop tickers in long running services.
- Setting the limit to exactly the provider maximum with no margin for retries.

> **Golden Rule**
> 
> Share one limiter across every goroutine that calls the same service and keep a little margin under the documented limit.

---

## 6. Interview Questions

Rate limiting is a classic backend interview topic.

| Question | Short answer |
|---|---|
| How do you limit requests per second in Go? | Wait on a time.Ticker or use a token bucket |
| What is a token bucket? | A store of tokens refilled at a fixed rate where each request uses one |
| How do you allow short bursts? | Let the bucket hold more than one token |
| Which package is common in production? | The rate package under golang.org/x |
| Why share one limiter? | So the total rate across all goroutines stays under the limit |

---

## 7. Quick Revision

The essentials.

- Rate limiting spaces requests to match what a service allows.
- A ticker gives a strict steady rate.
- A buffered channel refilled by a ticker gives a token bucket with bursts.
- The extended rate package offers Wait and Allow with context support.
- One shared limiter must guard all callers of the same service.

The next lesson **Error Groups with errgroup** runs goroutines together and stops on the first error.

