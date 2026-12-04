# OpenTelemetry

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-opentelemetry

*OpenTelemetry is one vendor neutral standard that a bridge can target and it defines a common format for traces metrics and logs across tools instead of every vendor inventing its own incompatible format.*

![Micrometer tracing covered the facade sitting in front of bridges while opentelemetry is one vendor neutral standard that bridge can target since it defines a common format for traces metrics and logs across tools](../images/spring-boot-microservices-a-to-z-opentelemetry/1788326022406-363491519.png)

---

## 1. What is OpenTelemetry?

It specifies a standard data format for traces metrics and logs.

It provides instrumentation libraries for many languages and frameworks.

Any compliant backend can receive data from any compliant instrumented app.

> 💡 **Definition**
> 
> OpenTelemetry is a vendor neutral standard defining a common data format for traces metrics and logs along with instrumentation libraries so any compliant backend can receive data from any compliant instrumented application.

---

## 2. Why OpenTelemetry Matters

Instrumenting every service with a proprietary vendor specific format locks a platform into one vendor's backend and makes migration expensive.

Instrumenting with OpenTelemetry instead lets a platform switch backend vendors without reinstrumenting any service.

### What OpenTelemetry Provides

- Freedom to switch observability vendors without reinstrumenting services
- One standard format shared across traces metrics and logs
- Broad instrumentation library support across many languages
- Compatibility with a growing ecosystem of compliant tools

---

## 3. Analogy: A Standard Shipping Container

Picture a standard shipping container size used by every port worldwide where any ship any crane and any truck can handle that same standard size and no cargo ever needs repackaging just because it changed carriers.

> 💡 **Analogy**
> 
> A standard shipping container size used by every port worldwide has any ship any crane and any truck handle that same standard size. No cargo ever needs repackaging just because it changed carriers along its journey. OpenTelemetry standardizes tracing data that same interoperable way.

![A standard shipping container size used by every port worldwide where any ship any crane and any truck can handle that same standard size and no cargo ever needs repackaging just because it changed carriers](../images/spring-boot-microservices-a-to-z-opentelemetry/1788326022964-82873948.png)

---

## 4. Core Concepts

A few core ideas define exactly what OpenTelemetry provides.

### 4.1 A Standard Data Format

It specifies a standard data format for traces metrics and logs.

### 4.2 Broad Instrumentation Support

It provides instrumentation libraries for many languages and frameworks.

### 4.3 Backend Interoperability

Any compliant backend can receive data from any compliant instrumented app.

![Core opentelemetry ideas including it specifies a standard data format for traces metrics and logs it provides instrumentation libraries for many languages and frameworks and any compliant backend can receive data from any compliant instrumented app](../images/spring-boot-microservices-a-to-z-opentelemetry/1788326023541-499283697.png)

---

## 5. How It Works

Data flows from instrumentation through a standard protocol to whichever collector and backend an operator has chosen.

1. A service is instrumented using the OpenTelemetry bridge for Micrometer
2. Spans are created and formatted according to the OpenTelemetry specification
3. Data is exported over the OpenTelemetry protocol to any compliant collector
4. The collector forwards it to whichever backend an operator has configured

![Service being instrumented using the opentelemetry bridge for micrometer spans being created and formatted according to the opentelemetry specification data being exported over the opentelemetry protocol to any compliant collector and the collector forwarding it to whichever backend an operator has configured](../images/spring-boot-microservices-a-to-z-opentelemetry/1788326024206-409251214.png)

---

## 6. Architecture & Components

OpenTelemetry standardizes the format and protocol while leaving backend choice completely open.

- The OpenTelemetry specification defining data formats
- Instrumentation libraries generating standardized telemetry data
- The OpenTelemetry protocol used for exporting that data
- A collector receiving and routing data to one or more backends

| Instrumentation Approach | Tradeoff |
|---|---|
| Instrumenting every service with a proprietary vendor specific format | Locks a platform into one vendor's backend and makes migration expensive |
| Instrumenting with OpenTelemetry instead | Lets a platform switch backend vendors without reinstrumenting any service |

---

## 7. Setup & Configuration

The OpenTelemetry bridge dependency swaps in for the Brave bridge with no application code changes.

**gradle**

```gradle
dependencies {
    implementation 'io.micrometer:micrometer-tracing-bridge-otel'
    implementation 'io.opentelemetry:opentelemetry-exporter-otlp'
}
```

This exact dependency pair uses OpenTelemetry as the tracing implementation and exports data over the standard OpenTelemetry protocol.

---

## 8. Basic Implementation

Configuring the exporter endpoint points telemetry data at a collector without touching business logic.

**yaml**

```yaml
management:
  otlp:
    tracing:
      endpoint: http://otel-collector:4318/v1/traces
```

This exact configuration sends every span produced by the application to the configured OpenTelemetry collector endpoint.

---

## 9. Advanced Concepts

Choosing a proprietary format versus OpenTelemetry dramatically affects how easily a platform can change observability vendors later.

### 9.1 Proprietary Vendor Formats

Instrumenting every service with a proprietary vendor specific format locks a platform into one vendor's backend and makes migration expensive.

### 9.2 OpenTelemetry

Instrumenting with OpenTelemetry instead lets a platform switch backend vendors without reinstrumenting any service.

![Instrumenting every service with a proprietary vendor specific format locking a platform into one vendor's backend and making migration expensive compared to instrumenting with opentelemetry instead letting a platform switch backend vendors without reinstrumenting any service](../images/spring-boot-microservices-a-to-z-opentelemetry/1788326024796-882117982.png)

---

## 10. Practical / Real-World Usage

A platform switching observability vendors shows exactly how OpenTelemetry avoids expensive reinstrumentation.

- A platform with forty services uses OpenTelemetry instrumentation everywhere
- The company switches from one commercial observability vendor to another
- Not a single service's instrumentation code needed to change
- Only the collector export destination was updated

![Platform with forty services using opentelemetry instrumentation everywhere with the company switching from one commercial observability vendor to another so not a single service's instrumentation code needed to change](../images/spring-boot-microservices-a-to-z-opentelemetry/1788326025347-360708813.png)

---

## 11. Error Handling & Troubleshooting

Most OpenTelemetry issues trace back to a misconfigured exporter endpoint or a missing collector.

| Problem | Likely Cause | Fix |
|---|---|---|
| No telemetry data reaches the backend | The exporter endpoint does not point at a running collector | Verify the exporter endpoint configuration and collector availability |
| Data appears malformed at the backend | A non compliant instrumentation library was mixed in | Use only OpenTelemetry compliant instrumentation consistently |
| Switching vendors still required code changes | Some services used vendor specific instrumentation instead of the standard | Migrate those services to standard OpenTelemetry instrumentation |
| The collector drops data under high volume | Collector resources were not sized for the platform's actual traffic | Scale collector resources to match real telemetry volume |

> **Note**
> 
> OpenTelemetry only delivers vendor freedom when every service consistently uses its standard instrumentation rather than mixing in proprietary formats.

---

## 12. Testing Performance & Security

### Testing

Verify telemetry data exported through OpenTelemetry arrives correctly formatted at the configured collector.

### Performance

The collector adds one additional hop but centralizes export logic away from every individual service.

### Security

Collector endpoints should stay restricted to the internal network since they receive telemetry from every instrumented service.

---

## 13. Best Practices

- Standardize on OpenTelemetry instrumentation across every service
- Avoid mixing proprietary vendor specific instrumentation into the platform
- Size collector resources to match real telemetry volume
- Restrict collector access to the internal network only
- Test vendor migrations against a subset of services before full rollout

### Key Takeaway

1. OpenTelemetry standardizes traces metrics and logs across tools and vendors
2. It removes the lock in risk that proprietary instrumentation formats create
3. A collector receives and routes standardized telemetry to any compliant backend
4. The next two topics cover Zipkin and Jaeger two concrete backends OpenTelemetry can feed

