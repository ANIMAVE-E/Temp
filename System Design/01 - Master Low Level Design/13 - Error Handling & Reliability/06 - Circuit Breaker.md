# Circuit Breaker

*Master Low Level Design › Error Handling & Reliability*

Source: https://algorithmxlr8.io/lld/circuit-breaker

Somewhere in your system there is a call to another service. A database, a payment gateway, a recommendation microservice, something you do not fully control.

Most of the time that call works fine. But when the downstream service starts failing, the naive thing your code does is keep calling it anyway, over and over, for every incoming request.

That is exactly the wrong move. Repeated calls to a service that is already struggling pile on more load, use up threads and connections, and slow your own service down while it waits for timeouts.

The Circuit Breaker pattern exists to stop that spiral. It watches for failures, and once things look bad enough, it stops calling the failing service at all for a while.

> A circuit breaker is a stateful guard around a risky call that fails fast once the call has been failing too often, instead of letting every request wait on a doomed attempt.

---

## 1. Why calling a failing service again and again makes things worse

Imagine a downstream payment service that has started timing out under load. Each call from your service waits the full timeout, say five seconds, before giving up.

If you have a hundred requests per second hitting that call path, you now have hundreds of threads sitting idle, waiting on a service that was never going to answer in time.

Your own service becomes slow and eventually runs out of connections or threads, even though the actual bug lives somewhere else entirely.

#### The cascading failure

This is how one failing service takes down its callers, and then their callers, and so on up the chain. It is called a cascading failure, and it is one of the most common causes of large outages.

![Flowchart showing how a slow failing downstream service holds threads in the caller, slowing it down and spreading failure further upstream](../images/circuit-breaker/1783512281648-836337273.png)

#### The fix is to stop trying

Instead of hoping the next call will succeed, a circuit breaker notices the pattern of failure and short circuits future calls immediately, returning an error or a fallback without even attempting the network call.

- Failing fast frees up threads and connections immediately
- It stops adding load to a service that is already struggling
- It gives the downstream service room to recover instead of being hit constantly
- It gives you a clear, fast error to handle instead of a slow timeout

---

## 2. The three states of a circuit breaker

A circuit breaker is named after an electrical circuit breaker, the switch in your fuse box that trips and cuts power when it detects a dangerous surge.

The software version borrows the same idea and the same three states.

1. Closed, the normal state where calls pass through as usual
2. Open, the tripped state where calls fail immediately without being attempted
3. Half Open, a cautious in between state where a few test calls are allowed through

![State machine diagram showing Closed, Open and Half Open states of a circuit breaker with labeled transitions](../images/circuit-breaker/1783495077890-189258274.png)

> **Think of it as a switch, not a filter**
> 
> A circuit breaker does not decide whether an individual request is good or bad. It only tracks whether the underlying call has been succeeding or failing recently, and switches state based on that history.

---

## 3. The Closed state, calls go through normally

Closed is the default and healthy state. Every request that comes in results in a real call to the downstream service.

While in this state, the breaker keeps a running count of recent failures. A timeout, a thrown exception, or an error response from the downstream service all count as a failure.

![Flowchart of the Closed state showing a request calling the downstream service, a failure count reset on success, and an incremented count on failure while staying below the threshold](../images/circuit-breaker/1783512283392-122956136.png)

#### Counting failures

Most implementations use either a simple rolling count of the last N calls, or a sliding time window, say the last ten seconds, to decide the current failure rate.

#### Tripping the breaker

As long as the failure count or failure rate stays under the configured threshold, the breaker stays Closed and nothing changes for the caller.

The moment failures cross that threshold, the breaker trips and moves to Open.

---

## 4. The Open state, calls fail fast without even trying

Once the breaker is Open, it stops calling the downstream service entirely. Every request during this state is rejected immediately, usually with a specific exception or a fallback value.

![Flowchart of a request arriving while the breaker is Open, showing the call rejected immediately with the downstream service never reached and a fallback returned](../images/circuit-breaker/1783512284888-900058530.png)

#### Fail fast, not fail slow

This is the whole point of the pattern. Instead of every caller waiting out a timeout against a service that is not answering, they get an instant, predictable failure.

#### The reset timeout

The breaker does not stay Open forever. It holds a reset timeout, for example thirty seconds, after which it assumes enough time has passed that the downstream service might have recovered.

Once that timeout elapses, the breaker moves itself to Half Open to check.

> 🧪 **Why not just retry immediately**
> 
> If the breaker allowed calls through right after tripping, it would just recreate the exact overload that caused the failures in the first place. The reset timeout gives the downstream service breathing room.

---

## 5. The Half Open state, a cautious probe to test recovery

Half Open is a trial period. The breaker allows a small, limited number of calls through to the downstream service, instead of the full normal traffic.

![Flowchart of the Half Open state showing a limited test call sent after the reset timeout, closing the breaker on success and reopening it on failure](../images/circuit-breaker/1783512286385-526917160.png)

#### Why not just close it immediately

Going straight from Open back to Closed would mean throwing the full volume of traffic at a service that may still be recovering, which risks tripping the breaker again right away.

#### What happens to the test calls

If those test calls succeed, the breaker concludes the downstream service is healthy again and moves back to Closed, resuming normal traffic.

If even one of those test calls fails, the breaker assumes the service has not recovered yet, and it moves straight back to Open, restarting the reset timeout.

> **Limit concurrent test calls**
> 
> A common implementation detail is to allow only one or a handful of calls through while Half Open, and reject any others as if the breaker were still Open, until the trial calls resolve.

---

## 6. State transition rules, summarized

Putting the three states together gives us a small, predictable state machine with exactly four transitions.

| State | What happens to calls | How it exits this state |
|---|---|---|
| Closed | Calls pass through normally, failures are counted | Failures cross threshold, moves to Open |
| Open | Calls fail immediately, downstream is never called | Reset timeout elapses, moves to Half Open |
| Half Open | A limited number of test calls are allowed through | Test call succeeds, moves to Closed. Test call fails, moves back to Open |

- Closed to Open, triggered by failure count or failure rate crossing a threshold
- Open to Half Open, triggered by the reset timeout elapsing
- Half Open to Closed, triggered by a successful test call
- Half Open to Open, triggered by a failed test call

Notice there is no direct path from Closed to Half Open, and no direct path from Open to Closed. Every recovery has to pass through the probing step.

---

## 7. Implementing a basic circuit breaker

At its core, a circuit breaker is just a small state machine plus a few counters. Let us build one piece at a time.

#### Step one, the state and counters

We need to track the current state, a failure count, the timestamp of when the breaker last opened, and configuration for the threshold and reset timeout.

**javascript**

```javascript
class CircuitBreaker {
  constructor({ failureThreshold = 5, resetTimeoutMs = 30000 } = {}) {
    this.state = 'CLOSED';
    this.failureCount = 0;
    this.failureThreshold = failureThreshold;
    this.resetTimeoutMs = resetTimeoutMs;
    this.openedAt = null;
  }

  recordSuccess() {
    this.failureCount = 0;
    this.state = 'CLOSED';
  }

  recordFailure() {
    this.failureCount += 1;
    if (this.state === 'HALF_OPEN' || this.failureCount >= this.failureThreshold) {
      this.state = 'OPEN';
      this.openedAt = Date.now();
      this.failureCount = 0;
    }
  }
}

module.exports = { CircuitBreaker };
```

**python**

```python
import time


class CircuitBreaker:
    def __init__(self, failure_threshold=5, reset_timeout_ms=30000):
        self.state = "CLOSED"
        self.failure_count = 0
        self.failure_threshold = failure_threshold
        self.reset_timeout_ms = reset_timeout_ms
        self.opened_at = None

    def record_success(self):
        self.failure_count = 0
        self.state = "CLOSED"

    def record_failure(self):
        self.failure_count += 1
        if self.state == "HALF_OPEN" or self.failure_count >= self.failure_threshold:
            self.state = "OPEN"
            self.opened_at = time.time() * 1000
            self.failure_count = 0


if __name__ == "__main__":
    breaker = CircuitBreaker(failure_threshold=3)

    for i in range(1, 4):
        breaker.record_failure()
        print(f"after failure {i}: state={breaker.state}")

    breaker.record_success()
    print(f"after success: state={breaker.state}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        CircuitBreaker breaker = new CircuitBreaker(3, 30000);

        for (int i = 1; i <= 3; i++) {
            breaker.recordFailure();
            System.out.println("after failure " + i + ": state=" + breaker.getState());
        }

        breaker.recordSuccess();
        System.out.println("after success: state=" + breaker.getState());
    }
}

class CircuitBreaker {
    private String state = "CLOSED";
    private int failureCount = 0;
    private final int failureThreshold;
    private final long resetTimeoutMs;
    private long openedAt = 0;

    public CircuitBreaker(int failureThreshold, long resetTimeoutMs) {
        this.failureThreshold = failureThreshold;
        this.resetTimeoutMs = resetTimeoutMs;
    }

    public void recordSuccess() {
        this.failureCount = 0;
        this.state = "CLOSED";
    }

    public void recordFailure() {
        this.failureCount++;
        if (state.equals("HALF_OPEN") || failureCount >= failureThreshold) {
            this.state = "OPEN";
            this.openedAt = System.currentTimeMillis();
            this.failureCount = 0;
        }
    }

    public String getState() {
        return state;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <chrono>

class CircuitBreaker {
public:
    CircuitBreaker(int failureThreshold, long long resetTimeoutMs)
        : state("CLOSED"), failureCount(0), failureThreshold(failureThreshold),
          resetTimeoutMs(resetTimeoutMs), openedAt(0) {}

    void recordSuccess() {
        failureCount = 0;
        state = "CLOSED";
    }

    void recordFailure() {
        failureCount++;
        if (state == "HALF_OPEN" || failureCount >= failureThreshold) {
            state = "OPEN";
            openedAt = currentMillis();
            failureCount = 0;
        }
    }

    std::string getState() const {
        return state;
    }

private:
    static long long currentMillis() {
        using namespace std::chrono;
        return duration_cast<milliseconds>(system_clock::now().time_since_epoch()).count();
    }

    std::string state;
    int failureCount;
    int failureThreshold;
    long long resetTimeoutMs;
    long long openedAt;
};

int main() {
    CircuitBreaker breaker(3, 30000);

    for (int i = 1; i <= 3; i++) {
        breaker.recordFailure();
        std::cout << "after failure " << i << ": state=" << breaker.getState() << std::endl;
    }

    breaker.recordSuccess();
    std::cout << "after success: state=" << breaker.getState() << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;

public class CircuitBreaker
{
    private string state = "CLOSED";
    private int failureCount = 0;
    private readonly int failureThreshold;
    private readonly long resetTimeoutMs;
    private long openedAt = 0;

    public CircuitBreaker(int failureThreshold, long resetTimeoutMs)
    {
        this.failureThreshold = failureThreshold;
        this.resetTimeoutMs = resetTimeoutMs;
    }

    public void RecordSuccess()
    {
        failureCount = 0;
        state = "CLOSED";
    }

    public void RecordFailure()
    {
        failureCount++;
        if (state == "HALF_OPEN" || failureCount >= failureThreshold)
        {
            state = "OPEN";
            openedAt = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds();
            failureCount = 0;
        }
    }

    public string GetState()
    {
        return state;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        CircuitBreaker breaker = new CircuitBreaker(3, 30000);

        for (int i = 1; i <= 3; i++)
        {
            breaker.RecordFailure();
            Console.WriteLine("after failure " + i + ": state=" + breaker.GetState());
        }

        breaker.RecordSuccess();
        Console.WriteLine("after success: state=" + breaker.GetState());
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type CircuitBreaker struct {
	state            string
	failureCount     int
	failureThreshold int
	resetTimeoutMs   int64
	openedAt         int64
}

func NewCircuitBreaker(failureThreshold int, resetTimeoutMs int64) *CircuitBreaker {
	return &CircuitBreaker{state: "CLOSED", failureThreshold: failureThreshold, resetTimeoutMs: resetTimeoutMs}
}

func currentMillis() int64 {
	return time.Now().UnixNano() / int64(time.Millisecond)
}

func (b *CircuitBreaker) RecordSuccess() {
	b.failureCount = 0
	b.state = "CLOSED"
}

func (b *CircuitBreaker) RecordFailure() {
	b.failureCount++
	if b.state == "HALF_OPEN" || b.failureCount >= b.failureThreshold {
		b.state = "OPEN"
		b.openedAt = currentMillis()
		b.failureCount = 0
	}
}

func (b *CircuitBreaker) GetState() string {
	return b.state
}

func main() {
	breaker := NewCircuitBreaker(3, 30000)

	for i := 1; i <= 3; i++ {
		breaker.RecordFailure()
		fmt.Printf("after failure %d: state=%s\n", i, breaker.GetState())
	}

	breaker.RecordSuccess()
	fmt.Println("after success: state=" + breaker.GetState())
}
```

#### Step two, deciding whether the reset timeout has elapsed

The breaker needs a way to check whether enough time has passed since it opened, so it can move itself into Half Open.

**javascript**

```javascript
// add this method to CircuitBreaker
CircuitBreaker.prototype.canAttempt = function () {
  if (this.state === 'CLOSED') return true;
  if (this.state === 'OPEN') {
    const elapsed = Date.now() - this.openedAt;
    if (elapsed >= this.resetTimeoutMs) {
      this.state = 'HALF_OPEN';
      return true;
    }
    return false;
  }
  // HALF_OPEN, allow the probe call
  return true;
};
```

**python**

```python
import time


class CircuitBreaker:
    def __init__(self, failure_threshold=5, reset_timeout_ms=30000):
        self.state = "CLOSED"
        self.failure_count = 0
        self.failure_threshold = failure_threshold
        self.reset_timeout_ms = reset_timeout_ms
        self.opened_at = None

    def record_success(self):
        self.failure_count = 0
        self.state = "CLOSED"

    def record_failure(self):
        self.failure_count += 1
        if self.state == "HALF_OPEN" or self.failure_count >= self.failure_threshold:
            self.state = "OPEN"
            self.opened_at = time.time() * 1000
            self.failure_count = 0

    def can_attempt(self):
        if self.state == "CLOSED":
            return True
        if self.state == "OPEN":
            elapsed = time.time() * 1000 - self.opened_at
            if elapsed >= self.reset_timeout_ms:
                self.state = "HALF_OPEN"
                return True
            return False
        return True


if __name__ == "__main__":
    breaker = CircuitBreaker(failure_threshold=1, reset_timeout_ms=100)

    breaker.record_failure()
    print(f"right after tripping: state={breaker.state} canAttempt={str(breaker.can_attempt()).lower()}")

    time.sleep(0.15)
    allowed = breaker.can_attempt()
    print(f"after reset timeout: canAttempt={str(allowed).lower()} state={breaker.state}")
```

**java**

```java
public class Main {
    public static void main(String[] args) throws InterruptedException {
        CircuitBreaker breaker = new CircuitBreaker(1, 100);

        breaker.recordFailure();
        System.out.println("right after tripping: state=" + breaker.getState() + " canAttempt=" + breaker.canAttempt());

        Thread.sleep(150);
        boolean allowed = breaker.canAttempt();
        System.out.println("after reset timeout: canAttempt=" + allowed + " state=" + breaker.getState());
    }
}

class CircuitBreaker {
    private String state = "CLOSED";
    private int failureCount = 0;
    private final int failureThreshold;
    private final long resetTimeoutMs;
    private long openedAt = 0;

    public CircuitBreaker(int failureThreshold, long resetTimeoutMs) {
        this.failureThreshold = failureThreshold;
        this.resetTimeoutMs = resetTimeoutMs;
    }

    public void recordSuccess() {
        this.failureCount = 0;
        this.state = "CLOSED";
    }

    public void recordFailure() {
        this.failureCount++;
        if (state.equals("HALF_OPEN") || failureCount >= failureThreshold) {
            this.state = "OPEN";
            this.openedAt = System.currentTimeMillis();
            this.failureCount = 0;
        }
    }

    public boolean canAttempt() {
        if (state.equals("CLOSED")) return true;
        if (state.equals("OPEN")) {
            long elapsed = System.currentTimeMillis() - openedAt;
            if (elapsed >= resetTimeoutMs) {
                state = "HALF_OPEN";
                return true;
            }
            return false;
        }
        return true;
    }

    public String getState() {
        return state;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <chrono>
#include <thread>

class CircuitBreaker {
public:
    CircuitBreaker(int failureThreshold, long long resetTimeoutMs)
        : state("CLOSED"), failureCount(0), failureThreshold(failureThreshold),
          resetTimeoutMs(resetTimeoutMs), openedAt(0) {}

    void recordSuccess() {
        failureCount = 0;
        state = "CLOSED";
    }

    void recordFailure() {
        failureCount++;
        if (state == "HALF_OPEN" || failureCount >= failureThreshold) {
            state = "OPEN";
            openedAt = currentMillis();
            failureCount = 0;
        }
    }

    bool canAttempt() {
        if (state == "CLOSED") return true;
        if (state == "OPEN") {
            long long elapsed = currentMillis() - openedAt;
            if (elapsed >= resetTimeoutMs) {
                state = "HALF_OPEN";
                return true;
            }
            return false;
        }
        return true;
    }

    std::string getState() const {
        return state;
    }

private:
    static long long currentMillis() {
        using namespace std::chrono;
        return duration_cast<milliseconds>(system_clock::now().time_since_epoch()).count();
    }

    std::string state;
    int failureCount;
    int failureThreshold;
    long long resetTimeoutMs;
    long long openedAt;
};

int main() {
    std::cout << std::boolalpha;
    CircuitBreaker breaker(1, 100);

    breaker.recordFailure();
    std::string stateNow = breaker.getState();
    bool canAttemptNow = breaker.canAttempt();
    std::cout << "right after tripping: state=" << stateNow
              << " canAttempt=" << canAttemptNow << std::endl;

    std::this_thread::sleep_for(std::chrono::milliseconds(150));
    bool allowed = breaker.canAttempt();
    std::cout << "after reset timeout: canAttempt=" << allowed
              << " state=" << breaker.getState() << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Threading;

public class CircuitBreaker
{
    private string state = "CLOSED";
    private int failureCount = 0;
    private readonly int failureThreshold;
    private readonly long resetTimeoutMs;
    private long openedAt = 0;

    public CircuitBreaker(int failureThreshold, long resetTimeoutMs)
    {
        this.failureThreshold = failureThreshold;
        this.resetTimeoutMs = resetTimeoutMs;
    }

    private static long CurrentMillis()
    {
        return DateTimeOffset.UtcNow.ToUnixTimeMilliseconds();
    }

    public void RecordSuccess()
    {
        failureCount = 0;
        state = "CLOSED";
    }

    public void RecordFailure()
    {
        failureCount++;
        if (state == "HALF_OPEN" || failureCount >= failureThreshold)
        {
            state = "OPEN";
            openedAt = CurrentMillis();
            failureCount = 0;
        }
    }

    public bool CanAttempt()
    {
        if (state == "CLOSED") return true;
        if (state == "OPEN")
        {
            long elapsed = CurrentMillis() - openedAt;
            if (elapsed >= resetTimeoutMs)
            {
                state = "HALF_OPEN";
                return true;
            }
            return false;
        }
        return true;
    }

    public string GetState()
    {
        return state;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        CircuitBreaker breaker = new CircuitBreaker(1, 100);

        breaker.RecordFailure();
        string stateNow = breaker.GetState();
        bool canAttemptNow = breaker.CanAttempt();
        Console.WriteLine("right after tripping: state=" + stateNow + " canAttempt=" + (canAttemptNow ? "true" : "false"));

        Thread.Sleep(150);
        bool allowed = breaker.CanAttempt();
        Console.WriteLine("after reset timeout: canAttempt=" + (allowed ? "true" : "false") + " state=" + breaker.GetState());
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type CircuitBreaker struct {
	state            string
	failureCount     int
	failureThreshold int
	resetTimeoutMs   int64
	openedAt         int64
}

func NewCircuitBreaker(failureThreshold int, resetTimeoutMs int64) *CircuitBreaker {
	return &CircuitBreaker{state: "CLOSED", failureThreshold: failureThreshold, resetTimeoutMs: resetTimeoutMs}
}

func currentMillis() int64 {
	return time.Now().UnixNano() / int64(time.Millisecond)
}

func (b *CircuitBreaker) RecordSuccess() {
	b.failureCount = 0
	b.state = "CLOSED"
}

func (b *CircuitBreaker) RecordFailure() {
	b.failureCount++
	if b.state == "HALF_OPEN" || b.failureCount >= b.failureThreshold {
		b.state = "OPEN"
		b.openedAt = currentMillis()
		b.failureCount = 0
	}
}

func (b *CircuitBreaker) CanAttempt() bool {
	if b.state == "CLOSED" {
		return true
	}
	if b.state == "OPEN" {
		elapsed := currentMillis() - b.openedAt
		if elapsed >= b.resetTimeoutMs {
			b.state = "HALF_OPEN"
			return true
		}
		return false
	}
	return true
}

func (b *CircuitBreaker) GetState() string {
	return b.state
}

func main() {
	breaker := NewCircuitBreaker(1, 100)

	breaker.RecordFailure()
	stateNow := breaker.GetState()
	canAttemptNow := breaker.CanAttempt()
	fmt.Printf("right after tripping: state=%s canAttempt=%t\n", stateNow, canAttemptNow)

	time.Sleep(150 * time.Millisecond)
	allowed := breaker.CanAttempt()
	fmt.Printf("after reset timeout: canAttempt=%t state=%s\n", allowed, breaker.GetState())
}
```

> **Keep the state machine tiny**
> 
> Resist the urge to add extra states. Closed, Open and Half Open cover the pattern completely. Anything else, like separate counters for different error types, can live outside the state machine as configuration.

---

## 8. Wrapping the actual call, checking state before calling through

The state machine alone does nothing. The important part is the wrapper function that every caller goes through instead of calling the downstream service directly.

#### The call wrapping logic

Before attempting the real call, we ask the breaker if it is allowed. If not, we fail immediately or return a fallback. If yes, we make the call and report the outcome back to the breaker.

**javascript**

```javascript
async function callThroughBreaker(breaker, fn, fallback) {
  if (!breaker.canAttempt()) {
    if (fallback) return fallback();
    throw new Error('Circuit is open, call rejected without attempting it');
  }

  try {
    const result = await fn();
    breaker.recordSuccess();
    return result;
  } catch (err) {
    breaker.recordFailure();
    throw err;
  }
}

module.exports = { callThroughBreaker };
```

**python**

```python
import time


class CircuitBreaker:
    def __init__(self, failure_threshold=5, reset_timeout_ms=30000):
        self.state = "CLOSED"
        self.failure_count = 0
        self.failure_threshold = failure_threshold
        self.reset_timeout_ms = reset_timeout_ms
        self.opened_at = None

    def record_success(self):
        self.failure_count = 0
        self.state = "CLOSED"

    def record_failure(self):
        self.failure_count += 1
        if self.state == "HALF_OPEN" or self.failure_count >= self.failure_threshold:
            self.state = "OPEN"
            self.opened_at = time.time() * 1000
            self.failure_count = 0

    def can_attempt(self):
        if self.state == "CLOSED":
            return True
        if self.state == "OPEN":
            elapsed = time.time() * 1000 - self.opened_at
            if elapsed >= self.reset_timeout_ms:
                self.state = "HALF_OPEN"
                return True
            return False
        return True


def call_through_breaker(breaker, fn, fallback=None):
    if not breaker.can_attempt():
        if fallback:
            return fallback()
        raise RuntimeError("Circuit is open, call rejected without attempting it")

    try:
        result = fn()
        breaker.record_success()
        return result
    except Exception as err:
        breaker.record_failure()
        raise err


def format_value(value):
    if value is None:
        return "null"
    if isinstance(value, bool):
        return "true" if value else "false"
    return str(value)


def format_map(data):
    return "{" + ", ".join(f"{k}={format_value(data[k])}" for k in sorted(data)) + "}"


def risky_call():
    raise RuntimeError("downstream timeout")


def fallback_call():
    return {"cached": True}


def main():
    breaker = CircuitBreaker(failure_threshold=1)

    try:
        result = call_through_breaker(breaker, risky_call, fallback_call)
        print(f"first call result: {format_map(result)}")
    except Exception as err:
        print(f"first call error: {err}")

    result = call_through_breaker(breaker, risky_call, fallback_call)
    print(f"second call result: {format_map(result)} state={breaker.state}")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.Map;
import java.util.concurrent.Callable;
import java.util.function.Supplier;

public class Main {
    public static void main(String[] args) throws Exception {
        CircuitBreaker breaker = new CircuitBreaker(1, 30000);
        BreakerCaller caller = new BreakerCaller();

        Callable<Map<String, Object>> riskyCall = () -> {
            throw new RuntimeException("downstream timeout");
        };
        Supplier<Map<String, Object>> fallbackCall = () -> Map.of("cached", true);

        try {
            Map<String, Object> result = caller.callThroughBreaker(breaker, riskyCall, fallbackCall);
            System.out.println("first call result: " + result);
        } catch (Exception err) {
            System.out.println("first call error: " + err.getMessage());
        }

        Map<String, Object> result = caller.callThroughBreaker(breaker, riskyCall, fallbackCall);
        System.out.println("second call result: " + result + " state=" + breaker.getState());
    }
}

class CircuitBreaker {
    private String state = "CLOSED";
    private int failureCount = 0;
    private final int failureThreshold;
    private final long resetTimeoutMs;
    private long openedAt = 0;

    public CircuitBreaker(int failureThreshold, long resetTimeoutMs) {
        this.failureThreshold = failureThreshold;
        this.resetTimeoutMs = resetTimeoutMs;
    }

    public void recordSuccess() {
        this.failureCount = 0;
        this.state = "CLOSED";
    }

    public void recordFailure() {
        this.failureCount++;
        if (state.equals("HALF_OPEN") || failureCount >= failureThreshold) {
            this.state = "OPEN";
            this.openedAt = System.currentTimeMillis();
            this.failureCount = 0;
        }
    }

    public boolean canAttempt() {
        if (state.equals("CLOSED")) return true;
        if (state.equals("OPEN")) {
            long elapsed = System.currentTimeMillis() - openedAt;
            if (elapsed >= resetTimeoutMs) {
                state = "HALF_OPEN";
                return true;
            }
            return false;
        }
        return true;
    }

    public String getState() {
        return state;
    }
}

class BreakerCaller {
    public <T> T callThroughBreaker(CircuitBreaker breaker, Callable<T> fn, Supplier<T> fallback) throws Exception {
        if (!breaker.canAttempt()) {
            if (fallback != null) return fallback.get();
            throw new IllegalStateException("Circuit is open, call rejected without attempting it");
        }

        try {
            T result = fn.call();
            breaker.recordSuccess();
            return result;
        } catch (Exception err) {
            breaker.recordFailure();
            throw err;
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <functional>
#include <stdexcept>
#include <chrono>

class CircuitBreaker {
public:
    CircuitBreaker(int failureThreshold, long long resetTimeoutMs)
        : state("CLOSED"), failureCount(0), failureThreshold(failureThreshold),
          resetTimeoutMs(resetTimeoutMs), openedAt(0) {}

    void recordSuccess() {
        failureCount = 0;
        state = "CLOSED";
    }

    void recordFailure() {
        failureCount++;
        if (state == "HALF_OPEN" || failureCount >= failureThreshold) {
            state = "OPEN";
            openedAt = currentMillis();
            failureCount = 0;
        }
    }

    bool canAttempt() {
        if (state == "CLOSED") return true;
        if (state == "OPEN") {
            long long elapsed = currentMillis() - openedAt;
            if (elapsed >= resetTimeoutMs) {
                state = "HALF_OPEN";
                return true;
            }
            return false;
        }
        return true;
    }

    std::string getState() const {
        return state;
    }

private:
    static long long currentMillis() {
        using namespace std::chrono;
        return duration_cast<milliseconds>(system_clock::now().time_since_epoch()).count();
    }

    std::string state;
    int failureCount;
    int failureThreshold;
    long long resetTimeoutMs;
    long long openedAt;
};

template <typename T>
T callThroughBreaker(CircuitBreaker& breaker, const std::function<T()>& fn, const std::function<T()>& fallback) {
    if (!breaker.canAttempt()) {
        if (fallback) return fallback();
        throw std::runtime_error("Circuit is open, call rejected without attempting it");
    }

    try {
        T result = fn();
        breaker.recordSuccess();
        return result;
    } catch (const std::exception&) {
        breaker.recordFailure();
        throw;
    }
}

int main() {
    CircuitBreaker breaker(1, 30000);

    std::function<std::string()> riskyCall = []() -> std::string {
        throw std::runtime_error("downstream timeout");
    };
    std::function<std::string()> fallbackCall = []() -> std::string {
        return "{cached=true}";
    };

    try {
        std::string result = callThroughBreaker<std::string>(breaker, riskyCall, fallbackCall);
        std::cout << "first call result: " << result << std::endl;
    } catch (const std::exception& err) {
        std::cout << "first call error: " << err.what() << std::endl;
    }

    std::string result = callThroughBreaker<std::string>(breaker, riskyCall, fallbackCall);
    std::cout << "second call result: " << result << " state=" << breaker.getState() << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

public class CircuitBreaker
{
    private string state = "CLOSED";
    private int failureCount = 0;
    private readonly int failureThreshold;
    private readonly long resetTimeoutMs;
    private long openedAt = 0;

    public CircuitBreaker(int failureThreshold, long resetTimeoutMs)
    {
        this.failureThreshold = failureThreshold;
        this.resetTimeoutMs = resetTimeoutMs;
    }

    private static long CurrentMillis()
    {
        return DateTimeOffset.UtcNow.ToUnixTimeMilliseconds();
    }

    public void RecordSuccess()
    {
        failureCount = 0;
        state = "CLOSED";
    }

    public void RecordFailure()
    {
        failureCount++;
        if (state == "HALF_OPEN" || failureCount >= failureThreshold)
        {
            state = "OPEN";
            openedAt = CurrentMillis();
            failureCount = 0;
        }
    }

    public bool CanAttempt()
    {
        if (state == "CLOSED") return true;
        if (state == "OPEN")
        {
            long elapsed = CurrentMillis() - openedAt;
            if (elapsed >= resetTimeoutMs)
            {
                state = "HALF_OPEN";
                return true;
            }
            return false;
        }
        return true;
    }

    public string GetState()
    {
        return state;
    }
}

public class BreakerCaller
{
    public T CallThroughBreaker<T>(CircuitBreaker breaker, Func<T> fn, Func<T> fallback)
    {
        if (!breaker.CanAttempt())
        {
            if (fallback != null) return fallback();
            throw new InvalidOperationException("Circuit is open, call rejected without attempting it");
        }

        try
        {
            T result = fn();
            breaker.RecordSuccess();
            return result;
        }
        catch (Exception)
        {
            breaker.RecordFailure();
            throw;
        }
    }
}

public class Program
{
    static string FormatValue(object value)
    {
        if (value == null) return "null";
        if (value is bool) return (bool)value ? "true" : "false";
        return value.ToString();
    }

    static string FormatMap(IDictionary<string, object> map)
    {
        return "{" + string.Join(", ", map.Keys.OrderBy(k => k, StringComparer.Ordinal).Select(k => k + "=" + FormatValue(map[k]))) + "}";
    }

    public static void Main(string[] args)
    {
        CircuitBreaker breaker = new CircuitBreaker(1, 30000);
        BreakerCaller caller = new BreakerCaller();

        Func<Dictionary<string, object>> riskyCall = () =>
        {
            throw new Exception("downstream timeout");
        };
        Func<Dictionary<string, object>> fallbackCall = () => new Dictionary<string, object> { { "cached", true } };

        try
        {
            Dictionary<string, object> first = caller.CallThroughBreaker(breaker, riskyCall, fallbackCall);
            Console.WriteLine("first call result: " + FormatMap(first));
        }
        catch (Exception err)
        {
            Console.WriteLine("first call error: " + err.Message);
        }

        Dictionary<string, object> result = caller.CallThroughBreaker(breaker, riskyCall, fallbackCall);
        Console.WriteLine("second call result: " + FormatMap(result) + " state=" + breaker.GetState());
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"sort"
	"strings"
	"time"
)

type CircuitBreaker struct {
	state            string
	failureCount     int
	failureThreshold int
	resetTimeoutMs   int64
	openedAt         int64
}

func NewCircuitBreaker(failureThreshold int, resetTimeoutMs int64) *CircuitBreaker {
	return &CircuitBreaker{state: "CLOSED", failureThreshold: failureThreshold, resetTimeoutMs: resetTimeoutMs}
}

func currentMillis() int64 {
	return time.Now().UnixNano() / int64(time.Millisecond)
}

func (b *CircuitBreaker) RecordSuccess() {
	b.failureCount = 0
	b.state = "CLOSED"
}

func (b *CircuitBreaker) RecordFailure() {
	b.failureCount++
	if b.state == "HALF_OPEN" || b.failureCount >= b.failureThreshold {
		b.state = "OPEN"
		b.openedAt = currentMillis()
		b.failureCount = 0
	}
}

func (b *CircuitBreaker) CanAttempt() bool {
	if b.state == "CLOSED" {
		return true
	}
	if b.state == "OPEN" {
		elapsed := currentMillis() - b.openedAt
		if elapsed >= b.resetTimeoutMs {
			b.state = "HALF_OPEN"
			return true
		}
		return false
	}
	return true
}

func (b *CircuitBreaker) GetState() string {
	return b.state
}

type BreakerCaller struct{}

func (c *BreakerCaller) CallThroughBreaker(breaker *CircuitBreaker, fn func() (interface{}, error), fallback func() interface{}) (interface{}, error) {
	if !breaker.CanAttempt() {
		if fallback != nil {
			return fallback(), nil
		}
		return nil, errors.New("Circuit is open, call rejected without attempting it")
	}

	result, err := fn()
	if err != nil {
		breaker.RecordFailure()
		return nil, err
	}
	breaker.RecordSuccess()
	return result, nil
}

func formatValue(value interface{}) string {
	if value == nil {
		return "null"
	}
	return fmt.Sprint(value)
}

func formatMap(m map[string]interface{}) string {
	keys := make([]string, 0, len(m))
	for k := range m {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	parts := make([]string, 0, len(keys))
	for _, k := range keys {
		parts = append(parts, k+"="+formatValue(m[k]))
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

func main() {
	breaker := NewCircuitBreaker(1, 30000)
	caller := &BreakerCaller{}

	riskyCall := func() (interface{}, error) {
		return nil, errors.New("downstream timeout")
	}
	fallbackCall := func() interface{} {
		return map[string]interface{}{"cached": true}
	}

	first, err := caller.CallThroughBreaker(breaker, riskyCall, fallbackCall)
	if err != nil {
		fmt.Println("first call error: " + err.Error())
	} else {
		fmt.Println("first call result: " + formatMap(first.(map[string]interface{})))
	}

	result, err := caller.CallThroughBreaker(breaker, riskyCall, fallbackCall)
	if err != nil {
		fmt.Println("second call error: " + err.Error())
		return
	}
	fmt.Println("second call result: " + formatMap(result.(map[string]interface{})) + " state=" + breaker.GetState())
}
```

This wrapper is the only place callers interact with the breaker. The rest of your code just calls callThroughBreaker instead of calling the flaky service directly.

---

## 9. A worked example, wrapping a flaky service call

Let us put it together with a fake service that fails on purpose for a while, then recovers, so we can watch the breaker trip and reset.

#### The flaky service

Imagine an inventory service that starts throwing errors for a stretch of calls, then goes back to responding normally.

**javascript**

```javascript
let callCount = 0;
async function flakyInventoryService() {
  callCount += 1;
  // fails for calls 3 through 7, recovers after that
  if (callCount >= 3 && callCount <= 7) {
    throw new Error('inventory service timeout');
  }
  return { itemId: 'sku-42', inStock: true };
}

async function demo() {
  const breaker = new CircuitBreaker({ failureThreshold: 3, resetTimeoutMs: 2000 });

  for (let i = 1; i <= 10; i++) {
    try {
      const result = await callThroughBreaker(breaker, flakyInventoryService, () => ({ inStock: null, cached: true }));
      console.log(`call ${i}: state=${breaker.state} result=${JSON.stringify(result)}`);
    } catch (err) {
      console.log(`call ${i}: state=${breaker.state} error=${err.message}`);
    }
    // wait a bit before some calls to let the reset timeout elapse
    if (i === 8) await new Promise((r) => setTimeout(r, 2100));
  }
}

demo();
```

**python**

```python
import time


class CircuitBreaker:
    def __init__(self, failure_threshold=5, reset_timeout_ms=30000):
        self.state = "CLOSED"
        self.failure_count = 0
        self.failure_threshold = failure_threshold
        self.reset_timeout_ms = reset_timeout_ms
        self.opened_at = None

    def record_success(self):
        self.failure_count = 0
        self.state = "CLOSED"

    def record_failure(self):
        self.failure_count += 1
        if self.state == "HALF_OPEN" or self.failure_count >= self.failure_threshold:
            self.state = "OPEN"
            self.opened_at = time.time() * 1000
            self.failure_count = 0

    def can_attempt(self):
        if self.state == "CLOSED":
            return True
        if self.state == "OPEN":
            elapsed = time.time() * 1000 - self.opened_at
            if elapsed >= self.reset_timeout_ms:
                self.state = "HALF_OPEN"
                return True
            return False
        return True


def call_through_breaker(breaker, fn, fallback=None):
    if not breaker.can_attempt():
        if fallback:
            return fallback()
        raise RuntimeError("Circuit is open, call rejected without attempting it")

    try:
        result = fn()
        breaker.record_success()
        return result
    except Exception as err:
        breaker.record_failure()
        raise err


def format_value(value):
    if value is None:
        return "null"
    if isinstance(value, bool):
        return "true" if value else "false"
    return str(value)


def format_map(data):
    return "{" + ", ".join(f"{k}={format_value(data[k])}" for k in sorted(data)) + "}"


def flaky_inventory_service(call_index):
    if 3 <= call_index <= 7:
        raise RuntimeError("inventory service timeout")
    return {"itemId": "sku-42", "inStock": True}


def fallback_response():
    return {"inStock": None, "cached": True}


def main():
    breaker = CircuitBreaker(failure_threshold=3, reset_timeout_ms=200)

    for i in range(1, 11):
        try:
            result = call_through_breaker(breaker, lambda i=i: flaky_inventory_service(i), fallback_response)
            print(f"call {i}: state={breaker.state} result={format_map(result)}")
        except Exception as err:
            print(f"call {i}: state={breaker.state} error={err}")
        if i == 8:
            time.sleep(0.25)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.Map;
import java.util.TreeMap;
import java.util.concurrent.Callable;
import java.util.function.Supplier;

public class Main {
    static Map<String, Object> flakyInventoryService(int callIndex) {
        if (callIndex >= 3 && callIndex <= 7) {
            throw new RuntimeException("inventory service timeout");
        }
        Map<String, Object> result = new TreeMap<>();
        result.put("itemId", "sku-42");
        result.put("inStock", true);
        return result;
    }

    public static void main(String[] args) throws Exception {
        CircuitBreaker breaker = new CircuitBreaker(3, 200);
        BreakerCaller caller = new BreakerCaller();

        for (int i = 1; i <= 10; i++) {
            final int callIndex = i;
            try {
                Map<String, Object> result = caller.callThroughBreaker(breaker,
                    () -> flakyInventoryService(callIndex),
                    () -> {
                        Map<String, Object> fallback = new TreeMap<>();
                        fallback.put("inStock", null);
                        fallback.put("cached", true);
                        return fallback;
                    });
                System.out.println("call " + i + ": state=" + breaker.getState() + " result=" + result);
            } catch (Exception err) {
                System.out.println("call " + i + ": state=" + breaker.getState() + " error=" + err.getMessage());
            }
            if (i == 8) Thread.sleep(250);
        }
    }
}

class CircuitBreaker {
    private String state = "CLOSED";
    private int failureCount = 0;
    private final int failureThreshold;
    private final long resetTimeoutMs;
    private long openedAt = 0;

    public CircuitBreaker(int failureThreshold, long resetTimeoutMs) {
        this.failureThreshold = failureThreshold;
        this.resetTimeoutMs = resetTimeoutMs;
    }

    public void recordSuccess() {
        this.failureCount = 0;
        this.state = "CLOSED";
    }

    public void recordFailure() {
        this.failureCount++;
        if (state.equals("HALF_OPEN") || failureCount >= failureThreshold) {
            this.state = "OPEN";
            this.openedAt = System.currentTimeMillis();
            this.failureCount = 0;
        }
    }

    public boolean canAttempt() {
        if (state.equals("CLOSED")) return true;
        if (state.equals("OPEN")) {
            long elapsed = System.currentTimeMillis() - openedAt;
            if (elapsed >= resetTimeoutMs) {
                state = "HALF_OPEN";
                return true;
            }
            return false;
        }
        return true;
    }

    public String getState() {
        return state;
    }
}

class BreakerCaller {
    public <T> T callThroughBreaker(CircuitBreaker breaker, Callable<T> fn, Supplier<T> fallback) throws Exception {
        if (!breaker.canAttempt()) {
            if (fallback != null) return fallback.get();
            throw new IllegalStateException("Circuit is open, call rejected without attempting it");
        }

        try {
            T result = fn.call();
            breaker.recordSuccess();
            return result;
        } catch (Exception err) {
            breaker.recordFailure();
            throw err;
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <functional>
#include <stdexcept>
#include <chrono>
#include <thread>

class CircuitBreaker {
public:
    CircuitBreaker(int failureThreshold, long long resetTimeoutMs)
        : state("CLOSED"), failureCount(0), failureThreshold(failureThreshold),
          resetTimeoutMs(resetTimeoutMs), openedAt(0) {}

    void recordSuccess() {
        failureCount = 0;
        state = "CLOSED";
    }

    void recordFailure() {
        failureCount++;
        if (state == "HALF_OPEN" || failureCount >= failureThreshold) {
            state = "OPEN";
            openedAt = currentMillis();
            failureCount = 0;
        }
    }

    bool canAttempt() {
        if (state == "CLOSED") return true;
        if (state == "OPEN") {
            long long elapsed = currentMillis() - openedAt;
            if (elapsed >= resetTimeoutMs) {
                state = "HALF_OPEN";
                return true;
            }
            return false;
        }
        return true;
    }

    std::string getState() const {
        return state;
    }

private:
    static long long currentMillis() {
        using namespace std::chrono;
        return duration_cast<milliseconds>(system_clock::now().time_since_epoch()).count();
    }

    std::string state;
    int failureCount;
    int failureThreshold;
    long long resetTimeoutMs;
    long long openedAt;
};

struct InventoryResult {
    bool cached = false;
    std::string itemId;
    bool inStock = false;
};

std::ostream& operator<<(std::ostream& os, const InventoryResult& r) {
    if (r.cached) {
        os << "{cached=true, inStock=null}";
    } else {
        os << "{inStock=" << (r.inStock ? "true" : "false") << ", itemId=" << r.itemId << "}";
    }
    return os;
}

template <typename T>
T callThroughBreaker(CircuitBreaker& breaker, const std::function<T()>& fn, const std::function<T()>& fallback) {
    if (!breaker.canAttempt()) {
        if (fallback) return fallback();
        throw std::runtime_error("Circuit is open, call rejected without attempting it");
    }

    try {
        T result = fn();
        breaker.recordSuccess();
        return result;
    } catch (const std::exception&) {
        breaker.recordFailure();
        throw;
    }
}

InventoryResult flakyInventoryService(int callIndex) {
    if (callIndex >= 3 && callIndex <= 7) {
        throw std::runtime_error("inventory service timeout");
    }
    InventoryResult r;
    r.itemId = "sku-42";
    r.inStock = true;
    return r;
}

int main() {
    CircuitBreaker breaker(3, 200);

    for (int i = 1; i <= 10; i++) {
        std::function<InventoryResult()> risky = [i]() { return flakyInventoryService(i); };
        std::function<InventoryResult()> fallback = []() {
            InventoryResult r;
            r.cached = true;
            return r;
        };

        try {
            InventoryResult result = callThroughBreaker<InventoryResult>(breaker, risky, fallback);
            std::cout << "call " << i << ": state=" << breaker.getState() << " result=" << result << std::endl;
        } catch (const std::exception& err) {
            std::cout << "call " << i << ": state=" << breaker.getState() << " error=" << err.what() << std::endl;
        }
        if (i == 8) std::this_thread::sleep_for(std::chrono::milliseconds(250));
    }

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;

public class CircuitBreaker
{
    private string state = "CLOSED";
    private int failureCount = 0;
    private readonly int failureThreshold;
    private readonly long resetTimeoutMs;
    private long openedAt = 0;

    public CircuitBreaker(int failureThreshold, long resetTimeoutMs)
    {
        this.failureThreshold = failureThreshold;
        this.resetTimeoutMs = resetTimeoutMs;
    }

    private static long CurrentMillis()
    {
        return DateTimeOffset.UtcNow.ToUnixTimeMilliseconds();
    }

    public void RecordSuccess()
    {
        failureCount = 0;
        state = "CLOSED";
    }

    public void RecordFailure()
    {
        failureCount++;
        if (state == "HALF_OPEN" || failureCount >= failureThreshold)
        {
            state = "OPEN";
            openedAt = CurrentMillis();
            failureCount = 0;
        }
    }

    public bool CanAttempt()
    {
        if (state == "CLOSED") return true;
        if (state == "OPEN")
        {
            long elapsed = CurrentMillis() - openedAt;
            if (elapsed >= resetTimeoutMs)
            {
                state = "HALF_OPEN";
                return true;
            }
            return false;
        }
        return true;
    }

    public string GetState()
    {
        return state;
    }
}

public class BreakerCaller
{
    public T CallThroughBreaker<T>(CircuitBreaker breaker, Func<T> fn, Func<T> fallback)
    {
        if (!breaker.CanAttempt())
        {
            if (fallback != null) return fallback();
            throw new InvalidOperationException("Circuit is open, call rejected without attempting it");
        }

        try
        {
            T result = fn();
            breaker.RecordSuccess();
            return result;
        }
        catch (Exception)
        {
            breaker.RecordFailure();
            throw;
        }
    }
}

public class Program
{
    static string FormatValue(object value)
    {
        if (value == null) return "null";
        if (value is bool) return (bool)value ? "true" : "false";
        return value.ToString();
    }

    static string FormatMap(IDictionary<string, object> map)
    {
        return "{" + string.Join(", ", map.Keys.OrderBy(k => k, StringComparer.Ordinal).Select(k => k + "=" + FormatValue(map[k]))) + "}";
    }

    static Dictionary<string, object> FlakyInventoryService(int callIndex)
    {
        if (callIndex >= 3 && callIndex <= 7)
        {
            throw new Exception("inventory service timeout");
        }
        Dictionary<string, object> result = new Dictionary<string, object>();
        result["itemId"] = "sku-42";
        result["inStock"] = true;
        return result;
    }

    public static void Main(string[] args)
    {
        CircuitBreaker breaker = new CircuitBreaker(3, 200);
        BreakerCaller caller = new BreakerCaller();

        for (int i = 1; i <= 10; i++)
        {
            int callIndex = i;
            try
            {
                Dictionary<string, object> result = caller.CallThroughBreaker(breaker,
                    () => FlakyInventoryService(callIndex),
                    () =>
                    {
                        Dictionary<string, object> fallback = new Dictionary<string, object>();
                        fallback["inStock"] = null;
                        fallback["cached"] = true;
                        return fallback;
                    });
                Console.WriteLine("call " + i + ": state=" + breaker.GetState() + " result=" + FormatMap(result));
            }
            catch (Exception err)
            {
                Console.WriteLine("call " + i + ": state=" + breaker.GetState() + " error=" + err.Message);
            }
            if (i == 8) Thread.Sleep(250);
        }
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"sort"
	"strings"
	"time"
)

type CircuitBreaker struct {
	state            string
	failureCount     int
	failureThreshold int
	resetTimeoutMs   int64
	openedAt         int64
}

func NewCircuitBreaker(failureThreshold int, resetTimeoutMs int64) *CircuitBreaker {
	return &CircuitBreaker{state: "CLOSED", failureThreshold: failureThreshold, resetTimeoutMs: resetTimeoutMs}
}

func currentMillis() int64 {
	return time.Now().UnixNano() / int64(time.Millisecond)
}

func (b *CircuitBreaker) RecordSuccess() {
	b.failureCount = 0
	b.state = "CLOSED"
}

func (b *CircuitBreaker) RecordFailure() {
	b.failureCount++
	if b.state == "HALF_OPEN" || b.failureCount >= b.failureThreshold {
		b.state = "OPEN"
		b.openedAt = currentMillis()
		b.failureCount = 0
	}
}

func (b *CircuitBreaker) CanAttempt() bool {
	if b.state == "CLOSED" {
		return true
	}
	if b.state == "OPEN" {
		elapsed := currentMillis() - b.openedAt
		if elapsed >= b.resetTimeoutMs {
			b.state = "HALF_OPEN"
			return true
		}
		return false
	}
	return true
}

func (b *CircuitBreaker) GetState() string {
	return b.state
}

type BreakerCaller struct{}

func (c *BreakerCaller) CallThroughBreaker(breaker *CircuitBreaker, fn func() (interface{}, error), fallback func() interface{}) (interface{}, error) {
	if !breaker.CanAttempt() {
		if fallback != nil {
			return fallback(), nil
		}
		return nil, errors.New("Circuit is open, call rejected without attempting it")
	}

	result, err := fn()
	if err != nil {
		breaker.RecordFailure()
		return nil, err
	}
	breaker.RecordSuccess()
	return result, nil
}

func formatValue(value interface{}) string {
	if value == nil {
		return "null"
	}
	return fmt.Sprint(value)
}

func formatMap(m map[string]interface{}) string {
	keys := make([]string, 0, len(m))
	for k := range m {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	parts := make([]string, 0, len(keys))
	for _, k := range keys {
		parts = append(parts, k+"="+formatValue(m[k]))
	}
	return "{" + strings.Join(parts, ", ") + "}"
}

func flakyInventoryService(callIndex int) (interface{}, error) {
	if callIndex >= 3 && callIndex <= 7 {
		return nil, errors.New("inventory service timeout")
	}
	result := map[string]interface{}{}
	result["itemId"] = "sku-42"
	result["inStock"] = true
	return result, nil
}

func main() {
	breaker := NewCircuitBreaker(3, 200)
	caller := &BreakerCaller{}

	for i := 1; i <= 10; i++ {
		callIndex := i
		result, err := caller.CallThroughBreaker(breaker,
			func() (interface{}, error) { return flakyInventoryService(callIndex) },
			func() interface{} {
				fallback := map[string]interface{}{}
				fallback["inStock"] = nil
				fallback["cached"] = true
				return fallback
			})
		if err != nil {
			fmt.Printf("call %d: state=%s error=%s\n", i, breaker.GetState(), err.Error())
		} else {
			fmt.Printf("call %d: state=%s result=%s\n", i, breaker.GetState(), formatMap(result.(map[string]interface{})))
		}
		if i == 8 {
			time.Sleep(250 * time.Millisecond)
		}
	}
}
```

#### Reading the trace

Calls one and two succeed with the breaker Closed. Calls three, four and five fail, and after the third failure the threshold of three is crossed, so the breaker trips to Open.

Calls six and seven are rejected instantly by the breaker itself, without ever reaching the flaky service, even though the service was going to fail anyway at that point.

After call eight we sleep past the reset timeout. Call nine becomes the Half Open probe. Since the service has recovered by call nine, that probe succeeds and the breaker closes again, so call ten runs normally.

![Timeline diagram of the worked example showing calls one and two succeeding, calls three to five failing and tripping the breaker, calls six and seven rejected instantly, then the half open probe succeeding and normal calls resuming](../images/circuit-breaker/1783512287885-694325902.png)

> 🧪 **What this buys you**
> 
> During calls six and seven, real production traffic would have failed instantly instead of waiting on a timeout that was never going to succeed, which keeps the caller responsive and reduces load on the struggling service.

---

## 10. Tuning thresholds and timeouts

The pattern is simple, but picking good numbers for it takes some judgement based on the traffic and the downstream service.

#### Failure threshold

Too low, and a couple of unlucky timeouts trip the breaker unnecessarily during normal blips. Too high, and you delay the fail fast benefit while the service is genuinely struggling.

#### Reset timeout

Too short, and the breaker keeps flapping between Open and Half Open before the service has really recovered. Too long, and you keep rejecting calls well after the service is healthy again.

#### Failure rate over a fixed count

Many production implementations use a failure rate over a sliding window, for example fifty percent of the last twenty calls, rather than a raw count, since raw counts behave oddly under bursty traffic.

| Setting | Too low | Too high |
|---|---|---|
| Failure threshold | Trips on normal, harmless blips | Delays protection during a real outage |
| Reset timeout | Flaps repeatedly before real recovery | Keeps rejecting calls after service is healthy |
| Half Open probe count | Slow to confirm recovery | Risks overloading a barely recovered service |

**✅ Pros**

- Prevents cascading failures across services
- Frees up threads and connections during an outage
- Gives callers a fast, predictable failure instead of a slow timeout
- Automatically probes for recovery without manual intervention

**❌ Cons**

- Adds another piece of state to configure and monitor per dependency
- Badly tuned thresholds can trip on harmless blips or miss real outages
- A fallback path, if one exists, needs its own testing and maintenance

---

## 11. How Circuit Breaker fits alongside retries and timeouts

Circuit Breaker is rarely used alone. It usually sits next to two other reliability patterns, timeouts and retries, and each one covers a different failure mode.

A timeout bounds how long a single call is allowed to take, so one slow request cannot hang forever. A retry handles the occasional, isolated failure by trying again, often with backoff.

Circuit Breaker steps in when failures stop being occasional and start being persistent. Retrying against a service that is completely down just multiplies the load on it, which is exactly the situation the breaker is built to prevent.

A common setup wraps the call with a timeout, wraps that with a retry for transient blips, and wraps the whole thing with a circuit breaker so that sustained failure stops the retries from hammering a service that needs time to recover.

> **Order matters**
> 
> Put the circuit breaker on the outside. If it is Open, you want to skip the retries and the timeouts entirely, not run them uselessly against a service you already know is down.

Used together, these three patterns turn a single flaky dependency from a threat to your whole system into a contained, well understood failure that your service can shrug off and recover from on its own.
