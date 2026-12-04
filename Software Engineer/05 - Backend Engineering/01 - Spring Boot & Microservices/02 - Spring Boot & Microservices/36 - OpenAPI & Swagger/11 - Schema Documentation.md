# Schema Documentation

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-schema-documentation

*Schema documentation describes the exact shape of a data model so every field its type and its meaning is clear wherever that model appears.*

![A Java model class scanned field by field with types inferred and schema annotations read producing a reusable schema in components](../images/spring-boot-microservices-a-to-z-schema-documentation/1788501380585-725595962.png)

---

## 1. What is Schema Documentation?

Schema documentation describes a model's fields their types whether they are required and what each one represents.

It is generated from a Java class's fields and can be enriched through Schema annotations for extra clarity.

A schema documented once is stored centrally and referenced by every endpoint that uses that model.

> 💡 **Definition**
> 
> Schema documentation describes the structure of a data model used somewhere in the API. It lists every field its type and whether it is required. A model documented once is stored in the document's components section and referenced by every request or response that uses it rather than being redefined repeatedly.

---

## 2. Why Schema Documentation Matters

A raw field name and type alone often leaves ambiguity about units formats or acceptable values.

Rich schema documentation removes that ambiguity so a consumer knows exactly what a field means without asking the owning team.

### What Rich Schema Documentation Provides

- Clear field level descriptions beyond a bare name and type
- Realistic example values that make an abstract schema concrete
- Consistent reuse of the same model definition across every endpoint that uses it
- Explicit constraints such as minimum and maximum values where they matter

---

## 3. Analogy: The Flat Pack Furniture Diagram

Flat pack furniture ships with an assembly diagram labeling every part. Nobody assembles it correctly by guessing.

> 💡 **Analogy**
> 
> A flat pack furniture box does not just contain loose parts with no explanation. An assembly diagram labels every part and shows exactly how they fit together letting someone assemble it correctly without guessing. Schema documentation plays the same role for a data model. Every field is labeled clearly so a consumer builds correct code around it the first time.

![Flat pack furniture with an assembly diagram labeling every part letting someone assemble it correctly without guessing](../images/spring-boot-microservices-a-to-z-schema-documentation/1788501381611-589346444.png)

---

## 4. Core Concepts

A schema's detail level ranges from a bare inferred shape to a richly annotated one.

### 4.1 Inferred Schema

Reflection alone produces a basic structural shape listing field names and types with no further context.

### 4.2 Annotated Schema

Schema annotations add descriptions examples and constraints that turn that bare structure into something truly useful for a consumer.

![Schema metadata sourced from an inferred Java type producing a basic shape or an explicit Schema annotation producing rich description example and constraint detail](../images/spring-boot-microservices-a-to-z-schema-documentation/1788501382377-662962023.png)

---

## 5. How It Works

A model is documented once and reused everywhere it appears in the API.

1. A model class is first referenced by some endpoint's request or response
2. Its schema is registered once in the document's components section
3. Every later reference to that same class points at the same registered schema
4. No duplicate schema definitions appear anywhere in the final document

![A model first referenced by an endpoint registering its schema in components with later references pointing at the same schema avoiding duplication](../images/spring-boot-microservices-a-to-z-schema-documentation/1788501383077-299098546.png)

---

## 6. Architecture & Components

A handful of annotations together shape how a class becomes a documented schema.

- The Schema annotation on the class itself describing the overall model
- Schema annotations on individual fields adding descriptions and examples
- Bean Validation annotations contributing required and constraint information
- The components section of the document storing every schema once for reuse

| Annotation Target | Adds |
|---|---|
| Class level Schema | Overall model description |
| Field level Schema | Field description and example |
| Bean Validation on fields | Required flags and value constraints |

---

## 7. Setup & Configuration

No extra dependency is required beyond the documentation library and standard Bean Validation.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

Schema annotations come from the same io.swagger.v3.oas.annotations.media package used across the rest of documentation.

---

## 8. Basic Implementation

A model class documents its own shape completely through field level annotations.

**java**

```java
@Schema(description = "An order placed by a customer")
public class OrderResponse {

    @Schema(description = "Unique order identifier", example = "1024")
    private Long id;

    @Schema(description = "Current order status", example = "SHIPPED")
    private OrderStatus status;

    @Schema(description = "Total order amount in the smallest currency unit", example = "4999")
    private Long amountInCents;
}
```

Every endpoint returning OrderResponse now shows this exact same well described schema automatically.

---

## 9. Advanced Concepts

Inheritance and polymorphism need extra configuration to document correctly.

### 9.1 Inherited Fields

A subclass extending a base model inherits the base class's fields into its own documented schema automatically.

### 9.2 Polymorphic Schemas

A discriminator field documented on a base schema lets tooling select the correct variant schema based on a type field's value at runtime.

![A base schema extended through inheritance into a polymorphic schema with a discriminator selecting the correct variant](../images/spring-boot-microservices-a-to-z-schema-documentation/1788501383727-950578581.png)

---

## 10. Practical / Real-World Usage

The OrderResponse model shows one well documented schema serving many endpoints consistently.

- OrderResponse fields are annotated once with clear descriptions and examples
- The get order list orders and update order endpoints all reference the same schema
- A consumer reading any one of those endpoints sees identical field documentation
- Updating a description in one place keeps every referencing endpoint consistent automatically

![An OrderResponse model with annotated fields shared across get list and update endpoints producing consistent documentation everywhere it appears](../images/spring-boot-microservices-a-to-z-schema-documentation/1788501384445-447609282.png)

---

## 11. Error Handling & Troubleshooting

Schema documentation gaps usually mean missing annotations or an unexpected inheritance structure.

| Problem | Likely Cause | Fix |
|---|---|---|
| A field shows no description | No Schema annotation was added to that field | Add a Schema annotation describing the field's purpose |
| Polymorphic response shows the wrong variant | No discriminator field is configured on the base schema | Configure a discriminator property mapping types to their schemas |
| Two endpoints show slightly different schemas for the same model | One endpoint uses a different DTO class than intended | Verify both endpoints reference the exact same model class |
| Circular references cause the document generation to fail | Two models reference each other directly creating an infinite loop | Break the cycle with a simplified reference or a dedicated summary DTO |

> **Note**
> 
> A schema is registered once per distinct class. Two different classes that happen to have identical fields still produce two separate schema entries in the document.

---

## 12. Testing Performance & Security

### Testing

Verify generated schemas include expected field descriptions and required flags as part of a documentation quality check.

### Performance

Schema registration happens once per model during document generation and adds no runtime overhead to actual requests.

### Security

Avoid documenting internal only fields on a model that is also exposed through a public facing endpoint.

---

## 13. Best Practices

- Annotate model fields with clear descriptions and realistic examples
- Reuse the same model class across endpoints rather than duplicating similar shapes
- Document discriminator fields explicitly for any polymorphic response types
- Keep internal only fields out of models exposed through public documentation
- Treat a missing field description as a documentation defect worth fixing

### Key Takeaway

1. Schema documentation describes a model's fields types and constraints in one place
2. A schema is registered once and referenced by every endpoint that uses that model
3. Schema annotations turn a bare inferred shape into a richly described contract
4. Inheritance and polymorphism need explicit configuration to document correctly

