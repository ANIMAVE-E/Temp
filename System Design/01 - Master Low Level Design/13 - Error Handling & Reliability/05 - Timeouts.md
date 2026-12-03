# Timeouts

*Master Low Level Design › Error Handling & Reliability*

Source: https://algorithmxlr8.io/lld/timeouts

Imagine an e-commerce application that needs to process a customer's order. After receiving the order, the application calls a payment service to charge the customer's card.

Normally, the payment service responds within a few hundred milliseconds. However, one day the payment service becomes slow due to a database issue and stops responding. If the e-commerce application keeps waiting indefinitely, the request thread remains blocked, consuming memory, CPU resources, and a connection from the thread pool. As more customer requests arrive, more threads become stuck waiting for the same slow dependency.

Eventually, the application runs out of available resources and becomes unresponsive, even though the original problem existed only in the payment service. To prevent this situation, distributed systems impose a maximum waiting period on every operation.

If the response does not arrive within that period, the operation is aborted and treated as a failure, allowing the system to recover gracefully and continue serving other requests.

---

## 1. What is a Timeout?

A **timeout** is a mechanism that limits how long a system waits for an operation to complete. If the operation exceeds the configured time limit, it is automatically terminated and an error is returned.

> Timeouts are essential when communicating with databases, APIs, microservices, and other external systems where delays or failures can occur.

By failing fast instead of waiting indefinitely, they prevent resource exhaustion, improve responsiveness, and stop slow dependencies from causing cascading failures across the system.

This lesson covers the four types of timeouts, deadline propagation, adaptive timeouts, and common mistakes when configuring them.

---

## 2. The Four Timeout Types

Every network operation has several distinct phases where things can stall. A single "**timeout**" value conflates them all which is why most HTTP clients and database drivers expose four separate knobs, each governing a different phase of the call.

1. Connect Timeout:** Limits how long the client waits to establish a connection with the server (TCP handshake). If the connection cannot be established within this time, the request fails.
2. Write Timeout:** Limits how long the client can spend sending the request data to the server. This is important for large request bodies or slow networks.
3. Read Timeout:** Limits how long the client waits to receive data from the server after the request has been sent. If no data arrives within the timeout period, the request fails.
4. Response Timeout:** Limits the total time allowed to receive the complete response from the server, from the first byte to the last byte.
5. Overall Deadline:** A global timeout that caps the entire end-to-end operation. Even if individual timeouts have not been exceeded, the request is terminated once the overall deadline is reached.

---

## 3. Connect timeout

The connect timeout governs the TCP handshake phase how long to wait for the remote server to accept the connection before giving up. If the server is down, unreachable, or firewalled, this is where the call stalls.

> **It should be short:** 1–5 seconds for services in the same data centre, up to 10 seconds for cross-region calls. A connection that has not been established in 5 seconds almost certainly will not succeed.

**javascript**

```javascript
// OkHttp — separate connect, read, write timeouts

OkHttpClient client = new OkHttpClient.Builder()
    .connectTimeout(Duration.ofSeconds(3))
    .readTimeout(Duration.ofSeconds(10))
    .writeTimeout(Duration.ofSeconds(10))
    .build();

// Java HttpClient (11+)

HttpClient httpClient = HttpClient.newBuilder()
    .connectTimeout(Duration.ofSeconds(3))
    .build();

// catch the specific exception

try {
    HttpResponse<String> resp = httpClient.send(req, BodyHandlers.ofString());
} catch (ConnectException | HttpConnectTimeoutException e) {
    log.warn("Connection timed out: {}", e.getMessage());
    throw new ServiceUnavailableException("Upstream unreachable", e);
}
```

**python**

```python
class ServiceUnavailableError(Exception):
    def __init__(self, message, cause=None):
        super().__init__(message)
        self.__cause__ = cause


# simulates an HTTP client with separate connect and read timeouts
class HttpClient:
    def __init__(self, connect_timeout_ms, read_timeout_ms):
        self.connect_timeout_ms = connect_timeout_ms
        self.read_timeout_ms = read_timeout_ms

    def send(self, simulate_connect_failure):
        if simulate_connect_failure:
            raise ConnectionError(f"connection refused after {self.connect_timeout_ms}ms")
        return "response body"


def main():
    http_client = HttpClient(connect_timeout_ms=3000, read_timeout_ms=10000)

    try:
        try:
            resp = http_client.send(True)
            print(resp)
        except ConnectionError as e:
            print(f"Connection timed out: {e}")
            raise ServiceUnavailableError("Upstream unreachable", e)
    except ServiceUnavailableError as e:
        print(f"Propagated: {e}")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.net.*;

public class Main {
    public static void main(String[] args) {
        HttpClient httpClient = new HttpClient(3000, 10000);

        try {
            try {
                String resp = httpClient.send(true);
                System.out.println(resp);
            } catch (Exception e) {
                System.out.println("Connection timed out: " + e.getMessage());
                throw new ServiceUnavailableException("Upstream unreachable", e);
            }
        } catch (ServiceUnavailableException e) {
            System.out.println("Propagated: " + e.getMessage());
        }
    }
}

class ServiceUnavailableException extends RuntimeException {
    ServiceUnavailableException(String msg, Throwable cause) { super(msg, cause); }
}

// simulates an HTTP client with separate connect and read timeouts
class HttpClient {
    long connectTimeoutMs;
    long readTimeoutMs;

    HttpClient(long connectTimeoutMs, long readTimeoutMs) {
        this.connectTimeoutMs = connectTimeoutMs;
        this.readTimeoutMs = readTimeoutMs;
    }

    String send(boolean simulateConnectFailure) throws Exception {
        if (simulateConnectFailure) {
            throw new ConnectException("connection refused after " + connectTimeoutMs + "ms");
        }
        return "response body";
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

struct ServiceUnavailableException : public runtime_error {
    ServiceUnavailableException(const string& msg) : runtime_error(msg) {}
};

// simulates an HTTP client with separate connect and read timeouts
class HttpClient {
public:
    int connectTimeoutMs, readTimeoutMs;

    HttpClient(int connectTimeoutMs, int readTimeoutMs)
        : connectTimeoutMs(connectTimeoutMs), readTimeoutMs(readTimeoutMs) {}

    string send(bool simulateConnectFailure) {
        if (simulateConnectFailure) {
            throw runtime_error("connection refused after " + to_string(connectTimeoutMs) + "ms");
        }
        return "response body";
    }
};

int main() {
    HttpClient httpClient(3000, 10000);

    try {
        try {
            string resp = httpClient.send(true);
            cout << resp << endl;
        } catch (const runtime_error& e) {
            cout << "Connection timed out: " << e.what() << endl;
            throw ServiceUnavailableException("Upstream unreachable");
        }
    } catch (const ServiceUnavailableException& e) {
        cout << "Propagated: " << e.what() << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;

class ConnectException : Exception
{
    public ConnectException(string msg) : base(msg) { }
}

class ServiceUnavailableException : Exception
{
    public ServiceUnavailableException(string msg, Exception cause) : base(msg, cause) { }
}

class HttpClient
{
    public long ConnectTimeoutMs;
    public long ReadTimeoutMs;

    public HttpClient(long connectTimeoutMs, long readTimeoutMs)
    {
        ConnectTimeoutMs = connectTimeoutMs;
        ReadTimeoutMs = readTimeoutMs;
    }

    public string Send(bool simulateConnectFailure)
    {
        if (simulateConnectFailure)
        {
            throw new ConnectException("connection refused after " + ConnectTimeoutMs + "ms");
        }
        return "response body";
    }
}

class Program
{
    static void Main(string[] args)
    {
        HttpClient httpClient = new HttpClient(3000, 10000);

        try
        {
            try
            {
                string resp = httpClient.Send(true);
                Console.WriteLine(resp);
            }
            catch (ConnectException e)
            {
                Console.WriteLine("Connection timed out: " + e.Message);
                throw new ServiceUnavailableException("Upstream unreachable", e);
            }
        }
        catch (ServiceUnavailableException e)
        {
            Console.WriteLine("Propagated: " + e.Message);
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

type ConnectError struct {
	msg string
}

func (e *ConnectError) Error() string { return e.msg }

type ServiceUnavailableError struct {
	msg   string
	cause error
}

func (e *ServiceUnavailableError) Error() string { return e.msg }

func (e *ServiceUnavailableError) Unwrap() error { return e.cause }

type HttpClient struct {
	connectTimeoutMs int64
	readTimeoutMs    int64
}

func NewHttpClient(connectTimeoutMs, readTimeoutMs int64) *HttpClient {
	return &HttpClient{connectTimeoutMs: connectTimeoutMs, readTimeoutMs: readTimeoutMs}
}

func (c *HttpClient) Send(simulateConnectFailure bool) (string, error) {
	if simulateConnectFailure {
		return "", &ConnectError{msg: fmt.Sprintf("connection refused after %dms", c.connectTimeoutMs)}
	}
	return "response body", nil
}

func call(httpClient *HttpClient) error {
	resp, err := httpClient.Send(true)
	if err != nil {
		fmt.Println("Connection timed out: " + err.Error())
		return &ServiceUnavailableError{msg: "Upstream unreachable", cause: err}
	}
	fmt.Println(resp)
	return nil
}

func main() {
	httpClient := NewHttpClient(3000, 10000)

	err := call(httpClient)
	var unavailable *ServiceUnavailableError
	if errors.As(err, &unavailable) {
		fmt.Println("Propagated: " + unavailable.Error())
	}
}
```

- Configure timeout values for the HTTP client.
- Create the HTTP client instance.
- Send a request to the upstream service.
- Attempt to establish a connection with the server.Wait up to 3 seconds for the connection to succeed.
- If the connection succeeds, continue processing the request.
- If the connection fails or exceeds 3 seconds, a connection timeout exception is thrown.
- Catch the timeout exception.
- Log the timeout event for monitoring and debugging.
- Convert the low-level network error into a business-level`ServiceUnavailableException`.
- Return the error to the caller instead of waiting indefinitely.

---

## 4. Read timeout

The read timeout governs inactivity between bytes arriving after the connection is established. **It fires if the server accepts the connection** and starts responding, but then goes silent for longer than the threshold most commonly because the server is overloaded mid-response.

Crucially**, the read timeout resets on every byte received. A 10-second read timeout on a slow streaming endpoint will not fire if the server keeps sending data, even slowly.

**javascript**

```javascript
// OkHttp: readTimeout is inactivity between bytes

OkHttpClient client = new OkHttpClient.Builder()
    .connectTimeout(Duration.ofSeconds(3))
    .readTimeout(Duration.ofSeconds(10))
    .build();

try {
    Response resp = client.newCall(request).execute();
} catch (SocketTimeoutException e) {
    // fires on read inactivity — upstream accepted but went silent
    log.warn("Read timeout — upstream stalled mid-response: {}", url);
    throw new GatewayTimeoutException("Upstream read timeout", e);
}

// JDBC: socket timeout for database queries

Properties props = new Properties();
props.setProperty("socketTimeout", "30000");   // 30s read timeout
Connection conn = DriverManager.getConnection(url, props);
```

**python**

```python
class GatewayTimeoutError(Exception):
    def __init__(self, message, cause=None):
        super().__init__(message)
        self.__cause__ = cause


# read timeout fires on inactivity BETWEEN bytes, not on total call duration
class HttpClient:
    def __init__(self, read_timeout_ms):
        self.read_timeout_ms = read_timeout_ms

    def execute(self, url, simulate_stall):
        if simulate_stall:
            raise TimeoutError(f"no bytes received for {self.read_timeout_ms}ms")
        return f"response from {url}"


def main():
    client = HttpClient(read_timeout_ms=10000)
    url = "https://payments.example.com/charge"

    try:
        try:
            resp = client.execute(url, True)
            print(resp)
        except TimeoutError as e:
            # fires on read inactivity, upstream accepted but went silent
            print(f"Read timeout, upstream stalled mid-response: {url}")
            raise GatewayTimeoutError("Upstream read timeout", e)
    except GatewayTimeoutError as e:
        print(f"Propagated: {e}")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.net.SocketTimeoutException;

public class Main {
    public static void main(String[] args) {
        HttpClient client = new HttpClient(10000);
        String url = "https://payments.example.com/charge";

        try {
            try {
                String resp = client.execute(url, true);
                System.out.println(resp);
            } catch (SocketTimeoutException e) {
                // fires on read inactivity, upstream accepted but went silent
                System.out.println("Read timeout, upstream stalled mid-response: " + url);
                throw new GatewayTimeoutException("Upstream read timeout", e);
            }
        } catch (GatewayTimeoutException e) {
            System.out.println("Propagated: " + e.getMessage());
        }
    }
}

class GatewayTimeoutException extends RuntimeException {
    GatewayTimeoutException(String msg, Throwable cause) { super(msg, cause); }
}

// readTimeout fires on inactivity BETWEEN bytes, not on total call duration
class HttpClient {
    long readTimeoutMs;
    HttpClient(long readTimeoutMs) { this.readTimeoutMs = readTimeoutMs; }

    String execute(String url, boolean simulateStall) throws SocketTimeoutException {
        if (simulateStall) {
            throw new SocketTimeoutException("no bytes received for " + readTimeoutMs + "ms");
        }
        return "response from " + url;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

struct GatewayTimeoutException : public runtime_error {
    GatewayTimeoutException(const string& msg) : runtime_error(msg) {}
};

// read timeout fires on inactivity BETWEEN bytes, not on total call duration
class HttpClient {
public:
    int readTimeoutMs;
    HttpClient(int readTimeoutMs) : readTimeoutMs(readTimeoutMs) {}

    string execute(const string& url, bool simulateStall) {
        if (simulateStall) {
            throw runtime_error("no bytes received for " + to_string(readTimeoutMs) + "ms");
        }
        return "response from " + url;
    }
};

int main() {
    HttpClient client(10000);
    string url = "https://payments.example.com/charge";

    try {
        try {
            string resp = client.execute(url, true);
            cout << resp << endl;
        } catch (const runtime_error& e) {
            // fires on read inactivity, upstream accepted but went silent
            cout << "Read timeout, upstream stalled mid-response: " << url << endl;
            throw GatewayTimeoutException("Upstream read timeout");
        }
    } catch (const GatewayTimeoutException& e) {
        cout << "Propagated: " << e.what() << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;

class SocketTimeoutException : Exception
{
    public SocketTimeoutException(string msg) : base(msg) { }
}

class GatewayTimeoutException : Exception
{
    public GatewayTimeoutException(string msg, Exception cause) : base(msg, cause) { }
}

class HttpClient
{
    public long ReadTimeoutMs;

    public HttpClient(long readTimeoutMs)
    {
        ReadTimeoutMs = readTimeoutMs;
    }

    public string Execute(string url, bool simulateStall)
    {
        if (simulateStall)
        {
            throw new SocketTimeoutException("no bytes received for " + ReadTimeoutMs + "ms");
        }
        return "response from " + url;
    }
}

class Program
{
    static void Main(string[] args)
    {
        HttpClient client = new HttpClient(10000);
        string url = "https://payments.example.com/charge";

        try
        {
            try
            {
                string resp = client.Execute(url, true);
                Console.WriteLine(resp);
            }
            catch (SocketTimeoutException e)
            {
                Console.WriteLine("Read timeout, upstream stalled mid-response: " + url);
                throw new GatewayTimeoutException("Upstream read timeout", e);
            }
        }
        catch (GatewayTimeoutException e)
        {
            Console.WriteLine("Propagated: " + e.Message);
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

type SocketTimeoutError struct {
	msg string
}

func (e *SocketTimeoutError) Error() string { return e.msg }

type GatewayTimeoutError struct {
	msg   string
	cause error
}

func (e *GatewayTimeoutError) Error() string { return e.msg }

func (e *GatewayTimeoutError) Unwrap() error { return e.cause }

type HttpClient struct {
	readTimeoutMs int64
}

func NewHttpClient(readTimeoutMs int64) *HttpClient {
	return &HttpClient{readTimeoutMs: readTimeoutMs}
}

func (c *HttpClient) Execute(url string, simulateStall bool) (string, error) {
	if simulateStall {
		return "", &SocketTimeoutError{msg: fmt.Sprintf("no bytes received for %dms", c.readTimeoutMs)}
	}
	return "response from " + url, nil
}

func call(client *HttpClient, url string) error {
	resp, err := client.Execute(url, true)
	if err != nil {
		var timeout *SocketTimeoutError
		if errors.As(err, &timeout) {
			fmt.Println("Read timeout, upstream stalled mid-response: " + url)
			return &GatewayTimeoutError{msg: "Upstream read timeout", cause: err}
		}
		return err
	}
	fmt.Println(resp)
	return nil
}

func main() {
	client := NewHttpClient(10000)
	url := "https://payments.example.com/charge"

	err := call(client, url)
	var gateway *GatewayTimeoutError
	if errors.As(err, &gateway) {
		fmt.Println("Propagated: " + gateway.Error())
	}
}
```

- Configure the HTTP client with a 3-second connect timeout and a 10-second read timeout.
- Create the`OkHttpClient`instance.Send the HTTP request using`client.newCall(request).execute()`.
- Successfully establish a connection with the upstream server.Wait for the server to send response data.
- If no response data is received for more than 10 seconds, a`SocketTimeoutException`is thrown.
- Catch the`SocketTimeoutException`.Log that the upstream service stalled while sending the response.
- Throw a`GatewayTimeoutException`indicating an upstream read timeout.
- Return the error to the caller instead of waiting indefinitely.

---

## 5. Overall deadline

The overall deadline caps the total elapsed time for an operation, regardless of how many individual timeouts fired or how many retries occurred.

This is the single most important timeout in any service because it bounds the worst-case latency a caller will ever experience.

**Without it**, three retries each with a 10-second read timeout can hold a thread for 30 seconds.

**javascript**

```javascript
import java.util.concurrent.*;

class PaymentService {
    private final ExecutorService executor = Executors.newCachedThreadPool();

    PaymentResult chargeWithDeadline(long accountId, double amount)
            throws Exception {
        Future<PaymentResult> future = executor.submit(
            () -> gateway.charge(accountId, amount)
        );
        try {
            // overall deadline — regardless of connect/read timeouts
            return future.get(5, TimeUnit.SECONDS);
        } catch (TimeoutException e) {
            future.cancel(true);
            throw new GatewayTimeoutException("Payment deadline exceeded");
        }
    }
}

// gRPC deadline — propagates through the call chain

PaymentServiceGrpc.PaymentServiceBlockingStub stub = baseStub
    .withDeadlineAfter(5, TimeUnit.SECONDS);
PaymentResponse resp = stub.charge(request);
```

**python**

```python
import concurrent.futures
import time


class GatewayTimeoutError(Exception):
    pass


class PaymentResult:
    def __init__(self, status):
        self.status = status


class Gateway:
    def charge(self, account_id, amount):
        time.sleep(0.3)   # simulates a slow downstream call
        return PaymentResult("charged")


class PaymentService:
    def __init__(self):
        self.executor = concurrent.futures.ThreadPoolExecutor()
        self.gateway = Gateway()

    def charge_with_deadline(self, account_id, amount):
        future = self.executor.submit(self.gateway.charge, account_id, amount)
        try:
            # overall deadline, regardless of connect/read timeouts
            return future.result(timeout=0.1)
        except concurrent.futures.TimeoutError:
            future.cancel()
            raise GatewayTimeoutError("Payment deadline exceeded")
        finally:
            self.executor.shutdown(wait=False)


def main():
    service = PaymentService()
    try:
        result = service.charge_with_deadline(1, 100.0)
        print(result.status)
    except GatewayTimeoutError as e:
        print(f"Caught: {e}")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.concurrent.*;

public class Main {
    public static void main(String[] args) throws Exception {
        PaymentService service = new PaymentService();
        try {
            PaymentResult result = service.chargeWithDeadline(1, 100.0);
            System.out.println(result.status);
        } catch (GatewayTimeoutException e) {
            System.out.println("Caught: " + e.getMessage());
        }
    }
}

class GatewayTimeoutException extends RuntimeException {
    GatewayTimeoutException(String msg) { super(msg); }
}

class PaymentResult {
    String status;
    PaymentResult(String status) { this.status = status; }
}

class Gateway {
    PaymentResult charge(long accountId, double amount) throws InterruptedException {
        Thread.sleep(300);   // simulates a slow downstream call
        return new PaymentResult("charged");
    }
}

class PaymentService {
    private final ExecutorService executor = Executors.newCachedThreadPool();
    private final Gateway gateway = new Gateway();

    PaymentResult chargeWithDeadline(long accountId, double amount) throws Exception {
        Future<PaymentResult> future = executor.submit(() -> gateway.charge(accountId, amount));
        try {
            // overall deadline, regardless of connect/read timeouts
            return future.get(100, TimeUnit.MILLISECONDS);
        } catch (TimeoutException e) {
            future.cancel(true);
            throw new GatewayTimeoutException("Payment deadline exceeded");
        } finally {
            executor.shutdownNow();
        }
    }
}
```

**cpp**

```cpp
#include <chrono>
#include <future>
#include <iostream>
#include <stdexcept>
#include <string>
#include <thread>
using namespace std;

struct GatewayTimeoutException : public runtime_error {
    GatewayTimeoutException(const string& msg) : runtime_error(msg) {}
};

struct PaymentResult {
    string status;
};

class Gateway {
public:
    PaymentResult charge(long accountId, double amount) {
        this_thread::sleep_for(chrono::milliseconds(300));   // simulates a slow downstream call
        return {"charged"};
    }
};

class PaymentService {
    Gateway gateway;
public:
    PaymentResult chargeWithDeadline(long accountId, double amount) {
        auto future = async(launch::async, [this, accountId, amount]() { return gateway.charge(accountId, amount); });

        // overall deadline, regardless of connect/read timeouts
        if (future.wait_for(chrono::milliseconds(100)) == future_status::timeout) {
            throw GatewayTimeoutException("Payment deadline exceeded");
        }
        return future.get();
    }
};

int main() {
    PaymentService service;
    try {
        PaymentResult result = service.chargeWithDeadline(1, 100.0);
        cout << result.status << endl;
    } catch (const GatewayTimeoutException& e) {
        cout << "Caught: " << e.what() << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class GatewayTimeoutException : Exception
{
    public GatewayTimeoutException(string msg) : base(msg) { }
}

class PaymentResult
{
    public string Status;

    public PaymentResult(string status)
    {
        Status = status;
    }
}

class Gateway
{
    public PaymentResult Charge(long accountId, double amount, CancellationToken token)
    {
        token.WaitHandle.WaitOne(300);
        token.ThrowIfCancellationRequested();
        return new PaymentResult("charged");
    }
}

class PaymentService
{
    private readonly Gateway gateway = new Gateway();

    public PaymentResult ChargeWithDeadline(long accountId, double amount)
    {
        CancellationTokenSource cts = new CancellationTokenSource();
        Task<PaymentResult> future = Task.Run(() => gateway.Charge(accountId, amount, cts.Token));
        if (future.Wait(TimeSpan.FromMilliseconds(100)))
        {
            return future.Result;
        }
        cts.Cancel();
        throw new GatewayTimeoutException("Payment deadline exceeded");
    }
}

class Program
{
    static void Main(string[] args)
    {
        PaymentService service = new PaymentService();
        try
        {
            PaymentResult result = service.ChargeWithDeadline(1, 100.0);
            Console.WriteLine(result.Status);
        }
        catch (GatewayTimeoutException e)
        {
            Console.WriteLine("Caught: " + e.Message);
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
	"time"
)

type GatewayTimeoutError struct {
	msg string
}

func (e *GatewayTimeoutError) Error() string { return e.msg }

type PaymentResult struct {
	status string
}

type Gateway struct{}

func (g *Gateway) Charge(accountId int64, amount float64, cancel <-chan struct{}) (*PaymentResult, error) {
	select {
	case <-time.After(300 * time.Millisecond):
		return &PaymentResult{status: "charged"}, nil
	case <-cancel:
		return nil, errors.New("interrupted")
	}
}

type PaymentService struct {
	gateway *Gateway
}

func NewPaymentService() *PaymentService {
	return &PaymentService{gateway: &Gateway{}}
}

func (s *PaymentService) ChargeWithDeadline(accountId int64, amount float64) (*PaymentResult, error) {
	done := make(chan *PaymentResult, 1)
	cancel := make(chan struct{})
	go func() {
		result, err := s.gateway.Charge(accountId, amount, cancel)
		if err == nil {
			done <- result
		}
	}()
	select {
	case result := <-done:
		return result, nil
	case <-time.After(100 * time.Millisecond):
		close(cancel)
		return nil, &GatewayTimeoutError{msg: "Payment deadline exceeded"}
	}
}

func main() {
	service := NewPaymentService()
	result, err := service.ChargeWithDeadline(1, 100.0)
	if err != nil {
		var timeout *GatewayTimeoutError
		if errors.As(err, &timeout) {
			fmt.Println("Caught: " + timeout.Error())
		}
		return
	}
	fmt.Println(result.status)
}
```

##### Future-based Overall Deadline

1. Create a background task to execute the payment request.
2. Submit the payment operation to the thread pool.
3. Wait for the payment result using `future.get(5, TimeUnit.SECONDS)`.
4. Allow a maximum of 5 seconds for the entire operation to complete.
5. If the payment completes within 5 seconds, return the result.
6. If the operation exceeds 5 seconds, a `TimeoutException` is thrown.
7. Cancel the running task using `future.cancel(true)`.
8. Throw a `GatewayTimeoutException` indicating that the overall deadline was exceeded.

---

##### gRPC Deadline

1. Create a gRPC stub with a 5-second deadline.
2. Send the `charge` request using the configured stub.
3. Propagate the 5-second deadline to downstream services automatically.
4. Allow the entire request chain to complete within 5 seconds.
5. If the deadline is exceeded at any point, gRPC terminates the request.
6. Return a deadline-exceeded error to the caller.

---

## 6. Deadline propagation

When Service A calls Service B which calls Service C, each service has its own timeout. But what matters to the original caller is the end-to-end budget.

Deadline propagation means passing the remaining time budget from caller to callee so that downstream services automatically shorten their own timeouts to fit what is left instead of each service blindly using its own default and potentially adding up to far longer than the original budget allows.

![Vehicle Parking Process Flow-2026-06-16-113023.png](../images/timeouts/1781610136818-631394008.png)

**javascript**

```javascript
// Pass deadline via gRPC context or HTTP header

class PaymentService {
    PaymentResult charge(ChargeRequest req, Deadline deadline) {
        // compute remaining budget for downstream calls
        Duration remaining = deadline.timeRemaining(TimeUnit.MILLISECONDS,
                                                    TimeUnit.MILLISECONDS);
        if (remaining.isNegative() || remaining.isZero())
            throw new DeadlineExceededException("Budget exhausted before DB call");

        // pass remaining budget to database client
        return dbClient
            .withTimeout(remaining)
            .query("SELECT balance FROM accounts WHERE id=?", req.accountId());
    }
}

// gRPC propagates deadline automatically across stubs

Context ctx = Context.current().withDeadlineAfter(5, SECONDS, scheduler);
ctx.run(() -> stub.charge(request));
```

**python**

```python
import time


class DeadlineExceededError(Exception):
    pass


class Deadline:
    def __init__(self, millis_from_now):
        self.deadline_at_millis = int(time.monotonic() * 1000) + millis_from_now

    def time_remaining_millis(self):
        return self.deadline_at_millis - int(time.monotonic() * 1000)


class DbClient:
    def with_timeout(self, remaining_millis):
        remaining_seconds = (remaining_millis + 999) // 1000
        print(f"DB client configured with remaining budget: {remaining_seconds}s")
        return self

    def query(self, sql, account_id):
        return f"balance for account {account_id}: $500"


class ChargeRequest:
    def __init__(self, account_id):
        self.account_id = account_id


class PaymentResult:
    def __init__(self, status):
        self.status = status


class PaymentService:
    def __init__(self):
        self.db_client = DbClient()

    def charge(self, req, deadline):
        # compute remaining budget for downstream calls
        remaining = deadline.time_remaining_millis()
        if remaining <= 0:
            raise DeadlineExceededError("Budget exhausted before DB call")

        # pass remaining budget to database client
        balance = self.db_client.with_timeout(remaining).query("SELECT balance FROM accounts WHERE id=?", req.account_id)
        return PaymentResult(balance)


def main():
    service = PaymentService()
    deadline = Deadline(5000)
    result = service.charge(ChargeRequest(42), deadline)
    print(result.status)


if __name__ == "__main__":
    main()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PaymentService service = new PaymentService();
        Deadline deadline = new Deadline(5000);
        PaymentResult result = service.charge(new ChargeRequest(42), deadline);
        System.out.println(result.status);
    }
}

class DeadlineExceededException extends RuntimeException {
    DeadlineExceededException(String msg) { super(msg); }
}

class Deadline {
    long deadlineAtMillis;
    Deadline(long millisFromNow) { this.deadlineAtMillis = System.currentTimeMillis() + millisFromNow; }
    long timeRemainingMillis() { return deadlineAtMillis - System.currentTimeMillis(); }
}

class DbClient {
    DbClient withTimeout(long remainingMillis) {
        long remainingSeconds = (remainingMillis + 999) / 1000;
        System.out.println("DB client configured with remaining budget: " + remainingSeconds + "s");
        return this;
    }
    String query(String sql, long accountId) {
        return "balance for account " + accountId + ": $500";
    }
}

class ChargeRequest {
    long accountId;
    ChargeRequest(long accountId) { this.accountId = accountId; }
    long accountId() { return accountId; }
}

class PaymentResult {
    String status;
    PaymentResult(String status) { this.status = status; }
}

class PaymentService {
    DbClient dbClient = new DbClient();

    PaymentResult charge(ChargeRequest req, Deadline deadline) {
        // compute remaining budget for downstream calls
        long remaining = deadline.timeRemainingMillis();
        if (remaining <= 0)
            throw new DeadlineExceededException("Budget exhausted before DB call");

        // pass remaining budget to database client
        String balance = dbClient.withTimeout(remaining).query("SELECT balance FROM accounts WHERE id=?", req.accountId());
        return new PaymentResult(balance);
    }
}
```

**cpp**

```cpp
#include <chrono>
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

struct DeadlineExceededException : public runtime_error {
    DeadlineExceededException(const string& msg) : runtime_error(msg) {}
};

class Deadline {
    chrono::steady_clock::time_point deadlineAt;
public:
    Deadline(int millisFromNow) {
        deadlineAt = chrono::steady_clock::now() + chrono::milliseconds(millisFromNow);
    }
    long timeRemainingMillis() {
        auto remaining = chrono::duration_cast<chrono::milliseconds>(deadlineAt - chrono::steady_clock::now());
        return remaining.count();
    }
};

class DbClient {
public:
    DbClient& withTimeout(long remainingMillis) {
        long remainingSeconds = (remainingMillis + 999) / 1000;
        cout << "DB client configured with remaining budget: " << remainingSeconds << "s" << endl;
        return *this;
    }
    string query(const string& sql, long accountId) {
        return "balance for account " + to_string(accountId) + ": $500";
    }
};

struct ChargeRequest {
    long accountId;
};

struct PaymentResult {
    string status;
};

class PaymentService {
    DbClient dbClient;
public:
    PaymentResult charge(const ChargeRequest& req, Deadline& deadline) {
        // compute remaining budget for downstream calls
        long remaining = deadline.timeRemainingMillis();
        if (remaining <= 0)
            throw DeadlineExceededException("Budget exhausted before DB call");

        // pass remaining budget to database client
        string balance = dbClient.withTimeout(remaining).query("SELECT balance FROM accounts WHERE id=?", req.accountId);
        return {balance};
    }
};

int main() {
    PaymentService service;
    Deadline deadline(5000);
    PaymentResult result = service.charge({42}, deadline);
    cout << result.status << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Diagnostics;

class DeadlineExceededException : Exception
{
    public DeadlineExceededException(string msg) : base(msg) { }
}

class Deadline
{
    private readonly Stopwatch clock = Stopwatch.StartNew();
    private readonly long deadlineAtMillis;

    public Deadline(long millisFromNow)
    {
        deadlineAtMillis = millisFromNow;
    }

    public long TimeRemainingMillis()
    {
        return deadlineAtMillis - clock.ElapsedMilliseconds;
    }
}

class DbClient
{
    public DbClient WithTimeout(long remainingMillis)
    {
        long remainingSeconds = (remainingMillis + 999) / 1000;
        Console.WriteLine("DB client configured with remaining budget: " + remainingSeconds + "s");
        return this;
    }

    public string Query(string sql, long accountId)
    {
        return "balance for account " + accountId + ": $500";
    }
}

class ChargeRequest
{
    public long AccountId { get; private set; }

    public ChargeRequest(long accountId)
    {
        AccountId = accountId;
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
    private readonly DbClient dbClient = new DbClient();

    public PaymentResult Charge(ChargeRequest req, Deadline deadline)
    {
        long remaining = deadline.TimeRemainingMillis();
        if (remaining <= 0)
            throw new DeadlineExceededException("Budget exhausted before DB call");

        string balance = dbClient.WithTimeout(remaining).Query("SELECT balance FROM accounts WHERE id=?", req.AccountId);
        return new PaymentResult(balance);
    }
}

class Program
{
    static void Main(string[] args)
    {
        PaymentService service = new PaymentService();
        Deadline deadline = new Deadline(5000);
        PaymentResult result = service.Charge(new ChargeRequest(42), deadline);
        Console.WriteLine(result.Status);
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

type DeadlineExceededError struct {
	msg string
}

func (e *DeadlineExceededError) Error() string { return e.msg }

type Deadline struct {
	deadlineAt time.Time
}

func NewDeadline(millisFromNow int64) *Deadline {
	return &Deadline{deadlineAt: time.Now().Add(time.Duration(millisFromNow) * time.Millisecond)}
}

func (d *Deadline) TimeRemainingMillis() int64 {
	return int64(time.Until(d.deadlineAt) / time.Millisecond)
}

type DbClient struct{}

func (c *DbClient) WithTimeout(remainingMillis int64) *DbClient {
	remainingSeconds := (remainingMillis + 999) / 1000
	fmt.Printf("DB client configured with remaining budget: %ds\n", remainingSeconds)
	return c
}

func (c *DbClient) Query(sql string, accountId int64) string {
	return fmt.Sprintf("balance for account %d: $500", accountId)
}

type ChargeRequest struct {
	accountId int64
}

func (r *ChargeRequest) AccountId() int64 { return r.accountId }

type PaymentResult struct {
	status string
}

type PaymentService struct {
	dbClient *DbClient
}

func NewPaymentService() *PaymentService {
	return &PaymentService{dbClient: &DbClient{}}
}

func (s *PaymentService) Charge(req *ChargeRequest, deadline *Deadline) (*PaymentResult, error) {
	remaining := deadline.TimeRemainingMillis()
	if remaining <= 0 {
		return nil, &DeadlineExceededError{msg: "Budget exhausted before DB call"}
	}

	balance := s.dbClient.WithTimeout(remaining).Query("SELECT balance FROM accounts WHERE id=?", req.AccountId())
	return &PaymentResult{status: balance}, nil
}

func main() {
	service := NewPaymentService()
	deadline := NewDeadline(5000)
	result, err := service.Charge(&ChargeRequest{accountId: 42}, deadline)
	if err != nil {
		fmt.Println(err.Error())
		return
	}
	fmt.Println(result.status)
}
```

##### Deadline Propagation Example

1. A request starts with a **5-second deadline**.
2. The deadline is passed to `PaymentService`.
3. Before making a database call, the service calculates the **remaining time budget**.
4. Check whether any time is left.If no time remains, throw a `DeadlineExceededException`.Avoid starting work that cannot finish within the deadline.
5. Pass the remaining time to the database client using `withTimeout(remaining)`.
6. Execute the database query within the remaining budget.
7. Return the result if the query completes before the deadline.

---

##### gRPC Deadline Propagation

1. Create a gRPC context with a **5-second deadline**.
2. Execute the `charge` request within that context.
3. gRPC automatically propagates the deadline to downstream services.
4. Each downstream service receives the same deadline and calculates its remaining time budget.
5. If the overall deadline is exceeded anywhere in the call chain, gRPC cancels the request.
6. A deadline-exceeded error is returned to the caller.

---

## 7. Adaptive timeouts

Static timeout values are a guess made at development time. Adaptive timeouts set the timeout based on observed recent latency typically the 99th percentile of recent call times, plus a safety margin.

This means timeouts automatically tighten when the upstream is fast and loosen when it is legitimately slow, without requiring a configuration change.

**javascript**

```javascript
class AdaptiveTimeout {
    private final Histogram latencyHistogram;
    private final double multiplier;
    private final Duration minTimeout, maxTimeout;

    Duration compute() {
        // p99 of recent calls × safety multiplier
        long p99Ms = (long) latencyHistogram.percentile(99.0);
        long adaptive = (long) (p99Ms * multiplier);
        return Duration.ofMillis(
            Math.min(maxTimeout.toMillis(),
                     Math.max(minTimeout.toMillis(), adaptive))
        );
    }

    <T> T execute(Callable<T> action) throws Exception {
        Duration timeout = compute();
        return CompletableFuture.supplyAsync(action::call)
            .orTimeout(timeout.toMillis(), TimeUnit.MILLISECONDS)
            .get();
    }
}
```

**python**

```python
import concurrent.futures
import math


class AdaptiveTimeout:
    def __init__(self, multiplier, min_timeout_ms, max_timeout_ms):
        self.recent_latencies_ms = []
        self.multiplier = multiplier
        self.min_timeout_ms = min_timeout_ms
        self.max_timeout_ms = max_timeout_ms

    def record_latency(self, ms):
        self.recent_latencies_ms.append(ms)

    def percentile_99(self):
        sorted_latencies = sorted(self.recent_latencies_ms)
        index = math.ceil(0.99 * len(sorted_latencies)) - 1
        return sorted_latencies[max(0, index)]

    def compute(self):
        # p99 of recent calls times a safety multiplier
        p99_ms = self.percentile_99()
        adaptive = int(p99_ms * self.multiplier)
        return min(self.max_timeout_ms, max(self.min_timeout_ms, adaptive))

    def execute(self, action):
        timeout_ms = self.compute()
        with concurrent.futures.ThreadPoolExecutor() as executor:
            future = executor.submit(action)
            return future.result(timeout=timeout_ms / 1000)


def main():
    adaptive_timeout = AdaptiveTimeout(multiplier=1.5, min_timeout_ms=100, max_timeout_ms=5000)
    for ms in [50, 60, 70, 80, 200]:
        adaptive_timeout.record_latency(ms)

    print(f"Computed adaptive timeout: {adaptive_timeout.compute()}ms")

    result = adaptive_timeout.execute(lambda: "call completed")
    print(result)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;
import java.util.concurrent.*;

public class Main {
    public static void main(String[] args) throws Exception {
        AdaptiveTimeout adaptiveTimeout = new AdaptiveTimeout(1.5, 100, 5000);
        for (long ms : new long[]{50, 60, 70, 80, 200}) adaptiveTimeout.recordLatency(ms);

        System.out.println("Computed adaptive timeout: " + adaptiveTimeout.compute() + "ms");

        String result = adaptiveTimeout.execute(() -> "call completed");
        System.out.println(result);
    }
}

class AdaptiveTimeout {
    List<Long> recentLatenciesMs = new ArrayList<>();
    double multiplier;
    long minTimeoutMs, maxTimeoutMs;

    AdaptiveTimeout(double multiplier, long minTimeoutMs, long maxTimeoutMs) {
        this.multiplier = multiplier;
        this.minTimeoutMs = minTimeoutMs;
        this.maxTimeoutMs = maxTimeoutMs;
    }

    void recordLatency(long ms) {
        recentLatenciesMs.add(ms);
    }

    long percentile99() {
        List<Long> sorted = new ArrayList<>(recentLatenciesMs);
        Collections.sort(sorted);
        int index = (int) Math.ceil(0.99 * sorted.size()) - 1;
        return sorted.get(Math.max(0, index));
    }

    long compute() {
        // p99 of recent calls times a safety multiplier
        long p99Ms = percentile99();
        long adaptive = (long) (p99Ms * multiplier);
        return Math.min(maxTimeoutMs, Math.max(minTimeoutMs, adaptive));
    }

    <T> T execute(Callable<T> action) throws Exception {
        long timeout = compute();
        ExecutorService executor = Executors.newSingleThreadExecutor();
        try {
            Future<T> future = executor.submit(action);
            return future.get(timeout, TimeUnit.MILLISECONDS);
        } finally {
            executor.shutdownNow();
        }
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <chrono>
#include <cmath>
#include <future>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

class AdaptiveTimeout {
    vector<long> recentLatenciesMs;
    double multiplier;
    long minTimeoutMs, maxTimeoutMs;
public:
    AdaptiveTimeout(double multiplier, long minTimeoutMs, long maxTimeoutMs)
        : multiplier(multiplier), minTimeoutMs(minTimeoutMs), maxTimeoutMs(maxTimeoutMs) {}

    void recordLatency(long ms) {
        recentLatenciesMs.push_back(ms);
    }

    long percentile99() {
        vector<long> sorted = recentLatenciesMs;
        sort(sorted.begin(), sorted.end());
        int index = max(0, (int)ceil(0.99 * sorted.size()) - 1);
        return sorted[index];
    }

    long compute() {
        // p99 of recent calls times a safety multiplier
        long p99Ms = percentile99();
        long adaptive = (long)(p99Ms * multiplier);
        return min(maxTimeoutMs, max(minTimeoutMs, adaptive));
    }

    template <typename Func>
    auto execute(Func action) -> decltype(action()) {
        long timeoutMs = compute();
        auto future = async(launch::async, action);
        if (future.wait_for(chrono::milliseconds(timeoutMs)) == future_status::timeout) {
            throw runtime_error("adaptive timeout exceeded");
        }
        return future.get();
    }
};

int main() {
    AdaptiveTimeout adaptiveTimeout(1.5, 100, 5000);
    for (long ms : {50, 60, 70, 80, 200}) adaptiveTimeout.recordLatency(ms);

    cout << "Computed adaptive timeout: " << adaptiveTimeout.compute() << "ms" << endl;

    string result = adaptiveTimeout.execute([]() { return string("call completed"); });
    cout << result << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

class AdaptiveTimeout
{
    private readonly List<long> recentLatenciesMs = new List<long>();
    private readonly double multiplier;
    private readonly long minTimeoutMs;
    private readonly long maxTimeoutMs;

    public AdaptiveTimeout(double multiplier, long minTimeoutMs, long maxTimeoutMs)
    {
        this.multiplier = multiplier;
        this.minTimeoutMs = minTimeoutMs;
        this.maxTimeoutMs = maxTimeoutMs;
    }

    public void RecordLatency(long ms)
    {
        recentLatenciesMs.Add(ms);
    }

    public long Percentile99()
    {
        List<long> sorted = new List<long>(recentLatenciesMs);
        sorted.Sort();
        int index = (int)Math.Ceiling(0.99 * sorted.Count) - 1;
        return sorted[Math.Max(0, index)];
    }

    public long Compute()
    {
        long p99Ms = Percentile99();
        long adaptive = (long)(p99Ms * multiplier);
        return Math.Min(maxTimeoutMs, Math.Max(minTimeoutMs, adaptive));
    }

    public T Execute<T>(Func<T> action)
    {
        long timeout = Compute();
        Task<T> future = Task.Run(action);
        if (!future.Wait(TimeSpan.FromMilliseconds(timeout)))
        {
            throw new TimeoutException("adaptive timeout exceeded");
        }
        return future.Result;
    }
}

class Program
{
    static void Main(string[] args)
    {
        AdaptiveTimeout adaptiveTimeout = new AdaptiveTimeout(1.5, 100, 5000);
        foreach (long ms in new long[] { 50, 60, 70, 80, 200 }) adaptiveTimeout.RecordLatency(ms);

        Console.WriteLine("Computed adaptive timeout: " + adaptiveTimeout.Compute() + "ms");

        string result = adaptiveTimeout.Execute(() => "call completed");
        Console.WriteLine(result);
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"math"
	"sort"
	"time"
)

type AdaptiveTimeout struct {
	recentLatenciesMs []int64
	multiplier        float64
	minTimeoutMs      int64
	maxTimeoutMs      int64
}

func NewAdaptiveTimeout(multiplier float64, minTimeoutMs, maxTimeoutMs int64) *AdaptiveTimeout {
	return &AdaptiveTimeout{multiplier: multiplier, minTimeoutMs: minTimeoutMs, maxTimeoutMs: maxTimeoutMs}
}

func minInt64(a, b int64) int64 {
	if a < b {
		return a
	}
	return b
}

func maxInt64(a, b int64) int64 {
	if a > b {
		return a
	}
	return b
}

func (a *AdaptiveTimeout) RecordLatency(ms int64) {
	a.recentLatenciesMs = append(a.recentLatenciesMs, ms)
}

func (a *AdaptiveTimeout) Percentile99() int64 {
	sorted := make([]int64, len(a.recentLatenciesMs))
	copy(sorted, a.recentLatenciesMs)
	sort.Slice(sorted, func(i, j int) bool { return sorted[i] < sorted[j] })
	index := int(math.Ceil(0.99*float64(len(sorted)))) - 1
	if index < 0 {
		index = 0
	}
	return sorted[index]
}

func (a *AdaptiveTimeout) Compute() int64 {
	p99Ms := a.Percentile99()
	adaptive := int64(float64(p99Ms) * a.multiplier)
	return minInt64(a.maxTimeoutMs, maxInt64(a.minTimeoutMs, adaptive))
}

func (a *AdaptiveTimeout) Execute(action func() interface{}) (interface{}, error) {
	timeout := a.Compute()
	done := make(chan interface{}, 1)
	go func() {
		done <- action()
	}()
	select {
	case result := <-done:
		return result, nil
	case <-time.After(time.Duration(timeout) * time.Millisecond):
		return nil, errors.New("adaptive timeout exceeded")
	}
}

func main() {
	adaptiveTimeout := NewAdaptiveTimeout(1.5, 100, 5000)
	for _, ms := range []int64{50, 60, 70, 80, 200} {
		adaptiveTimeout.RecordLatency(ms)
	}

	fmt.Printf("Computed adaptive timeout: %dms\n", adaptiveTimeout.Compute())

	result, err := adaptiveTimeout.Execute(func() interface{} { return "call completed" })
	if err != nil {
		fmt.Println(err.Error())
		return
	}
	fmt.Println(result.(string))
}
```

##### Adaptive Timeout Flow

1. Collect latency metrics from recent requests using a histogram.
2. Calculate the **99th percentile (P99)** latency from the histogram.
3. Multiply the P99 latency by a safety factor (`multiplier`) to determine the timeout.
4. Ensure the calculated timeout stays within the configured minimum and maximum limits.
5. Return the computed adaptive timeout value.
6. Before executing an operation, calculate the current adaptive timeout.
7. Execute the task asynchronously using `CompletableFuture`.
8. Apply the computed timeout using `orTimeout()`.
9. If the task completes within the timeout, return the result.
10. If the task exceeds the timeout, automatically fail the operation with a timeout exception.
11. Continuously adjust future timeout values based on the latest latency measurements.

---

## 8. Timeout values by context

1. Same data centre (LAN) **Connect: 200–500ms. Read: 1–5s. Overall: 2–10s. Sub-millisecond RTT any longer means something is wrong.
2. Cross-region / WAN **Connect: 2–5s. Read: 5–15s. Overall: 10–30s. Account for 50–200ms baseline RTT plus processing.
3. External payment / third-party API **Connect: 5s. Read: 15–30s. Overall: 30s. External SLAs often allow up to 30s; cap to protect your own SLA.
4. Database query **Statement timeout: 1–10s for OLTP. Longer only for batch/analytics. Always set socket timeout separately from statement timeout.
5. User-facing request **Overall deadline: 200–500ms for interactive UI. 2–5s absolute maximum before the user perceives the page as broken.
6. Background / async jobs **Per-step timeout: 30s–5min. Overall job timeout: depends on SLA. Set both a step can stall even if the job has time left.

---

## 9. Design rules

1. Always set all four timeouts explicitly. **Every HTTP client and DB driver ships with a default that is either infinite or far too long. Treat every unconfigured timeout as a future outage waiting to happen.
2. Set an overall deadline, not just per-call timeouts. **Per-call timeouts let retries stack up. The overall deadline is the single ceiling that bounds worst-case latency regardless of retries.
3. Propagate deadlines downstream. **Pass the remaining budget to every downstream call. A service that has already used 4 of its 5 seconds should give its database client a 1-second budget, not its default 30 seconds.
4. Log the timeout value alongside the error. **A timeout exception with no context tells you nothing. Log which upstream timed out, the configured timeout, and the actual elapsed time essential for tuning.
5. Never catch TimeoutException and silently return null or a default. **A timeout that is swallowed looks like a success to the caller. The caller proceeds as if the operation succeeded, with incorrect data or missing state.
6. Never set timeouts longer than the caller's SLA. **If your API must respond in 500ms, no downstream call timeout should exceed 400ms you need some budget for your own processing and network overhead.
7. Check whether the operation is idempotent before retrying a timeout. **A timeout means the server may or may not have acted. Retrying without an idempotency key can cause duplicate side effects.

---

## 10. Common mistakes

**Mistake 1: no timeout at all **The most dangerous configuration. Any library method call that involves a network socket has a default timeout of "wait forever" unless you explicitly set one. A single hung connection holds a thread, exhausts the connection pool, and takes down the service. Default to explicit timeouts on every external call, no exceptions.

**Mistake 2: one giant timeout for everything **Setting a single 30-second timeout on an HTTP client and using it for both a fast health-check endpoint and a slow bulk export makes both timeouts wrong. Fast calls should time out fast; slow calls need their own budget. Separate clients or per-request timeout configuration.

**Mistake 3: timeout without cancellation **Catching the timeout, throwing a`TimeoutException`to the caller, but leaving the underlying work still running wastes threads, database connections, and CPU. Always cancel the underlying task or interrupt the blocking call when the timeout fires.

**Mistake 4: ignoring the deadline when entering a retry loop **A retry loop with three attempts and a 10-second per-attempt timeout can run for 30 seconds. If the caller's deadline was 5 seconds, you have already exceeded it on the second attempt. Check the remaining deadline before every retry attempt, not just at the start.

**Mistake 5: socket timeout vs statement timeout confusion (databases) **Most JDBC drivers have two separate concepts: the socket timeout (how long to wait for bytes from the DB server over TCP) and the query statement timeout (how long the DB server allows the query to execute). Both must be set. Setting only the statement timeout still leaves you exposed to infinite waits on TCP-level stalls.

---

## 11. Quick reference

- Connect timeout **Caps the TCP handshake. Short: 1–5s. A failed connect almost never succeeds with more time.
- Read timeout **Inactivity between bytes received. Resets on each byte. Protects against slow or stalled responses mid-stream.
- Overall deadline **Single ceiling on the entire operation including retries. The most important timeout in any service.
- Deadline propagation **Pass remaining budget to every downstream call. Prevents downstream defaults from blowing the caller's SLA.
- Adaptive timeout **Set at p99 × multiplier of recent latency. Automatically tracks normal variance without manual tuning.
- On timeout fire **Cancel the work, log with context, throw a named exception, and check idempotency before any retry.
