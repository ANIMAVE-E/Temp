# WireMock

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-wiremock

*WireMock runs a real embedded HTTP server that returns exactly the responses a test configures for it.*

![A real HTTP client calling a WireMock server which returns a scripted response leading to the response being parsed](../images/spring-boot-microservices-a-to-z-wiremock/1788695322206-452389281.png)

---

## 1. What is WireMock?

Unlike the mock service approach covered in the previous topic which fakes a Java object WireMock fakes an entire HTTP endpoint.

A real HTTP client such as RestTemplate or WebClient can call WireMock exactly as it would call the real remote service.

This is especially useful when the code under test does its own HTTP request building and response parsing.

WireMock can simulate delays specific status codes and malformed responses that a Java level mock cannot represent as realistically.

> 💡 **Definition**
> 
> WireMock is a library that runs a real embedded HTTP server configured to return specific stubbed responses for specific requests during a test.

---

## 2. Why WireMock Matters

A Java level mock never actually exercises the HTTP client code that builds requests and parses responses.

WireMock closes that gap by giving the real HTTP client something genuine to talk to.

### What WireMock Provides

- A real HTTP server for a test to send genuine requests against
- Fine grained control over status codes headers and response bodies
- The ability to simulate network delays and connection failures
- Verification that the correct request was actually sent to the dependency

---

## 3. Analogy: A Voice Actor Recording Scripted Lines for a Missing Actor

Think of WireMock like a voice actor who steps in and reads exact scripted lines whenever the real actor cannot be present for a scene.

> 💡 **Analogy**
> 
> A film crew still needs to record a scene even when the real actor is unavailable that day. A voice actor reads the exact scripted lines through the same microphone setup so every other part of the recording process happens completely normally. Nobody downstream needs to change anything about how the recording equipment works. WireMock plays that exact same role for an HTTP dependency. It answers through a real server exactly the way the real dependency would using whatever script the test provides.

![A real actor missing so a voice actor reads scripted lines leading to the recording being completed](../images/spring-boot-microservices-a-to-z-wiremock/1788695322877-410797464.png)

---

## 4. Core Concepts

### 4.1 Stubbing a Request

A stub definition matches an incoming request by path method and sometimes headers or body content.

### 4.2 The WireMock JUnit 5 Extension

@WireMockTest or a registered WireMockExtension starts a real embedded server automatically for the duration of a test class run.

### 4.3 Response Templates

A stubbed response can include a status code specific headers and a JSON or plain text body matching exactly what the real dependency would send back.

### 4.4 Request Verification

WireMock can confirm that a specific request pattern was actually sent exactly the expected number of times.

---

## 5. How It Works

A typical WireMock based test follows a consistent sequence.

1. A WireMock server starts on a random or configured port before the test runs
2. The application's HTTP client is pointed at that local WireMock address instead of the real remote service
3. The test registers a stub describing an expected request and its scripted response
4. The code under test sends a real HTTP request which WireMock intercepts and answers
5. Assertions check the resulting behavior and optionally verify the exact request that was sent

---

## 6. Architecture & Components

- The WireMock embedded server itself
- Stub definitions describing request matching and scripted responses
- The application's real HTTP client configured to point at WireMock during the test
- Request verification confirming the exact calls that were made

| Aspect | Mock Service | WireMock |
|---|---|---|
| What is faked | A Java object | A real HTTP endpoint |
| Exercises the real HTTP client | No | Yes |
| Good fit for | Testing internal logic in isolation | Testing HTTP request building and response parsing |

---

## 7. Setup & Configuration

A project adds the WireMock JUnit 5 dependency alongside the standard testing starter.

**xml**

```xml
<dependency>
    <groupId>org.wiremock</groupId>
    <artifactId>wiremock-standalone</artifactId>
    <scope>test</scope>
</dependency>
```

Application configuration under test typically points its remote base URL at localhost using the WireMock server's actual assigned port.

---

## 8. Basic Implementation

A test stubs an inventory lookup and confirms the calling service parses the response correctly.

**java**

```java
@WireMockTest
class InventoryClientWireMockTest {

    @Test
    void parsesStockResponseCorrectly(WireMockRuntimeInfo wireMock) {
        stubFor(get("/stock/SKU-100")
            .willReturn(okJson("{\"sku\":\"SKU-100\",\"quantity\":10}")));

        InventoryClient client = new InventoryClient(wireMock.getHttpBaseUrl());

        StockResponse response = client.checkStock("SKU-100");

        assertEquals(10, response.getQuantity());
    }
}
```

The real InventoryClient sends a genuine HTTP request to WireMock and parses the genuine response body it gets back.

---

## 9. Advanced Concepts

### 9.1 Simulating Delays and Faults

A stub can add a fixed delay or simulate a dropped connection letting a test confirm timeout and retry handling actually works.

### 9.2 Recording Real Responses

WireMock can run as a recording proxy against a real service once to capture realistic stub definitions for later offline use.

---

## 10. Practical / Real-World Usage

A shipping integration team wants confidence their client survives a slow carrier API without hanging forever.

1. A WireMock stub is configured with a multi second delay before responding
2. The shipping client is configured with a shorter timeout than that delay
3. The test confirms the client throws a timeout exception rather than hanging indefinitely
4. The team confirms their retry logic then handles that timeout correctly

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Client gets a 404 from WireMock unexpectedly | The stubbed path or method does not exactly match the real request | Double check the exact path method and headers configured in the stub |
| Test passes but real integration fails | The stubbed response shape drifted away from what the real dependency now returns | Periodically refresh stubs against the real dependency's current contract |
| WireMock port conflicts with another running process | A fixed port was configured instead of a dynamically assigned one | Let WireMock choose a random free port automatically |

> **Note**
> 
> Refresh WireMock stubs regularly since a stub that never changes can quietly drift away from what the real dependency actually returns.

---

## 12. Testing Performance & Security

### Testing

Use WireMock specifically when the HTTP client building and response parsing code genuinely needs exercising.

### Performance

An embedded WireMock server starts quickly enough to run comfortably inside a normal test suite without noticeable slowdown.

### Security

Never point a WireMock based test configuration at a real external hostname by mistake since that would send genuine requests outward.

---

## 13. Best Practices

- Reserve WireMock for testing real HTTP client behavior rather than internal logic
- Match stub request patterns precisely to avoid false confidence
- Simulate delays and failures to confirm timeout and retry behavior
- Refresh stubs periodically against the real dependency's current contract
- Let WireMock assign its own port to avoid conflicts

### Key Takeaway

1. WireMock runs a real embedded HTTP server returning scripted stubbed responses
2. It exercises the real HTTP client unlike a plain Java level mock service
3. Delays and faults can be simulated to test timeout and retry behavior realistically
4. This closes out the mocking focused topics before the module moves into broader system level testing

