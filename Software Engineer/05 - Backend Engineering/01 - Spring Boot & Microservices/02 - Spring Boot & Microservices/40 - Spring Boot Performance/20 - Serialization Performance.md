# Serialization Performance

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-serialization-performance

*Serialization performance is how efficiently an application converts Java objects into JSON and back again.*

![A Java object being converted by the Jackson ObjectMapper into JSON bytes before the response is sent](../images/spring-boot-microservices-a-to-z-serialization-performance/1788694688061-320066202.png)

---

## 1. What is Serialization Performance?

Serialization performance measures how quickly an application can convert objects to JSON and parse JSON back into objects.

Spring Boot uses Jackson as its default JSON library through the shared ObjectMapper bean.

The previous topic in this module covered response shaping in general terms.

Serialization sits directly underneath every JSON response and every JSON request body an application handles.

Even a well shaped DTO can serialize slowly if the underlying ObjectMapper configuration is not efficient.

> 💡 **Definition**
> 
> Serialization performance is how efficiently Jackson converts Java objects into JSON output and parses JSON input back into Java objects.

---

## 2. Why Serialization Performance Matters

Every single JSON request and response passes through the serialization layer at least once.

A slow ObjectMapper configuration adds a small but constant cost that scales with every single request an application handles.

### What Serialization Tuning Provides

- Lower CPU cost per request for JSON heavy endpoints
- Smaller JSON output when unnecessary fields are excluded
- Faster overall response construction under high request volume
- Fewer surprises from unexpected null fields or verbose default output

---

## 3. Analogy: Packing A Suitcase Efficiently

A carefully packed suitcase fits everything needed while a carelessly stuffed one wastes space and takes longer to close.

> 💡 **Analogy**
> 
> A traveler who folds clothes carefully and skips items they will not actually need packs a suitcase quickly and neatly. A traveler who stuffs everything in without a plan wastes space and struggles just to get the suitcase closed. Serialization behaves the exact same way with a Java object. A carefully configured ObjectMapper skips unnecessary null fields and represents data efficiently. A default unconfigured mapper can produce a bulkier slower result for the exact same underlying data.

![Items being packed either carefully so the suitcase closes easily or carelessly leaving the suitcase overstuffed](../images/spring-boot-microservices-a-to-z-serialization-performance/1788694688660-940964919.png)

---

## 4. Core Concepts

A handful of concrete Jackson features account for most real serialization tuning.

### 4.1 ObjectMapper Reuse

Creating a new ObjectMapper per request is wasteful. Spring Boot autoconfigures and reuses one single shared instance automatically.

### 4.2 @JsonInclude

Setting this to NON_NULL or NON_EMPTY on a class skips writing fields with no meaningful value which shrinks output size.

### 4.3 Streaming API

Jackson's streaming JsonGenerator and JsonParser avoid building a full in memory tree for very large payloads.

### 4.4 Avoiding Reflection Where Possible

Jackson relies heavily on reflection out of the box. Generating serializers at build time or using Jackson's Afterburner module can reduce that overhead for hot paths.

---

## 5. How It Works

A typical JSON response passes through the same serialization pipeline on every request.

1. A controller method returns a Java object from a request handler
2. Spring's HTTP message converter delegates to the shared Jackson ObjectMapper
3. Jackson inspects the object's fields either through reflection or a generated serializer
4. Configured rules such as @JsonInclude decide which fields actually get written
5. Jackson writes the resulting JSON directly into the outgoing response stream
6. The client receives and parses that JSON using its own equivalent deserialization logic

---

## 6. Architecture & Components

A few Jackson pieces work together every time an object gets converted to or from JSON.

- The shared ObjectMapper bean Spring Boot autoconfigures
- HttpMessageConverter implementations bridging Spring MVC and Jackson
- Annotations like @JsonInclude and @JsonIgnore controlling field level behavior
- Optional modules such as Afterburner for reduced reflection overhead

| Default Configuration | Tuned Configuration |
|---|---|
| Null fields always included | Null fields excluded with NON_NULL |
| Reflection based field access | Optionally reduced with Afterburner |
| No explicit size consideration | DTOs shaped deliberately for smaller output |

---

## 7. Setup & Configuration

Jackson behavior can be tuned globally through Spring Boot properties without touching individual classes.

**yaml**

```yaml
spring:
  jackson:
    default-property-inclusion: non_null
    serialization:
      write-dates-as-timestamps: false
```

default-property-inclusion applies the NON_NULL behavior across the entire application instead of annotating every single class individually.

---

## 8. Basic Implementation

A customized ObjectMapper bean gives full control when global properties are not flexible enough.

**java**

```java
@Configuration
public class JacksonConfig {

    @Bean
    public ObjectMapper objectMapper() {
        return JsonMapper.builder()
                .addModule(new JavaTimeModule())
                .serializationInclusion(JsonInclude.Include.NON_NULL)
                .build();
    }
}
```

Registering this bean replaces Spring Boot's autoconfigured mapper with one built exactly the way the application needs.

---

## 9. Advanced Concepts

Two refinements matter once basic Jackson configuration is already handled.

### 9.1 Custom Serializers For Hot Paths

A hand written serializer for a very frequently serialized class can outperform Jackson's default reflection based approach significantly.

### 9.2 Avoiding Unnecessary Deep Object Graphs

Serializing a deeply nested entity graph is far slower than serializing a flat purpose built DTO covered in the previous topic.

---

## 10. Practical / Real-World Usage

Picture a high traffic endpoint returning a large list of objects where CPU profiling shows serialization as a real hot spot.

- The team confirms through profiling that Jackson serialization accounts for a meaningful share of request time
- default-property-inclusion is set to non_null across the application to shrink output
- The endpoint switches to a flat DTO instead of serializing a deeply nested entity graph
- CPU time spent on serialization drops noticeably under the same load

---

## 11. Error Handling & Troubleshooting

Serialization problems tend to show up as either unexpected output shape or a surprising performance cost.

| Problem | Likely Cause | Fix |
|---|---|---|
| Response includes many unwanted null fields | Default inclusion was never configured | Set default-property-inclusion to non_null globally |
| Serialization shows up as a hot spot in profiling | A deeply nested entity graph is being serialized directly | Switch to a flat purpose built DTO |
| Date fields serialize as raw numeric timestamps | write-dates-as-timestamps was left at its default value | Disable it and register the JavaTimeModule explicitly |

> **Note**
> 
> Profiling data should always confirm serialization is a real bottleneck before spending time hand optimizing it.

---

## 12. Testing Performance & Security

### Testing

Test serialized JSON output directly to confirm field inclusion rules behave exactly as configured.

### Performance

Serialization tuning matters most for high throughput endpoints where the same conversion cost repeats on every single request.

### Security

Use @JsonIgnore or a dedicated DTO to guarantee sensitive fields never accidentally reach a serialized response.

---

## 13. Best Practices

- Reuse a single shared ObjectMapper instead of creating new ones per request
- Set default-property-inclusion to non_null across the application
- Serialize flat DTOs rather than deeply nested entity graphs
- Profile before optimizing serialization by hand
- Explicitly exclude sensitive fields rather than relying on accidental omission

### Key Takeaway

1. Serialization performance covers how efficiently Jackson converts objects to and from JSON
2. A shared well configured ObjectMapper avoids repeated per request overhead
3. Flat DTOs consistently serialize faster than deeply nested entity graphs
4. This work directly extends the response shaping ideas from the previous topic

