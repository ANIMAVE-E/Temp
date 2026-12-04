# Custom HTTP Message Converters

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-custom-http-message-converters

*A custom HTTP message converter teaches Spring MVC how to turn a request body into an object or an object into a response body for a content type Jackson does not already understand.*

---

## 1. What are Custom HTTP Message Converters?

Every time a controller returns an object something has to turn that object into bytes on the wire.

Spring MVC delegates that job to a chain of HttpMessageConverter implementations.

By default this chain already handles JSON through Jackson. It also handles plain text and a few other common formats out of the box.

A custom converter adds support for a content type the default chain does not cover. Think CSV a binary protocol or a legacy XML format.

> 💡 **Definition**
> 
> A custom HttpMessageConverter is a class that plugs into Spring MVC's read and write pipeline. It converts request and response bodies for a content type the built in converters do not already support.

---

## 2. Why Custom Converters Matter

Most APIs never need one because JSON covers almost every situation.

Some integrations genuinely require a different wire format though. Without a converter that requirement turns into manual parsing scattered across every controller method.

### What a Custom Converter Provides

- One centralized place that knows how to read and write a specific content type
- Controllers that stay unaware of the wire format and just work with plain Java objects
- Automatic content negotiation based on the Accept and Content-Type headers
- A clean way to support legacy clients without polluting business logic

---

## 3. Analogy: A Universal Translator at a Conference

Think of a custom message converter like adding a new translator to a conference that already has translators for English and French.

> 💡 **Analogy**
> 
> A conference keeps a booth of translators. Each one is fluent in a specific language. A speaker never worries about which language the audience speaks. They just talk and the right translator converts it. If a delegate only speaks a rare language the conference simply hires one more translator fluent in it. Nobody asks every speaker to learn that language instead. Spring MVC's message converter chain works the exact same way. Controllers just hand back plain objects. Whichever converter understands the requested content type does the translation.

---

## 4. Core Concepts

A small set of pieces make up this whole conversion pipeline.

### 4.1 HttpMessageConverter Interface

This interface defines canRead canWrite read and write methods. Every converter custom or built in must implement all four.

### 4.2 AbstractHttpMessageConverter

This base class handles the boilerplate around media type matching. A custom converter usually only needs to implement readInternal and writeInternal on top of it.

### 4.3 Supported Media Types

Every converter declares the MediaType values it supports. Spring uses that declaration together with the Accept header to pick the right converter for a given request.

### 4.4 Converter Ordering

Converters get tried in order. A custom converter registered too late can end up skipped in favor of a built in one that also claims to support the same type.

---

## 5. How It Works

The conversion pipeline runs on both the way in and the way out of a controller method.

1. A request arrives carrying a Content-Type header that describes the body format
2. Spring MVC walks the registered converters looking for one whose canRead returns true for that media type and the target parameter type
3. The matching converter's read method turns the raw bytes into a Java object handed to the controller
4. The controller returns a plain Java object with no knowledge of the wire format
5. Spring MVC checks the request's Accept header and walks the converters again looking for one whose canWrite matches
6. The matching converter's write method serializes the object into the response body

---

## 6. Architecture & Components

A custom converter sits inside the same chain as the built in ones. It does not replace the whole mechanism.

- The DispatcherServlet which delegates body conversion to the configured converter chain
- The full list of HttpMessageConverter beans built in and custom alike
- A WebMvcConfigurer that registers the custom converter into that list
- The controller methods that stay completely unaware of any of this

| Aspect | Built-in Jackson Converter | Custom Converter |
|---|---|---|
| Content type | application/json | Whatever you declare such as text/csv |
| Registration | Autoconfigured by Spring Boot | Registered manually through WebMvcConfigurer |
| Typical use | Nearly every modern REST API | Legacy formats or non JSON integrations |

---

## 7. Setup & Configuration

Registering a custom converter means implementing WebMvcConfigurer and overriding extendMessageConverters.

**java**

```java
@Configuration
public class WebConfig implements WebMvcConfigurer {
    @Override
    public void extendMessageConverters(List<HttpMessageConverter<?>> converters) {
        converters.add(0, new CsvOrderMessageConverter());
    }
}
```

Adding the converter at index 0 gives it first chance to claim a request before the built in converters ever get tried.

---

## 8. Basic Implementation

A converter for a simple CSV order format only needs two methods on top of AbstractHttpMessageConverter.

**java**

```java
public class CsvOrderMessageConverter extends AbstractHttpMessageConverter<Order> {

    public CsvOrderMessageConverter() {
        super(new MediaType("text", "csv"));
    }

    @Override
    protected boolean supports(Class<?> clazz) {
        return Order.class.isAssignableFrom(clazz);
    }

    @Override
    protected Order readInternal(Class<? extends Order> clazz, HttpInputMessage inputMessage) throws IOException {
        String line = new String(inputMessage.getBody().readAllBytes(), StandardCharsets.UTF_8);
        String[] fields = line.trim().split(",");
        return new Order(fields[0], Long.parseLong(fields[1]), new BigDecimal(fields[2]));
    }

    @Override
    protected void writeInternal(Order order, HttpOutputMessage outputMessage) throws IOException {
        String line = order.id() + "," + order.customerId() + "," + order.amount();
        outputMessage.getBody().write(line.getBytes(StandardCharsets.UTF_8));
    }
}
```

A client that sends Content-Type text/csv now gets parsed straight into an Order object. A client that sends Accept text/csv gets back a CSV line instead of JSON.

---

## 9. Advanced Concepts

Two things start to matter once a custom converter moves beyond a toy example.

### 9.1 Streaming Large Payloads

Reading the entire body into memory works fine for small CSV lines. It falls apart for large exports though. A production converter should stream through the input and output streams directly instead of buffering everything up front.

### 9.2 Coexisting With Jackson

A custom converter should declare the narrowest media type that accurately describes its format. A broad declaration risks accidentally intercepting requests meant for the default Jackson converter.

---

## 10. Practical / Real-World Usage

A common real case is a partner integration that still exchanges data in a fixed width or CSV format instead of JSON.

- A partner system uploads a batch of orders as a CSV file to an endpoint
- The controller method simply declares an Order parameter with no special parsing code
- The custom converter recognizes the text/csv content type and produces the Order object automatically
- The same endpoint still accepts application/json from every other client through the default converter

---

## 11. Error Handling & Troubleshooting

Most problems with custom converters trace back to registration order or an overly broad media type declaration.

| Problem | Likely Cause | Fix |
|---|---|---|
| HttpMediaTypeNotSupportedException on a request that should work | The converter was never registered or its declared media type does not match the request's Content-Type exactly | Confirm the converter is added in extendMessageConverters and its MediaType matches what the client sends |
| The wrong converter handles a request | Converter ordering places a broader converter ahead of the custom one | Insert the custom converter at an earlier index in the list |
| Large uploads run out of memory | readInternal buffers the entire body before parsing | Stream the input instead of reading it fully into a byte array |
| Response comes back as JSON instead of the custom format | The client did not send a matching Accept header | Confirm the Accept header exactly matches the converter's declared media type |

> **Note**
> 
> Keep a custom converter's supported media type as narrow as possible. A converter that claims */* can silently swallow requests meant for Jackson and produce confusing failures far from the actual cause.

---

## 12. Testing Performance & Security

### Testing

Use MockMvc with an explicit Content-Type and Accept header. Confirm the custom converter actually gets invoked for both reading and writing.

### Performance

Stream large bodies rather than buffering them. A converter sits directly in the request and response path for every matching call.

### Security

Validate parsed fields inside readInternal just as carefully as you would validate a JSON request body. A custom parser carries no built in schema validation of its own.

---

## 13. Best Practices

- Extend AbstractHttpMessageConverter instead of implementing the interface directly
- Declare the narrowest media type that accurately describes the format
- Stream large payloads instead of buffering them fully in memory
- Register custom converters early in the list so they get first chance at a matching request
- Validate parsed data the same way you would validate any other request body

### Key Takeaway

1. A custom HttpMessageConverter adds support for a content type the default Jackson converter does not cover
2. It plugs into the same read and write pipeline every built in converter uses
3. Controllers stay completely unaware of the wire format either way
4. Careful media type scoping and registration order keep a custom converter from interfering with the rest of the API

