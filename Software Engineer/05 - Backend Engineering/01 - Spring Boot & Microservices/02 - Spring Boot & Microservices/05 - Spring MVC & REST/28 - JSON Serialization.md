# JSON Serialization

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-json-serialization

*Response Body mentioned serialisation happening behind an HttpMessageConverter without ever looking at what serialisation does step by step. This topic opens that process up directly before the next two topics name the exact library doing the work.*

![A Java object serialized into JSON text](../images/spring-boot-microservices-a-to-z-json-serialization/1787214768398-730044782.png)

---

## 1. What is JSON Serialization?

JSON serialisation is the process of converting a Java object into a JSON formatted text representation that any client written in any language can read and understand.

> 💡 **Definition**
> 
> JSON serialisation is the process of converting an in memory Java object into a JSON text representation mapping each field to a corresponding key value pair recursively across nested objects and collections.

---

## 2. Why Do We Need It?

A Java object only exists meaningfully inside a running JVM. JSON is the universally understood text format that lets a completely different client written in any language consume that same data.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Translating A Book Into A Universal Language**
> 
> A book written in one specific language can only be read by someone who understands that language. Translating it into a widely understood language lets far more readers consume it. JSON serialisation does the exact same thing for a Java object. It translates something meaningful only inside a JVM into a widely understood text format any client anywhere can consume.

![A book translated into a universally readable language](../images/spring-boot-microservices-a-to-z-json-serialization/1787214768716-838629575.png)

---

## 4. Core Concepts

Every Java field name conventionally becomes the matching JSON key while that field's value becomes the corresponding JSON value in a direct one to one mapping.

![A field name becoming a JSON key and its value becoming the corresponding JSON value](../images/spring-boot-microservices-a-to-z-json-serialization/1787214768776-431877734.png)

---

## 5. How It Works

1. The serialiser walks the full object graph starting from the root object
2. Every nested object is recursed into and converted the same way
3. A complete JSON tree representing the entire structure is built

![An object graph walked recursively through nested objects to build the final JSON tree](../images/spring-boot-microservices-a-to-z-json-serialization/1787214768836-385127169.png)

---

## 6. Architecture & Components

HttpMessageConverter already introduced in earlier topics of this module delegates the actual serialisation work to Jackson which the next topic covers directly as the library doing this job.

![HttpMessageConverter delegating to Jackson with the resulting bytes written to the response](../images/spring-boot-microservices-a-to-z-json-serialization/1787214768903-903298368.png)

---

## 7. Setup & Configuration

No extra setup is required. JSON serialisation is enabled automatically by spring-boot-starter-web covered in Module 3.

---

## 8. Basic Implementation

**java**

```java
public class Order { private Long id; private String sku; private int quantity;
}
```

**json**

```json
{ "id": 1, "sku": "ABC123", "quantity": 2
}
```

---

## 9. Advanced Concepts

A field left null by default still appears in the resulting JSON as a null value unless serialisation is explicitly configured to omit it which the Jackson Configuration topic later in this module covers directly.

---

## 10. Practical / Real-World Usage

![An order with a nested items list serializing into a nested JSON array in the response](../images/spring-boot-microservices-a-to-z-json-serialization/1787214769051-825622003.png)

An order carrying a nested list of items serialises into a nested JSON array automatically without any extra code needed for the collection specifically.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| StackOverflowError during serialisation | A circular reference exists between two objects referencing each other |
| Unexpected field appears in the response | A public getter exposes a field never meant to be serialised |
| Field missing from the output entirely | The field has no accessible getter or is explicitly marked to be ignored |
| Date serialises in an unexpected format | No custom date format was configured for that field type |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc can assert directly on the exact JSON shape produced confirming serialisation behaves as expected for every field.

### 12.2 Performance

Serialisation cost scales roughly with object graph size and depth which matters for any response returning a large or deeply nested structure.

### 12.3 Security

Serialising a raw entity directly risks exposing a field never meant to leave the server which is exactly the problem the upcoming DTO topics in this module solve properly.

---

## 13. Best Practices

- Avoid circular references between serialised objects entirely
- Explicitly exclude any field never meant to leave the server
- Keep response object graphs reasonably shallow for large collections
- Prefer a dedicated response type over serialising a raw entity directly

### Key Takeaway

1. JSON serialisation converts a Java object into a universally readable text format
2. Every field name conventionally becomes a matching JSON key
3. Nested objects and collections serialise recursively into a full JSON tree
4. A raw entity serialised directly risks exposing a field never meant to leave the server

