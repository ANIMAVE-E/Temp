# Build Your Own LLM Client

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-llm-client

Almost every AI feature starts the same way. Your code sends a prompt to a model and gets a reply back.

The one-line version is easy. Call the provider's SDK print the result done. The version that survives production needs more: retries when the network hiccups a timeout so a stuck call cannot hang your app and a way to stream tokens back as they arrive.

This project builds that small piece of infrastructure from scratch an LLM client small enough to read in a few minutes but real enough to show exactly what every framework like the OpenAI SDK is doing underneath.

![A request goes out from an LLM client to a provider. If it fails the client waits and retries automatically. Once it succeeds tokens stream back to the app one at a time](images/build-your-own-llm-client/1786045508366-979714043.png)

*The whole mechanism this project builds: send retry on failure stream the reply back.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A team ships a chatbot by calling the provider SDK directly from a route handler. It works fine in the demo.
> 
> Two weeks after launch the provider has a brief outage. A handful of requests time out and every one of them crashes the route with an unhandled exception instead of retrying. Users see a blank screen with no explanation.
> 
> The fix is not a bigger try or catch block copied into every route. It is one client every part of the app goes through so retry logic gets written once and applied everywhere automatically.

That single client becomes the one place where timeouts retries and streaming all live. Every route that needs the model calls through it instead of talking to the provider directly and the same idea scales from a single hobby project to a company with dozens of AI features built on top of it.

---

## 2. Core Concepts

A handful of ideas make up almost the entire client. Each one answers a different question about what can go wrong on a network call to a model provider.

- Timeout: giving up cleanly after a fixed number of seconds so one slow request cannot hang your whole app.
- Retry: automatically sending a failed request again instead of giving up on the first error.
- Backoff: waiting a little longer before each retry so a struggling provider is not hit even harder.
- Rate limit: a cap the provider enforces on how many requests you can send per second or per minute.
- Streaming: receiving the reply token by token as it is generated instead of waiting for the whole thing.
- Idempotency: sending the exact same request twice should be safe that matters a lot once retries are involved.
- Error classification: telling a transient error worth retrying apart from a permanent one that never will succeed.

The version below is the simplest possible call: no retry no timeout nothing but a prompt going in and a reply coming out. Everything else in this project is built as a layer around this one call.

**python**

```python
def mock_chat_completion(prompt: str) -> str:
    """Stands in for a real provider call. Returns a canned reply built from the prompt."""
    return f"Mock reply to: {prompt}"


def call_llm(prompt: str) -> str:
    """The simplest possible LLM call: no retry, no timeout, no error handling."""
    response = mock_chat_completion(prompt)
    return response


if __name__ == "__main__":
    result = call_llm("What is the capital of France?")
    print(result)

# Output:
# Mock reply to: What is the capital of France?

```

**java**

```java
public class SingleShot {
    // Stands in for a real provider call. Returns a canned reply built from the prompt.
    static String mockChatCompletion(String prompt) {
        return "Mock reply to: " + prompt;
    }

    // The simplest possible LLM call: no retry, no timeout, no error handling.
    static String callLlm(String prompt) {
        return mockChatCompletion(prompt);
    }

    public static void main(String[] args) {
        String result = callLlm("What is the capital of France?");
        System.out.println(result);
        // Output: Mock reply to: What is the capital of France?
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

// Stands in for a real provider call. Returns a canned reply built from the prompt.
std::string mockChatCompletion(const std::string& prompt) {
    return "Mock reply to: " + prompt;
}

// The simplest possible LLM call: no retry, no timeout, no error handling.
std::string callLlm(const std::string& prompt) {
    return mockChatCompletion(prompt);
}

int main() {
    std::string result = callLlm("What is the capital of France?");
    std::cout << result << "\n";
    // Output: Mock reply to: What is the capital of France?
    return 0;
}

```

---

## 3. How It Works

### 3.1 The retry loop step by step

> 💡 **Step-by-step workflow**
> 
> - Build the request from the prompt and settings.
> - Send it to the provider.
> - If it succeeds return the result immediately.
> - If it fails with a transient error wait a short moment then try again.
> - After a fixed number of attempts give up and raise a clear error.

![A request is built and sent. If it succeeds the result is returned. If it fails and retries remain the client waits then sends again. Once retries run out it raises a final error](images/build-your-own-llm-client/1786045510870-217004661.png)

*The core loop behind every call the client makes.*

### 3.2 Exponential backoff between retries

![Attempt one fails and the client waits one second. Attempt two fails and it waits two seconds. Attempt three fails and it waits four seconds. Attempt four finally succeeds](images/build-your-own-llm-client/1786045513538-642988612.png)

*The wait doubles after every failure so a struggling provider gets breathing room instead of a hammering.*

Doubling the wait after each failed attempt called exponential backoff is the most common choice. The snippet below runs that exact loop against a fake provider that fails twice before succeeding so the behavior is fully visible without a real network call.

**python**

```python
import time


class TransientError(Exception):
    pass


def flaky_provider(prompt, state={"calls": 0}):
    state["calls"] += 1
    if state["calls"] < 3:
        raise TransientError("simulated timeout")
    return f"Reply to: {prompt}"


def call_with_retry(send_fn, prompt, max_retries=4, base_delay=0.01):
    last_error = None
    for attempt in range(max_retries):
        try:
            return send_fn(prompt)
        except TransientError as exc:
            last_error = exc
            delay = base_delay * (2 ** attempt)
            print(f"Attempt {attempt + 1} failed, waiting {delay:.2f}s before retry")
            time.sleep(delay)
    raise RuntimeError(f"Failed after {max_retries} attempts: {last_error}")


if __name__ == "__main__":
    result = call_with_retry(flaky_provider, "Summarize this document")
    print(result)

# Output:
# Attempt 1 failed, waiting 0.01s before retry
# Attempt 2 failed, waiting 0.02s before retry
# Reply to: Summarize this document

```

**java**

```java
public class RetryBackoff {
    static class TransientError extends RuntimeException {
        TransientError(String msg) { super(msg); }
    }

    interface SendFn { String send(String prompt) throws TransientError; }

    static int callCount = 0;

    static String flakyProvider(String prompt) {
        callCount++;
        if (callCount < 3) throw new TransientError("simulated timeout");
        return "Reply to: " + prompt;
    }

    static String callWithRetry(SendFn sendFn, String prompt, int maxRetries, double baseDelay) throws InterruptedException {
        TransientError lastError = null;
        for (int attempt = 0; attempt < maxRetries; attempt++) {
            try {
                return sendFn.send(prompt);
            } catch (TransientError exc) {
                lastError = exc;
                double delay = baseDelay * Math.pow(2, attempt);
                System.out.printf("Attempt %d failed, waiting %.2fs before retry%n", attempt + 1, delay);
                Thread.sleep((long) (delay * 1000));
            }
        }
        throw new RuntimeException("Failed after " + maxRetries + " attempts: " + lastError);
    }

    public static void main(String[] args) throws InterruptedException {
        String result = callWithRetry(RetryBackoff::flakyProvider, "Summarize this document", 4, 0.01);
        System.out.println(result);
        // Output: Attempt 1 failed, waiting 0.01s before retry
        //         Attempt 2 failed, waiting 0.02s before retry
        //         Reply to: Summarize this document
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <thread>
#include <chrono>
#include <cmath>
#include <functional>
#include <stdexcept>

struct TransientError : public std::runtime_error {
    TransientError(const std::string& msg) : std::runtime_error(msg) {}
};

int callCount = 0;

std::string flakyProvider(const std::string& prompt) {
    callCount++;
    if (callCount < 3) throw TransientError("simulated timeout");
    return "Reply to: " + prompt;
}

std::string callWithRetry(std::function<std::string(const std::string&)> sendFn,
                           const std::string& prompt, int maxRetries, double baseDelay) {
    std::string lastError;
    for (int attempt = 0; attempt < maxRetries; attempt++) {
        try {
            return sendFn(prompt);
        } catch (const TransientError& exc) {
            lastError = exc.what();
            double delay = baseDelay * std::pow(2, attempt);
            printf("Attempt %d failed, waiting %.2fs before retry\n", attempt + 1, delay);
            std::this_thread::sleep_for(std::chrono::milliseconds((long)(delay * 1000)));
        }
    }
    throw std::runtime_error("Failed after " + std::to_string(maxRetries) + " attempts: " + lastError);
}

int main() {
    std::string result = callWithRetry(flakyProvider, "Summarize this document", 4, 0.01);
    std::cout << result << "\n";
    // Output: Attempt 1 failed, waiting 0.01s before retry
    //         Attempt 2 failed, waiting 0.02s before retry
    //         Reply to: Summarize this document
    return 0;
}

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![The app calls a client wrapper that applies retry and backoff then a timeout guard before reaching the provider API. The response flows back through the same wrapper to the app](images/build-your-own-llm-client/1786045515484-30912111.png)

*End to end: one wrapper sits between every route and the provider.*

### 4.2 Timeouts and cancellation

![A request is sent while a timeout clock runs alongside it. If the request finishes before the clock runs out the result is returned otherwise the request is cancelled and a timeout error is raised](images/build-your-own-llm-client/1786045517244-423987962.png)

*A timeout is a race between the request and the clock not just a number passed to a function.*

A timeout needs to actually cancel the in-flight call not just stop waiting for it. The version below fires a deliberately slow fake call and shows the timeout catching it then a fast call that succeeds well inside the same limit.

**python**

```python
import time
from concurrent.futures import ThreadPoolExecutor, TimeoutError as FutureTimeoutError


def slow_provider(prompt, latency):
    time.sleep(latency)
    return f"Reply to: {prompt}"


def call_with_timeout(send_fn, prompt, latency, timeout_seconds):
    with ThreadPoolExecutor(max_workers=1) as pool:
        future = pool.submit(send_fn, prompt, latency)
        try:
            return future.result(timeout=timeout_seconds)
        except FutureTimeoutError:
            raise TimeoutError(f"Request exceeded {timeout_seconds}s timeout")


if __name__ == "__main__":
    try:
        call_with_timeout(slow_provider, "Write a poem", latency=0.3, timeout_seconds=0.05)
    except TimeoutError as exc:
        print(f"Caught: {exc}")

    result = call_with_timeout(slow_provider, "Write a poem", latency=0.01, timeout_seconds=0.5)
    print(result)

# Output:
# Caught: Request exceeded 0.05s timeout
# Reply to: Write a poem

```

**java**

```java
import java.util.concurrent.*;

public class TimeoutDemo {
    static String slowProvider(String prompt, double latency) throws InterruptedException {
        Thread.sleep((long) (latency * 1000));
        return "Reply to: " + prompt;
    }

    static String callWithTimeout(String prompt, double latency, double timeoutSeconds) throws Exception {
        ExecutorService pool = Executors.newSingleThreadExecutor();
        try {
            Future<String> future = pool.submit(() -> slowProvider(prompt, latency));
            try {
                return future.get((long) (timeoutSeconds * 1000), TimeUnit.MILLISECONDS);
            } catch (TimeoutException e) {
                future.cancel(true);
                throw new TimeoutException("Request exceeded " + timeoutSeconds + "s timeout");
            }
        } finally {
            pool.shutdown();
        }
    }

    public static void main(String[] args) throws Exception {
        try {
            callWithTimeout("Write a poem", 0.3, 0.05);
        } catch (TimeoutException exc) {
            System.out.println("Caught: " + exc.getMessage());
        }

        String result = callWithTimeout("Write a poem", 0.01, 0.5);
        System.out.println(result);
        // Output: Caught: Request exceeded 0.05s timeout
        //         Reply to: Write a poem
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <future>
#include <chrono>
#include <stdexcept>

std::string slowProvider(const std::string& prompt, double latency) {
    std::this_thread::sleep_for(std::chrono::milliseconds((long)(latency * 1000)));
    return "Reply to: " + prompt;
}

std::string callWithTimeout(const std::string& prompt, double latency, double timeoutSeconds) {
    auto future = std::async(std::launch::async, slowProvider, prompt, latency);
    auto status = future.wait_for(std::chrono::milliseconds((long)(timeoutSeconds * 1000)));
    if (status == std::future_status::timeout) {
        throw std::runtime_error("Request exceeded " + std::to_string(timeoutSeconds) + "s timeout");
    }
    return future.get();
}

int main() {
    try {
        callWithTimeout("Write a poem", 0.3, 0.05);
    } catch (const std::runtime_error& exc) {
        std::cout << "Caught: Request exceeded 0.05s timeout\n";
    }

    std::string result = callWithTimeout("Write a poem", 0.01, 0.5);
    std::cout << result << "\n";
    // Output: Caught: Request exceeded 0.05s timeout
    //         Reply to: Write a poem
    return 0;
}

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A coding assistant sends thousands of completion requests per minute across its whole user base. During a provider incident a fraction of those requests time out or get a 503.
> 
> Without a shared client that incident becomes thousands of visible errors in the product. With one the retry layer quietly absorbs most of it and only the requests that never recover surface as a real error to the user.

The same client also handles the boring constant case: a single flaky mobile network connection causing one user's request to time out on a completely healthy provider. Neither case needs different code since the client does not know or care whether the failure is a global outage or one person's subway tunnel.

---

## 6. Code Implementation

The first version below combines everything from sections 3 and 4 into one reusable class: retries backoff and a timeout on every attempt. This is the client every route in a real app would import.

The fake send_fn fails twice before succeeding exactly like the retry demo earlier so the whole loop is visible without a real API key.

**python**

```python
import time
from concurrent.futures import ThreadPoolExecutor, TimeoutError as FutureTimeoutError


class TransientError(Exception):
    """Raised for errors worth retrying, like a network hiccup or a 503."""
    pass


class LLMClient:
    """Wraps any chat-completion style call with retries, backoff, and a timeout."""

    def __init__(self, send_fn, max_retries=3, timeout_seconds=1.0, base_delay=0.01):
        self.send_fn = send_fn            # the underlying provider call, injected for testability
        self.max_retries = max_retries
        self.timeout_seconds = timeout_seconds
        self.base_delay = base_delay

    def _send_once(self, prompt):
        with ThreadPoolExecutor(max_workers=1) as pool:
            future = pool.submit(self.send_fn, prompt)
            try:
                return future.result(timeout=self.timeout_seconds)
            except FutureTimeoutError:
                raise TransientError(f"timed out after {self.timeout_seconds}s")

    def send(self, prompt):
        last_error = None
        for attempt in range(self.max_retries):
            try:
                return self._send_once(prompt)
            except TransientError as exc:
                last_error = exc
                delay = self.base_delay * (2 ** attempt)
                print(f"Attempt {attempt + 1} failed ({exc}), retrying in {delay:.2f}s")
                time.sleep(delay)
        raise RuntimeError(f"LLM request failed after {self.max_retries} attempts: {last_error}")


if __name__ == "__main__":
    call_count = {"n": 0}

    def flaky_request(prompt):
        call_count["n"] += 1
        if call_count["n"] < 3:
            raise TransientError("simulated network hiccup")
        return f"Reply to: {prompt}"

    client = LLMClient(flaky_request, max_retries=4, timeout_seconds=1.0)
    result = client.send("Say hello in five words")
    print(f"Succeeded after {call_count['n']} attempts")
    print(result)

# Output:
# Attempt 1 failed (simulated network hiccup), retrying in 0.01s
# Attempt 2 failed (simulated network hiccup), retrying in 0.02s
# Succeeded after 3 attempts
# Reply to: Say hello in five words

```

**java**

```java
import java.util.concurrent.*;

public class LLMClient {
    static class TransientError extends RuntimeException {
        TransientError(String msg) { super(msg); }
    }

    interface SendFn { String send(String prompt) throws Exception; }

    SendFn sendFn;      // the underlying provider call, injected for testability
    int maxRetries;
    double timeoutSeconds;
    double baseDelay;

    LLMClient(SendFn sendFn, int maxRetries, double timeoutSeconds, double baseDelay) {
        this.sendFn = sendFn;
        this.maxRetries = maxRetries;
        this.timeoutSeconds = timeoutSeconds;
        this.baseDelay = baseDelay;
    }

    String sendOnce(String prompt) throws Exception {
        ExecutorService pool = Executors.newSingleThreadExecutor();
        try {
            Future<String> future = pool.submit(() -> sendFn.send(prompt));
            try {
                return future.get((long) (timeoutSeconds * 1000), TimeUnit.MILLISECONDS);
            } catch (TimeoutException e) {
                throw new TransientError("timed out after " + timeoutSeconds + "s");
            } catch (ExecutionException e) {
                if (e.getCause() instanceof TransientError) throw (TransientError) e.getCause();
                throw new RuntimeException(e.getCause());
            }
        } finally {
            pool.shutdown();
        }
    }

    String send(String prompt) throws Exception {
        TransientError lastError = null;
        for (int attempt = 0; attempt < maxRetries; attempt++) {
            try {
                return sendOnce(prompt);
            } catch (TransientError exc) {
                lastError = exc;
                double delay = baseDelay * Math.pow(2, attempt);
                System.out.printf("Attempt %d failed (%s), retrying in %.2fs%n", attempt + 1, exc.getMessage(), delay);
                Thread.sleep((long) (delay * 1000));
            }
        }
        throw new RuntimeException("LLM request failed after " + maxRetries + " attempts: " + lastError);
    }

    public static void main(String[] args) throws Exception {
        int[] callCount = {0};
        LLMClient client = new LLMClient(prompt -> {
            callCount[0]++;
            if (callCount[0] < 3) throw new TransientError("simulated network hiccup");
            return "Reply to: " + prompt;
        }, 4, 1.0, 0.01);

        String result = client.send("Say hello in five words");
        System.out.println("Succeeded after " + callCount[0] + " attempts");
        System.out.println(result);
        // Output: Attempt 1 failed (simulated network hiccup), retrying in 0.01s
        //         Attempt 2 failed (simulated network hiccup), retrying in 0.02s
        //         Succeeded after 3 attempts
        //         Reply to: Say hello in five words
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <future>
#include <chrono>
#include <functional>
#include <stdexcept>

struct TransientError : public std::runtime_error {
    TransientError(const std::string& msg) : std::runtime_error(msg) {}
};

class LLMClient {
public:
    std::function<std::string(const std::string&)> sendFn;  // injected for testability
    int maxRetries;
    double timeoutSeconds;
    double baseDelay;

    LLMClient(std::function<std::string(const std::string&)> sendFn, int maxRetries, double timeoutSeconds, double baseDelay)
        : sendFn(sendFn), maxRetries(maxRetries), timeoutSeconds(timeoutSeconds), baseDelay(baseDelay) {}

    std::string sendOnce(const std::string& prompt) {
        auto future = std::async(std::launch::async, sendFn, prompt);
        auto status = future.wait_for(std::chrono::milliseconds((long)(timeoutSeconds * 1000)));
        if (status == std::future_status::timeout) {
            throw TransientError("timed out after " + std::to_string(timeoutSeconds) + "s");
        }
        return future.get();
    }

    std::string send(const std::string& prompt) {
        std::string lastError;
        for (int attempt = 0; attempt < maxRetries; attempt++) {
            try {
                return sendOnce(prompt);
            } catch (const TransientError& exc) {
                lastError = exc.what();
                double delay = baseDelay * std::pow(2, attempt);
                printf("Attempt %d failed (%s), retrying in %.2fs\n", attempt + 1, lastError.c_str(), delay);
                std::this_thread::sleep_for(std::chrono::milliseconds((long)(delay * 1000)));
            }
        }
        throw std::runtime_error("LLM request failed after " + std::to_string(maxRetries) + " attempts: " + lastError);
    }
};

int main() {
    int callCount = 0;
    auto flakyRequest = [&callCount](const std::string& prompt) -> std::string {
        callCount++;
        if (callCount < 3) throw TransientError("simulated network hiccup");
        return "Reply to: " + prompt;
    };

    LLMClient client(flakyRequest, 4, 1.0, 0.01);
    std::string result = client.send("Say hello in five words");
    std::cout << "Succeeded after " << callCount << " attempts\n";
    std::cout << result << "\n";
    // Output: Attempt 1 failed (simulated network hiccup), retrying in 0.01s
    //         Attempt 2 failed (simulated network hiccup), retrying in 0.02s
    //         Succeeded after 3 attempts
    //         Reply to: Say hello in five words
    return 0;
}

```

A real chat interface should not wait for the whole reply before showing anything. The version below yields tokens one at a time from a mock stream the same shape a real provider's streaming API uses.

Notice the caller loop below looks almost identical to a plain for loop. Streaming does not need to be complicated on the consuming side even though the provider side is doing more work.

**python**

```python
import time


class TransientError(Exception):
    pass


def mock_stream_provider(prompt):
    """Simulates a provider streaming back tokens one at a time."""
    tokens = ["Hello", ",", " here", " is", " your", " reply", "."]
    for token in tokens:
        time.sleep(0.005)  # tiny delay to mimic real network pacing
        yield token


class StreamingLLMClient:
    """Same retry idea as LLMClient, but yields tokens as they arrive instead of
    waiting for the full reply."""

    def __init__(self, stream_fn, max_retries=3, base_delay=0.01):
        self.stream_fn = stream_fn
        self.max_retries = max_retries
        self.base_delay = base_delay

    def stream(self, prompt):
        last_error = None
        for attempt in range(self.max_retries):
            try:
                for token in self.stream_fn(prompt):
                    yield token
                return
            except TransientError as exc:
                last_error = exc
                delay = self.base_delay * (2 ** attempt)
                print(f"Stream attempt {attempt + 1} failed, retrying in {delay:.2f}s")
                time.sleep(delay)
        raise RuntimeError(f"Streaming failed after {self.max_retries} attempts: {last_error}")


if __name__ == "__main__":
    client = StreamingLLMClient(mock_stream_provider)
    full_reply = ""
    for token in client.stream("Greet the user"):
        full_reply += token
        print(f"Received token: {token!r}")

    print(f"Full reply: {full_reply}")

# Output:
# Received token: 'Hello'
# Received token: ','
# Received token: ' here'
# Received token: ' is'
# Received token: ' your'
# Received token: ' reply'
# Received token: '.'
# Full reply: Hello, here is your reply.

```

**java**

```java
import java.util.*;

public class Streaming {
    static List<String> mockStreamProvider(String prompt) throws InterruptedException {
        List<String> tokens = Arrays.asList("Hello", ",", " here", " is", " your", " reply", ".");
        List<String> out = new ArrayList<>();
        for (String t : tokens) {
            Thread.sleep(5);  // tiny delay to mimic real network pacing
            out.add(t);
        }
        return out;
    }

    public static void main(String[] args) throws InterruptedException {
        List<String> tokens = mockStreamProvider("Greet the user");
        StringBuilder fullReply = new StringBuilder();
        for (String token : tokens) {
            fullReply.append(token);
            System.out.println("Received token: '" + token + "'");
        }
        System.out.println("Full reply: " + fullReply);
        // Output: Received token: 'Hello'
        //         Received token: ','
        //         Received token: ' here'
        //         Received token: ' is'
        //         Received token: ' your'
        //         Received token: ' reply'
        //         Received token: '.'
        //         Full reply: Hello, here is your reply.
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <thread>
#include <chrono>

std::vector<std::string> mockStreamProvider(const std::string& prompt) {
    std::vector<std::string> tokens = {"Hello", ",", " here", " is", " your", " reply", "."};
    std::vector<std::string> out;
    for (const auto& t : tokens) {
        std::this_thread::sleep_for(std::chrono::milliseconds(5));  // tiny delay to mimic real network pacing
        out.push_back(t);
    }
    return out;
}

int main() {
    auto tokens = mockStreamProvider("Greet the user");
    std::string fullReply;
    for (const auto& token : tokens) {
        fullReply += token;
        std::cout << "Received token: '" << token << "'\n";
    }
    std::cout << "Full reply: " << fullReply << "\n";
    // Output: Received token: 'Hello'
    //         Received token: ','
    //         Received token: ' here'
    //         Received token: ' is'
    //         Received token: ' your'
    //         Received token: ' reply'
    //         Received token: '.'
    //         Full reply: Hello, here is your reply.
    return 0;
}

```

### 6.1 Going further: a provider-agnostic interface

![An agnostic client depends only on a shared provider interface. Behind that interface sit adapters for OpenAI Anthropic and a local model each shaped to fit the same contract](images/build-your-own-llm-client/1786045520178-168634445.png)

*Swapping providers becomes a one-line change instead of a rewrite.*

Every real provider returns a differently shaped response. The example below hides that behind one small interface with two mock adapters shaped like the real OpenAI and Anthropic response formats so the client never needs to know which vendor is on the other end.

**python**

```python
from abc import ABC, abstractmethod


class Provider(ABC):
    """Common interface every provider adapter must implement."""

    @abstractmethod
    def complete(self, prompt: str) -> str:
        ...


class MockOpenAIProvider(Provider):
    """Shaped like the real OpenAI response: nested choices/message/content."""

    def complete(self, prompt: str) -> str:
        response = {"choices": [{"message": {"content": f"OpenAI-style reply to: {prompt}"}}]}
        return response["choices"][0]["message"]["content"]


class MockAnthropicProvider(Provider):
    """Shaped like the real Anthropic response: a content list of blocks."""

    def complete(self, prompt: str) -> str:
        response = {"content": [{"type": "text", "text": f"Anthropic-style reply to: {prompt}"}]}
        return response["content"][0]["text"]


class AgnosticClient:
    """Depends only on the Provider interface, not on any one vendor's shape."""

    def __init__(self, provider: Provider):
        self.provider = provider

    def send(self, prompt: str) -> str:
        return self.provider.complete(prompt)


if __name__ == "__main__":
    for provider in [MockOpenAIProvider(), MockAnthropicProvider()]:
        client = AgnosticClient(provider)
        print(client.send("Explain retries in one line"))

# Output:
# OpenAI-style reply to: Explain retries in one line
# Anthropic-style reply to: Explain retries in one line

```

**java**

```java
import java.util.*;

public class ProviderAgnostic {
    interface Provider { String complete(String prompt); }

    static class MockOpenAIProvider implements Provider {
        public String complete(String prompt) {
            return "OpenAI-style reply to: " + prompt;
        }
    }

    static class MockAnthropicProvider implements Provider {
        public String complete(String prompt) {
            return "Anthropic-style reply to: " + prompt;
        }
    }

    static class AgnosticClient {
        Provider provider;
        AgnosticClient(Provider provider) { this.provider = provider; }
        String send(String prompt) { return provider.complete(prompt); }
    }

    public static void main(String[] args) {
        List<Provider> providers = Arrays.asList(new MockOpenAIProvider(), new MockAnthropicProvider());
        for (Provider p : providers) {
            AgnosticClient client = new AgnosticClient(p);
            System.out.println(client.send("Explain retries in one line"));
        }
        // Output: OpenAI-style reply to: Explain retries in one line
        //         Anthropic-style reply to: Explain retries in one line
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
#include <vector>

class Provider {
public:
    virtual std::string complete(const std::string& prompt) = 0;
    virtual ~Provider() {}
};

class MockOpenAIProvider : public Provider {
public:
    std::string complete(const std::string& prompt) override {
        return "OpenAI-style reply to: " + prompt;
    }
};

class MockAnthropicProvider : public Provider {
public:
    std::string complete(const std::string& prompt) override {
        return "Anthropic-style reply to: " + prompt;
    }
};

class AgnosticClient {
public:
    Provider* provider;
    AgnosticClient(Provider* provider) : provider(provider) {}
    std::string send(const std::string& prompt) { return provider->complete(prompt); }
};

int main() {
    MockOpenAIProvider openai;
    MockAnthropicProvider anthropic;
    std::vector<Provider*> providers = {&openai, &anthropic};
    for (auto p : providers) {
        AgnosticClient client(p);
        std::cout << client.send("Explain retries in one line") << "\n";
    }
    // Output: OpenAI-style reply to: Explain retries in one line
    //         Anthropic-style reply to: Explain retries in one line
    return 0;
}

```

### 6.2 Rate limit handling with a token bucket

![A token bucket refills over time. Each incoming request checks whether a token is available. If yes it consumes one and proceeds if no it is rejected or queued](images/build-your-own-llm-client/1786045521759-654188022.png)

*Rate limiting your own outgoing requests before the provider does it for you.*

A token bucket holds a capacity of tokens that refill at a steady rate. The demo below allows two requests in a quick burst since the bucket starts full then rejects a third before it has had time to refill.

**python**

```python
import time


class TokenBucket:
    """Classic token bucket: capacity tokens, refilled at a fixed rate per second."""

    def __init__(self, capacity, refill_rate_per_sec):
        self.capacity = capacity
        self.tokens = capacity
        self.refill_rate = refill_rate_per_sec
        self.last_check = time.monotonic()

    def _refill(self):
        now = time.monotonic()
        elapsed = now - self.last_check
        self.tokens = min(self.capacity, self.tokens + elapsed * self.refill_rate)
        self.last_check = now

    def allow(self):
        """Returns True and consumes one token if a request is allowed right now."""
        self._refill()
        if self.tokens >= 1:
            self.tokens -= 1
            return True
        return False


if __name__ == "__main__":
    bucket = TokenBucket(capacity=2, refill_rate_per_sec=100)  # 2 requests burst, fast refill for the demo

    results = []
    for i in range(4):
        results.append(bucket.allow())  # first two pass (burst), third is rate limited
        if i == 2:
            time.sleep(0.02)  # let the bucket refill a bit before the fourth check

    print(results)

# Output:
# [True, True, False, True]

```

**java**

```java
import java.util.*;

public class TokenBucket {
    double capacity;
    double tokens;
    double refillRate;
    long lastCheckNanos;

    TokenBucket(double capacity, double refillRatePerSec) {
        this.capacity = capacity;
        this.tokens = capacity;
        this.refillRate = refillRatePerSec;
        this.lastCheckNanos = System.nanoTime();
    }

    void refill() {
        long now = System.nanoTime();
        double elapsed = (now - lastCheckNanos) / 1_000_000_000.0;
        tokens = Math.min(capacity, tokens + elapsed * refillRate);
        lastCheckNanos = now;
    }

    boolean allow() {
        refill();
        if (tokens >= 1) {
            tokens -= 1;
            return true;
        }
        return false;
    }

    public static void main(String[] args) throws InterruptedException {
        TokenBucket bucket = new TokenBucket(2, 100);  // 2 requests burst, fast refill for the demo

        List<Boolean> results = new ArrayList<>();
        for (int i = 0; i < 4; i++) {
            results.add(bucket.allow());  // first two pass (burst), third is rate limited
            if (i == 2) Thread.sleep(20);  // let the bucket refill a bit before the fourth check
        }

        System.out.println(results);
        // Output: [true, true, false, true]
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <chrono>
#include <thread>
#include <algorithm>

class TokenBucket {
public:
    double capacity;
    double tokens;
    double refillRate;
    std::chrono::steady_clock::time_point lastCheck;

    TokenBucket(double capacity, double refillRatePerSec)
        : capacity(capacity), tokens(capacity), refillRate(refillRatePerSec),
          lastCheck(std::chrono::steady_clock::now()) {}

    void refill() {
        auto now = std::chrono::steady_clock::now();
        double elapsed = std::chrono::duration<double>(now - lastCheck).count();
        tokens = std::min(capacity, tokens + elapsed * refillRate);
        lastCheck = now;
    }

    bool allow() {
        refill();
        if (tokens >= 1) {
            tokens -= 1;
            return true;
        }
        return false;
    }
};

int main() {
    TokenBucket bucket(2, 100);  // 2 requests burst, fast refill for the demo

    std::vector<bool> results;
    for (int i = 0; i < 4; i++) {
        results.push_back(bucket.allow());  // first two pass (burst), third is rate limited
        if (i == 2) std::this_thread::sleep_for(std::chrono::milliseconds(20));
    }

    std::cout << "[";
    for (size_t i = 0; i < results.size(); i++) {
        std::cout << (results[i] ? "true" : "false");
        if (i + 1 < results.size()) std::cout << ", ";
    }
    std::cout << "]\n";
    // Output: [true, true, false, true]
    return 0;
}

```

---

## 7. Testing Your Code

The retry loop is worth testing directly without touching a real provider at all. A fake provider that fails a controlled number of times before succeeding makes every branch of the loop reachable on demand.

Three cases matter most: succeeding immediately succeeding after some failures and exhausting every retry and giving up. The suite below covers all three with plain assert statements.

**python**

```python
class TransientError(Exception):
    pass


def fake_provider_factory(fail_times=0):
    state = {"calls": 0}

    def fake_provider(prompt):
        state["calls"] += 1
        if state["calls"] <= fail_times:
            raise TransientError("simulated failure")
        return f"Reply to: {prompt}"

    return fake_provider


def call_with_retry(send_fn, prompt, max_retries=3):
    last_error = None
    for attempt in range(max_retries):
        try:
            return send_fn(prompt)
        except TransientError as exc:
            last_error = exc
    raise RuntimeError(f"failed after {max_retries} attempts: {last_error}")


def test_succeeds_on_first_try():
    provider = fake_provider_factory(fail_times=0)
    assert call_with_retry(provider, "hi") == "Reply to: hi"


def test_succeeds_after_two_failures():
    provider = fake_provider_factory(fail_times=2)
    assert call_with_retry(provider, "hi", max_retries=3) == "Reply to: hi"


def test_gives_up_after_max_retries():
    provider = fake_provider_factory(fail_times=5)
    try:
        call_with_retry(provider, "hi", max_retries=3)
        assert False, "expected RuntimeError"
    except RuntimeError as exc:
        assert "failed after 3 attempts" in str(exc)


if __name__ == "__main__":
    test_succeeds_on_first_try()
    test_succeeds_after_two_failures()
    test_gives_up_after_max_retries()
    print("All tests passed")

# Output:
# All tests passed

```

**java**

```java
public class RetryTests {
    static class TransientError extends RuntimeException {
        TransientError(String msg) { super(msg); }
    }

    interface SendFn { String send(String prompt); }

    static SendFn fakeProviderFactory(int failTimes) {
        int[] calls = {0};
        return prompt -> {
            calls[0]++;
            if (calls[0] <= failTimes) throw new TransientError("simulated failure");
            return "Reply to: " + prompt;
        };
    }

    static String callWithRetry(SendFn sendFn, String prompt, int maxRetries) {
        TransientError lastError = null;
        for (int attempt = 0; attempt < maxRetries; attempt++) {
            try {
                return sendFn.send(prompt);
            } catch (TransientError exc) {
                lastError = exc;
            }
        }
        throw new RuntimeException("failed after " + maxRetries + " attempts: " + lastError);
    }

    static void assertTrue(boolean cond, String msg) {
        if (!cond) throw new AssertionError(msg);
    }

    static void testSucceedsOnFirstTry() {
        SendFn provider = fakeProviderFactory(0);
        assertTrue(callWithRetry(provider, "hi", 3).equals("Reply to: hi"), "first try");
    }

    static void testSucceedsAfterTwoFailures() {
        SendFn provider = fakeProviderFactory(2);
        assertTrue(callWithRetry(provider, "hi", 3).equals("Reply to: hi"), "after two failures");
    }

    static void testGivesUpAfterMaxRetries() {
        SendFn provider = fakeProviderFactory(5);
        try {
            callWithRetry(provider, "hi", 3);
            throw new AssertionError("expected RuntimeException");
        } catch (RuntimeException exc) {
            assertTrue(exc.getMessage().contains("failed after 3 attempts"), "error message");
        }
    }

    public static void main(String[] args) {
        testSucceedsOnFirstTry();
        testSucceedsAfterTwoFailures();
        testGivesUpAfterMaxRetries();
        System.out.println("All tests passed");
        // Output: All tests passed
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <functional>
#include <stdexcept>
#include <cassert>

struct TransientError : public std::runtime_error {
    TransientError(const std::string& msg) : std::runtime_error(msg) {}
};

std::function<std::string(const std::string&)> fakeProviderFactory(int failTimes) {
    auto calls = std::make_shared<int>(0);
    return [calls, failTimes](const std::string& prompt) -> std::string {
        (*calls)++;
        if (*calls <= failTimes) throw TransientError("simulated failure");
        return "Reply to: " + prompt;
    };
}

std::string callWithRetry(std::function<std::string(const std::string&)> sendFn,
                           const std::string& prompt, int maxRetries) {
    std::string lastError;
    for (int attempt = 0; attempt < maxRetries; attempt++) {
        try {
            return sendFn(prompt);
        } catch (const TransientError& exc) {
            lastError = exc.what();
        }
    }
    throw std::runtime_error("failed after " + std::to_string(maxRetries) + " attempts: " + lastError);
}

void testSucceedsOnFirstTry() {
    auto provider = fakeProviderFactory(0);
    assert(callWithRetry(provider, "hi", 3) == "Reply to: hi");
}

void testSucceedsAfterTwoFailures() {
    auto provider = fakeProviderFactory(2);
    assert(callWithRetry(provider, "hi", 3) == "Reply to: hi");
}

void testGivesUpAfterMaxRetries() {
    auto provider = fakeProviderFactory(5);
    try {
        callWithRetry(provider, "hi", 3);
        assert(false && "expected std::runtime_error");
    } catch (const std::runtime_error& exc) {
        std::string msg = exc.what();
        assert(msg.find("failed after 3 attempts") != std::string::npos);
    }
}

int main() {
    testSucceedsOnFirstTry();
    testSucceedsAfterTwoFailures();
    testGivesUpAfterMaxRetries();
    std::cout << "All tests passed\n";
    // Output: All tests passed
    return 0;
}

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| openai (official SDK) | A typed client with retries and timeouts already built in | Talking to OpenAI models in production once you understand what it does underneath |
| anthropic (official SDK) | The same idea as the OpenAI SDK shaped for Claude models | Talking to Anthropic models without hand-rolling the request format |
| tenacity | A general-purpose retry and backoff decorator for any Python function | Replacing a hand-written retry loop once you trust the concept behind it |
| httpx | An HTTP client with built-in async support and connection pooling | Building a custom client against any provider that exposes a plain REST API |

---

## 9. Advantages and Limitations

| Aspect | Advantage | Limitation |
|---|---|---|
| Retries | Recovers automatically from transient network and provider issues | Adds latency to every failing request and can retry non-idempotent calls unsafely if misused |
| Timeouts | Stops one slow call from hanging the whole app | Too short a timeout cuts off requests that would have succeeded |
| Streaming | Users see output immediately instead of staring at a blank screen | Harder to retry mid-stream without duplicating already-shown tokens |
| Provider abstraction | Switching vendors becomes a small contained change | The shared interface can hide vendor-specific features that do not fit it |

---

## 10. Best Practices

- Always set an explicit timeout. Never rely on a library's default since defaults vary and some have none at all.
- Use backoff between retries not an immediate retry. Hammering a struggling provider makes the problem worse.
- Add a small random jitter to the backoff delay so many clients retrying at once do not all hit the provider at the exact same moment.
- Never log the raw prompt or response body. Log lengths and identifiers instead since prompts can contain sensitive data.
- Only retry errors known to be transient like timeouts and 503s. Retrying a 400 for a malformed request just wastes time.
- Raise a clear specific error after the final retry so calling code can tell "failed" from "still trying".
- Reuse one client and one connection pool across requests instead of creating a new one for every call.

---

## 11. Common Mistakes and How to Avoid Them

Most of these mistakes only show up once real traffic hits the client since a single manual test rarely triggers a retry storm or a silent failure.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Retrying every error blindly including 400s and bad prompts | Wastes time and money retrying a request that will never succeed | Classify errors first as shown in the retry loop in section 3 and only retry transient ones |
| No jitter on the backoff delay | Many clients that failed at the same moment all retry at the same moment causing a thundering herd | Add a small random offset to each computed delay |
| Swallowing the final error instead of raising it | Calling code cannot tell a real failure from a slow success and bugs go unnoticed | Always raise a clear error once retries are exhausted as the client does above |

---

## 12. Real Company Usage

Every major AI product from chat apps to coding assistants has some version of this client sitting between its code and the model provider usually the first piece of infrastructure a team builds before anything else. When a provider has an outage the difference between a graceful retry and a full outage on your own app almost always comes down to whether this client exists and is actually used everywhere not just in one route.

---

## 13. Hands-on Project: Build and Extend It

Build the LLMClient class from section 6 first and confirm the printed output matches what is shown above using the fake provider.

- Swap in a real HTTP call to an actual provider using your own API key behind the same send_fn shape.
- Add the streaming client from section 6 on top of a real streaming endpoint.
- Add a second provider adapter using the interface from section 6.1 then switch between them with one line changed.
- Wire the token bucket from section 6.2 in front of the client so it self-limits before the provider ever rejects a request.
- Log every retry attempt using the pattern from section 14 without ever logging the prompt itself.

![Starting from a working retry client four separate extensions branch off it: adding streaming adding a second provider adding rate limiting and adding structured logs](images/build-your-own-llm-client/1786045523418-564554228.png)

*Each extension below builds on the same base client not a separate rewrite.*

---

## 14. Production Tips and Debugging

A request that fails somewhere between your app the client and the provider needs a way to trace it. A correlation id generated once per request is the cheapest way to do that.

Attach that same id to every log line for the request from the moment it starts to the moment it ends. Then a support ticket that mentions a failed reply can be traced through logs in seconds instead of guesswork.

Log structured fields not sentences meant for a human to read. A dictionary or JSON object with fixed keys can be searched and aggregated later a free-form log message cannot.

The example below logs a start and end event for one request tagged with a fixed correlation id in a structured greppable shape.

**python**

```python
import json


def log_event(event, **fields):
    record = {"event": event, **fields}
    print(json.dumps(record, sort_keys=True))


def call_llm_with_correlation(prompt, mock_complete, request_id):
    log_event("llm_request_start", request_id=request_id, prompt_len=len(prompt))
    result = mock_complete(prompt)
    log_event("llm_request_end", request_id=request_id, response_len=len(result))
    return result


if __name__ == "__main__":
    def mock_complete(prompt):
        return f"Reply to: {prompt}"

    call_llm_with_correlation("Explain backoff", mock_complete, request_id="req-demo-001")

# Output:
# {"event": "llm_request_start", "prompt_len": 15, "request_id": "req-demo-001"}
# {"event": "llm_request_end", "request_id": "req-demo-001", "response_len": 25}

```

**java**

```java
import java.util.function.Function;

public class Correlation {
    // Field order matches Python's json.dumps(sort_keys=True): plain alphabetical.
    static void logStart(String requestId, int promptLen) {
        System.out.println(String.format(
            "{\"event\": \"llm_request_start\", \"prompt_len\": %d, \"request_id\": \"%s\"}", promptLen, requestId));
    }

    static void logEnd(String requestId, int responseLen) {
        System.out.println(String.format(
            "{\"event\": \"llm_request_end\", \"request_id\": \"%s\", \"response_len\": %d}", requestId, responseLen));
    }

    static String callLlmWithCorrelation(String prompt, Function<String, String> mockComplete, String requestId) {
        logStart(requestId, prompt.length());
        String result = mockComplete.apply(prompt);
        logEnd(requestId, result.length());
        return result;
    }

    public static void main(String[] args) {
        Function<String, String> mockComplete = prompt -> "Reply to: " + prompt;
        callLlmWithCorrelation("Explain backoff", mockComplete, "req-demo-001");
        // Output: {"event": "llm_request_start", "prompt_len": 15, "request_id": "req-demo-001"}
        //         {"event": "llm_request_end", "request_id": "req-demo-001", "response_len": 25}
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <functional>
#include <cstdio>

// Field order matches Python's json.dumps(sort_keys=True): plain alphabetical.
void logStart(const std::string& requestId, size_t promptLen) {
    printf("{\"event\": \"llm_request_start\", \"prompt_len\": %zu, \"request_id\": \"%s\"}\n",
           promptLen, requestId.c_str());
}

void logEnd(const std::string& requestId, size_t responseLen) {
    printf("{\"event\": \"llm_request_end\", \"request_id\": \"%s\", \"response_len\": %zu}\n",
           requestId.c_str(), responseLen);
}

std::string callLlmWithCorrelation(const std::string& prompt,
                                    std::function<std::string(const std::string&)> mockComplete,
                                    const std::string& requestId) {
    logStart(requestId, prompt.size());
    std::string result = mockComplete(prompt);
    logEnd(requestId, result.size());
    return result;
}

int main() {
    auto mockComplete = [](const std::string& prompt) { return "Reply to: " + prompt; };
    callLlmWithCorrelation("Explain backoff", mockComplete, "req-demo-001");
    // Output: {"event": "llm_request_start", "prompt_len": 15, "request_id": "req-demo-001"}
    //         {"event": "llm_request_end", "request_id": "req-demo-001", "response_len": 25}
    return 0;
}

```

---

## 15. Performance at Scale

Sending requests one after another wastes most of the wall clock time waiting on network latency since the CPU sits idle for almost the whole request.

Sending them concurrently up to a sensible limit lets multiple requests wait on the network at the same time instead of queued up one behind another.

The demo below sends five mock requests sequentially then concurrently and confirms the concurrent version finishes meaningfully faster using the exact same simulated latency per call.

**python**

```python
import time
from concurrent.futures import ThreadPoolExecutor


def mock_provider_call(prompt, latency=0.05):
    time.sleep(latency)  # simulates network latency, identical for every call
    return f"Reply to: {prompt}"


def send_sequential(prompts):
    return [mock_provider_call(p) for p in prompts]


def send_concurrent(prompts, max_workers=5):
    with ThreadPoolExecutor(max_workers=max_workers) as pool:
        return list(pool.map(mock_provider_call, prompts))


if __name__ == "__main__":
    prompts = [f"prompt {i}" for i in range(5)]

    start = time.perf_counter()
    send_sequential(prompts)
    sequential_time = time.perf_counter() - start

    start = time.perf_counter()
    send_concurrent(prompts)
    concurrent_time = time.perf_counter() - start

    print(f"Concurrent finished faster than sequential: {concurrent_time < sequential_time}")
    print(f"Sequential took at least 0.2s: {sequential_time >= 0.2}")
    print(f"Concurrent took less than 0.15s: {concurrent_time < 0.15}")

# Output:
# Concurrent finished faster than sequential: True
# Sequential took at least 0.2s: True
# Concurrent took less than 0.15s: True

```

**java**

```java
import java.util.*;
import java.util.concurrent.*;

public class PerfDemo {
    static String mockProviderCall(String prompt, double latency) throws InterruptedException {
        Thread.sleep((long) (latency * 1000));  // simulates network latency, identical for every call
        return "Reply to: " + prompt;
    }

    static void sendSequential(List<String> prompts) throws InterruptedException {
        for (String p : prompts) mockProviderCall(p, 0.05);
    }

    static void sendConcurrent(List<String> prompts) throws Exception {
        ExecutorService pool = Executors.newFixedThreadPool(5);
        List<Future<String>> futures = new ArrayList<>();
        for (String p : prompts) futures.add(pool.submit(() -> mockProviderCall(p, 0.05)));
        for (Future<String> f : futures) f.get();
        pool.shutdown();
    }

    public static void main(String[] args) throws Exception {
        List<String> prompts = new ArrayList<>();
        for (int i = 0; i < 5; i++) prompts.add("prompt " + i);

        long start = System.nanoTime();
        sendSequential(prompts);
        double sequentialSeconds = (System.nanoTime() - start) / 1_000_000_000.0;

        start = System.nanoTime();
        sendConcurrent(prompts);
        double concurrentSeconds = (System.nanoTime() - start) / 1_000_000_000.0;

        System.out.println("Concurrent finished faster than sequential: " + (concurrentSeconds < sequentialSeconds));
        System.out.println("Sequential took at least 0.2s: " + (sequentialSeconds >= 0.2));
        System.out.println("Concurrent took less than 0.15s: " + (concurrentSeconds < 0.15));
        // Output: Concurrent finished faster than sequential: true
        //         Sequential took at least 0.2s: true
        //         Concurrent took less than 0.15s: true
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <thread>
#include <chrono>
#include <future>

std::string mockProviderCall(const std::string& prompt, double latency) {
    std::this_thread::sleep_for(std::chrono::milliseconds((long)(latency * 1000)));  // simulates network latency
    return "Reply to: " + prompt;
}

void sendSequential(const std::vector<std::string>& prompts) {
    for (const auto& p : prompts) mockProviderCall(p, 0.05);
}

void sendConcurrent(const std::vector<std::string>& prompts) {
    std::vector<std::future<std::string>> futures;
    for (const auto& p : prompts) {
        futures.push_back(std::async(std::launch::async, mockProviderCall, p, 0.05));
    }
    for (auto& f : futures) f.get();
}

int main() {
    std::vector<std::string> prompts;
    for (int i = 0; i < 5; i++) prompts.push_back("prompt " + std::to_string(i));

    auto start = std::chrono::steady_clock::now();
    sendSequential(prompts);
    double sequentialSeconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count();

    start = std::chrono::steady_clock::now();
    sendConcurrent(prompts);
    double concurrentSeconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count();

    std::cout << "Concurrent finished faster than sequential: " << (concurrentSeconds < sequentialSeconds ? "true" : "false") << "\n";
    std::cout << "Sequential took at least 0.2s: " << (sequentialSeconds >= 0.2 ? "true" : "false") << "\n";
    std::cout << "Concurrent took less than 0.15s: " << (concurrentSeconds < 0.15 ? "true" : "false") << "\n";
    // Output: Concurrent finished faster than sequential: true
    //         Sequential took at least 0.2s: true
    //         Concurrent took less than 0.15s: true
    return 0;
}

```

![A hundred prompts sent one at a time adds up fast while the same hundred prompts sent concurrently over shared connections finish much faster](images/build-your-own-llm-client/1786045525003-478752530.png)

*The exact same work just no longer waiting for one request before starting the next.*

---

## 16. Frequently Asked Questions

Q: Why not just use the official SDK from day one?

A: You should in a real project. Building this once by hand is what makes the official SDK's retry and timeout options make sense instead of being settings you copy without understanding.

Q: How many retries is reasonable?

A: Three is a common default. More than that usually means the problem is not transient and retrying just delays a failure that was going to happen anyway.

Q: Does backoff need to double every time?

A: Doubling called exponential backoff is the most common choice. What matters more is that the wait grows not that it grows by exactly that rate.

Q: Is streaming harder to retry than a plain call?

A: Yes. Once tokens have already been shown to a user retrying from scratch can duplicate content. Many real systems simply do not retry mid-stream and instead let the caller decide whether to start over.

Q: What is the difference between a timeout and a rate limit?

A: A timeout is something your own client enforces to protect itself from a slow call. A rate limit is enforced by the provider to protect its own servers from too many calls.

---

## 17. Quick Reference: Retry and Timeout Settings at a Glance

These are reasonable starting defaults not fixed rules. Adjust them based on how your specific provider behaves under load.

| Setting | Reasonable default | Notes |
|---|---|---|
| Max retries | 3 | More than this usually means the error is not transient |
| Base backoff delay | 0.5 to 1 second | Doubles on each subsequent attempt |
| Per-request timeout | 10 to 30 seconds | Shorter for interactive chat longer for long generations |
| Jitter | Up to 20 percent of the computed delay | Prevents many clients from retrying at the exact same moment |
| Rate limit bucket capacity | Match the provider's published burst limit | Check the provider's documentation this varies a lot by plan |

---

## 18. Self-Check: Test Your Understanding

1. What happens if a request keeps timing out even after every retry is used up?

2. Why does the backoff delay grow after each failed attempt instead of staying constant?

3. What is the risk of retrying a request that is not idempotent?

4. Why does the streaming client in section 6 yield tokens instead of returning one full string?

5. What problem does the provider-agnostic interface in section 6.1 solve that a single hardcoded provider call does not?

---

## 19. Summary

An LLM client is one small piece of infrastructure with a focused job: send a request retry it sensibly if it fails give up cleanly if it never succeeds and stream the reply back as it arrives.

Every AI feature that calls a model eventually needs this same layer. Building it once by hand is what makes every setting on the official SDKs make sense instead of configuration you copy without understanding.

The core loop from section 3 barely changes as the project grows. Provider abstraction rate limiting and structured logging are all layers added around that same loop not replacements for it.

From here the natural next step is plugging this client behind a real provider API key and watching the exact same retry and timeout behavior handle a real network instead of a mock one.

