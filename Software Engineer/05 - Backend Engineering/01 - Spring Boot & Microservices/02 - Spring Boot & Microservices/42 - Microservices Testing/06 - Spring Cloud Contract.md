# Spring Cloud Contract

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-spring-cloud-contract

*Spring Cloud Contract automates contract testing by generating both provider tests and consumer stubs from one shared contract definition.*

![A contract DSL file generating a provider test and a consumer stub leading to both sides being verified](../images/spring-boot-microservices-a-to-z-spring-cloud-contract/1788695309757-465613763.png)

---

## 1. What is Spring Cloud Contract?

It turns the manual contract testing idea covered earlier in this module into a repeatable generated workflow.

A contract is written once using a Groovy or YAML DSL.

Spring Cloud Contract then generates a real test on the provider side and a WireMock style stub on the consumer side from that same definition.

This removes the risk of a hand written provider test drifting away from what a consumer actually expects.

> 💡 **Definition**
> 
> Spring Cloud Contract is a Spring project that generates provider verification tests and consumer stubs automatically from a single shared contract definition.

---

## 2. Why Spring Cloud Contract Matters

Writing provider tests and consumer stubs by hand for every contract is repetitive and easy to let drift out of sync.

Spring Cloud Contract keeps both sides generated from the exact same source so they can never quietly disagree.

### What Spring Cloud Contract Provides

- Generated provider tests directly from a contract definition
- Generated WireMock stubs the consumer can run locally
- A single source of truth shared between provider and consumer
- Tight integration with Maven and Gradle build plugins

---

## 3. Analogy: A Notary Verifying Signed Agreements

Think of Spring Cloud Contract like a notary who produces one official copy of an agreement and hands identical certified copies to both sides.

> 💡 **Analogy**
> 
> A handshake deal between two people can be remembered differently by each side later. A notarized document removes that risk entirely by producing one official text both parties certify against. Spring Cloud Contract plays that exact notary role for two services. It takes one written contract and produces a certified check for the provider and a certified stub for the consumer from that same official text.

![A handshake deal going to a notary who produces a certified copy for each side leading to the agreement being trusted](../images/spring-boot-microservices-a-to-z-spring-cloud-contract/1788695310341-437838230.png)

---

## 4. Core Concepts

### 4.1 The Contract DSL

A contract file describes a request and its expected response using a Groovy or YAML based domain specific language.

### 4.2 Base Test Classes

Generated provider tests extend a base test class the team writes containing shared setup such as mocked collaborators.

### 4.3 Stub Runner

Stub Runner is the consumer side library that downloads and starts generated stubs automatically during a consumer's own tests.

### 4.4 Contract Repository

Contracts and their generated stubs are typically published as a jar artifact to a shared repository both teams can pull from.

---

## 5. How It Works

Spring Cloud Contract fits into the build process on both sides.

1. A contract file is added to the provider project describing a request and response
2. The Spring Cloud Contract build plugin generates a JUnit test from that contract
3. The generated test extends a base class and runs against the real controller
4. The plugin also packages a WireMock stub matching the same contract
5. The consumer pulls that stub jar using Stub Runner and runs its own tests against it

---

## 6. Architecture & Components

- The contract DSL files living in the provider's source tree
- The Spring Cloud Contract Maven or Gradle plugin generating tests and stubs
- A base test class supplying shared provider side setup
- Stub Runner on the consumer side downloading and starting generated stubs

| Side | Artifact Generated | Purpose |
|---|---|---|
| Provider | A JUnit test class | Confirms the real controller matches the contract |
| Consumer | A WireMock stub jar | Lets the consumer test against realistic responses without the real provider |

---

## 7. Setup & Configuration

The provider build declares the Spring Cloud Contract plugin alongside the verifier dependency mentioned in the previous topic.

**xml**

```xml
<plugin>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-contract-maven-plugin</artifactId>
    <version>4.1.0</version>
    <extensions>true</extensions>
    <configuration>
        <baseClassForTests>com.example.contract.BaseContractTest</baseClassForTests>
    </configuration>
</plugin>
```

The baseClassForTests setting points every generated test at shared setup such as MockMvc configuration.

---

## 8. Basic Implementation

A contract file written in the Groovy DSL describes a simple order lookup.

**groovy**

```groovy
Contract.make {
    request {
        method GET()
        url "/orders/1"
    }
    response {
        status OK()
        body([
            id: 1,
            status: "NEW"
        ])
        headers {
            contentType applicationJson()
        }
    }
}
```

This single file becomes both a generated provider test and a generated consumer stub returning that exact body.

---

## 9. Advanced Concepts

### 9.1 Dynamic Values

Instead of hardcoding a value like an id a contract can use a matcher so the provider accepts any valid value while the stub still returns a concrete example.

### 9.2 Messaging Contracts

Spring Cloud Contract also supports asynchronous messaging contracts for systems built around Kafka or RabbitMQ which are both covered later in this module.

---

## 10. Practical / Real-World Usage

An order service team wants every consumer to trust the order status field without hand writing separate tests on each side.

1. A contract describing the order lookup endpoint is added to the provider project
2. The build generates a provider test that runs against the real controller automatically
3. The same build publishes a stub jar to the shared artifact repository
4. Consumer teams pull that stub jar and build their own tests against it with confidence

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Generated test fails against the real controller | The controller behavior no longer matches the written contract | Update either the contract or the controller so both agree again |
| Consumer stub returns an outdated response | An old stub jar version is still cached locally | Pull the latest stub jar version from the shared repository |
| Plugin fails to generate any tests | The contract file has invalid DSL syntax | Check the exact line reported by the plugin build output |

> **Note**
> 
> Keep the base test class thin since every generated test inherits whatever setup lives there.

---

## 12. Testing Performance & Security

### Testing

Run the generated provider tests as part of the normal build so a broken contract fails the build immediately.

### Performance

Generated stubs run entirely in memory on the consumer side which keeps consumer tests just as fast as a plain unit test.

### Security

Restrict who can publish updated stub artifacts to the shared repository to avoid a tampered stub silently changing consumer test results.

---

## 13. Best Practices

- Keep each contract file focused on one request and response pair
- Use matchers instead of hardcoded values where the exact value truly does not matter
- Publish stub artifacts to a shared repository every consumer can access
- Keep the base test class focused only on shared setup
- Run generated provider tests in the same pipeline as every other test

### Key Takeaway

1. Spring Cloud Contract generates both provider tests and consumer stubs from one shared contract
2. The Groovy or YAML DSL describes a request and its expected response
3. Stub Runner lets a consumer test against a realistic stub without the real provider running
4. This automates the consumer driven contract workflow covered earlier in this module

