# Mocking with Interfaces

*Go › Testing*

Source: https://algorithmxlr8.io/languages/go/module-22-testing/go-mocking-with-interfaces

Mocking means replacing a real dependency like a database or a payment API with a small fake during a test. In Go you do it with interfaces. Your code depends on an interface and the test passes in its own type that satisfies it. No mocking library is needed for most cases.

![QuoteService needs a RateSource and a Notifier which are a live API and SMS gateway in production and a fake and a spy in tests](../images/go-mocking-with-interfaces/overview.png)

*The same service with real or fake dependencies*

This lesson shows how to design code so it can be tested without the network. You will write a fake that returns fixed data and a spy that records calls. You will also learn the Go habit of keeping interfaces small and defining them where they are used.

---

## 1. Tests That Need the Internet

Code that calls outside services directly is hard to test and slow to run.

### 1.1 A story from Proddatur

> 💡 **Step by Step**
> 
> - Srinivas runs a gold jewellery showroom in Proddatur that sends price quotes to customers by SMS.
> - His developer Padmaja first wrote the quote code to call the live gold rate API and the SMS gateway directly.
> - Every test run sent real SMS messages and failed whenever the rate API was slow.
> - She could not test what happens when the rate API is down without waiting for it to go down.
> - Padmaja put both services behind small interfaces and tests now run in milliseconds with fakes.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a dummy cricket ball made of tennis rubber used in a practice net. The batter practises the same shots and the bowler the same action. Nobody gets hurt and you can bowl a hundred balls in an hour.
> 
> **The real leather ball is the live API. The tennis ball is the fake. The batting technique is your code which stays the same. The net is the test where you can repeat any situation safely.**

---

## 2. Design for Replacement

The trick is to depend on behaviour and not on a concrete type.

```go
type RateSource interface {
	GoldRatePerGram(ctx context.Context) (int, error)
}
```

- Define the interface in the package that uses it, not in the package that implements it.
- Keep it small. One or two methods is normal in Go.
- Put dependencies in struct fields so a test can set them.
- Go interfaces are satisfied without any keyword so a fake needs only the right methods.

---

## 3. Kinds of Test Doubles

People use many names. In Go you usually need only three shapes.

![To replace a dependency use a stub or fake for a fixed answer or a spy to record calls or a fake that returns an error for the failure path](../images/go-mocking-with-interfaces/kinds.png)

*Pick the test double by what the test needs*

| Double | What it does | Example in the demo |
|---|---|---|
| Stub or fake | Returns fixed data | `fakeRates{rate: 7000}` |
| Spy | Records calls for later checks | `spyNotifier` keeps each message |
| Error fake | Returns an error to test failure paths | `fakeRates{err: ...}` |

---

## 4. Full Example

The demo folder has a quote service and its tests. It needs Go 1.22 or newer.

```go
package jewels

import (
	"context"
	"errors"
	"fmt"
)

type RateSource interface {
	GoldRatePerGram(ctx context.Context) (int, error)
}

type Notifier interface {
	Send(ctx context.Context, phone, msg string) error
}

type QuoteService struct {
	Rates  RateSource
	Notify Notifier
}

var ErrRateDown = errors.New("rate service unavailable")

func (q QuoteService) Quote(ctx context.Context, phone string, grams, makingPercent int) (int, error) {
	rate, err := q.Rates.GoldRatePerGram(ctx)
	if err != nil {
		return 0, fmt.Errorf("quote: %w", ErrRateDown)
	}
	gold := rate * grams
	total := gold + gold*makingPercent/100
	msg := fmt.Sprintf("Your quote for %d g is Rs %d", grams, total)
	if err := q.Notify.Send(ctx, phone, msg); err != nil {
		return 0, err
	}
	return total, nil
}
```

The tests define a fake rate source and a spy notifier right in the test file.

```go
package jewels

import (
	"context"
	"errors"
	"testing"
)

type fakeRates struct {
	rate int
	err  error
}

func (f fakeRates) GoldRatePerGram(ctx context.Context) (int, error) {
	return f.rate, f.err
}

type spyNotifier struct {
	sent []string
}

func (s *spyNotifier) Send(ctx context.Context, phone, msg string) error {
	s.sent = append(s.sent, phone+" "+msg)
	return nil
}

func TestQuoteSendsSMS(t *testing.T) {
	spy := &spyNotifier{}
	svc := QuoteService{Rates: fakeRates{rate: 7000}, Notify: spy}

	total, err := svc.Quote(context.Background(), "98480", 10, 12)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if total != 78400 {
		t.Errorf("total = %d, want 78400", total)
	}
	if len(spy.sent) != 1 {
		t.Fatalf("sent %d messages, want 1", len(spy.sent))
	}
	t.Log(spy.sent[0])
}

func TestQuoteRateDown(t *testing.T) {
	spy := &spyNotifier{}
	svc := QuoteService{Rates: fakeRates{err: errors.New("timeout")}, Notify: spy}

	_, err := svc.Quote(context.Background(), "98480", 10, 12)
	if !errors.Is(err, ErrRateDown) {
		t.Errorf("err = %v, want ErrRateDown", err)
	}
	if len(spy.sent) != 0 {
		t.Errorf("sent %d messages, want 0", len(spy.sent))
	}
}
```

Run `go test -v` in the folder. The last line has its run time removed.

```plaintext
=== RUN   TestQuoteSendsSMS
    quote_test.go:41: 98480 Your quote for 10 g is Rs 78400
--- PASS: TestQuoteSendsSMS (0.00s)
=== RUN   TestQuoteRateDown
--- PASS: TestQuoteRateDown (0.00s)
PASS
ok  	proddatur/jewels
```

![The test builds the service with a fake and a spy then calls Quote which gets 7000 from the fake and sends one message to the spy and the test checks both](../images/go-mocking-with-interfaces/flow.png)

*What happens inside TestQuoteSendsSMS*

1. The fake returns 7000 per gram so ten grams of gold cost 70000.
2. Twelve percent making charge adds 8400 for a total of 78400.
3. The spy holds exactly one message and the test logs it.
4. In the second test the fake returns an error and the service wraps it as `ErrRateDown`.
5. The spy shows zero messages so no SMS goes out when the rate is missing.

Try these changes yourself.

- Add a fake notifier that returns an error and test that Quote returns it.
- Add a third method to RateSource and see every fake stop compiling.
- Write a real `HTTPRates` type and pass it from main only.

---

## 5. Common Mistakes

Mocking goes wrong when tests copy the code instead of checking behaviour.

- Making huge interfaces that mirror a whole client library.
- Defining the interface next to the real implementation so every user depends on all of it.
- Checking the exact order of every internal call so any refactor breaks the test.
- Mocking types you own and that are cheap to use directly like a pure function.

> **Golden Rule**
> 
> Accept small interfaces and return concrete types. Fake only what crosses a process boundary like networks and disks and clocks.

---

## 6. Interview Questions

These test design sense as much as testing skill.

| Question | Short answer |
|---|---|
| How do you mock in Go without a library? | Depend on an interface and pass a test type that implements it |
| Where should the interface live? | In the package that consumes it |
| Stub versus spy? | A stub returns data while a spy also records calls |
| Why keep interfaces small? | Fakes stay short and code depends only on what it uses |
| What should you not mock? | Cheap code you own such as pure functions |

---

## 7. Quick Revision

Remember these points.

- Depend on small interfaces so tests can swap in fakes.
- Define the interface where it is used.
- Fakes return fixed data and spies record calls.
- Use an error fake to test failure paths.
- Mock only things that cross process boundaries.

The next lesson **Fuzz Testing** lets Go generate inputs for you to find cases you never thought of.

