# Structured Logging

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-structured-logging

*Structured logging replaces free text log lines with labeled machine parseable fields making logs searchable and aggregatable at scale.*

![A free text log line becoming a structured JSON log entry with machine parseable fields](../images/spring-boot-microservices-a-to-z-structured-logging/1788104192159-81312226.png)

---

## 1. What is Structured Logging?

Structured logging formats each log entry as a set of labeled fields typically encoded as JSON rather than a single free text sentence.

Each field such as the timestamp level message and any contextual data becomes independently searchable.

This contrasts with the plain text output produced by default in the Logback setup earlier in this module.

Structured logging becomes essential once logs are aggregated across many service instances as covered in the centralized logging topic later in this module.

> 💡 **Definition**
> 
> Structured logging is the practice of formatting log entries as labeled machine parseable fields typically JSON rather than free text sentences.

---

## 2. Why Structured Logging Matters

Free text logs are easy for a human to read one at a time but hard for a machine to search reliably across millions of entries.

Structured logging trades a little human readability for enormous gains in searchability and aggregation.

### What Structured Logging Provides

- Reliable field level search across huge volumes of log entries
- Consistent field names across every service in the platform
- Easy aggregation and dashboarding by any field
- A natural fit for the log aggregation tools covered later in this module

---

## 3. Analogy: A Hospital Intake Form

Think of structured logging like a hospital intake form with labeled fields for name age and symptoms rather than a handwritten free text note where any single detail is hard to find later.

> 💡 **Analogy**
> 
> A handwritten note might say the patient arrived with a fever and a cough. A labeled intake form has a dedicated symptoms field that any nurse can search instantly. Structured logging plays that exact same role turning free text into instantly searchable labeled fields.

![A hospital intake desk comparing a handwritten free text note to a labeled intake form with instantly searchable fields](../images/spring-boot-microservices-a-to-z-structured-logging/1788104192736-679621815.png)

---

## 4. Core Concepts

A handful of fields appear in nearly every structured log entry.

### 4.1 Timestamp Field

A precise machine parseable timestamp anchors every entry in time.

### 4.2 Level Field

The severity level across the earlier topics in this module becomes its own dedicated field.

### 4.3 Message And Context Fields

The human readable message sits alongside dedicated context fields such as an order identifier or a customer identifier.

![Common structured fields including timestamp level message and context fields like order id](../images/spring-boot-microservices-a-to-z-structured-logging/1788104193301-657418498.png)

---

## 5. How It Works

A structured logging encoder sits between the application code and the final output stream.

1. An application log statement executes exactly as covered in earlier topics
2. A JSON encoder formats the entry into labeled fields
3. A single JSON line is written to the configured output
4. A downstream log aggregator parses the fields directly without guessing

![An application log statement formatted by a JSON encoder into a single JSON line parsed directly by a log aggregator](../images/spring-boot-microservices-a-to-z-structured-logging/1788104193886-792511560.png)

---

## 6. Architecture & Components

Structured logging builds directly on the Logback foundation earlier in this module.

- Logback encoders swapped for a JSON encoder implementation
- The Logstash encoder library commonly used to produce JSON output from Logback
- MDC already referenced briefly and covered fully in the next topic supplying context fields
- Downstream log aggregators that consume the resulting JSON stream

| Format | Human Readability | Machine Searchability |
|---|---|---|
| Plain text | High | Low |
| Structured JSON | Moderate | High |

---

## 7. Setup & Configuration

A JSON encoder replaces the pattern based encoder in the Logback topic.

**xml**

```xml
<appender name="JSON" class="ch.qos.logback.core.ConsoleAppender"> <encoder class="net.logstash.logback.encoder.LogstashEncoder" />
</appender>
```

This encoder emits each log entry as a single JSON line ready for a downstream aggregator to parse.

---

## 8. Basic Implementation

Adding structured context fields to a log statement uses key value arguments rather than string concatenation.

**java**

```java
log.info("Order placed", kv("orderId", orderId), kv("customerId", customerId));
```

The key value pairs become independent fields in the resulting JSON entry rather than being embedded in the message text.

---

## 9. Advanced Concepts

Nested context and field naming consistency both matter as structured logging scales across many services.

### 9.1 Nested Context Flattening

A nested context object in the payload is commonly flattened into dotted field keys so it remains queryable at any depth.

### 9.2 Consistent Field Naming

Using the exact same field name for the same concept across every service keeps cross service search reliable.

![A nested context object flattened into dotted field keys that remain queryable at any depth](../images/spring-boot-microservices-a-to-z-structured-logging/1788104194453-164511476.png)

---

## 10. Practical / Real-World Usage

An order service emitting structured logs shows the searchability payoff directly.

- The order service emits structured JSON logs with a dedicated orderId field
- An engineer searches the aggregator directly by that orderId field
- Matching entries return instantly across every service instance
- No free text pattern matching or guessing is required

![An order service emitting structured logs searched instantly by orderId field in a log aggregator](../images/spring-boot-microservices-a-to-z-structured-logging/1788104195025-688942470.png)

---

## 11. Error Handling & Troubleshooting

Most structured logging problems come from inconsistent fields or malformed JSON output.

| Problem | Likely Cause | Fix |
|---|---|---|
| A field cannot be found in the aggregator | The field name differs slightly across services | Standardize field names across the platform as covered earlier |
| Log entries fail to parse as JSON | A raw newline or unescaped character broke a line | Verify the JSON encoder configuration is applied consistently |
| Context data is missing from an entry | The key value arguments were not passed to the log call | Pass context as key value arguments as shown earlier |
| Search results miss entries at a nested field | The nested object was not flattened correctly | Flatten nested context into dotted keys as covered earlier |

> **Note**
> 
> Keep field names consistent across every service before rolling out structured logging platform wide. Inconsistent names quietly defeat the entire purpose.

---

## 12. Testing Performance & Security

### Testing

Verify that emitted log lines are valid JSON and that expected fields are present with the correct names.

### Performance

JSON encoding adds a small overhead compared to plain text but this is negligible next to the searchability gained at scale.

### Security

Structured fields make it easier to accidentally expose sensitive data in a clearly labeled field which the dedicated sensitive data topic later in this module addresses directly.

---

## 13. Best Practices

- Use a JSON encoder once logs are aggregated across multiple services
- Keep field names consistent across every service in the platform
- Prefer key value context arguments over string concatenation
- Flatten nested context so every field remains queryable
- Review structured fields for accidentally exposed sensitive data

### Key Takeaway

1. Structured logging formats entries as labeled machine parseable fields
2. It trades a little human readability for reliable searchability at scale
3. Consistent field names across services keep cross service search reliable
4. It forms the natural foundation for the centralized logging covered later

