# Idempotency

*Master Low Level Design › Error Handling & Reliability*

Source: https://algorithmxlr8.io/lld/idempotency

In distributed systems, communication between clients and servers happens over networks, and networks are inherently unreliable. A request may reach the server successfully, but the response can be lost due to a timeout, network failure, or temporary outage.

From the client's perspective, it is impossible to know whether the operation actually executed or not. **To improve reliability, clients often retry failed requests. However, retries create a new challenge: the same operation may be executed multiple times. **

For read operations, this is usually harmless, but for write operations such as creating an order, processing a payment, or booking a ticket, duplicate execution can lead to serious issues like double charges, duplicate records, or multiple shipments.

To safely support retries without causing unintended side effects, distributed systems rely on the concept of idempotency.

---

## 1. What is Idempotency?

Idempotency is the property that calling an operation multiple times produces exactly the same result as calling it once. In distributed systems, the network can drop a response after the server has already acted on the request.

The client retries, thinking the first attempt failed. Without idempotency, the user gets charged twice, the order ships twice, or the record is duplicated.

> With **idempotency**, the second call simply returns the already-computed result as if the first call were the only one.

**This lesson covers:** what idempotency means, the problem it solves, idempotency keys, server-side deduplication, database-level enforcement, HTTP method semantics, expiry and storage design, and the mistakes that break idempotency guarantees.

### 

## 2. The core problem: at-most-once vs at-least-once

Every distributed call falls into one of two delivery guarantees. At-most-once means the operation runs zero or one times if the network drops, the client accepts the loss.

At-least-once means the client retries until it gets confirmation but that creates the risk of the operation running more than once. Idempotency is what makes at-least-once delivery safe for writes.

### Without Idempotency

1. The client sends a request: **"Charge $100"**.
2. The server receives the request and successfully charges the customer.
3. Before the response reaches the client, the response is lost due to a network issue.
4. The client assumes the request failed because it never received confirmation.
5. The client retries the same request: **"Charge $100"**.
6. The server treats it as a completely new request and charges the customer again.

> **Result:** The customer is charged **twice** even though they intended to make only one payment.

---

### With Idempotency Key

1. The client generates a unique idempotency key, for example **"abc"**.
2. The request becomes: **"Charge $100, Key=abc"**.
3. The server processes the payment, stores the result, and associates it with key **abc**.
4. The response is lost.
5. The client retries with the **same idempotency key**.
6. The server checks its storage and finds that key **abc** has already been processed.
7. Instead of charging again, it returns the previously stored result.

> Result:** The customer is charged only once**.

---

## 3. HTTP method idempotency

The HTTP spec defines which methods are safe to call multiple times. This is the first line of idempotency in any API design choosing the right verb communicates the contract to every caller and every infrastructure layer in between.

- GET; Idempotent and safe.**Reads the same data every time. No side effects. Safe to retry unconditionally.
- PUT: Idempotent.**Replaces a resource entirely. Sending`PUT /orders/42`twice with the same body leaves exactly one order in the exact same state.
- DELETE: Idempotent.**Deleting something that is already deleted is a no-op. The resource is absent either way same final state.
- POST: Not idempotent by default.**Creates a new resource each time. Safe to retry only when the server implements an idempotency key mechanism on top.
- PATCH: Depends on the operation.**`PATCH balance += 100`is not idempotent.`PATCH balance = 500`is. Design PATCH bodies as absolute replacements, not relative increments, to make them safe to retry.

---

## 4. Idempotency keys

When an operation cannot be made inherently idempotent through its semantics (such as a payment charge via POST), the standard pattern is an idempotency key.

The client generates a unique token before the first attempt and sends it in every retry.

The server stores the result of the first successful execution against that key and returns it on every subsequent call with the same key without re-executing the operation.

### Key generation rules

1. Generate once, before the first attempt. **The key must be stable across all retries of the same logical operation. Generate it at the point you decide to perform the operation, not inside the retry loop.
2. Use a UUID v4 or ULID. **Cryptographically random, globally unique, no coordination needed. ULIDs have the bonus of being lexicographically sortable by creation time.
3. Scope the key to the logical operation. **A key for "charge order #99" should not be reused for "refund order #99." Each distinct business action gets its own key.
4. Never generate a new key inside the retry loop.**This defeats the entire purpose each retry would be treated as a fresh first call, and you're back to double-charging.

**javascript**

```javascript
class OrderService {

    PaymentResult chargeForOrder(long orderId, double amount) {
        // generate key ONCE before the retry loop
        String idempotencyKey = "order-charge-" + orderId + "-" + UUID.randomUUID();

        return retryWithBackoff(3, () -> {
            return paymentClient.charge(
                ChargeRequest.builder()
                    .amount(amount)
                    .currency("USD")
                    .idempotencyKey(idempotencyKey)
                    .build()
            );
        });
    }
}

// HTTP client — sends key as header on every call

class PaymentClient {
    PaymentResult charge(ChargeRequest req) {
        return httpClient.post("/charges")
            .header("Idempotency-Key", req.getIdempotencyKey())
            .body(req)
            .execute(PaymentResult.class);
    }
}
```

**python**

```python
import time
import uuid


class ChargeRequest:
    def __init__(self, amount, currency, idempotency_key):
        self.amount = amount
        self.currency = currency
        self.idempotency_key = idempotency_key


class PaymentResult:
    def __init__(self, status):
        self.status = status


# HTTP client, sends key as header on every call (simulated here without a real network call)
class PaymentClient:
    def __init__(self):
        self.attempts = 0
        self.keys_seen = set()

    def charge(self, req):
        self.attempts += 1
        self.keys_seen.add(req.idempotency_key)
        print(f"POST /charges attempt {self.attempts} with Idempotency-Key header")
        if self.attempts == 1:
            raise RuntimeError("timeout")
        return PaymentResult(f"charged ${req.amount}")


class OrderService:
    def __init__(self):
        self.payment_client = PaymentClient()

    def charge_for_order(self, order_id, amount):
        # generate key ONCE before the retry loop
        idempotency_key = f"order-charge-{order_id}-{uuid.uuid4()}"

        return self.retry_with_backoff(3, lambda: self.payment_client.charge(
            ChargeRequest(amount, "USD", idempotency_key)
        ))

    def retry_with_backoff(self, max_attempts, action):
        attempt = 1
        while True:
            try:
                return action()
            except Exception as e:
                if attempt >= max_attempts:
                    raise
                print(f"Attempt {attempt} failed: {e}, retrying with the same key")
                time.sleep(attempt / 1000)
                attempt += 1


def main():
    service = OrderService()
    result = service.charge_for_order(42, 250.0)
    print(f"Result: {result.status}")
    print(f"Distinct keys sent: {len(service.payment_client.keys_seen)}")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;
import java.util.concurrent.Callable;

public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        PaymentResult result = service.chargeForOrder(42, 250.0);
        System.out.println("Result: " + result.status);
        System.out.println("Distinct keys sent: " + service.paymentClient.keysSeen.size());
    }
}

class ChargeRequest {
    double amount;
    String currency;
    String idempotencyKey;

    static Builder builder() { return new Builder(); }

    static class Builder {
        private ChargeRequest req = new ChargeRequest();
        Builder amount(double amount) { req.amount = amount; return this; }
        Builder currency(String currency) { req.currency = currency; return this; }
        Builder idempotencyKey(String key) { req.idempotencyKey = key; return this; }
        ChargeRequest build() { return req; }
    }

    String getIdempotencyKey() { return idempotencyKey; }
}

class PaymentResult {
    String status;
    PaymentResult(String status) { this.status = status; }
}

// HTTP client, sends key as header on every call (simulated here without a real network call)
class PaymentClient {
    int attempts = 0;
    Set<String> keysSeen = new HashSet<>();

    PaymentResult charge(ChargeRequest req) {
        attempts++;
        keysSeen.add(req.getIdempotencyKey());
        System.out.println("POST /charges attempt " + attempts + " with Idempotency-Key header");
        if (attempts == 1) {
            throw new RuntimeException("timeout");
        }
        return new PaymentResult("charged $" + req.amount);
    }
}

class OrderService {
    PaymentClient paymentClient = new PaymentClient();

    PaymentResult chargeForOrder(long orderId, double amount) {
        // generate key ONCE before the retry loop
        String idempotencyKey = "order-charge-" + orderId + "-" + UUID.randomUUID();

        return retryWithBackoff(3, () -> paymentClient.charge(
            ChargeRequest.builder()
                .amount(amount)
                .currency("USD")
                .idempotencyKey(idempotencyKey)
                .build()
        ));
    }

    PaymentResult retryWithBackoff(int maxAttempts, Callable<PaymentResult> action) {
        for (int attempt = 1; ; attempt++) {
            try {
                return action.call();
            } catch (Exception e) {
                if (attempt >= maxAttempts) {
                    throw new RuntimeException(e);
                }
                System.out.println("Attempt " + attempt + " failed: " + e.getMessage() + ", retrying with the same key");
                try {
                    Thread.sleep(attempt);
                } catch (InterruptedException ie) {
                    throw new RuntimeException(ie);
                }
            }
        }
    }
}
```

**cpp**

```cpp
#include <chrono>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <random>
#include <set>
#include <sstream>
#include <stdexcept>
#include <string>
#include <thread>
using namespace std;

string formatAmount(double v) {
    ostringstream out;
    if (v == floor(v)) {
        out << fixed << setprecision(1) << v;
    } else {
        out << v;
    }
    return out.str();
}

string randomUuid() {
    random_device rd;
    mt19937 gen(rd());
    uniform_int_distribution<int> dist(0, 15);
    const char* hex = "0123456789abcdef";
    string s = "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx";
    for (char& c : s) {
        if (c == 'x') c = hex[dist(gen)];
        else if (c == 'y') c = hex[(dist(gen) & 3) | 8];
    }
    return s;
}

struct ChargeRequest {
    double amount;
    string currency;
    string idempotencyKey;
};

struct PaymentResult {
    string status;
};

// HTTP client, sends key as header on every call (simulated here without a real network call)
class PaymentClient {
public:
    int attempts = 0;
    set<string> keysSeen;

    PaymentResult charge(const ChargeRequest& req) {
        attempts++;
        keysSeen.insert(req.idempotencyKey);
        cout << "POST /charges attempt " << attempts << " with Idempotency-Key header" << endl;
        if (attempts == 1) {
            throw runtime_error("timeout");
        }
        return {"charged $" + formatAmount(req.amount)};
    }
};

class OrderService {
public:
    PaymentClient paymentClient;

    PaymentResult chargeForOrder(long orderId, double amount) {
        // generate key ONCE before the retry loop
        string idempotencyKey = "order-charge-" + to_string(orderId) + "-" + randomUuid();

        ChargeRequest req{amount, "USD", idempotencyKey};
        return retryWithBackoff(3, [&]() { return paymentClient.charge(req); });
    }

    template <typename Func>
    PaymentResult retryWithBackoff(int maxAttempts, Func action) {
        for (int attempt = 1; ; attempt++) {
            try {
                return action();
            } catch (const exception& e) {
                if (attempt >= maxAttempts) {
                    throw;
                }
                cout << "Attempt " << attempt << " failed: " << e.what() << ", retrying with the same key" << endl;
                this_thread::sleep_for(chrono::milliseconds(attempt));
            }
        }
    }
};

int main() {
    OrderService service;
    PaymentResult result = service.chargeForOrder(42, 250.0);
    cout << "Result: " << result.status << endl;
    cout << "Distinct keys sent: " << service.paymentClient.keysSeen.size() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Threading;

public class Program
{
    public static void Main(string[] args)
    {
        OrderService service = new OrderService();
        PaymentResult result = service.ChargeForOrder(42, 250.0);
        Console.WriteLine("Result: " + result.Status);
        Console.WriteLine("Distinct keys sent: " + service.PaymentClient.KeysSeen.Count);
    }
}

class ChargeRequest
{
    public double Amount;
    public string Currency;
    public string IdempotencyKey;

    public static Builder CreateBuilder() { return new Builder(); }

    public class Builder
    {
        private ChargeRequest req = new ChargeRequest();
        public Builder Amount(double amount) { req.Amount = amount; return this; }
        public Builder Currency(string currency) { req.Currency = currency; return this; }
        public Builder IdempotencyKey(string key) { req.IdempotencyKey = key; return this; }
        public ChargeRequest Build() { return req; }
    }

    public string GetIdempotencyKey() { return IdempotencyKey; }
}

class PaymentResult
{
    public string Status;
    public PaymentResult(string status) { Status = status; }
}

// HTTP client, sends key as header on every call (simulated here without a real network call)
class PaymentClient
{
    public int Attempts = 0;
    public HashSet<string> KeysSeen = new HashSet<string>();

    public PaymentResult Charge(ChargeRequest req)
    {
        Attempts++;
        KeysSeen.Add(req.GetIdempotencyKey());
        Console.WriteLine("POST /charges attempt " + Attempts + " with Idempotency-Key header");
        if (Attempts == 1)
        {
            throw new Exception("timeout");
        }
        return new PaymentResult("charged $" + req.Amount.ToString("0.0###", CultureInfo.InvariantCulture));
    }
}

class OrderService
{
    public PaymentClient PaymentClient = new PaymentClient();

    public PaymentResult ChargeForOrder(long orderId, double amount)
    {
        // generate key ONCE before the retry loop
        string idempotencyKey = "order-charge-" + orderId + "-" + Guid.NewGuid();

        return RetryWithBackoff(3, () => PaymentClient.Charge(
            ChargeRequest.CreateBuilder()
                .Amount(amount)
                .Currency("USD")
                .IdempotencyKey(idempotencyKey)
                .Build()
        ));
    }

    public PaymentResult RetryWithBackoff(int maxAttempts, Func<PaymentResult> action)
    {
        for (int attempt = 1; ; attempt++)
        {
            try
            {
                return action();
            }
            catch (Exception e)
            {
                if (attempt >= maxAttempts)
                {
                    throw;
                }
                Console.WriteLine("Attempt " + attempt + " failed: " + e.Message + ", retrying with the same key");
                Thread.Sleep(attempt);
            }
        }
    }
}
```

**go**

```go
package main

import (
	"crypto/rand"
	"errors"
	"fmt"
	"math"
	"strconv"
	"time"
)

func formatAmount(v float64) string {
	if v == math.Trunc(v) {
		return fmt.Sprintf("%.1f", v)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

func randomUUID() string {
	b := make([]byte, 16)
	rand.Read(b)
	b[6] = (b[6] & 0x0f) | 0x40
	b[8] = (b[8] & 0x3f) | 0x80
	return fmt.Sprintf("%x-%x-%x-%x-%x", b[0:4], b[4:6], b[6:8], b[8:10], b[10:16])
}

type ChargeRequest struct {
	Amount         float64
	Currency       string
	IdempotencyKey string
}

type ChargeRequestBuilder struct {
	req ChargeRequest
}

func NewChargeRequestBuilder() *ChargeRequestBuilder {
	return &ChargeRequestBuilder{}
}

func (b *ChargeRequestBuilder) Amount(amount float64) *ChargeRequestBuilder {
	b.req.Amount = amount
	return b
}

func (b *ChargeRequestBuilder) Currency(currency string) *ChargeRequestBuilder {
	b.req.Currency = currency
	return b
}

func (b *ChargeRequestBuilder) IdempotencyKey(key string) *ChargeRequestBuilder {
	b.req.IdempotencyKey = key
	return b
}

func (b *ChargeRequestBuilder) Build() ChargeRequest {
	return b.req
}

type PaymentResult struct {
	Status string
}

// HTTP client, sends key as header on every call (simulated here without a real network call)
type PaymentClient struct {
	Attempts int
	KeysSeen map[string]bool
}

func (c *PaymentClient) Charge(req ChargeRequest) (*PaymentResult, error) {
	c.Attempts++
	c.KeysSeen[req.IdempotencyKey] = true
	fmt.Printf("POST /charges attempt %d with Idempotency-Key header\n", c.Attempts)
	if c.Attempts == 1 {
		return nil, errors.New("timeout")
	}
	return &PaymentResult{Status: "charged $" + formatAmount(req.Amount)}, nil
}

type OrderService struct {
	PaymentClient *PaymentClient
}

func NewOrderService() *OrderService {
	return &OrderService{PaymentClient: &PaymentClient{KeysSeen: make(map[string]bool)}}
}

func (s *OrderService) ChargeForOrder(orderID int64, amount float64) (*PaymentResult, error) {
	// generate key ONCE before the retry loop
	idempotencyKey := "order-charge-" + strconv.FormatInt(orderID, 10) + "-" + randomUUID()

	return s.RetryWithBackoff(3, func() (*PaymentResult, error) {
		return s.PaymentClient.Charge(
			NewChargeRequestBuilder().
				Amount(amount).
				Currency("USD").
				IdempotencyKey(idempotencyKey).
				Build(),
		)
	})
}

func (s *OrderService) RetryWithBackoff(maxAttempts int, action func() (*PaymentResult, error)) (*PaymentResult, error) {
	for attempt := 1; ; attempt++ {
		result, err := action()
		if err == nil {
			return result, nil
		}
		if attempt >= maxAttempts {
			return nil, err
		}
		fmt.Printf("Attempt %d failed: %s, retrying with the same key\n", attempt, err.Error())
		time.Sleep(time.Duration(attempt) * time.Millisecond)
	}
}

func main() {
	service := NewOrderService()
	result, err := service.ChargeForOrder(42, 250.0)
	if err != nil {
		panic(err)
	}
	fmt.Println("Result: " + result.Status)
	fmt.Printf("Distinct keys sent: %d\n", len(service.PaymentClient.KeysSeen))
}
```

---

## 5. Server-side deduplication

The server receives the key and must decide: have I seen this key before? If yes, return the stored result.

If no, execute the operation, store the result, and return it. The store must be fast enough to check on every request and durable enough to survive restarts.

**javascript**

```javascript
@Service
class PaymentService {
    private final IdempotencyStore store;   // backed by Redis or DB

    public PaymentResult charge(ChargeRequest req) {
        String key = req.getIdempotencyKey();

        // 1. check store first
        Optional<PaymentResult> cached = store.get(key);
        if (cached.isPresent()) {
            log.info("Idempotent replay for key={}", key);
            return cached.get();
        }

        // 2. execute — only runs once per key
        PaymentResult result = doCharge(req.getAmount(), req.getCurrency());

        // 3. store result with TTL
        store.put(key, result, Duration.ofDays(7));

        return result;
    }
}
```

**python**

```python
class ChargeRequest:
    def __init__(self, amount, currency, idempotency_key):
        self.amount = amount
        self.currency = currency
        self.idempotency_key = idempotency_key


class PaymentResult:
    def __init__(self, status):
        self.status = status


# backed by Redis or a DB in production, an in-memory dict here for demonstration
class IdempotencyStore:
    def __init__(self):
        self.store = {}

    def get(self, key):
        return self.store.get(key)

    def put(self, key, result):
        self.store[key] = result


class PaymentService:
    def __init__(self):
        self.store = IdempotencyStore()

    def charge(self, req):
        key = req.idempotency_key

        # 1. check store first
        cached = self.store.get(key)
        if cached is not None:
            print(f"Idempotent replay for key={key}")
            return cached

        # 2. execute, only runs once per key
        result = self._do_charge(req.amount, req.currency)

        # 3. store result (with a TTL in a real store)
        self.store.put(key, result)

        return result

    def _do_charge(self, amount, currency):
        return PaymentResult(f"charged {amount} {currency}")


def main():
    service = PaymentService()
    req = ChargeRequest(100.0, "USD", "key-abc")

    print(service.charge(req).status)
    print(service.charge(req).status)   # same key, replayed from store


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        PaymentService service = new PaymentService();
        ChargeRequest req = new ChargeRequest(100.0, "USD", "key-abc");

        System.out.println(service.charge(req).status);
        System.out.println(service.charge(req).status);   // same key, replayed from store
    }
}

class ChargeRequest {
    double amount;
    String currency;
    String idempotencyKey;
    ChargeRequest(double amount, String currency, String idempotencyKey) {
        this.amount = amount;
        this.currency = currency;
        this.idempotencyKey = idempotencyKey;
    }
    String getIdempotencyKey() { return idempotencyKey; }
    double getAmount() { return amount; }
    String getCurrency() { return currency; }
}

class PaymentResult {
    String status;
    PaymentResult(String status) { this.status = status; }
}

// backed by Redis or a DB in production, an in-memory map here for demonstration
class IdempotencyStore {
    Map<String, PaymentResult> store = new HashMap<>();

    Optional<PaymentResult> get(String key) {
        return Optional.ofNullable(store.get(key));
    }

    void put(String key, PaymentResult result) {
        store.put(key, result);
    }
}

class PaymentService {
    private final IdempotencyStore store = new IdempotencyStore();

    public PaymentResult charge(ChargeRequest req) {
        String key = req.getIdempotencyKey();

        // 1. check store first
        Optional<PaymentResult> cached = store.get(key);
        if (cached.isPresent()) {
            System.out.println("Idempotent replay for key=" + key);
            return cached.get();
        }

        // 2. execute, only runs once per key
        PaymentResult result = doCharge(req.getAmount(), req.getCurrency());

        // 3. store result (with a TTL in a real store)
        store.put(key, result);

        return result;
    }

    private PaymentResult doCharge(double amount, String currency) {
        return new PaymentResult("charged " + amount + " " + currency);
    }
}
```

**cpp**

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>
#include <optional>
#include <sstream>
#include <string>
#include <unordered_map>
using namespace std;

string formatAmount(double v) {
    ostringstream out;
    if (v == floor(v)) {
        out << fixed << setprecision(1) << v;
    } else {
        out << v;
    }
    return out.str();
}

struct ChargeRequest {
    double amount;
    string currency;
    string idempotencyKey;
};

struct PaymentResult {
    string status;
};

// backed by Redis or a DB in production, an in-memory map here for demonstration
class IdempotencyStore {
public:
    unordered_map<string, PaymentResult> store;

    optional<PaymentResult> get(const string& key) {
        auto it = store.find(key);
        if (it == store.end()) return nullopt;
        return it->second;
    }

    void put(const string& key, const PaymentResult& result) {
        store[key] = result;
    }
};

class PaymentService {
    IdempotencyStore store;
public:
    PaymentResult charge(const ChargeRequest& req) {
        const string& key = req.idempotencyKey;

        // 1. check store first
        auto cached = store.get(key);
        if (cached.has_value()) {
            cout << "Idempotent replay for key=" << key << endl;
            return cached.value();
        }

        // 2. execute, only runs once per key
        PaymentResult result = doCharge(req.amount, req.currency);

        // 3. store result (with a TTL in a real store)
        store.put(key, result);

        return result;
    }

private:
    PaymentResult doCharge(double amount, const string& currency) {
        return {"charged " + formatAmount(amount) + " " + currency};
    }
};

int main() {
    PaymentService service;
    ChargeRequest req{100.0, "USD", "key-abc"};

    cout << service.charge(req).status << endl;
    cout << service.charge(req).status << endl;   // same key, replayed from store
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentService service = new PaymentService();
        ChargeRequest req = new ChargeRequest(100.0, "USD", "key-abc");

        Console.WriteLine(service.Charge(req).Status);
        Console.WriteLine(service.Charge(req).Status);   // same key, replayed from store
    }
}

class ChargeRequest
{
    public double Amount { get; private set; }
    public string Currency { get; private set; }
    public string IdempotencyKey { get; private set; }

    public ChargeRequest(double amount, string currency, string idempotencyKey)
    {
        Amount = amount;
        Currency = currency;
        IdempotencyKey = idempotencyKey;
    }
}

class PaymentResult
{
    public string Status;
    public PaymentResult(string status) { Status = status; }
}

// backed by Redis or a DB in production, an in-memory map here for demonstration
class IdempotencyStore
{
    private Dictionary<string, PaymentResult> store = new Dictionary<string, PaymentResult>();

    public PaymentResult Get(string key)
    {
        PaymentResult result;
        return store.TryGetValue(key, out result) ? result : null;
    }

    public void Put(string key, PaymentResult result)
    {
        store[key] = result;
    }
}

class PaymentService
{
    private readonly IdempotencyStore store = new IdempotencyStore();

    public PaymentResult Charge(ChargeRequest req)
    {
        string key = req.IdempotencyKey;

        // 1. check store first
        PaymentResult cached = store.Get(key);
        if (cached != null)
        {
            Console.WriteLine("Idempotent replay for key=" + key);
            return cached;
        }

        // 2. execute, only runs once per key
        PaymentResult result = DoCharge(req.Amount, req.Currency);

        // 3. store result (with a TTL in a real store)
        store.Put(key, result);

        return result;
    }

    private PaymentResult DoCharge(double amount, string currency)
    {
        return new PaymentResult("charged " + amount.ToString("0.0###", CultureInfo.InvariantCulture) + " " + currency);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func formatAmount(v float64) string {
	if v == math.Trunc(v) {
		return fmt.Sprintf("%.1f", v)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

type ChargeRequest struct {
	Amount         float64
	Currency       string
	IdempotencyKey string
}

type PaymentResult struct {
	Status string
}

// backed by Redis or a DB in production, an in-memory map here for demonstration
type IdempotencyStore struct {
	store map[string]*PaymentResult
}

func NewIdempotencyStore() *IdempotencyStore {
	return &IdempotencyStore{store: make(map[string]*PaymentResult)}
}

func (s *IdempotencyStore) Get(key string) (*PaymentResult, bool) {
	result, ok := s.store[key]
	return result, ok
}

func (s *IdempotencyStore) Put(key string, result *PaymentResult) {
	s.store[key] = result
}

type PaymentService struct {
	store *IdempotencyStore
}

func NewPaymentService() *PaymentService {
	return &PaymentService{store: NewIdempotencyStore()}
}

func (s *PaymentService) Charge(req ChargeRequest) *PaymentResult {
	key := req.IdempotencyKey

	// 1. check store first
	if cached, ok := s.store.Get(key); ok {
		fmt.Println("Idempotent replay for key=" + key)
		return cached
	}

	// 2. execute, only runs once per key
	result := s.doCharge(req.Amount, req.Currency)

	// 3. store result (with a TTL in a real store)
	s.store.Put(key, result)

	return result
}

func (s *PaymentService) doCharge(amount float64, currency string) *PaymentResult {
	return &PaymentResult{Status: "charged " + formatAmount(amount) + " " + currency}
}

func main() {
	service := NewPaymentService()
	req := ChargeRequest{Amount: 100.0, Currency: "USD", IdempotencyKey: "key-abc"}

	fmt.Println(service.Charge(req).Status)
	fmt.Println(service.Charge(req).Status) // same key, replayed from store
}
```

---

## 6. In-flight deduplication (concurrent same key)

**A subtle race:** two retries arrive at the server simultaneously, before either has finished executing.

Both check the store, both find nothing, both start executing and you get two charges again. The fix is to lock the key for the duration of the first execution so the second waits and then reads the stored result.

**javascript**

```javascript
class PaymentService {
    // Redis SET NX (set-if-not-exists) as a distributed lock
    PaymentResult charge(ChargeRequest req) throws Exception {
        String key = req.getIdempotencyKey();
        String lockKey = "lock:" + key;

        // try to acquire lock — only first caller wins
        boolean locked = redis.setNX(lockKey, "1", Duration.ofSeconds(30));

        if (!locked) {
            // another thread is executing — wait for result
            return waitForResult(key);
        }

        try {
            Optional<PaymentResult> cached = store.get(key);
            if (cached.isPresent()) return cached.get();

            PaymentResult result = doCharge(req.getAmount(), req.getCurrency());
            store.put(key, result, Duration.ofDays(7));
            return result;
        } finally {
            redis.del(lockKey);
        }
    }
}
```

**python**

```python
class PaymentResult:
    def __init__(self, status):
        self.status = status


class ChargeRequest:
    def __init__(self, amount, currency, idempotency_key):
        self.amount = amount
        self.currency = currency
        self.idempotency_key = idempotency_key


# simulates a Redis client's SET NX (set-if-not-exists) as a distributed lock,
# using an in-memory set here since there is no real Redis in this demo
class FakeRedis:
    def __init__(self):
        self.locks = set()

    def set_nx(self, key):
        if key in self.locks:
            return False
        self.locks.add(key)
        return True

    def delete(self, key):
        self.locks.discard(key)


class PaymentService:
    def __init__(self):
        self.redis = FakeRedis()
        self.store = {}

    def charge(self, req):
        key = req.idempotency_key
        lock_key = f"lock:{key}"

        # try to acquire lock, only first caller wins
        locked = self.redis.set_nx(lock_key)

        if not locked:
            # another thread is executing, wait for result
            return self._wait_for_result(key)

        try:
            cached = self.store.get(key)
            if cached is not None:
                return cached

            result = PaymentResult(f"charged {req.amount} {req.currency}")
            self.store[key] = result
            return result
        finally:
            self.redis.delete(lock_key)

    def _wait_for_result(self, key):
        return self.store.get(key)


def main():
    service = PaymentService()
    result = service.charge(ChargeRequest(75.0, "USD", "key-xyz"))
    print(result.status)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;
import java.util.concurrent.*;

public class Main {
    public static void main(String[] args) {
        PaymentService service = new PaymentService();
        PaymentResult result = service.charge(new ChargeRequest(75.0, "USD", "key-xyz"));
        System.out.println(result.status);
    }
}

class PaymentResult {
    String status;
    PaymentResult(String status) { this.status = status; }
}

class ChargeRequest {
    double amount;
    String currency;
    String idempotencyKey;
    ChargeRequest(double amount, String currency, String idempotencyKey) {
        this.amount = amount;
        this.currency = currency;
        this.idempotencyKey = idempotencyKey;
    }
    String getIdempotencyKey() { return idempotencyKey; }
    double getAmount() { return amount; }
    String getCurrency() { return currency; }
}

// simulates a Redis client's SET NX (set-if-not-exists) as a distributed lock,
// using an in-memory set here since there is no real Redis in this demo
class FakeRedis {
    Set<String> locks = ConcurrentHashMap.newKeySet();

    boolean setNX(String key) {
        return locks.add(key);   // true only if key was not already present
    }

    void del(String key) {
        locks.remove(key);
    }
}

class PaymentService {
    FakeRedis redis = new FakeRedis();
    Map<String, PaymentResult> store = new ConcurrentHashMap<>();

    PaymentResult charge(ChargeRequest req) {
        String key = req.getIdempotencyKey();
        String lockKey = "lock:" + key;

        // try to acquire lock, only first caller wins
        boolean locked = redis.setNX(lockKey);

        if (!locked) {
            // another thread is executing, wait for result
            return waitForResult(key);
        }

        try {
            PaymentResult cached = store.get(key);
            if (cached != null) return cached;

            PaymentResult result = new PaymentResult("charged " + req.getAmount() + " " + req.getCurrency());
            store.put(key, result);
            return result;
        } finally {
            redis.del(lockKey);
        }
    }

    PaymentResult waitForResult(String key) {
        return store.get(key);
    }
}
```

**cpp**

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>
#include <set>
#include <sstream>
#include <string>
#include <unordered_map>
using namespace std;

string formatAmount(double v) {
    ostringstream out;
    if (v == floor(v)) {
        out << fixed << setprecision(1) << v;
    } else {
        out << v;
    }
    return out.str();
}

struct PaymentResult {
    string status;
};

struct ChargeRequest {
    double amount;
    string currency;
    string idempotencyKey;
};

// simulates a Redis client's SET NX (set-if-not-exists) as a distributed lock,
// using an in-memory set here since there is no real Redis in this demo
class FakeRedis {
public:
    set<string> locks;

    bool setNX(const string& key) {
        return locks.insert(key).second;
    }

    void del(const string& key) {
        locks.erase(key);
    }
};

class PaymentService {
    FakeRedis redis;
    unordered_map<string, PaymentResult> store;
public:
    PaymentResult charge(const ChargeRequest& req) {
        const string& key = req.idempotencyKey;
        string lockKey = "lock:" + key;

        // try to acquire lock, only first caller wins
        bool locked = redis.setNX(lockKey);

        if (!locked) {
            // another thread is executing, wait for result
            return waitForResult(key);
        }

        auto cached = store.find(key);
        if (cached != store.end()) {
            redis.del(lockKey);
            return cached->second;
        }

        PaymentResult result{"charged " + formatAmount(req.amount) + " " + req.currency};
        store[key] = result;
        redis.del(lockKey);
        return result;
    }

    PaymentResult waitForResult(const string& key) {
        return store[key];
    }
};

int main() {
    PaymentService service;
    PaymentResult result = service.charge({75.0, "USD", "key-xyz"});
    cout << result.status << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentService service = new PaymentService();
        PaymentResult result = service.Charge(new ChargeRequest(75.0, "USD", "key-xyz"));
        Console.WriteLine(result.Status);
    }
}

class PaymentResult
{
    public string Status;
    public PaymentResult(string status) { Status = status; }
}

class ChargeRequest
{
    public double Amount { get; private set; }
    public string Currency { get; private set; }
    public string IdempotencyKey { get; private set; }

    public ChargeRequest(double amount, string currency, string idempotencyKey)
    {
        Amount = amount;
        Currency = currency;
        IdempotencyKey = idempotencyKey;
    }
}

// simulates a Redis client's SET NX (set-if-not-exists) as a distributed lock,
// using an in-memory set here since there is no real Redis in this demo
class FakeRedis
{
    private readonly HashSet<string> locks = new HashSet<string>();

    public bool SetNX(string key)
    {
        lock (locks)
        {
            return locks.Add(key);
        }
    }

    public void Del(string key)
    {
        lock (locks)
        {
            locks.Remove(key);
        }
    }
}

class PaymentService
{
    private readonly FakeRedis redis = new FakeRedis();
    private readonly Dictionary<string, PaymentResult> store = new Dictionary<string, PaymentResult>();

    public PaymentResult Charge(ChargeRequest req)
    {
        string key = req.IdempotencyKey;
        string lockKey = "lock:" + key;

        // try to acquire lock, only first caller wins
        bool locked = redis.SetNX(lockKey);

        if (!locked)
        {
            // another thread is executing, wait for result
            return WaitForResult(key);
        }

        try
        {
            PaymentResult cached = WaitForResult(key);
            if (cached != null) return cached;

            PaymentResult result = new PaymentResult("charged " + req.Amount.ToString("0.0###", CultureInfo.InvariantCulture) + " " + req.Currency);
            lock (store)
            {
                store[key] = result;
            }
            return result;
        }
        finally
        {
            redis.Del(lockKey);
        }
    }

    public PaymentResult WaitForResult(string key)
    {
        lock (store)
        {
            PaymentResult result;
            return store.TryGetValue(key, out result) ? result : null;
        }
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
	"sync"
)

func formatAmount(v float64) string {
	if v == math.Trunc(v) {
		return fmt.Sprintf("%.1f", v)
	}
	return strconv.FormatFloat(v, 'f', -1, 64)
}

type PaymentResult struct {
	Status string
}

type ChargeRequest struct {
	Amount         float64
	Currency       string
	IdempotencyKey string
}

// simulates a Redis client's SET NX (set-if-not-exists) as a distributed lock,
// using an in-memory set here since there is no real Redis in this demo
type FakeRedis struct {
	mu    sync.Mutex
	locks map[string]bool
}

func (r *FakeRedis) SetNX(key string) bool {
	r.mu.Lock()
	defer r.mu.Unlock()
	if r.locks[key] {
		return false
	}
	r.locks[key] = true
	return true
}

func (r *FakeRedis) Del(key string) {
	r.mu.Lock()
	defer r.mu.Unlock()
	delete(r.locks, key)
}

type PaymentService struct {
	redis *FakeRedis
	mu    sync.Mutex
	store map[string]*PaymentResult
}

func NewPaymentService() *PaymentService {
	return &PaymentService{
		redis: &FakeRedis{locks: make(map[string]bool)},
		store: make(map[string]*PaymentResult),
	}
}

func (s *PaymentService) Charge(req ChargeRequest) *PaymentResult {
	key := req.IdempotencyKey
	lockKey := "lock:" + key

	// try to acquire lock, only first caller wins
	locked := s.redis.SetNX(lockKey)

	if !locked {
		// another thread is executing, wait for result
		return s.WaitForResult(key)
	}
	defer s.redis.Del(lockKey)

	if cached := s.WaitForResult(key); cached != nil {
		return cached
	}

	result := &PaymentResult{Status: "charged " + formatAmount(req.Amount) + " " + req.Currency}
	s.mu.Lock()
	s.store[key] = result
	s.mu.Unlock()
	return result
}

func (s *PaymentService) WaitForResult(key string) *PaymentResult {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.store[key]
}

func main() {
	service := NewPaymentService()
	result := service.Charge(ChargeRequest{Amount: 75.0, Currency: "USD", IdempotencyKey: "key-xyz"})
	fmt.Println(result.Status)
}
```

### 

## 7. Database-level enforcement

For operations that write to a database, a unique constraint on the idempotency key column is the most reliable safety net.

Even if application logic has a bug that skips the key check, the database will reject the duplicate insert. The unique constraint is the last line of defence.

**javascript**

```javascript
-- Schema: unique constraint on idempotency_key
CREATE TABLE payments (
    id               BIGSERIAL PRIMARY KEY,
    idempotency_key  TEXT        NOT NULL UNIQUE,
    account_id       BIGINT      NOT NULL,
    amount           NUMERIC     NOT NULL,
    status           TEXT        NOT NULL,
    created_at       TIMESTAMPTZ DEFAULT now()
);

// Java: catch duplicate key violation
try {
    paymentRepo.insert(new Payment(key, accountId, amount, "COMPLETED"));
} catch (DataIntegrityViolationException e) {
    // duplicate key — return existing record
    return paymentRepo.findByIdempotencyKey(key)
                      .orElseThrow();
}
```

**python**

```python
# Schema: unique constraint on idempotency_key
# CREATE TABLE payments (
#     id               BIGSERIAL PRIMARY KEY,
#     idempotency_key  TEXT        NOT NULL UNIQUE,
#     account_id       BIGINT      NOT NULL,
#     amount           NUMERIC     NOT NULL,
#     status           TEXT        NOT NULL,
#     created_at       TIMESTAMPTZ DEFAULT now()
# );

class Payment:
    def __init__(self, idempotency_key, account_id, amount, status):
        self.idempotency_key = idempotency_key
        self.account_id = account_id
        self.amount = amount
        self.status = status


class DuplicateKeyError(Exception):
    pass


# simulates a database enforcing a UNIQUE constraint on idempotency_key
class PaymentRepository:
    def __init__(self):
        self.by_key = {}

    def insert(self, payment):
        if payment.idempotency_key in self.by_key:
            raise DuplicateKeyError()
        self.by_key[payment.idempotency_key] = payment
        return payment

    def find_by_idempotency_key(self, key):
        return self.by_key.get(key)


def main():
    payment_repo = PaymentRepository()
    key = "key-1"
    account_id = 7
    amount = 250.0

    try:
        result = payment_repo.insert(Payment(key, account_id, amount, "COMPLETED"))
    except DuplicateKeyError:
        # duplicate key, return existing record
        result = payment_repo.find_by_idempotency_key(key)
    print(f"Status: {result.status}")

    # second attempt with the same key hits the duplicate branch
    try:
        result = payment_repo.insert(Payment(key, account_id, amount, "COMPLETED"))
    except DuplicateKeyError:
        result = payment_repo.find_by_idempotency_key(key)
        print("Duplicate detected, returned existing record")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

// Schema: unique constraint on idempotency_key
// CREATE TABLE payments (
//     id               BIGSERIAL PRIMARY KEY,
//     idempotency_key  TEXT        NOT NULL UNIQUE,
//     account_id       BIGINT      NOT NULL,
//     amount           NUMERIC     NOT NULL,
//     status           TEXT        NOT NULL,
//     created_at       TIMESTAMPTZ DEFAULT now()
// );

public class Main {
    public static void main(String[] args) {
        PaymentRepository paymentRepo = new PaymentRepository();
        String key = "key-1";
        long accountId = 7;
        double amount = 250.0;

        Payment result;
        try {
            result = paymentRepo.insert(new Payment(key, accountId, amount, "COMPLETED"));
        } catch (DuplicateKeyException e) {
            // duplicate key, return existing record
            result = paymentRepo.findByIdempotencyKey(key);
        }
        System.out.println("Status: " + result.status);

        // second attempt with the same key hits the duplicate branch
        try {
            result = paymentRepo.insert(new Payment(key, accountId, amount, "COMPLETED"));
        } catch (DuplicateKeyException e) {
            result = paymentRepo.findByIdempotencyKey(key);
            System.out.println("Duplicate detected, returned existing record");
        }
    }
}

class Payment {
    String idempotencyKey;
    long accountId;
    double amount;
    String status;
    Payment(String idempotencyKey, long accountId, double amount, String status) {
        this.idempotencyKey = idempotencyKey;
        this.accountId = accountId;
        this.amount = amount;
        this.status = status;
    }
}

class DuplicateKeyException extends RuntimeException {}

// simulates a database enforcing a UNIQUE constraint on idempotency_key
class PaymentRepository {
    Map<String, Payment> byKey = new HashMap<>();

    Payment insert(Payment payment) {
        if (byKey.containsKey(payment.idempotencyKey)) {
            throw new DuplicateKeyException();
        }
        byKey.put(payment.idempotencyKey, payment);
        return payment;
    }

    Payment findByIdempotencyKey(String key) {
        return byKey.get(key);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
using namespace std;

// Schema: unique constraint on idempotency_key
// CREATE TABLE payments (
//     id               BIGSERIAL PRIMARY KEY,
//     idempotency_key  TEXT        NOT NULL UNIQUE,
//     account_id       BIGINT      NOT NULL,
//     amount           NUMERIC     NOT NULL,
//     status           TEXT        NOT NULL,
//     created_at       TIMESTAMPTZ DEFAULT now()
// );

struct Payment {
    string idempotencyKey;
    long accountId;
    double amount;
    string status;
};

struct DuplicateKeyException : public exception {};

// simulates a database enforcing a UNIQUE constraint on idempotency_key
class PaymentRepository {
public:
    unordered_map<string, Payment> byKey;

    Payment insert(const Payment& payment) {
        if (byKey.count(payment.idempotencyKey)) {
            throw DuplicateKeyException();
        }
        byKey[payment.idempotencyKey] = payment;
        return payment;
    }

    Payment findByIdempotencyKey(const string& key) {
        return byKey[key];
    }
};

int main() {
    PaymentRepository paymentRepo;
    string key = "key-1";
    long accountId = 7;
    double amount = 250.0;

    Payment result;
    try {
        result = paymentRepo.insert({key, accountId, amount, "COMPLETED"});
    } catch (const DuplicateKeyException&) {
        // duplicate key, return existing record
        result = paymentRepo.findByIdempotencyKey(key);
    }
    cout << "Status: " << result.status << endl;

    // second attempt with the same key hits the duplicate branch
    try {
        result = paymentRepo.insert({key, accountId, amount, "COMPLETED"});
    } catch (const DuplicateKeyException&) {
        result = paymentRepo.findByIdempotencyKey(key);
        cout << "Duplicate detected, returned existing record" << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

// Schema: unique constraint on idempotency_key
// CREATE TABLE payments (
//     id               BIGSERIAL PRIMARY KEY,
//     idempotency_key  TEXT        NOT NULL UNIQUE,
//     account_id       BIGINT      NOT NULL,
//     amount           NUMERIC     NOT NULL,
//     status           TEXT        NOT NULL,
//     created_at       TIMESTAMPTZ DEFAULT now()
// );

public class Program
{
    public static void Main(string[] args)
    {
        PaymentRepository paymentRepo = new PaymentRepository();
        string key = "key-1";
        long accountId = 7;
        double amount = 250.0;

        Payment result;
        try
        {
            result = paymentRepo.Insert(new Payment(key, accountId, amount, "COMPLETED"));
        }
        catch (DuplicateKeyException)
        {
            // duplicate key, return existing record
            result = paymentRepo.FindByIdempotencyKey(key);
        }
        Console.WriteLine("Status: " + result.Status);

        // second attempt with the same key hits the duplicate branch
        try
        {
            result = paymentRepo.Insert(new Payment(key, accountId, amount, "COMPLETED"));
        }
        catch (DuplicateKeyException)
        {
            result = paymentRepo.FindByIdempotencyKey(key);
            Console.WriteLine("Duplicate detected, returned existing record");
        }
    }
}

class Payment
{
    public string IdempotencyKey;
    public long AccountId;
    public double Amount;
    public string Status;

    public Payment(string idempotencyKey, long accountId, double amount, string status)
    {
        IdempotencyKey = idempotencyKey;
        AccountId = accountId;
        Amount = amount;
        Status = status;
    }
}

class DuplicateKeyException : Exception
{
}

// simulates a database enforcing a UNIQUE constraint on idempotency_key
class PaymentRepository
{
    private readonly Dictionary<string, Payment> byKey = new Dictionary<string, Payment>();

    public Payment Insert(Payment payment)
    {
        if (byKey.ContainsKey(payment.IdempotencyKey))
        {
            throw new DuplicateKeyException();
        }
        byKey[payment.IdempotencyKey] = payment;
        return payment;
    }

    public Payment FindByIdempotencyKey(string key)
    {
        Payment payment;
        return byKey.TryGetValue(key, out payment) ? payment : null;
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

// Schema: unique constraint on idempotency_key
// CREATE TABLE payments (
//     id               BIGSERIAL PRIMARY KEY,
//     idempotency_key  TEXT        NOT NULL UNIQUE,
//     account_id       BIGINT      NOT NULL,
//     amount           NUMERIC     NOT NULL,
//     status           TEXT        NOT NULL,
//     created_at       TIMESTAMPTZ DEFAULT now()
// );

type Payment struct {
	IdempotencyKey string
	AccountID      int64
	Amount         float64
	Status         string
}

var ErrDuplicateKey = errors.New("duplicate key")

// simulates a database enforcing a UNIQUE constraint on idempotency_key
type PaymentRepository struct {
	byKey map[string]*Payment
}

func NewPaymentRepository() *PaymentRepository {
	return &PaymentRepository{byKey: make(map[string]*Payment)}
}

func (r *PaymentRepository) Insert(payment *Payment) (*Payment, error) {
	if _, exists := r.byKey[payment.IdempotencyKey]; exists {
		return nil, ErrDuplicateKey
	}
	r.byKey[payment.IdempotencyKey] = payment
	return payment, nil
}

func (r *PaymentRepository) FindByIdempotencyKey(key string) *Payment {
	return r.byKey[key]
}

func main() {
	paymentRepo := NewPaymentRepository()
	key := "key-1"
	var accountID int64 = 7
	amount := 250.0

	result, err := paymentRepo.Insert(&Payment{key, accountID, amount, "COMPLETED"})
	if errors.Is(err, ErrDuplicateKey) {
		// duplicate key, return existing record
		result = paymentRepo.FindByIdempotencyKey(key)
	}
	fmt.Println("Status: " + result.Status)

	// second attempt with the same key hits the duplicate branch
	result, err = paymentRepo.Insert(&Payment{key, accountID, amount, "COMPLETED"})
	if errors.Is(err, ErrDuplicateKey) {
		result = paymentRepo.FindByIdempotencyKey(key)
		fmt.Println("Duplicate detected, returned existing record")
	}
}
```

### 

## 8. Key expiry and storage design

Idempotency keys cannot be stored forever the store would grow unboundedly.

The TTL (time-to-live) must be long enough that any realistic retry window fits comfortably inside it, but short enough to reclaim space. A common choice is 7 to 30 days for payment-level operations.

##### What to store

- The idempotency key itself
- The serialised response body
- The HTTP status code returned
- A timestamp of first execution
- The request fingerprint (optional, to detect key reuse with a different payload)

##### Storage backend choice

- Redis with `SET key value EX ttl` fast, simple, right for most cases
- Database unique column slower but durable across restarts, doubles as audit trail
- In-memory map only valid for single-node, single-process, non-persistent scenarios
- **Avoid**: Bloom filters alone (false negatives possible), file system (no atomic check-and-set)

---

## 9. Payload fingerprinting

What should the server do if the same key arrives with a different payload? The safe answer is to reject it return a 422 or 409 and tell the caller that this key has already been used for a different operation.

This prevents an attacker (or a buggy client) from reusing a key to change the amount of an already-processed charge.

**javascript**

```javascript
class IdempotencyStore {
    record Entry(String fingerprint, Object result) {}

    Object getOrExecute(String key, String fingerprint,
                         Supplier<Object> action) {
        Entry existing = store.get(key);
        if (existing != null) {
            if (!existing.fingerprint().equals(fingerprint))
                throw new ConflictException(
                    "Key already used with different payload");
            return existing.result();
        }
        Object result = action.get();
        store.put(key, new Entry(fingerprint, result), TTL);
        return result;
    }
}

// fingerprint = SHA-256 hash of sorted request body
String fingerprint = sha256(sortedJson(req));
```

**python**

```python
import hashlib


class ConflictError(Exception):
    pass


class Entry:
    def __init__(self, fingerprint, result):
        self.fingerprint = fingerprint
        self.result = result


class IdempotencyStore:
    def __init__(self):
        self.store = {}

    def get_or_execute(self, key, fingerprint, action):
        existing = self.store.get(key)
        if existing is not None:
            if existing.fingerprint != fingerprint:
                raise ConflictError("Key already used with different payload")
            return existing.result
        result = action()
        self.store[key] = Entry(fingerprint, result)
        return result

    @staticmethod
    def sha256(text):
        return hashlib.sha256(text.encode()).hexdigest()


def main():
    idempotency_store = IdempotencyStore()
    key = "key-1"

    # fingerprint = SHA-256 hash of sorted request body
    fingerprint = IdempotencyStore.sha256('{"amount":100}')

    result = idempotency_store.get_or_execute(key, fingerprint, lambda: "charged $100")
    print(f"Result: {result}")

    # same key and same fingerprint, replayed
    replay = idempotency_store.get_or_execute(key, fingerprint, lambda: "charged $100")
    print(f"Replay: {replay}")

    # same key but different payload, conflict
    try:
        different_fingerprint = IdempotencyStore.sha256('{"amount":500}')
        idempotency_store.get_or_execute(key, different_fingerprint, lambda: "charged $500")
    except ConflictError as e:
        print(f"Conflict detected: {e}")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;
import java.security.MessageDigest;

public class Main {
    public static void main(String[] args) {
        IdempotencyStore idempotencyStore = new IdempotencyStore();
        String key = "key-1";

        // fingerprint = SHA-256 hash of sorted request body
        String fingerprint = IdempotencyStore.sha256("{\"amount\":100}");

        Object result = idempotencyStore.getOrExecute(key, fingerprint, () -> "charged $100");
        System.out.println("Result: " + result);

        // same key and same fingerprint, replayed
        Object replay = idempotencyStore.getOrExecute(key, fingerprint, () -> "charged $100");
        System.out.println("Replay: " + replay);

        // same key but different payload, conflict
        try {
            String differentFingerprint = IdempotencyStore.sha256("{\"amount\":500}");
            idempotencyStore.getOrExecute(key, differentFingerprint, () -> "charged $500");
        } catch (ConflictException e) {
            System.out.println("Conflict detected: " + e.getMessage());
        }
    }
}

class ConflictException extends RuntimeException {
    ConflictException(String msg) { super(msg); }
}

class Entry {
    String fingerprint;
    Object result;
    Entry(String fingerprint, Object result) {
        this.fingerprint = fingerprint;
        this.result = result;
    }
}

class IdempotencyStore {
    Map<String, Entry> store = new HashMap<>();

    Object getOrExecute(String key, String fingerprint, java.util.function.Supplier<Object> action) {
        Entry existing = store.get(key);
        if (existing != null) {
            if (!existing.fingerprint.equals(fingerprint))
                throw new ConflictException("Key already used with different payload");
            return existing.result;
        }
        Object result = action.get();
        store.put(key, new Entry(fingerprint, result));
        return result;
    }

    static String sha256(String input) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(input.getBytes("UTF-8"));
            StringBuilder hex = new StringBuilder();
            for (byte b : hash) hex.append(String.format("%02x", b));
            return hex.toString();
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
```

**cpp**

```cpp
#include <cstdint>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>
using namespace std;

struct ConflictException : public runtime_error {
    ConflictException(const string& msg) : runtime_error(msg) {}
};

struct Entry {
    string fingerprint;
    string result;
};

class IdempotencyStore {
public:
    unordered_map<string, Entry> store;

    template <typename Func>
    string getOrExecute(const string& key, const string& fingerprint, Func action) {
        auto it = store.find(key);
        if (it != store.end()) {
            if (it->second.fingerprint != fingerprint)
                throw ConflictException("Key already used with different payload");
            return it->second.result;
        }
        string result = action();
        store[key] = {fingerprint, result};
        return result;
    }

    static string sha256(const string& input) {
        static const uint32_t k[64] = {
            0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
            0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
            0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
            0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
            0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
            0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
            0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
            0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
        };
        uint32_t h[8] = {0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19};
        vector<uint8_t> msg(input.begin(), input.end());
        uint64_t bitLen = (uint64_t)msg.size() * 8;
        msg.push_back(0x80);
        while (msg.size() % 64 != 56) msg.push_back(0);
        for (int i = 7; i >= 0; i--) msg.push_back((uint8_t)(bitLen >> (i * 8)));
        auto rotr = [](uint32_t x, int n) { return (x >> n) | (x << (32 - n)); };
        for (size_t off = 0; off < msg.size(); off += 64) {
            uint32_t w[64];
            for (int i = 0; i < 16; i++) {
                w[i] = ((uint32_t)msg[off + 4 * i] << 24) | ((uint32_t)msg[off + 4 * i + 1] << 16)
                     | ((uint32_t)msg[off + 4 * i + 2] << 8) | (uint32_t)msg[off + 4 * i + 3];
            }
            for (int i = 16; i < 64; i++) {
                uint32_t s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
                uint32_t s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
                w[i] = w[i - 16] + s0 + w[i - 7] + s1;
            }
            uint32_t a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7];
            for (int i = 0; i < 64; i++) {
                uint32_t t1 = hh + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ (~e & g)) + k[i] + w[i];
                uint32_t t2 = (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
                hh = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
            }
            h[0] += a; h[1] += b; h[2] += c; h[3] += d; h[4] += e; h[5] += f; h[6] += g; h[7] += hh;
        }
        ostringstream hex;
        for (uint32_t v : h) hex << std::hex << setw(8) << setfill('0') << v;
        return hex.str();
    }
};

int main() {
    IdempotencyStore idempotencyStore;
    string key = "key-1";

    // fingerprint = SHA-256 hash of sorted request body
    string fingerprint = IdempotencyStore::sha256(R"({"amount":100})");

    string result = idempotencyStore.getOrExecute(key, fingerprint, []() { return string("charged $100"); });
    cout << "Result: " << result << endl;

    // same key and same fingerprint, replayed
    string replay = idempotencyStore.getOrExecute(key, fingerprint, []() { return string("charged $100"); });
    cout << "Replay: " << replay << endl;

    // same key but different payload, conflict
    try {
        string differentFingerprint = IdempotencyStore::sha256(R"({"amount":500})");
        idempotencyStore.getOrExecute(key, differentFingerprint, []() { return string("charged $500"); });
    } catch (const ConflictException& e) {
        cout << "Conflict detected: " << e.what() << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Security.Cryptography;
using System.Text;

public class Program
{
    public static void Main(string[] args)
    {
        IdempotencyStore idempotencyStore = new IdempotencyStore();
        string key = "key-1";

        // fingerprint = SHA-256 hash of sorted request body
        string fingerprint = IdempotencyStore.Sha256("{\"amount\":100}");

        object result = idempotencyStore.GetOrExecute(key, fingerprint, () => "charged $100");
        Console.WriteLine("Result: " + result);

        // same key and same fingerprint, replayed
        object replay = idempotencyStore.GetOrExecute(key, fingerprint, () => "charged $100");
        Console.WriteLine("Replay: " + replay);

        // same key but different payload, conflict
        try
        {
            string differentFingerprint = IdempotencyStore.Sha256("{\"amount\":500}");
            idempotencyStore.GetOrExecute(key, differentFingerprint, () => "charged $500");
        }
        catch (ConflictException e)
        {
            Console.WriteLine("Conflict detected: " + e.Message);
        }
    }
}

class ConflictException : Exception
{
    public ConflictException(string msg) : base(msg) { }
}

class Entry
{
    public string Fingerprint;
    public object Result;

    public Entry(string fingerprint, object result)
    {
        Fingerprint = fingerprint;
        Result = result;
    }
}

class IdempotencyStore
{
    private readonly Dictionary<string, Entry> store = new Dictionary<string, Entry>();

    public object GetOrExecute(string key, string fingerprint, Func<object> action)
    {
        Entry existing;
        if (store.TryGetValue(key, out existing))
        {
            if (existing.Fingerprint != fingerprint)
                throw new ConflictException("Key already used with different payload");
            return existing.Result;
        }
        object result = action();
        store[key] = new Entry(fingerprint, result);
        return result;
    }

    public static string Sha256(string input)
    {
        using (SHA256 digest = SHA256.Create())
        {
            byte[] hash = digest.ComputeHash(Encoding.UTF8.GetBytes(input));
            StringBuilder hex = new StringBuilder();
            foreach (byte b in hash) hex.Append(b.ToString("x2"));
            return hex.ToString();
        }
    }
}
```

**go**

```go
package main

import (
	"crypto/sha256"
	"encoding/hex"
	"fmt"
)

type ConflictError struct {
	msg string
}

func (e *ConflictError) Error() string {
	return e.msg
}

type Entry struct {
	Fingerprint string
	Result      interface{}
}

type IdempotencyStore struct {
	store map[string]*Entry
}

func NewIdempotencyStore() *IdempotencyStore {
	return &IdempotencyStore{store: make(map[string]*Entry)}
}

func (s *IdempotencyStore) GetOrExecute(key, fingerprint string, action func() interface{}) (interface{}, error) {
	if existing, ok := s.store[key]; ok {
		if existing.Fingerprint != fingerprint {
			return nil, &ConflictError{msg: "Key already used with different payload"}
		}
		return existing.Result, nil
	}
	result := action()
	s.store[key] = &Entry{Fingerprint: fingerprint, Result: result}
	return result, nil
}

func Sha256(input string) string {
	hash := sha256.Sum256([]byte(input))
	return hex.EncodeToString(hash[:])
}

func main() {
	idempotencyStore := NewIdempotencyStore()
	key := "key-1"

	// fingerprint = SHA-256 hash of sorted request body
	fingerprint := Sha256(`{"amount":100}`)

	result, _ := idempotencyStore.GetOrExecute(key, fingerprint, func() interface{} { return "charged $100" })
	fmt.Printf("Result: %v\n", result)

	// same key and same fingerprint, replayed
	replay, _ := idempotencyStore.GetOrExecute(key, fingerprint, func() interface{} { return "charged $100" })
	fmt.Printf("Replay: %v\n", replay)

	// same key but different payload, conflict
	differentFingerprint := Sha256(`{"amount":500}`)
	if _, err := idempotencyStore.GetOrExecute(key, differentFingerprint, func() interface{} { return "charged $500" }); err != nil {
		fmt.Println("Conflict detected: " + err.Error())
	}
}
```

Suppose a client sends:

**java**

```java
Key = abc
Amount = $100
```

The server processes the payment and stores:

- Idempotency Key: `abc`
- Fingerprint (hash of the request payload)
- Result

Later, someone sends:

**java**

```java
Key = abc
Amount = $500
```

using the **same idempotency key** but with a **different payload**.

The server checks the stored fingerprint against the new request's fingerprint. If they don't match, it rejects the request with an error such as **409 Conflict** or **422 Unprocessable Entity**.

This prevents a buggy client or attacker from reusing an old idempotency key to perform a different operation.

In short:

- **Same key + same payload** → Return the cached result.
- **Same key + different payload** → Reject the request.
- **New key** → Process normally.

This ensures that an idempotency key always represents **one specific operation and one specific payload**.

---

## 10. Common mistakes

**Mistake 1: new key per retry **The most common mistake. The key is generated inside the retry loop, so every attempt is a fresh first call. The server sees three different keys, executes three times, and the user is charged three times. Generate the key once, before any attempt.

**Mistake 2: no concurrent deduplication **Two retries arrive simultaneously. Both check the store and find nothing. Both execute. The unique constraint on the database catches it, but only after both charges have been issued to the payment network. Add a distributed lock (Redis SET NX) to prevent concurrent execution of the same key, not just sequential deduplication.

**Mistake 3: no payload fingerprint check **Same key, different amount. Without fingerprinting the payload, the server happily charges the new amount and treats it as the cached response for the original key. Always hash the request body and reject mismatches.

**Mistake 4: storing keys in memory only **An in-memory map works until the server restarts. After restart, the store is empty every previously-seen key looks new, and the next retry causes a duplicate execution. Use Redis or a database for the idempotency store in any production service.

**Mistake 5: TTL too short **A 60-second TTL means any client that retries after a minute sees a fresh key and causes a duplicate. TTL must cover the entire realistic retry window including backoff, plus a margin. For payment-level operations, 7 days is the industry standard minimum.

---

## 11. Quick reference

1. Idempotency key **UUID generated once per logical operation, before any attempt, sent on every retry as a header or body field.
2. Server deduplication **Check store on arrival. Cache hit → return stored result. Cache miss → execute, store, return.
3. Concurrent safety **Redis SET NX lock per key prevents two simultaneous first executions from both slipping through the empty store check.
4. Database constraint **Unique index on the idempotency key column is the last-resort safety net even if application logic has a bug.
5. Payload fingerprint **SHA-256 of the canonical request body stored with the key. Reject any replay that arrives with a different hash.
6. TTL **7–30 days for payment-scale operations. Must exceed the maximum realistic retry window by a comfortable margin.
