# Execution Pointcut

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-execution-pointcut

*The execution designator matches methods based on their complete signature and is the single most commonly used pointcut designator.*

![A full method signature broken into a return type pattern a declaring type pattern a method name pattern and a parameter pattern](../images/spring-boot-microservices-a-to-z-execution-pointcut/1788010959044-159637804.png)

---

## 1. What is an Execution Pointcut?

An execution pointcut uses the execution designator to match methods based on the complete details of their signature.

This includes modifiers the return type the declaring type the method name the parameter types and even the declared throws clause.

Each of these pieces can be a specific value or a wildcard giving this designator enormous flexibility.

This is the designator used in nearly every pointcut expression example seen throughout this module so far.

> 💡 **Definition**
> 
> An execution pointcut uses the execution designator to match methods based on their complete signature including modifiers return type declaring type name parameters and throws clause.

---

## 2. Why Execution Pointcut Matters

This is by far the most common designator because method signature is usually the most natural way to describe which methods a concern should apply to.

Understanding its full syntax unlocks precise targeting for nearly any pointcut a developer will realistically need to write.

### What Execution Pointcuts Provide

- Fine grained targeting based on the complete method signature
- Wildcard support for every individual piece of that signature
- The most common and well understood designator in the ecosystem
- A single expression capable of expressing very specific targeting criteria

---

## 3. Analogy: A Detailed Job Posting Template With Specific Fields

Think of an execution pointcut like a detailed job posting template with specific fields for title department and required skills rather than one vague sentence.

> 💡 **Analogy**
> 
> A vague job posting attracts every kind of candidate imaginable. A detailed template with specific fields for title department and skills attracts exactly the right candidates. An execution pointcut expression works the exact same way with each signature piece acting as its own specific field.

![A detailed job posting template with separate title department and required skills fields](../images/spring-boot-microservices-a-to-z-execution-pointcut/1788010959688-124547975.png)

---

## 4. Core Concepts

The full execution pattern follows a specific ordered structure.

### 4.1 The Return Type Pattern

This required piece names the method's return type and is very commonly just a wildcard matching any return type.

### 4.2 The Declaring Type And Method Name

These pieces together identify which class and which method name the pattern targets often using wildcards for broad matching.

### 4.3 The Parameter Pattern

This required piece describes the method's parameter list and the double dot wildcard is commonly used to match any number of parameters.

![The execution pattern broken into modifiers return type declaring type method name parameters and throws pieces](../images/spring-boot-microservices-a-to-z-execution-pointcut/1788010960371-975703097.png)

---

## 5. How It Works

Every piece of the pattern must match for the overall expression to match a candidate method.

1. The candidate method's modifiers are checked against any modifiers pattern
2. Its return type is checked against the return type pattern
3. Its declaring type is checked against the declaring type pattern if one is present
4. Its method name is checked against the name pattern
5. Its parameter types are checked against the parameter pattern before the method is considered matched

![A candidate method checked step by step against modifiers return type declaring type name and parameter patterns](../images/spring-boot-microservices-a-to-z-execution-pointcut/1788010961108-558663894.png)

---

## 6. Architecture & Components

This designator relies purely on reflection based matching against a method's declared signature.

- The execution keyword itself introducing the designator
- Each individual pattern segment for modifiers return type declaring type name parameters and throws
- Wildcard characters filling in any segment that should match broadly
- The overall pattern evaluated once during proxy creation for every candidate bean

| Expression | What It Matches |
|---|---|
| execution(* com.example.service.*.*(..)) | Any method with any return type in any class directly inside the service package |
| execution(public * com.example.service.OrderService.*(..)) | Only public methods on OrderService specifically |
| execution(* com.example.service.*.*(String)) | Any method taking exactly one String parameter |

---

## 7. Setup & Configuration

No special configuration beyond the AOP setup earlier is needed to use execution expressions.

**java**

```java
@Pointcut("execution(public com.example.model.Order com.example.service.OrderService.createOrder(..))")
public void createOrderMethod() {
}
```

This precise expression matches only the public createOrder method on OrderService returning an Order object.

---

## 8. Basic Implementation

Combining wildcards with specific segments strikes a balance between precision and reasonable scope.

**java**

```java
@Pointcut("execution(* com.example.service.OrderService.create*(..)) || execution(* com.example.service.OrderService.update*(..))")
public void mutatingOrderMethods() {
}
```

This expression matches any method on OrderService starting with either create or update while excluding read only methods entirely.

---

## 9. Advanced Concepts

Every piece of the signature can independently drive precise matching.

### 9.1 Matching By Return Type

A return type pattern narrower than a wildcard can target only methods returning a specific class such as Order rather than every method regardless of what it returns.

### 9.2 Matching By Throws Clause

An execution expression can optionally include a throws pattern matching only methods that declare a specific checked exception.

![Precise targeting achieved by matching on return type parameter type and declared throws clause](../images/spring-boot-microservices-a-to-z-execution-pointcut/1788010961802-523272270.png)

---

## 10. Practical / Real-World Usage

An audit aspect commonly targets only mutating methods rather than every method in a service class.

- createOrder and updateOrder both match a create or update prefixed name pattern
- getOrderById is deliberately excluded since it does not start with create or update
- This precision keeps the audit aspect focused only on genuine mutations
- Read operations never generate unnecessary audit records

![An execution expression matching createOrder and updateOrder while excluding getOrderById entirely](../images/spring-boot-microservices-a-to-z-execution-pointcut/1788010962514-830364927.png)

---

## 11. Error Handling & Troubleshooting

Most execution pointcut problems come from a signature segment that does not match reality.

| Problem | Likely Cause | Fix |
|---|---|---|
| An expression matches nothing at all | One signature segment such as the return type does not match | Verify each individual segment against the real method signature |
| An expression matches far more than expected | A wildcard segment was left too permissive | Narrow the specific segment causing the overly broad match |
| A parameter pattern never matches an overloaded method | The pattern targets one specific overload but the call uses a different one | Write a separate pattern or a broader parameter wildcard for each overload |
| A throws pattern never matches | The declared checked exception in the pattern does not match the real method | Verify the exact declared exception type against the real method signature |

> **Note**
> 
> Always verify an execution pattern segment by segment against the real method signature. A single mismatched segment causes the entire expression to fail matching.

---

## 12. Testing Performance & Security

### Testing

Test an execution pointcut against methods with different signatures to confirm exactly which ones match and which do not.

### Performance

Execution pattern matching happens once during proxy creation regardless of how many signature segments the pattern specifies.

### Security

A precise execution expression on a security aspect avoids either missing a sensitive method or accidentally covering unrelated ones.

---

## 13. Best Practices

- Write execution expressions as specific as the actual targeting need requires
- Use wildcards deliberately rather than defaulting to the broadest possible pattern
- Verify each signature segment individually against real method signatures
- Combine execution expressions with logical operators for precise coverage
- Prefer explicit method name patterns over overly broad wildcards for sensitive aspects

### Key Takeaway

1. The execution designator matches methods based on their complete signature
2. Every piece from modifiers to throws clause can be a specific value or a wildcard
3. This is the most commonly used designator in real world pointcut expressions
4. Precision comes from carefully choosing which segments stay broad versus specific

