# JSON Deserialization

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-json-deserialization

*JSON Serialization covered turning a Java object into JSON text for a response. This topic covers the exact reverse direction that RequestBody has relied on quietly throughout this entire module.*

![JSON text deserialized into a Java object](../images/spring-boot-microservices-a-to-z-json-deserialization/1787214926305-143072536.png)

---

## 1. What is JSON Deserialization?

JSON deserialisation is the process of converting incoming JSON text back into a real Java object matching each JSON key to a corresponding field and converting its value into the correct Java type.

> 💡 **Definition**
> 
> JSON deserialisation is the process of parsing JSON text and constructing a Java object from it by matching each key to a field and converting its value into that field's declared type.

---

## 2. Why Do We Need It?

A client sends plain text over the wire. Deserialisation is what turns that text back into a real typed object a controller method can work with directly.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Assembling Flat Pack Furniture From Instructions**
> 
> Flat pack furniture instructions describe exactly how loose parts fit together into a finished piece. Following them step by step turns disconnected pieces into something usable. Deserialisation follows that same instruction sheet approach. JSON text describes exactly how a Java object should be built and following that description step by step produces a usable object.

![Flat pack instructions followed step by step to assemble finished furniture](../images/spring-boot-microservices-a-to-z-json-deserialization/1787214926585-763028741.png)

---

## 4. Core Concepts

Each JSON key is matched against a field name on the target class and its value is converted into that field's declared type before being assigned.

![A JSON key matched to a field name with its value converted and assigned](../images/spring-boot-microservices-a-to-z-json-deserialization/1787214926641-394610824.png)

---

## 5. How It Works

1. The raw JSON text is parsed into an internal tree structure
2. A no-arg constructor on the target class is called to create an empty instance
3. Every matching field is populated from the parsed tree

![JSON text parsed into a tree with a no-arg constructor called and fields populated](../images/spring-boot-microservices-a-to-z-json-deserialization/1787214926698-222570255.png)

---

## 6. Architecture & Components

ObjectMapper is the same Jackson component performing deserialisation here that already handled serialisation in the previous topic which is exactly why both directions behave consistently.

![ObjectMapper as the same engine RequestBody uses giving consistent behaviour everywhere](../images/spring-boot-microservices-a-to-z-json-deserialization/1787214926752-279909504.png)

---

## 7. Setup & Configuration

No extra setup is required. JSON deserialisation is enabled automatically by spring-boot-starter-web covered in Module 3.

---

## 8. Basic Implementation

**json**

```json
{ "sku": "ABC123", "quantity": 2
}
```

**java**

```java
@PostMapping("/orders")
public Order create(@RequestBody Order order) { // order.getSku() and order.getQuantity() already populated return orderService.create(order);
}
```

---

## 9. Advanced Concepts

An unknown property present in the incoming JSON but missing from the target class is ignored silently by default rather than causing an error which can hide a genuine typo in a client payload.

---

## 10. Practical / Real-World Usage

![An incoming POST body deserialized through RequestBody into a DTO ready for the service layer](../images/spring-boot-microservices-a-to-z-json-deserialization/1787214926868-594866622.png)

Every creation and update endpoint written throughout this module relies on this exact deserialisation process happening automatically behind RequestBody.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| HttpMessageNotReadableException | The JSON is malformed or does not match the expected structure at all |
| Field always null despite being sent | No no-arg constructor exists or the field has no accessible setter |
| Unexpected type conversion failure | The JSON value cannot convert cleanly into the declared field type |
| Unknown field silently ignored | Default Jackson behaviour ignores unrecognised properties rather than failing |

---

## 12. Testing Performance & Security

### 12.1 Testing

Tests should cover both a well formed payload and a deliberately malformed one to confirm deserialisation fails gracefully rather than crashing unexpectedly.

### 12.2 Performance

Deserialisation cost scales with payload size which is exactly why the maximum request size limit covered in an earlier topic of this module matters.

### 12.3 Security

Deserialising into a strict typed class rather than a generic Map avoids a whole category of deserialization based attacks that looser typing can expose.

---

## 13. Best Practices

- Always combine deserialisation with Valid to catch bad data immediately
- Deserialise into a strict typed class rather than a generic Map whenever possible
- Test malformed payloads explicitly rather than only testing well formed ones
- Decide deliberately whether unknown properties should fail loudly or be ignored silently

### Key Takeaway

1. JSON deserialisation converts incoming text back into a real typed Java object
2. Each JSON key matches a field name with its value converted into that field's type
3. ObjectMapper handles both serialisation and deserialisation for consistent behaviour
4. Deserialising into a strict typed class is safer than accepting a generic Map

