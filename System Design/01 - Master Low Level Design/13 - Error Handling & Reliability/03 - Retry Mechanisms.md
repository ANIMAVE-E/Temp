# Retry Mechanisms

*Master Low Level Design › Error Handling & Reliability*

Source: https://algorithmxlr8.io/lld/retry-mechanisms

Most failures in distributed systems are temporary. A payment gateway times out not because the gateway is broken but because it was briefly overloaded.

A database connection drops not because the database is down but because a network hiccup lasted 200ms. Retrying those calls at the right time, with the right limits recovers from failures that would otherwise reach the user as errors.

> **This lesson covers:** fixed delay, exponential backoff, jitter, retry predicates, idempotency, max attempts, dead-letter fallback, and the mistakes that turn a retry mechanism into an outage amplifier.

---

## 1. What is Retryable?

A retry mechanism in Low-Level Design (LLD) is a fault-tolerance technique that automatically re-executes an operation when it fails due to a temporary or transient issue.

Instead of immediately treating the failure as permanent, the system attempts the operation again based on a predefined retry policy.

**The goal is to improve reliability and availability by handling short-lived failures such as network timeouts, temporary service outages, or intermittent communication errors.**

A retry mechanism typically defines how many times an operation should be retried, how long the system should wait between attempts, and which types of errors are eligible for retry.

More advanced implementations may use strategies such as exponential backoff and jitter to reduce system load and prevent large numbers of clients from retrying simultaneously.

**For example,** if a service request to an external API fails because of a timeout, the system may wait for a short period and retry the request. If the API becomes available during a subsequent attempt, the operation succeeds without requiring user intervention.

If all retry attempts fail, the system reports the operation as unsuccessful and may trigger additional error-handling mechanisms.

### 

## 2. What makes a failure retryable?

Before writing a single retry loop, answer one question: is this failure transient? Transient failures are caused by temporary conditions network blips, overloaded upstreams, brief lock contention.

**Permanent failures** are caused by logic errors invalid input, missing records, authentication failures. Retrying a permanent failure wastes time and makes the error message arrive later than it should.

![image.png](../images/retry-mechanisms/1781598240824-560502356.png)

---

### Strategy 1: fixed delay retry

The simplest retry strategy: wait a fixed amount of time between each attempt. Easy to reason about, easy to implement.

The right choice when you know roughly how long the upstream needs to recover, and when the volume of retries is low enough that a stampede is not a concern.

**javascript**

```javascript
class RetryConfig {
    int maxAttempts;
    long delayMs;
    Set<Class<? extends Exception>> retryOn;
}

class FixedDelayRetry {

    static <T> T execute(RetryConfig cfg, Callable<T> action) throws Exception {
        int attempt = 0;
        while (true) {
            try {
                return action.call();
            } catch (Exception e) {
                attempt++;
                boolean retryable = cfg.retryOn.stream()
                    .anyMatch(c -> c.isInstance(e));
                if (!retryable || attempt >= cfg.maxAttempts) throw e;
                log.warn("Attempt {} failed, retrying in {}ms", attempt, cfg.delayMs, e);
                Thread.sleep(cfg.delayMs);
            }
        }
    }
}

// usage
RetryConfig cfg = new RetryConfig();
cfg.maxAttempts = 3;
cfg.delayMs = 500;
cfg.retryOn = Set.of(TimeoutException.class, ConnectException.class);

String result = FixedDelayRetry.execute(cfg, () -> paymentGateway.charge(order));
```

**python**

```python
import time


class RetryConfig:
    def __init__(self, max_attempts, delay_ms, retry_on):
        self.max_attempts = max_attempts
        self.delay_ms = delay_ms
        self.retry_on = retry_on


def fixed_delay_retry(cfg, action):
    attempt = 0
    while True:
        try:
            return action()
        except Exception as e:
            attempt += 1
            retryable = isinstance(e, cfg.retry_on)
            if not retryable or attempt >= cfg.max_attempts:
                raise
            print(f"Attempt {attempt} failed, retrying in {cfg.delay_ms}ms: {e}")
            time.sleep(cfg.delay_ms / 1000)


call_count = 0


def flaky_charge():
    global call_count
    call_count += 1
    if call_count < 3:
        raise TimeoutError("gateway timed out")
    return "charge-success"


if __name__ == "__main__":
    cfg = RetryConfig(max_attempts=3, delay_ms=100, retry_on=(TimeoutError,))
    result = fixed_delay_retry(cfg, flaky_charge)
    print(f"Result: {result}")
```

**java**

```java
import java.util.*;
import java.util.concurrent.Callable;

public class Main {
    static int callCount = 0;

    static String flakyCharge() throws Exception {
        callCount++;
        if (callCount < 3) throw new java.util.concurrent.TimeoutException("gateway timed out");
        return "charge-success";
    }

    public static void main(String[] args) throws Exception {
        RetryConfig cfg = new RetryConfig();
        cfg.maxAttempts = 3;
        cfg.delayMs = 100;
        cfg.retryOn = Set.of(java.util.concurrent.TimeoutException.class);

        String result = FixedDelayRetry.execute(cfg, Main::flakyCharge);
        System.out.println("Result: " + result);
    }
}

class RetryConfig {
    int maxAttempts;
    long delayMs;
    Set<Class<? extends Exception>> retryOn;
}

class FixedDelayRetry {

    static <T> T execute(RetryConfig cfg, Callable<T> action) throws Exception {
        int attempt = 0;
        while (true) {
            try {
                return action.call();
            } catch (Exception e) {
                attempt++;
                boolean retryable = cfg.retryOn.stream()
                    .anyMatch(c -> c.isInstance(e));
                if (!retryable || attempt >= cfg.maxAttempts) throw e;
                System.out.println("Attempt " + attempt + " failed, retrying in " + cfg.delayMs + "ms: " + e.getMessage());
                Thread.sleep(cfg.delayMs);
            }
        }
    }
}
```

**cpp**

```cpp
#include <chrono>
#include <iostream>
#include <stdexcept>
#include <string>
#include <thread>
using namespace std;

struct RetryConfig {
    int maxAttempts;
    int delayMs;
};

template <typename Func>
auto fixedDelayRetry(const RetryConfig& cfg, Func action) -> decltype(action()) {
    int attempt = 0;
    while (true) {
        try {
            return action();
        } catch (const runtime_error& e) {
            attempt++;
            if (attempt >= cfg.maxAttempts) throw;
            cout << "Attempt " << attempt << " failed, retrying in " << cfg.delayMs << "ms: " << e.what() << endl;
            this_thread::sleep_for(chrono::milliseconds(cfg.delayMs));
        }
    }
}

int callCount = 0;

string flakyCharge() {
    callCount++;
    if (callCount < 3) throw runtime_error("gateway timed out");
    return "charge-success";
}

int main() {
    RetryConfig cfg{3, 100};
    string result = fixedDelayRetry(cfg, flakyCharge);
    cout << "Result: " << result << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;

class RetryConfig
{
    public int MaxAttempts;
    public int DelayMs;
    public HashSet<Type> RetryOn;
}

static class FixedDelayRetry
{
    public static T Execute<T>(RetryConfig cfg, Func<T> action)
    {
        int attempt = 0;
        while (true)
        {
            try
            {
                return action();
            }
            catch (Exception e)
            {
                attempt++;
                bool retryable = cfg.RetryOn.Any(c => c.IsInstanceOfType(e));
                if (!retryable || attempt >= cfg.MaxAttempts) throw;
                Console.WriteLine("Attempt " + attempt + " failed, retrying in " + cfg.DelayMs + "ms: " + e.Message);
                Thread.Sleep(cfg.DelayMs);
            }
        }
    }
}

public class Program
{
    static int callCount = 0;

    static string FlakyCharge()
    {
        callCount++;
        if (callCount < 3) throw new TimeoutException("gateway timed out");
        return "charge-success";
    }

    public static void Main(string[] args)
    {
        RetryConfig cfg = new RetryConfig();
        cfg.MaxAttempts = 3;
        cfg.DelayMs = 100;
        cfg.RetryOn = new HashSet<Type> { typeof(TimeoutException) };

        string result = FixedDelayRetry.Execute<string>(cfg, FlakyCharge);
        Console.WriteLine("Result: " + result);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"reflect"
	"time"
)

type TimeoutError struct {
	msg string
}

func (e *TimeoutError) Error() string {
	return e.msg
}

type RetryConfig struct {
	maxAttempts int
	delayMs     int
	retryOn     []reflect.Type
}

func fixedDelayRetry(cfg RetryConfig, action func() (string, error)) (string, error) {
	attempt := 0
	for {
		result, err := action()
		if err == nil {
			return result, nil
		}
		attempt++
		retryable := false
		for _, t := range cfg.retryOn {
			if reflect.TypeOf(err) == t {
				retryable = true
				break
			}
		}
		if !retryable || attempt >= cfg.maxAttempts {
			return "", err
		}
		fmt.Printf("Attempt %d failed, retrying in %dms: %s\n", attempt, cfg.delayMs, err.Error())
		time.Sleep(time.Duration(cfg.delayMs) * time.Millisecond)
	}
}

var callCount = 0

func flakyCharge() (string, error) {
	callCount++
	if callCount < 3 {
		return "", &TimeoutError{msg: "gateway timed out"}
	}
	return "charge-success", nil
}

func main() {
	cfg := RetryConfig{
		maxAttempts: 3,
		delayMs:     100,
		retryOn:     []reflect.Type{reflect.TypeOf(&TimeoutError{})},
	}

	result, err := fixedDelayRetry(cfg, flakyCharge)
	if err != nil {
		fmt.Println("Failed: " + err.Error())
		return
	}
	fmt.Println("Result: " + result)
}
```

---

### Strategy 2: exponential backoff

Instead of waiting the same amount each time, the delay doubles on every attempt. This gives the upstream increasingly more time to recover, and dramatically reduces the load a fleet of clients puts on an already-struggling server early retries are cheap, later ones are rare.

The formula: `delay = baseDelay × 2^attempt`. A base of 200ms with three retries gives waits of 200ms, 400ms, 800ms. A cap prevents the delay from growing unboundedly.

**javascript**

```javascript
class ExponentialBackoff {
    static <T> T execute(int maxAttempts, long baseMs, long capMs,
                          Callable<T> action) throws Exception {
        int attempt = 0;
        while (true) {
            try {
                return action.call();
            } catch (TransientException e) {
                if (++attempt >= maxAttempts) throw e;
                long delay = Math.min(baseMs * (1L << attempt), capMs);
                log.warn("Attempt {} failed, backing off {}ms", attempt, delay, e);
                Thread.sleep(delay);
            }
        }
    }
}

// attempt 1 → wait 400ms, attempt 2 → 800ms, attempt 3 → 1600ms (capped at 10s)
String r = ExponentialBackoff.execute(5, 200, 10_000,
                                       () -> gateway.charge(order));
```

**python**

```python
import time


class TransientError(Exception):
    pass


def exponential_backoff(max_attempts, base_ms, cap_ms, action):
    attempt = 0
    while True:
        try:
            return action()
        except TransientError as e:
            attempt += 1
            if attempt >= max_attempts:
                raise
            delay = min(base_ms * (2 ** (attempt - 1)), cap_ms)
            print(f"Attempt {attempt} failed, backing off {delay}ms: {e}")
            time.sleep(delay / 1000)


call_count = 0


def flaky_charge():
    global call_count
    call_count += 1
    if call_count < 4:
        raise TransientError("gateway busy")
    return "charge-success"


if __name__ == "__main__":
    # attempt 1 -> wait 20ms, attempt 2 -> 40ms, attempt 3 -> 80ms (capped at 10s)
    result = exponential_backoff(5, 20, 10000, flaky_charge)
    print(f"Result: {result}")
```

**java**

```java
import java.util.concurrent.Callable;

public class Main {
    static int callCount = 0;

    static String flakyCharge() throws TransientException {
        callCount++;
        if (callCount < 4) throw new TransientException("gateway busy");
        return "charge-success";
    }

    public static void main(String[] args) throws Exception {
        // attempt 1 -> wait 20ms, attempt 2 -> 40ms, attempt 3 -> 80ms (capped at 10s)
        String r = ExponentialBackoff.execute(5, 20, 10_000, Main::flakyCharge);
        System.out.println("Result: " + r);
    }
}

class TransientException extends Exception {
    TransientException(String msg) { super(msg); }
}

class ExponentialBackoff {
    static <T> T execute(int maxAttempts, long baseMs, long capMs,
                          Callable<T> action) throws Exception {
        int attempt = 0;
        while (true) {
            try {
                return action.call();
            } catch (TransientException e) {
                if (++attempt >= maxAttempts) throw e;
                long delay = Math.min(baseMs * (1L << (attempt - 1)), capMs);
                System.out.println("Attempt " + attempt + " failed, backing off " + delay + "ms: " + e.getMessage());
                Thread.sleep(delay);
            }
        }
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <chrono>
#include <iostream>
#include <stdexcept>
#include <string>
#include <thread>
using namespace std;

struct TransientException : public runtime_error {
    TransientException(const string& msg) : runtime_error(msg) {}
};

template <typename Func>
auto exponentialBackoff(int maxAttempts, long baseMs, long capMs, Func action) -> decltype(action()) {
    int attempt = 0;
    while (true) {
        try {
            return action();
        } catch (const TransientException& e) {
            if (++attempt >= maxAttempts) throw;
            long delay = min(baseMs * (1L << (attempt - 1)), capMs);
            cout << "Attempt " << attempt << " failed, backing off " << delay << "ms: " << e.what() << endl;
            this_thread::sleep_for(chrono::milliseconds(delay));
        }
    }
}

int callCount = 0;

string flakyCharge() {
    callCount++;
    if (callCount < 4) throw TransientException("gateway busy");
    return "charge-success";
}

int main() {
    // attempt 1 -> wait 20ms, attempt 2 -> 40ms, attempt 3 -> 80ms (capped at 10s)
    string r = exponentialBackoff(5, 20, 10000, flakyCharge);
    cout << "Result: " << r << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Threading;

class TransientException : Exception
{
    public TransientException(string msg) : base(msg) { }
}

static class ExponentialBackoff
{
    public static T Execute<T>(int maxAttempts, long baseMs, long capMs, Func<T> action)
    {
        int attempt = 0;
        while (true)
        {
            try
            {
                return action();
            }
            catch (TransientException e)
            {
                if (++attempt >= maxAttempts) throw;
                long delay = Math.Min(baseMs * (1L << (attempt - 1)), capMs);
                Console.WriteLine("Attempt " + attempt + " failed, backing off " + delay + "ms: " + e.Message);
                Thread.Sleep((int)delay);
            }
        }
    }
}

public class Program
{
    static int callCount = 0;

    static string FlakyCharge()
    {
        callCount++;
        if (callCount < 4) throw new TransientException("gateway busy");
        return "charge-success";
    }

    public static void Main(string[] args)
    {
        string r = ExponentialBackoff.Execute<string>(5, 20, 10000, FlakyCharge);
        Console.WriteLine("Result: " + r);
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"time"
)

type TransientError struct {
	msg string
}

func (e *TransientError) Error() string {
	return e.msg
}

func minInt64(a, b int64) int64 {
	if a < b {
		return a
	}
	return b
}

func exponentialBackoff(maxAttempts int, baseMs, capMs int64, action func() (string, error)) (string, error) {
	attempt := 0
	for {
		result, err := action()
		if err == nil {
			return result, nil
		}
		var transient *TransientError
		if !errors.As(err, &transient) {
			return "", err
		}
		attempt++
		if attempt >= maxAttempts {
			return "", err
		}
		delay := minInt64(baseMs*(int64(1)<<uint(attempt-1)), capMs)
		fmt.Printf("Attempt %d failed, backing off %dms: %s\n", attempt, delay, err.Error())
		time.Sleep(time.Duration(delay) * time.Millisecond)
	}
}

var callCount = 0

func flakyCharge() (string, error) {
	callCount++
	if callCount < 4 {
		return "", &TransientError{msg: "gateway busy"}
	}
	return "charge-success", nil
}

func main() {
	r, err := exponentialBackoff(5, 20, 10000, flakyCharge)
	if err != nil {
		fmt.Println("Failed: " + err.Error())
		return
	}
	fmt.Println("Result: " + r)
}
```

---

### Strategy 3: exponential backoff with jitter

Exponential backoff is almost but not quite enough. If hundreds of clients all fail at the same moment and all back off by the same computed delay, they all retry at the same moment too.

This "**thundering herd**" hits the recovering server with a spike that causes it to fail again. Jitter adds randomness to the delay, spreading retries across a time window instead of synchronising them.

**The standard formula:** `delay = random(0, min(cap, base × 2^attempt))`. Full jitter is the most effective approach for reducing server load during recovery.

**javascript**

```javascript
import java.util.concurrent.ThreadLocalRandom;

class BackoffWithJitter {
    static <T> T execute(int maxAttempts, long baseMs, long capMs,
                          Callable<T> action) throws Exception {
        int attempt = 0;
        while (true) {
            try {
                return action.call();
            } catch (TransientException e) {
                if (++attempt >= maxAttempts) throw e;
                long ceiling = Math.min(baseMs * (1L << attempt), capMs);
                long delay = ThreadLocalRandom.current().nextLong(0, ceiling);
                log.warn("Backing off {}ms (jitter)", delay, e);
                Thread.sleep(delay);
            }
        }
    }
}
```

**python**

```python
import time
import random


class TransientError(Exception):
    pass


def backoff_with_jitter(max_attempts, base_ms, cap_ms, action):
    attempt = 0
    while True:
        try:
            return action()
        except TransientError as e:
            attempt += 1
            if attempt >= max_attempts:
                raise
            ceiling = min(base_ms * (2 ** attempt), cap_ms)
            delay = random.randrange(0, ceiling)
            print(f"Backing off a random 0 to {ceiling}ms (jitter): {e}")
            time.sleep(delay / 1000)


call_count = 0


def flaky_charge():
    global call_count
    call_count += 1
    if call_count < 3:
        raise TransientError("gateway busy")
    return "charge-success"


if __name__ == "__main__":
    result = backoff_with_jitter(5, 20, 10000, flaky_charge)
    print(f"Result: {result}")
```

**java**

```java
import java.util.concurrent.ThreadLocalRandom;

public class Main {
    static int callCount = 0;

    static String flakyCharge() throws TransientException {
        callCount++;
        if (callCount < 3) throw new TransientException("gateway busy");
        return "charge-success";
    }

    public static void main(String[] args) throws Exception {
        String result = BackoffWithJitter.execute(5, 20, 10_000, Main::flakyCharge);
        System.out.println("Result: " + result);
    }
}

class TransientException extends Exception {
    TransientException(String msg) { super(msg); }
}

class BackoffWithJitter {
    static <T> T execute(int maxAttempts, long baseMs, long capMs, java.util.concurrent.Callable<T> action) throws Exception {
        int attempt = 0;
        while (true) {
            try {
                return action.call();
            } catch (TransientException e) {
                if (++attempt >= maxAttempts) throw e;
                long ceiling = Math.min(baseMs * (1L << attempt), capMs);
                long delay = ThreadLocalRandom.current().nextLong(0, ceiling);
                System.out.println("Backing off a random 0 to " + ceiling + "ms (jitter): " + e.getMessage());
                Thread.sleep(delay);
            }
        }
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <chrono>
#include <iostream>
#include <random>
#include <stdexcept>
#include <string>
#include <thread>
using namespace std;

struct TransientException : public runtime_error {
    TransientException(const string& msg) : runtime_error(msg) {}
};

template <typename Func>
auto backoffWithJitter(int maxAttempts, long baseMs, long capMs, Func action) -> decltype(action()) {
    int attempt = 0;
    random_device rd;
    mt19937 gen(rd());
    while (true) {
        try {
            return action();
        } catch (const TransientException& e) {
            if (++attempt >= maxAttempts) throw;
            long ceiling = min(baseMs * (1L << attempt), capMs);
            uniform_int_distribution<long> dist(0, ceiling - 1);
            long delay = dist(gen);
            cout << "Backing off a random 0 to " << ceiling << "ms (jitter): " << e.what() << endl;
            this_thread::sleep_for(chrono::milliseconds(delay));
        }
    }
}

int callCount = 0;

string flakyCharge() {
    callCount++;
    if (callCount < 3) throw TransientException("gateway busy");
    return "charge-success";
}

int main() {
    string result = backoffWithJitter(5, 20, 10000, flakyCharge);
    cout << "Result: " << result << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Threading;

class TransientException : Exception
{
    public TransientException(string msg) : base(msg) { }
}

static class BackoffWithJitter
{
    static readonly Random random = new Random();

    public static T Execute<T>(int maxAttempts, long baseMs, long capMs, Func<T> action)
    {
        int attempt = 0;
        while (true)
        {
            try
            {
                return action();
            }
            catch (TransientException e)
            {
                if (++attempt >= maxAttempts) throw;
                long ceiling = Math.Min(baseMs * (1L << attempt), capMs);
                int delay = random.Next(0, (int)ceiling);
                Console.WriteLine("Backing off a random 0 to " + ceiling + "ms (jitter): " + e.Message);
                Thread.Sleep(delay);
            }
        }
    }
}

public class Program
{
    static int callCount = 0;

    static string FlakyCharge()
    {
        callCount++;
        if (callCount < 3) throw new TransientException("gateway busy");
        return "charge-success";
    }

    public static void Main(string[] args)
    {
        string result = BackoffWithJitter.Execute<string>(5, 20, 10000, FlakyCharge);
        Console.WriteLine("Result: " + result);
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"math/rand"
	"time"
)

type TransientError struct {
	msg string
}

func (e *TransientError) Error() string {
	return e.msg
}

func minInt64(a, b int64) int64 {
	if a < b {
		return a
	}
	return b
}

func backoffWithJitter(maxAttempts int, baseMs, capMs int64, action func() (string, error)) (string, error) {
	attempt := 0
	rng := rand.New(rand.NewSource(time.Now().UnixNano()))
	for {
		result, err := action()
		if err == nil {
			return result, nil
		}
		var transient *TransientError
		if !errors.As(err, &transient) {
			return "", err
		}
		attempt++
		if attempt >= maxAttempts {
			return "", err
		}
		ceiling := minInt64(baseMs*(int64(1)<<uint(attempt)), capMs)
		delay := rng.Int63n(ceiling)
		fmt.Printf("Backing off a random 0 to %dms (jitter): %s\n", ceiling, err.Error())
		time.Sleep(time.Duration(delay) * time.Millisecond)
	}
}

var callCount = 0

func flakyCharge() (string, error) {
	callCount++
	if callCount < 3 {
		return "", &TransientError{msg: "gateway busy"}
	}
	return "charge-success", nil
}

func main() {
	result, err := backoffWithJitter(5, 20, 10000, flakyCharge)
	if err != nil {
		fmt.Println("Failed: " + err.Error())
		return
	}
	fmt.Println("Result: " + result)
}
```

---

## 3. Idempotency:  the prerequisite for safe retries

A retry sends the same request more than once. If the first attempt partially succeeded before failing a payment was charged but the response never arrived a naive retry charges the user twice.

Retrying is only safe when the operation is idempotent: calling it multiple times with the same inputs produces exactly the same outcome as calling it once.

**javascript**

```javascript
// Idempotency key: a stable, unique token for each logical operation
class PaymentRequest {
    String idempotencyKey;   // e.g. UUID generated before first attempt
    String accountId;
    double amount;
}

// Server side: first call executes, subsequent calls with same key return cached result

class PaymentService {
    Map<String, PaymentResult> processed = new ConcurrentHashMap<>();

    PaymentResult charge(PaymentRequest req) {
        return processed.computeIfAbsent(req.idempotencyKey, k -> {
            return doCharge(req);   // only executed once per key
        });
    }
}

// Client: generate key once, reuse on every retry

String key = UUID.randomUUID().toString();
for (int i = 0; i < 3; i++) {
    try {
        return service.charge(new PaymentRequest(key, accountId, amount));
    } catch (TransientException e) { Thread.sleep(500); }
}
```

**python**

```python
import uuid


# Idempotency key: a stable, unique token for each logical operation
class PaymentRequest:
    def __init__(self, idempotency_key, account_id, amount):
        self.idempotency_key = idempotency_key
        self.account_id = account_id
        self.amount = amount


class PaymentResult:
    def __init__(self, status):
        self.status = status


# Server side: first call executes, subsequent calls with same key return cached result
class PaymentService:
    def __init__(self):
        self.processed = {}
        self.execution_count = 0

    def charge(self, req):
        if req.idempotency_key not in self.processed:
            self.execution_count += 1
            self.processed[req.idempotency_key] = PaymentResult(f"charged {req.account_id} ${req.amount}")
        return self.processed[req.idempotency_key]


if __name__ == "__main__":
    service = PaymentService()

    # Client: generate key once, reuse on every retry
    key = str(uuid.uuid4())
    result = None
    for _ in range(3):
        result = service.charge(PaymentRequest(key, "acc-1", 100.0))

    print(f"Result: {result.status}")
    print(f"Actual charges executed: {service.execution_count} (only once despite 3 calls)")
```

**java**

```java
import java.util.*;
import java.util.concurrent.*;

public class Main {
    public static void main(String[] args) throws Exception {
        PaymentService service = new PaymentService();

        // Client: generate key once, reuse on every retry
        String key = UUID.randomUUID().toString();
        PaymentResult result = null;
        for (int i = 0; i < 3; i++) {
            result = service.charge(new PaymentRequest(key, "acc-1", 100.0));
        }

        System.out.println("Result: " + result.status);
        System.out.println("Actual charges executed: " + service.executionCount + " (only once despite 3 calls)");
    }
}

// Idempotency key: a stable, unique token for each logical operation
class PaymentRequest {
    String idempotencyKey;
    String accountId;
    double amount;

    PaymentRequest(String idempotencyKey, String accountId, double amount) {
        this.idempotencyKey = idempotencyKey;
        this.accountId = accountId;
        this.amount = amount;
    }
}

class PaymentResult {
    String status;
    PaymentResult(String status) { this.status = status; }
}

// Server side: first call executes, subsequent calls with same key return cached result
class PaymentService {
    Map<String, PaymentResult> processed = new ConcurrentHashMap<>();
    int executionCount = 0;

    PaymentResult charge(PaymentRequest req) {
        return processed.computeIfAbsent(req.idempotencyKey, k -> {
            executionCount++;
            return new PaymentResult("charged " + req.accountId + " $" + req.amount);
        });
    }
}
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <unordered_map>
using namespace std;

// Idempotency key: a stable, unique token for each logical operation
struct PaymentRequest {
    string idempotencyKey;
    string accountId;
    double amount;
};

struct PaymentResult {
    string status;
};

// Server side: first call executes, subsequent calls with same key return cached result
class PaymentService {
public:
    unordered_map<string, PaymentResult> processed;
    int executionCount = 0;

    PaymentResult charge(const PaymentRequest& req) {
        auto it = processed.find(req.idempotencyKey);
        if (it == processed.end()) {
            executionCount++;
            ostringstream amountText;
            amountText << fixed << setprecision(1) << req.amount;
            PaymentResult result{"charged " + req.accountId + " $" + amountText.str()};
            processed[req.idempotencyKey] = result;
            return result;
        }
        return it->second;
    }
};

int main() {
    PaymentService service;

    // Client: generate key once, reuse on every retry (a fixed key simulates a real UUID here)
    string key = "idem-key-123";
    PaymentResult result;
    for (int i = 0; i < 3; i++) {
        result = service.charge({key, "acc-1", 100.0});
    }

    cout << "Result: " << result.status << endl;
    cout << "Actual charges executed: " << service.executionCount << " (only once despite 3 calls)" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class PaymentRequest
{
    public string IdempotencyKey;
    public string AccountId;
    public double Amount;

    public PaymentRequest(string idempotencyKey, string accountId, double amount)
    {
        IdempotencyKey = idempotencyKey;
        AccountId = accountId;
        Amount = amount;
    }
}

class PaymentResult
{
    public string Status;

    public PaymentResult(string status)
    {
        Status = status;
    }
}

class PaymentService
{
    public Dictionary<string, PaymentResult> Processed = new Dictionary<string, PaymentResult>();
    public int ExecutionCount = 0;
    private readonly object sync = new object();

    public PaymentResult Charge(PaymentRequest req)
    {
        lock (sync)
        {
            PaymentResult existing;
            if (Processed.TryGetValue(req.IdempotencyKey, out existing))
            {
                return existing;
            }
            ExecutionCount++;
            PaymentResult result = new PaymentResult("charged " + req.AccountId + " $" + req.Amount.ToString("0.0", CultureInfo.InvariantCulture));
            Processed[req.IdempotencyKey] = result;
            return result;
        }
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        PaymentService service = new PaymentService();

        string key = Guid.NewGuid().ToString();
        PaymentResult result = null;
        for (int i = 0; i < 3; i++)
        {
            result = service.Charge(new PaymentRequest(key, "acc-1", 100.0));
        }

        Console.WriteLine("Result: " + result.Status);
        Console.WriteLine("Actual charges executed: " + service.ExecutionCount + " (only once despite 3 calls)");
    }
}
```

**go**

```go
package main

import (
	"crypto/rand"
	"fmt"
	"sync"
)

type PaymentRequest struct {
	idempotencyKey string
	accountID      string
	amount         float64
}

type PaymentResult struct {
	status string
}

type PaymentService struct {
	mu             sync.Mutex
	processed      map[string]*PaymentResult
	executionCount int
}

func NewPaymentService() *PaymentService {
	return &PaymentService{processed: make(map[string]*PaymentResult)}
}

func (s *PaymentService) charge(req PaymentRequest) *PaymentResult {
	s.mu.Lock()
	defer s.mu.Unlock()
	if existing, ok := s.processed[req.idempotencyKey]; ok {
		return existing
	}
	s.executionCount++
	result := &PaymentResult{status: fmt.Sprintf("charged %s $%.1f", req.accountID, req.amount)}
	s.processed[req.idempotencyKey] = result
	return result
}

func newKey() string {
	b := make([]byte, 16)
	rand.Read(b)
	return fmt.Sprintf("%x-%x-%x-%x-%x", b[0:4], b[4:6], b[6:8], b[8:10], b[10:16])
}

func main() {
	service := NewPaymentService()

	key := newKey()
	var result *PaymentResult
	for i := 0; i < 3; i++ {
		result = service.charge(PaymentRequest{key, "acc-1", 100.0})
	}

	fmt.Println("Result: " + result.status)
	fmt.Printf("Actual charges executed: %d (only once despite 3 calls)\n", service.executionCount)
}
```

---

## 4. Dead-letter fallback

When all retry attempts are exhausted, the failure is no longer transient or at least it has exceeded what the system is willing to wait for.

The response at this point is to route the failed operation to a dead-letter queue or a fallback handler, rather than silently dropping it or crashing.

Dead-lettered operations can be replayed manually, alerted on, or used to trigger circuit breakers.

**javascript**

```javascript
class RetryWithDLQ {
    private final DeadLetterQueue dlq;

    <T> Optional<T> execute(Callable<T> action, PaymentRequest req) {
        try {
            return Optional.of(BackoffWithJitter.execute(5, 200, 10_000, action));
        } catch (TransientException e) {
            log.error("All retries exhausted for key={}", req.idempotencyKey, e);
            dlq.send(new FailedOperation(req, e, Instant.now()));
            alerting.trigger("payment-retry-exhausted", req.accountId);
            return Optional.empty();
        }
    }
}

// DLQ consumer — runs separately, replays failed operations

class DLQConsumer {
    void processFailed(FailedOperation op) {
        // human review, manual replay, or compensating transaction
        log.info("Replaying failed payment: key={}", op.request.idempotencyKey);
        service.charge(op.request);
    }
}
```

**python**

```python
class PaymentRequest:
    def __init__(self, idempotency_key, account_id):
        self.idempotency_key = idempotency_key
        self.account_id = account_id


class FailedOperation:
    def __init__(self, request, error):
        self.request = request
        self.error = error


class DeadLetterQueue:
    def __init__(self):
        self.items = []

    def send(self, op):
        self.items.append(op)


class RetryWithDLQ:
    def __init__(self, dlq):
        self.dlq = dlq

    def execute(self, action, req, max_attempts=3):
        attempt = 0
        while attempt < max_attempts:
            try:
                return action()
            except Exception as e:
                attempt += 1
                if attempt >= max_attempts:
                    print(f"All retries exhausted for key={req.idempotency_key}")
                    self.dlq.send(FailedOperation(req, e))
                    print(f"Alert triggered: payment-retry-exhausted for {req.account_id}")
                    return None
        return None


# DLQ consumer, runs separately, replays failed operations
class DLQConsumer:
    def process_failed(self, op):
        # human review, manual replay, or compensating transaction
        print(f"Replaying failed payment: key={op.request.idempotency_key}")


if __name__ == "__main__":
    dlq = DeadLetterQueue()
    retrier = RetryWithDLQ(dlq)
    req = PaymentRequest("key-1", "acc-1")

    def always_fails():
        raise RuntimeError("gateway permanently down")

    result = retrier.execute(always_fails, req)
    print(f"Result present: {str(result is not None).lower()}")

    consumer = DLQConsumer()
    for op in dlq.items:
        consumer.process_failed(op)
```

**java**

```java
import java.util.*;
import java.util.concurrent.Callable;

public class Main {
    public static void main(String[] args) {
        DeadLetterQueue dlq = new DeadLetterQueue();
        RetryWithDLQ retrier = new RetryWithDLQ(dlq);
        PaymentRequest req = new PaymentRequest("key-1", "acc-1");

        Optional<String> result = retrier.execute(() -> {
            throw new RuntimeException("gateway permanently down");
        }, req);

        System.out.println("Result present: " + result.isPresent());

        DLQConsumer consumer = new DLQConsumer();
        for (FailedOperation op : dlq.items) {
            consumer.processFailed(op);
        }
    }
}

class PaymentRequest {
    String idempotencyKey;
    String accountId;
    PaymentRequest(String idempotencyKey, String accountId) {
        this.idempotencyKey = idempotencyKey;
        this.accountId = accountId;
    }
}

class FailedOperation {
    PaymentRequest request;
    Exception error;
    FailedOperation(PaymentRequest request, Exception error) {
        this.request = request;
        this.error = error;
    }
}

class DeadLetterQueue {
    List<FailedOperation> items = new ArrayList<>();
    void send(FailedOperation op) { items.add(op); }
}

class RetryWithDLQ {
    private final DeadLetterQueue dlq;

    RetryWithDLQ(DeadLetterQueue dlq) { this.dlq = dlq; }

    <T> Optional<T> execute(Callable<T> action, PaymentRequest req) {
        int attempt = 0;
        int maxAttempts = 3;
        while (attempt < maxAttempts) {
            try {
                return Optional.of(action.call());
            } catch (Exception e) {
                attempt++;
                if (attempt >= maxAttempts) {
                    System.out.println("All retries exhausted for key=" + req.idempotencyKey);
                    dlq.send(new FailedOperation(req, e));
                    System.out.println("Alert triggered: payment-retry-exhausted for " + req.accountId);
                    return Optional.empty();
                }
            }
        }
        return Optional.empty();
    }
}

// DLQ consumer, runs separately, replays failed operations
class DLQConsumer {
    void processFailed(FailedOperation op) {
        // human review, manual replay, or compensating transaction
        System.out.println("Replaying failed payment: key=" + op.request.idempotencyKey);
    }
}
```

**cpp**

```cpp
#include <exception>
#include <iostream>
#include <optional>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

struct PaymentRequest {
    string idempotencyKey;
    string accountId;
};

struct FailedOperation {
    PaymentRequest request;
    string error;
};

class DeadLetterQueue {
public:
    vector<FailedOperation> items;
    void send(const FailedOperation& op) { items.push_back(op); }
};

class RetryWithDLQ {
    DeadLetterQueue& dlq;
public:
    RetryWithDLQ(DeadLetterQueue& dlq) : dlq(dlq) {}

    template <typename Func>
    optional<string> execute(Func action, const PaymentRequest& req, int maxAttempts = 3) {
        int attempt = 0;
        while (attempt < maxAttempts) {
            try {
                return action();
            } catch (const exception& e) {
                attempt++;
                if (attempt >= maxAttempts) {
                    cout << "All retries exhausted for key=" << req.idempotencyKey << endl;
                    dlq.send({req, e.what()});
                    cout << "Alert triggered: payment-retry-exhausted for " << req.accountId << endl;
                    return nullopt;
                }
            }
        }
        return nullopt;
    }
};

// DLQ consumer, runs separately, replays failed operations
class DLQConsumer {
public:
    void processFailed(const FailedOperation& op) {
        // human review, manual replay, or compensating transaction
        cout << "Replaying failed payment: key=" << op.request.idempotencyKey << endl;
    }
};

int main() {
    DeadLetterQueue dlq;
    RetryWithDLQ retrier(dlq);
    PaymentRequest req{"key-1", "acc-1"};

    auto result = retrier.execute([]() -> string {
        throw runtime_error("gateway permanently down");
    }, req);

    cout << "Result present: " << (result.has_value() ? "true" : "false") << endl;

    DLQConsumer consumer;
    for (auto& op : dlq.items) {
        consumer.processFailed(op);
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class PaymentRequest
{
    public string IdempotencyKey;
    public string AccountId;

    public PaymentRequest(string idempotencyKey, string accountId)
    {
        IdempotencyKey = idempotencyKey;
        AccountId = accountId;
    }
}

class FailedOperation
{
    public PaymentRequest Request;
    public Exception Error;

    public FailedOperation(PaymentRequest request, Exception error)
    {
        Request = request;
        Error = error;
    }
}

class DeadLetterQueue
{
    public List<FailedOperation> Items = new List<FailedOperation>();

    public void Send(FailedOperation op)
    {
        Items.Add(op);
    }
}

class RetryWithDLQ
{
    private readonly DeadLetterQueue dlq;

    public RetryWithDLQ(DeadLetterQueue dlq)
    {
        this.dlq = dlq;
    }

    public T Execute<T>(Func<T> action, PaymentRequest req) where T : class
    {
        int attempt = 0;
        int maxAttempts = 3;
        while (attempt < maxAttempts)
        {
            try
            {
                return action();
            }
            catch (Exception e)
            {
                attempt++;
                if (attempt >= maxAttempts)
                {
                    Console.WriteLine("All retries exhausted for key=" + req.IdempotencyKey);
                    dlq.Send(new FailedOperation(req, e));
                    Console.WriteLine("Alert triggered: payment-retry-exhausted for " + req.AccountId);
                    return null;
                }
            }
        }
        return null;
    }
}

class DLQConsumer
{
    public void ProcessFailed(FailedOperation op)
    {
        Console.WriteLine("Replaying failed payment: key=" + op.Request.IdempotencyKey);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        DeadLetterQueue dlq = new DeadLetterQueue();
        RetryWithDLQ retrier = new RetryWithDLQ(dlq);
        PaymentRequest req = new PaymentRequest("key-1", "acc-1");

        string result = retrier.Execute<string>(() =>
        {
            throw new InvalidOperationException("gateway permanently down");
        }, req);

        Console.WriteLine("Result present: " + (result != null ? "true" : "false"));

        DLQConsumer consumer = new DLQConsumer();
        foreach (FailedOperation op in dlq.Items)
        {
            consumer.ProcessFailed(op);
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
)

type PaymentRequest struct {
	idempotencyKey string
	accountID      string
}

type FailedOperation struct {
	request PaymentRequest
	err     error
}

type DeadLetterQueue struct {
	items []FailedOperation
}

func (q *DeadLetterQueue) send(op FailedOperation) {
	q.items = append(q.items, op)
}

type RetryWithDLQ struct {
	dlq *DeadLetterQueue
}

func NewRetryWithDLQ(dlq *DeadLetterQueue) *RetryWithDLQ {
	return &RetryWithDLQ{dlq: dlq}
}

func (r *RetryWithDLQ) execute(action func() (string, error), req PaymentRequest) (string, bool) {
	attempt := 0
	maxAttempts := 3
	for attempt < maxAttempts {
		result, err := action()
		if err == nil {
			return result, true
		}
		attempt++
		if attempt >= maxAttempts {
			fmt.Println("All retries exhausted for key=" + req.idempotencyKey)
			r.dlq.send(FailedOperation{request: req, err: err})
			fmt.Println("Alert triggered: payment-retry-exhausted for " + req.accountID)
			return "", false
		}
	}
	return "", false
}

type DLQConsumer struct{}

func (c DLQConsumer) processFailed(op FailedOperation) {
	fmt.Println("Replaying failed payment: key=" + op.request.idempotencyKey)
}

func main() {
	dlq := &DeadLetterQueue{}
	retrier := NewRetryWithDLQ(dlq)
	req := PaymentRequest{idempotencyKey: "key-1", accountID: "acc-1"}

	_, present := retrier.execute(func() (string, error) {
		return "", errors.New("gateway permanently down")
	}, req)

	fmt.Printf("Result present: %t\n", present)

	consumer := DLQConsumer{}
	for _, op := range dlq.items {
		consumer.processFailed(op)
	}
}
```

### 

## 5. Design rules

1. Always define a retry predicate. **Never catch`Exception`broadly and retry everything. Explicitly enumerate which exception types are transient. Permanent failures should propagate immediately.
2. Always set a max attempts cap. **An uncapped retry loop can run forever under certain failure modes, holding threads or coroutines hostage. Three to five attempts covers the vast majority of transient failures.
3. Use jitter in high-concurrency systems. **Fixed and pure exponential backoff cause synchronized retry storms when many clients fail together. Add randomness proportional to the computed ceiling.
4. Verify idempotency before retrying writes. **Reads are safe to retry unconditionally. Writes need either server-side idempotency keys or idempotent operation semantics (e.g. PUT instead of POST).
5. Never retry inside a database transaction. **A transaction that retries an inner call holds locks for the full retry duration, causing cascading lock contention. Retry at the level above the transaction boundary.
6. Never swallow the final exception. **When retries are exhausted, the exception must go somewhere a DLQ, an alert, a logged error. Catching and returning null silently hides failures that need human attention.
7. Respect `Retry-After` headers. **When an upstream returns HTTP 429 with a`Retry-After`header, use that value as the delay instead of your computed backoff. Ignoring it makes you an abusive client.

---

## 6. Common mistakes

**Mistake 1: retrying 400 Bad Request**

A 400 means the server understood the request and rejected it because the input was wrong. Retrying the identical request produces the identical rejection, forever. Always check the status code or exception type before deciding to retry.

---

**Mistake 2: no jitter in a fleet**

Thirty services all time out at second 5.000 and all retry at second 5.500. The overloaded server gets hit with thirty simultaneous retries a thundering herd. Jitter is not optional in any system where multiple clients can fail at the same time.

---

**Mistake 3: retrying inside a transaction**

The transaction holds a row-level lock from attempt 1. Attempt 2 waits behind a fresh connection. Attempt 3 makes it three waiters. By the time any of them succeed the transaction timeout has fired. Retry at the service layer, not inside the repository layer.

---

**Mistake 4: generating a new idempotency key per retry**

The whole point of the key is that it is stable across attempts. Generating a new UUID on each retry sends three separate payments and charges the user three times. Generate the key once, before the first attempt, and pass it through every retry.

---

**Mistake 5: no cap on exponential delay**

Without a cap, attempt 20 of an exponential backoff with base 200ms computes a delay of 200ms × 2²⁰ = 209 seconds.

The operation is effectively dead at that point but the retry loop keeps running. Always set a sensible cap typically 10–30 seconds for interactive flows, up to a few minutes for background jobs.

---

## 7. Quick reference

- Fixed delay **Same wait every time. Simple, predictable. Right for low-volume flows with known recovery time.
- Exponential backoff **Delay doubles each attempt. Reduces load on struggling upstream. Always set a cap.
- Jitter **Randomises the delay within the computed ceiling. Prevents thundering herds in concurrent systems.
- Retry predicate **The explicit list of exception types or status codes that are safe to retry. Everything else fails immediately.
- Idempotency key **A stable token generated before the first attempt and reused on every retry. Prevents duplicate side effects.
- Dead-letter queue **Where operations go when all retries are exhausted. Enables manual replay, alerting, and circuit breaking.
