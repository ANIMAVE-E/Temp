# Custom Validation

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-custom-validation

*Custom validation extends Bean Validation with an application specific rule that no built in constraint like NotNull or Size can express.*

![An annotated field checked by a custom validator either passing validation or reporting a violation](../images/spring-boot-microservices-a-to-z-custom-validation/1788508338872-622772237.png)

---

## 1. What is Custom Validation?

Bean Validation ships common constraints such as NotNull Size and Email covering typical field level checks.

Custom validation adds a new constraint annotation paired with a validator class implementing the actual rule.

It plugs into the exact same validation pipeline every built in constraint already runs through.

> 💡 **Definition**
> 
> Custom validation is a domain specific constraint built from a new annotation and a ConstraintValidator implementation. The annotation marks a field or class while the validator's isValid method contains the actual check logic. Once registered it behaves identically to any built in constraint like NotNull participating in the same validation trigger and violation reporting.

---

## 2. Why Custom Validation Matters

Many business rules go beyond a generic check such as confirming a field is present or under a certain length.

Custom validation expresses a domain specific rule declaratively right alongside the built in constraints on the same class.

### What Custom Validation Enables

- Domain specific format checks such as a valid coupon code pattern
- Cross field rules such as confirming a start date falls before an end date
- Database backed checks such as confirming a value is truly unique
- Reusable validation logic applied consistently across every DTO that needs it

---

## 3. Analogy: The Custom Stamp Of Approval

A standard inspector checks generic things like weight and size while a specialty inspector applies a custom stamp for a domain specific certification.

> 💡 **Analogy**
> 
> A quality control line has a standard inspector stamping products that pass a generic weight and size check. A specialty inspector applies an entirely different custom stamp certifying something domain specific like organic certification that the standard check never covers. Custom validation works the same way. Built in constraints cover generic rules while a custom validator applies the exact domain specific check a particular business needs.

![A standard inspector stamping generic checks while a specialty inspector applies a custom stamp both leading to product approval](../images/spring-boot-microservices-a-to-z-custom-validation/1788508339844-640131193.png)

---

## 4. Core Concepts

Every custom constraint pairs a declarative annotation with the class containing its real logic.

### 4.1 Custom Constraint Annotation

A new annotation declares the constraint's name default message and which validator class implements it.

### 4.2 ConstraintValidator Implementation

A class implementing ConstraintValidator contains the isValid method holding the actual rule logic.

![A business rule expressed as a custom constraint annotation paired with its ConstraintValidator implementation wired together automatically](../images/spring-boot-microservices-a-to-z-custom-validation/1788508340544-975798103.png)

---

## 5. How It Works

Custom validators run through the exact same trigger and reporting mechanism as every built in constraint.

1. A request carrying a Valid annotated body triggers validation on that object
2. Bean Validation finds the registered validator for each constraint annotation present
3. The validator's isValid method runs against the actual field or object value
4. Every failing constraint becomes a violation that gets collected and reported together

![A validated request triggering a registered validator whose isValid result determines whether the request proceeds or is rejected](../images/spring-boot-microservices-a-to-z-custom-validation/1788508341224-963577828.png)

---

## 6. Architecture & Components

A well designed custom constraint separates its declaration cleanly from its validation logic.

- The annotation itself carrying a default message and a reference to its validator class
- The ConstraintValidator class implementing the actual isValid check logic
- A message key resolved from a properties file allowing a translated error message
- Support for both field level and class level constraint targets

| Component | Responsibility |
|---|---|
| Annotation | Declares the constraint and its default message |
| ConstraintValidator | Implements the actual validation logic |
| message.properties | Supplies a translated or customized error message |
| Target ElementType | Determines whether it applies to a field or a whole class |

---

## 7. Setup & Configuration

A custom constraint annotation references its validator class through the Constraint meta annotation.

**java**

```java
@Target(ElementType.FIELD)
@Retention(RetentionPolicy.RUNTIME)
@Constraint(validatedBy = CouponCodeValidator.class)
public @interface ValidCouponCode {
    String message() default "Invalid coupon code format";
    Class<?>[] groups() default {};
    Class<? extends Payload>[] payload() default {};
}
```

This annotation can now be placed on any field the exact same way as a built in constraint like Size.

---

## 8. Basic Implementation

The validator class contains the real pattern check behind the new annotation.

**java**

```java
public class CouponCodeValidator implements ConstraintValidator<ValidCouponCode, String> {

    private static final Pattern PATTERN = Pattern.compile("^[A-Z]{4}-\\d{4}$");

    @Override
    public boolean isValid(String value, ConstraintValidatorContext context) {
        return value != null && PATTERN.matcher(value).matches();
    }
}
```

Any DTO field annotated ValidCouponCode now gets checked against this exact pattern automatically.

---

## 9. Advanced Concepts

A validator is not limited to a single field and can even reach into Spring managed beans.

### 9.1 Class Level Cross Field Validation

Targeting a whole class instead of a single field lets a validator compare two related fields such as a start and end date.

### 9.2 Injecting A Spring Bean Into A Validator

Spring's constraint validator factory allows dependency injection into a validator enabling a database backed check such as uniqueness.

![A class level validator checking a cross field rule alongside a validator with an injected repository checking database uniqueness](../images/spring-boot-microservices-a-to-z-custom-validation/1788508342030-866785386.png)

---

## 10. Practical / Real-World Usage

Custom validators typically encode the exact rules a business cares about most beyond generic field checks.

- A domain specific format check such as a regional phone number pattern
- A cross field business rule such as confirming a discount end date is after its start date
- A database backed uniqueness check confirming a username or email is not already taken
- A conditional rule that only applies when another field holds a specific value

![A REST API applying a domain specific format check a cross field business rule and a database backed uniqueness check](../images/spring-boot-microservices-a-to-z-custom-validation/1788508342724-20938537.png)

---

## 11. Error Handling & Troubleshooting

Most custom validation bugs come from an unhandled null or a validator that never gets triggered.

| Problem | Likely Cause | Fix |
|---|---|---|
| Validator throws a null pointer exception | isValid did not handle a null input before running its check logic | Always guard against null and let NotNull handle presence separately |
| Custom error message never appears | The message key referenced in the annotation was missing from the properties file | Add the matching message key or use an inline default message |
| Cross field validator runs but reports on the wrong field | The violation was added at the class level instead of a specific field path | Use addPropertyNode to attach the violation to the relevant field |
| A database backed validator slows down every request | It queried the database on every single validation call unnecessarily | Cache recent lookups or move an expensive check outside hot validation paths |

> **Note**
> 
> NotNull and a custom validator are separate constraints by design. A custom validator should assume its input might be null and simply skip its own check rather than failing since presence is NotNull's responsibility.

---

## 12. Testing Performance & Security

### Testing

Test a custom validator directly against both valid and invalid input values covering edge cases like null and empty strings.

### Performance

Keep validator logic fast since it runs on every request and avoid an expensive database call unless the rule truly requires one.

### Security

Validate input server side through these constraints regardless of any client side validation since client checks can always be bypassed.

---

## 13. Best Practices

- Keep each custom validator focused on exactly one clear business rule
- Always handle a null input gracefully rather than throwing from inside isValid
- Reuse a custom constraint annotation across every DTO that shares the same rule
- Prefer a class level validator for any rule spanning more than one field
- Cache or limit expensive database backed checks to avoid slowing down validation

### Key Takeaway

1. Custom validation pairs a new annotation with a ConstraintValidator implementing its logic
2. It plugs into the same trigger and violation reporting pipeline as every built in constraint
3. Class level validators enable cross field rules a single field constraint cannot express
4. Injected Spring beans let a validator perform a real database backed check when needed

