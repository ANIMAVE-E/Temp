# @PostAuthorize

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-postauthorize

*PostAuthorize evaluates a SpEL expression after a method finishes running and can block the return value based on what that method produced.*

![A method running to completion before a PostAuthorize expression checks the produced result and either returns it or throws AccessDeniedException](../images/spring-boot-microservices-a-to-z-postauthorize/1788000303983-758422896.png)

---

## 1. What is PostAuthorize?

PostAuthorize is a method annotation that evaluates a SpEL expression only after the annotated method has fully executed.

It has access to a special variable called returnObject representing whatever the method returned.

A false result throws AccessDeniedException and the return value never reaches the original caller.

This makes it useful for checks that can only be evaluated once the actual entity has been loaded.

> 💡 **Definition**
> 
> PostAuthorize is a method annotation that evaluates a SpEL expression after the method executes with access to returnObject and blocks the result from reaching the caller when the expression is false.

---

## 2. Why PostAuthorize Matters

Some authorization decisions cannot be made before a method runs because the deciding data only exists on the loaded entity.

PostAuthorize lets that decision reference the actual returned object rather than only the incoming arguments.

### What PostAuthorize Provides

- Access to the actual return value through returnObject inside the expression
- A natural place for ownership checks that depend on loaded entity data
- A final safety check applied right before the value reaches the caller
- A complement to PreAuthorize for checks that cannot happen beforehand

---

## 3. Analogy: A Quality Inspector Checking The Item After It Is Pulled

Think of PostAuthorize like a warehouse inspector who checks an item only after it has already been pulled off the shelf.

> 💡 **Analogy**
> 
> A warehouse worker cannot judge whether an item is fit to ship until it is retrieved and inspected. The inspector examines the specific item after it comes off the shelf and only then decides whether it reaches the customer. PostAuthorize applies that exact same after the fact inspection to a method's return value.

![A warehouse item pulled off the shelf and inspected before either being handed to the customer or sent back](../images/spring-boot-microservices-a-to-z-postauthorize/1788000304626-867862597.png)

---

## 4. Core Concepts

Two special references make up most PostAuthorize expressions.

### 4.1 returnObject

returnObject represents the actual value the annotated method produced and its fields can be referenced directly in the expression.

### 4.2 principal

principal still refers to the currently authenticated user and is commonly compared against a field on returnObject.

### 4.3 Difference From PreAuthorize

PreAuthorize runs before the method and cannot see its result while PostAuthorize runs after and can see exactly what was produced.

![A PostAuthorize expression built from a returnObject reference and a principal reference](../images/spring-boot-microservices-a-to-z-postauthorize/1788000305216-860331982.png)

---

## 5. How It Works

The method body always runs to completion before PostAuthorize gets a chance to evaluate anything.

1. The annotated method executes fully and produces a return value
2. That return value is bound into the expression context as returnObject
3. The PostAuthorize expression is evaluated against returnObject and the current Authentication
4. A true result lets the value flow back to the original caller
5. A false result throws AccessDeniedException and the caller never receives the value

![A method executing fully producing a return value binding it as returnObject and then evaluating the expression](../images/spring-boot-microservices-a-to-z-postauthorize/1788000305816-802211024.png)

---

## 6. Architecture & Components

PostAuthorize reuses the exact same AOP proxy infrastructure as PreAuthorize with a different evaluation point.

- The PostAuthorize annotation carrying the SpEL expression
- returnObject exposing the method's produced result to the expression
- The same MethodSecurityExpressionHandler used by other method security annotations
- AuthorizationManager making the final decision after evaluation

| Piece | Role |
|---|---|
| PostAuthorize | Carries the SpEL expression evaluated after the method runs |
| returnObject | Represents the actual value the method produced |
| MethodSecurityExpressionHandler | Resolves the expression evaluation context |
| AuthorizationManager | Makes the final allow or deny decision |

---

## 7. Setup & Configuration

PostAuthorize needs the exact same enabling configuration as PreAuthorize.

**java**

```java
@Configuration
@EnableMethodSecurity
public class MethodSecurityConfig {
}
```

prePostEnabled defaults to true so PostAuthorize is ready to use immediately.

---

## 8. Basic Implementation

A common pattern loads an entity and checks ownership against the loaded result.

**java**

```java
@PostAuthorize("returnObject.owner == principal.username")
public Document getDocument(Long documentId) { return documentRepository.findById(documentId).orElseThrow();
}
```

The document is fully loaded before the ownership comparison ever runs against returnObject.

---

## 9. Advanced Concepts

Combining both annotations covers scenarios neither one alone can fully express.

### 9.1 An Important Side Effect Caveat

Because the method already ran any side effect it caused has already happened even if PostAuthorize ultimately denies the result. This makes PostAuthorize a poor fit for methods that mutate state.

### 9.2 Combining PreAuthorize And PostAuthorize

PreAuthorize can perform a coarse role check first while PostAuthorize performs a finer ownership check on the actual loaded result.

![A coarse PreAuthorize check running first followed by the method execution and then a finer PostAuthorize check](../images/spring-boot-microservices-a-to-z-postauthorize/1788000306509-792978388.png)

---

## 10. Practical / Real-World Usage

A document retrieval endpoint commonly uses PostAuthorize since ownership can only be known after the document is loaded.

- getDocument fetches the requested document from the database
- PostAuthorize compares the document's stored owner against the current principal
- A matching owner allows the document to be returned
- A mismatched owner results in a 403 response and the document is never returned

![A getDocument method fetching a document then checking ownership through PostAuthorize before returning it or denying with 403](../images/spring-boot-microservices-a-to-z-postauthorize/1788000307142-376340794.png)

---

## 11. Error Handling & Troubleshooting

Most PostAuthorize problems come from confusing it with a pre invocation check.

| Problem | Likely Cause | Fix |
|---|---|---|
| A mutating operation still happens despite a denied result | PostAuthorize was used on a method that changes state as a side effect | Move the check to PreAuthorize for any method with side effects |
| returnObject is null unexpectedly | The method itself returned null before the expression ever ran | Handle the null case explicitly inside the expression or the method |
| The expression throws instead of evaluating cleanly | A field referenced on returnObject does not exist on that return type | Verify the referenced field exists on the returned type |
| A collection result cannot be filtered element by element | PostAuthorize evaluates the whole return value not individual elements | Use PostFilter for that kind of per-element post processing instead |

> **Note**
> 
> Reserve PostAuthorize for read only methods. Any method with a real side effect should rely on PreAuthorize instead so the effect never happens on a denied call.

---

## 12. Testing Performance & Security

### Testing

Test PostAuthorize by mocking the repository to return entities owned by different users and confirming the expected allow or deny outcome.

### Performance

The overhead is limited to one SpEL evaluation performed once after the method already completed its own work.

### Security

Never use PostAuthorize as the only guard on a method that writes or deletes data since the write already happened by the time the check runs.

---

## 13. Best Practices

- Reserve PostAuthorize for read only methods without side effects
- Combine it with PreAuthorize when both a coarse and a fine check are needed
- Keep returnObject expressions simple and directly tied to loaded entity fields
- Handle a possible null returnObject explicitly inside the expression
- Prefer PreAuthorize whenever the decision can be made before the method runs

### Key Takeaway

1. PostAuthorize evaluates a SpEL expression after the method fully executes
2. returnObject gives the expression direct access to the produced result
3. A denied result still means any side effect the method caused already happened
4. PostAuthorize suits read only ownership checks better than mutating operations

