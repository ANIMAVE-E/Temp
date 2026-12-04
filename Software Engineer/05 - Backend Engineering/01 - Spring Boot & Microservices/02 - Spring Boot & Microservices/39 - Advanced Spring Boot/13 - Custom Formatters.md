# Custom Formatters

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-custom-formatters

*A custom formatter converts an object to locale aware display text and parses that same text back into the object in both directions.*

![An object printed into locale aware text and that text parsed back into the object again](../images/spring-boot-microservices-a-to-z-custom-formatters/1788508636365-770857582.png)

---

## 1. What is a Custom Formatter?

A Formatter implementation supports two directions unlike a plain Converter which only goes one way.

Print turns an object into its display text and parse turns submitted text back into that object.

Both methods receive the current locale letting the same formatter adapt its output per region.

> 💡 **Definition**
> 
> A custom formatter is a Spring bean implementing the Formatter interface combining a print method and a parse method for one type. Print renders an object as locale aware display text and parse converts submitted text back into that object. Registering it makes Spring apply consistent locale sensitive formatting anywhere that type appears in a form or view.

---

## 2. Why Custom Formatters Matter

A date or currency value looks different depending on region and a plain one way converter cannot handle both display and input consistently.

A formatter handles both directions together so display and parsing always stay in sync for the same locale rules.

### What Custom Formatters Enable

- Consistent locale aware display text generated from a domain object automatically
- Submitted form text parsed back into the correct domain object respecting the same locale
- One shared implementation instead of separate display and parsing logic drifting apart
- Field level formatting control through an annotation driven formatter factory

---

## 3. Analogy: The Bilingual Translator

A bilingual translator at a conference converts speech in both directions consistently no matter which speaker is talking.

> 💡 **Analogy**
> 
> A bilingual translator at an international conference converts a speaker's words into the audience's language and just as easily converts a question from the audience back into the speaker's language. The same translator handles both directions consistently accounting for regional dialect along the way. A custom formatter plays that same role for an application. Print and parse move in opposite directions but stay perfectly consistent with each other.

![A bilingual translator converting speech in both directions between two speakers of different languages](../images/spring-boot-microservices-a-to-z-custom-formatters/1788508637390-343649299.png)

---

## 4. Core Concepts

Every formatter combines two methods with a shared awareness of locale.

### 4.1 Print And Parse Methods

Print converts an object into display text while parse converts submitted text back into that same object type.

### 4.2 Locale Awareness

Both methods receive a Locale parameter letting the formatter adjust date or number formatting per region automatically.

![A Formatter interface exposing print and parse methods both aware of the current locale](../images/spring-boot-microservices-a-to-z-custom-formatters/1788508638253-720398565.png)

---

## 5. How It Works

The two directions activate at different points depending on whether a form is being submitted or rendered.

1. A form submission arrives carrying raw text for a formatted field
2. Parse is called with the current locale converting that text into the target object
3. A view rendering that same field later calls print with the current locale
4. The resulting locale aware text is what the user sees on screen

![Parse converting submitted text into an object on form submission and print converting that object back into displayed text](../images/spring-boot-microservices-a-to-z-custom-formatters/1788508639257-835588482.png)

---

## 6. Architecture & Components

A formatter differs from a plain converter specifically in its bidirectional and locale aware design.

- Formatter extending both Printer and Parser for the same target type
- Registration through FormatterRegistry rather than a plain converter registry method
- AnnotationFormatterFactory binding a formatter to a specific custom annotation
- Consistent locale handling shared between both the print and parse directions

| Aspect | Converter | Formatter |
|---|---|---|
| Direction | One way only | Both directions |
| Locale aware | No | Yes |
| Typical use | Request parameter binding | Form field display and input |
| Registration | addConverter | addFormatter |

---

## 7. Setup & Configuration

A formatter is registered the same way a converter is through WebMvcConfigurer.

**java**

```java
@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Override
    public void addFormatters(FormatterRegistry registry) {
        registry.addFormatter(new MoneyFormatter());
    }
}
```

Once registered this formatter handles both display and parsing for any field bound to the Money type.

---

## 8. Basic Implementation

A Money formatter can render and parse an amount using locale specific currency formatting.

**java**

```java
public class MoneyFormatter implements Formatter<Money> {

    @Override
    public String print(Money money, Locale locale) {
        return NumberFormat.getCurrencyInstance(locale).format(money.getAmount());
    }

    @Override
    public Money parse(String text, Locale locale) throws ParseException {
        Number amount = NumberFormat.getCurrencyInstance(locale).parse(text);
        return new Money(amount.doubleValue());
    }
}
```

The same formatter renders an amount correctly for a user's region and parses their submitted text back accurately.

---

## 9. Advanced Concepts

Formatters can be tied to a specific field through an annotation rather than applying globally to a type.

### 9.1 Annotation Driven Formatting

AnnotationFormatterFactory binds a formatter to a custom annotation letting only specifically annotated fields receive that formatting behavior.

### 9.2 Combining With Bean Validation

A formatted field can still carry validation constraints so parsing and validation both run together during binding.

![A custom format annotation processed through an AnnotationFormatterFactory applying field level format control](../images/spring-boot-microservices-a-to-z-custom-formatters/1788508640013-665546391.png)

---

## 10. Practical / Real-World Usage

Formatters commonly handle any field where region specific display and parsing both matter.

- Currency amounts displayed and parsed correctly per user locale
- Dates rendered and accepted in the exact format a given region expects
- Phone numbers formatted consistently for display while still parsing raw digits reliably
- Measurement units displayed in a user's preferred system while stored consistently internally

![A web form handling currency display region specific date formatting and phone number formatting all through locale aware binding](../images/spring-boot-microservices-a-to-z-custom-formatters/1788508640840-218034420.png)

---

## 11. Error Handling & Troubleshooting

Most custom formatter issues come from a locale mismatch or an unclear parsing failure.

| Problem | Likely Cause | Fix |
|---|---|---|
| A value displays correctly but fails to parse back | Print and parse used inconsistent formatting rules for the same locale | Ensure both methods share the exact same formatting logic and locale handling |
| Parse throws an unclear exception on invalid input | The raw submitted text was not included in the thrown error | Include the original input text in the exception message for easier debugging |
| Formatting looks wrong for a specific region | The locale was not passed through correctly during binding | Confirm the request's locale resolver is configured and forwarding the correct locale |
| A formatter seems to have no effect on a field | It was registered for the wrong target type or never registered at all | Confirm addFormatter was called and the type matches the bound field exactly |

> **Note**
> 
> Print and parse must stay logically consistent with each other. A formatter whose print output cannot be parsed back by its own parse method creates a confusing broken round trip for users editing that field.

---

## 12. Testing Performance & Security

### Testing

Test a formatter's full round trip printing a value and parsing it back under several different locales.

### Performance

Formatter logic runs on every relevant field render and submission so keep locale lookups and parsing lightweight.

### Security

Treat parsed input as untrusted and validate the resulting object just as carefully as any other user supplied data.

---

## 13. Best Practices

- Keep print and parse logically consistent so a printed value always parses back correctly
- Always respect the passed locale rather than hardcoding a single region's format
- Include the original input text in any parse failure message for easier debugging
- Use AnnotationFormatterFactory when only specific fields need special formatting
- Test the full print then parse round trip under multiple locales

### Key Takeaway

1. A custom formatter combines print and parse for full bidirectional locale aware conversion
2. It differs from a plain converter by handling both display and input consistently
3. AnnotationFormatterFactory enables field level formatting control through a custom annotation
4. Consistent print and parse logic keeps a formatted field's round trip reliable for users

