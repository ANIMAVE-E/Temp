# Configuration Validation

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-configuration-validation-m41

*Configuration validation catches a bad or missing property at startup instead of letting it surface as a confusing failure much later.*

![Properties being bound and checked against constraints leading to a fast startup failure when unsatisfied](../images/spring-boot-microservices-a-to-z-configuration-validation-m41/1788694584610-396200599.png)

---

## 1. What is Configuration Validation?

A @ConfigurationProperties class can be annotated with @Validated to apply standard bean validation constraints.

Jakarta validation annotations such as @NotBlank @Min and @Max describe what a valid value actually looks like.

If a bound value violates a constraint Spring Boot refuses to start the application at all.

This builds directly on the production configuration and externalized configuration covered elsewhere in this module since both feed values into these same validated classes.

Failing fast at startup is far preferable to discovering a bad value deep inside a running request.

> 💡 **Definition**
> 
> Configuration validation is the use of bean validation constraints on a @ConfigurationProperties class to reject invalid property values at application startup.

---

## 2. Why Configuration Validation Matters

A missing or malformed property without validation might not fail until the exact moment it is finally used deep inside a request.

Validating configuration at startup turns that delayed confusing failure into an immediate obvious one.

### What Configuration Validation Provides

- An immediate startup failure instead of a delayed runtime surprise
- A clear error message naming exactly which property is invalid
- A single declarative place describing what a valid configuration actually looks like
- Confidence that a deployed application is running with sane values

---

## 3. Analogy: An Airport Security Checkpoint

Think of configuration validation like an airport checkpoint that inspects every bag before it ever reaches the gate.

> 💡 **Analogy**
> 
> An airport does not wait until a passenger is already seated on the plane to discover a prohibited item in their bag. A checkpoint inspects every bag right at the entrance and stops anything that fails inspection immediately. Passengers with a problem get caught early with plenty of time to fix it rather than causing a delay right at departure. Configuration validation inspects every property value the exact same way right at startup before the application ever begins serving real traffic.

![A bag being scanned and checked for passing inspection leading to being stopped at the checkpoint if it fails](../images/spring-boot-microservices-a-to-z-configuration-validation-m41/1788694585194-464402802.png)

---

## 4. Core Concepts

A short list of annotations covers the majority of real world validation needs.

### 4.1 @Validated On A Properties Class

This tells Spring Boot to actually run bean validation against the bound values of the annotated properties type.

### 4.2 Field Level Constraints

Annotations such as @NotBlank @Min @Max and @Pattern describe the exact valid shape of a single field.

### 4.3 @ConfigurationPropertiesScan

This enables component scanning for @ConfigurationProperties classes that are not otherwise registered as beans.

### 4.4 Nested Validation

A nested object inside a properties class needs @Valid on its field for its own constraints to actually run.

---

## 5. How It Works

Validation runs automatically as part of the standard property binding process.

1. Spring Boot locates every property matching the configured prefix for a properties class
2. It binds those values onto the fields of the target class
3. Because the class is annotated @Validated bean validation runs against the bound instance
4. If any constraint fails Spring Boot throws a clear binding exception during startup
5. If every constraint passes the properties bean becomes available for injection normally

---

## 6. Architecture & Components

Configuration validation sits directly on top of the standard property binding mechanism.

- A @ConfigurationProperties class defining the shape of a configuration group
- Jakarta validation annotations describing constraints on individual fields
- The @Validated annotation activating enforcement of those constraints
- Spring Boot's binder which throws a startup failure on any violation

| Constraint | Purpose | Example Field |
|---|---|---|
| @NotBlank | Rejects a null or empty string | A required service name |
| @Min and @Max | Bounds a numeric value within a valid range | A page size or a thread pool count |
| @Pattern | Requires a value to match a specific format | An environment name matching a fixed set |

---

## 7. Setup & Configuration

A validated properties class needs no special property file syntax beyond normal values.

**yaml**

```yaml
orders:
  page-size: 25
  audit-enabled: true
  environment: production
```

---

## 8. Basic Implementation

Adding constraints directly to a properties record enforces valid configuration automatically.

**java**

```java
@ConfigurationProperties(prefix = "orders")
@Validated
public record OrdersProperties(
    @Min(1) @Max(200) int pageSize,
    boolean auditEnabled,
    @NotBlank String environment
) {
}
```

If pageSize is set to zero or environment is left blank the application refuses to start with a clear descriptive error.

---

## 9. Advanced Concepts

Two refinements matter once validation needs to cover more complex configuration shapes.

### 9.1 Custom Constraints

A custom validation annotation can express a rule that a standard jakarta validation constraint cannot capture on its own.

### 9.2 Cross Field Validation

A class level constraint can validate a relationship between two fields such as one value needing to stay smaller than another.

---

## 10. Practical / Real-World Usage

A team catches a deployment mistake immediately thanks to configuration validation.

- A deployment script accidentally sets pageSize to a negative number
- The application attempts to start in the target environment
- Startup fails immediately with a clear message naming pageSize as the invalid field
- The deployment is rolled back automatically before any real traffic is ever affected

---

## 11. Error Handling & Troubleshooting

Validation failures are usually straightforward once the underlying binding exception is actually read carefully.

| Problem | Likely Cause | Fix |
|---|---|---|
| The application fails to start with a binding exception | A configured property genuinely violates a declared constraint | Correct the offending property value in the environment |
| Validation never seems to run at all | The properties class is missing @Validated | Add @Validated to the @ConfigurationProperties class |
| A nested object's constraints are ignored | The nested field is missing @Valid | Add @Valid to the nested field to cascade validation into it |

> **Note**
> 
> Read the full binding exception message carefully. It names the exact property and constraint that failed which usually points directly to the fix.

---

## 12. Testing Performance & Security

### Testing

Load the application context in a test with a deliberately invalid property value and assert that startup fails as expected.

### Performance

Validation runs once at startup so it adds no measurable overhead to normal request handling afterward.

### Security

Use constraints to reject obviously unsafe values such as an empty encryption key rather than allowing a silently insecure fallback.

---

## 13. Best Practices

- Add @Validated to every @ConfigurationProperties class that has meaningful constraints
- Use specific jakarta validation annotations rather than manual checks scattered in code
- Cascade validation into nested configuration objects with @Valid
- Treat a startup validation failure as a safety feature rather than an annoyance
- Write a custom constraint whenever a standard annotation cannot express the real rule

### Key Takeaway

1. Configuration validation catches invalid property values at startup rather than later
2. @Validated combined with jakarta validation annotations enforces this automatically
3. A clear binding exception names exactly which property failed and why
4. Failing fast at startup protects a deployment before it can ever serve bad traffic

