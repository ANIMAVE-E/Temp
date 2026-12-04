# Custom Converters

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-custom-converters

*A custom converter centralizes how one type turns into another so Spring can apply it automatically anywhere that conversion is needed.*

![A raw string parameter passed through a registered converter producing a target type bound to a method argument](../images/spring-boot-microservices-a-to-z-custom-converters/1788508532266-19309142.png)

---

## 1. What is a Custom Converter?

A Converter implementation defines exactly how one source type becomes one target type.

Once registered with Spring's ConversionService it applies automatically during data binding wherever that type pair appears.

This removes repeated manual parsing code scattered across controllers and services.

> 💡 **Definition**
> 
> A custom converter is a Spring bean implementing the Converter interface that turns one source type into one target type. Registering it with ConversionService makes Spring apply it automatically during request parameter binding form binding and other conversion points. The same converter logic runs consistently everywhere that specific type pair shows up.

---

## 2. Why Custom Converters Matter

Parsing a raw string into a domain type by hand inside every controller method invites duplication and inconsistency.

A registered converter handles that parsing once centrally and Spring applies it wherever the conversion is needed.

### What Custom Converters Enable

- Automatic conversion of request parameters into a domain specific value object
- Consistent parsing logic reused across every controller instead of duplicated by hand
- Cleaner controller methods that receive already converted typed arguments
- A single place to fix a parsing bug rather than hunting through scattered code

---

## 3. Analogy: The Currency Exchange Booth

A currency exchange booth converts one currency into another using a fixed defined rate no matter who walks up to the counter.

> 💡 **Analogy**
> 
> A currency exchange booth at an airport converts a traveler's foreign currency into local currency using a fixed defined rate applied consistently to everyone. Nobody negotiates their own personal exchange rate at the counter. A custom converter behaves the same way inside a Spring application. Once registered it applies the exact same conversion rule consistently wherever that type pair is needed.

![A currency exchange booth converting a traveler's currency using a fixed rate into local currency](../images/spring-boot-microservices-a-to-z-custom-converters/1788508533214-21838724.png)

---

## 4. Core Concepts

A converter needs both an implementation and a registration step to take effect.

### 4.1 The Converter Interface

Converter of source and target declares a single convert method containing the actual transformation logic.

### 4.2 Registering With ConversionService

Adding the converter to the FormatterRegistry or ConversionService makes Spring aware of it for automatic binding.

![A Converter interface implementation registered with ConversionService becoming available for automatic binding](../images/spring-boot-microservices-a-to-z-custom-converters/1788508533979-886696206.png)

---

## 5. How It Works

Spring consults the ConversionService whenever a raw value needs to become a specific target type.

1. A request parameter arrives as a raw string value
2. Spring's ConversionService looks up a registered converter for the target type
3. A matching converter's convert method is invoked with the raw value
4. The converted result is bound directly to the target method argument

![A raw request parameter looked up against ConversionService and converted before being bound to the method argument](../images/spring-boot-microservices-a-to-z-custom-converters/1788508534811-858788280.png)

---

## 6. Architecture & Components

Spring offers a few converter shapes for different levels of flexibility.

- Converter handling exactly one source to target type pair
- GenericConverter handling several related source and target pairs in one implementation
- ConverterFactory producing a converter for a whole family of related target types such as every Enum
- ConditionalConverter adding a matches check before a converter applies at all

| Interface | Handles |
|---|---|
| Converter | Exactly one source to target type pair |
| GenericConverter | Several related type pairs in one class |
| ConverterFactory | A whole family of related target types |
| ConditionalConverter | A converter that only applies under a condition |

---

## 7. Setup & Configuration

A converter is registered through WebMvcConfigurer so Spring MVC picks it up for parameter binding.

**java**

```java
@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Override
    public void addFormatters(FormatterRegistry registry) {
        registry.addConverter(new StringToProductStatusConverter());
    }
}
```

Once registered this converter applies automatically to any controller parameter expecting a ProductStatus.

---

## 8. Basic Implementation

A converter can parse a raw string into a domain enum with custom fallback handling.

**java**

```java
public class StringToProductStatusConverter implements Converter<String, ProductStatus> {

    @Override
    public ProductStatus convert(String source) {
        try {
            return ProductStatus.valueOf(source.toUpperCase());
        } catch (IllegalArgumentException ex) {
            throw new IllegalArgumentException("Unknown product status: " + source);
        }
    }
}
```

Any controller method now receives an already parsed ProductStatus argument instead of a raw string needing manual parsing.

---

## 9. Advanced Concepts

Some conversion needs go beyond a single fixed type pair.

### 9.1 GenericConverter For Multiple Pairs

A single GenericConverter can declare support for several distinct source and target combinations in one implementation.

### 9.2 ConverterFactory For A Type Family

A ConverterFactory produces a converter for any target type sharing a common shape such as every Enum subtype in the codebase.

![A GenericConverter handling multiple type pairs alongside a ConverterFactory handling a family of related target types](../images/spring-boot-microservices-a-to-z-custom-converters/1788508535593-405051037.png)

---

## 10. Practical / Real-World Usage

Custom converters commonly bridge raw external input into clean typed domain values.

- A query parameter converted directly into a domain specific value object
- A CSV import mapping each raw column string into its proper domain type
- A path variable converted into a strongly typed id wrapper instead of a plain string
- A request header value parsed into a domain specific enum consistently everywhere it appears

![A REST API converting query parameters CSV rows and path variables into consistently typed domain values](../images/spring-boot-microservices-a-to-z-custom-converters/1788508536276-531308318.png)

---

## 11. Error Handling & Troubleshooting

Most custom converter bugs come from a missing registration or an unclear failure message.

| Problem | Likely Cause | Fix |
|---|---|---|
| Binding fails with a generic conversion error | The converter was never registered with the ConversionService | Confirm addConverter was called inside addFormatters |
| Ambiguous conversion error at startup | Two converters both claimed the same source and target type pair | Remove or scope one of the conflicting converters clearly |
| Client receives an unclear four hundred error | An exception inside convert propagated with a generic unhelpful message | Throw a clear descriptive exception explaining exactly what input was invalid |
| Conversion works in one controller but not another | A converter was registered only on a scoped configuration rather than globally | Register shared converters at the application wide WebMvcConfigurer level |

> **Note**
> 
> A converter's exception message becomes part of what a client sees in an error response. A vague message like invalid input makes debugging much harder than one stating exactly what value was rejected and why.

---

## 12. Testing Performance & Security

### Testing

Test a converter directly against valid input invalid input and edge cases like an empty string.

### Performance

Conversion logic runs on every relevant request so keep it lightweight and avoid an expensive lookup inside a hot conversion path.

### Security

Treat converter input as untrusted since it often comes directly from a raw client supplied request parameter.

---

## 13. Best Practices

- Register a converter once centrally rather than duplicating parsing logic across controllers
- Throw a clear descriptive exception when a converter cannot parse its input
- Prefer a plain Converter unless a genuine need for GenericConverter or ConverterFactory exists
- Keep conversion logic fast since it runs on the hot path of every matching request
- Test every converter directly rather than only indirectly through a full controller test

### Key Takeaway

1. A custom converter centralizes how one type becomes another for consistent reuse
2. Registering it with ConversionService makes Spring apply it automatically during binding
3. GenericConverter and ConverterFactory extend coverage beyond a single fixed type pair
4. Clear exception messages inside a converter make client facing errors far easier to debug

