# @PatchMapping

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-patchmapping

*PutMapping covered replacing an entire resource in full. This topic covers the far more common real world case where only one or two fields need to change while everything else on the resource stays exactly as it was.*

![A PATCH request to orders 5 handled by PatchMapping updating only the supplied field](../images/spring-boot-microservices-a-to-z-patchmapping/1787211618691-851814952.png)

---

## 1. What is @PatchMapping?

PatchMapping is the shortcut annotation equivalent to RequestMapping with method fixed to PATCH used for an endpoint that updates only specific fields of an existing resource rather than replacing the whole thing.

> 💡 **Definition**
> 
> PatchMapping is a shortcut annotation for RequestMapping with method fixed to PATCH conventionally used to apply a partial update where only the fields present in the request change on the target resource.

---

## 2. Why Do We Need It?

Forcing a client to resend every single field just to change one of them wastes bandwidth and creates real risk of accidentally overwriting a field the client never intended to touch.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Editing One Line Of A Document**
> 
> Editing one line inside a long document does not require retyping the entire document from scratch. The rest of the document stays exactly as it was while only that one line changes. PATCH behaves the same way by convention. Sending only the field that needs to change leaves everything else on the resource completely untouched rather than forcing a full resend the way PUT does.

![One line of a full document being edited while the rest of the document stays untouched](../images/spring-boot-microservices-a-to-z-patchmapping/1787211618890-515511051.png)

---

## 4. Core Concepts

- Partial update meaning only the fields present in the request change
- Every field omitted from the request stays exactly as it already was
- PATCH is not guaranteed idempotent by the HTTP specification though many real implementations still are in practice

![PATCH applying a partial update where only supplied fields change and the rest stays as is](../images/spring-boot-microservices-a-to-z-patchmapping/1787211618997-870158020.png)

---

## 5. How It Works

PatchMapping resolves through the exact same matching mechanism covered in the RequestMapping topic since it is nothing more than that same annotation with method already fixed.

![PatchMapping shown as shorthand for RequestMapping with method fixed to PATCH](../images/spring-boot-microservices-a-to-z-patchmapping/1787211619052-282212982.png)

---

## 6. Architecture & Components

JSON Merge Patch is a common convention where the request body carries only the keys that changed and the server merges those keys onto the existing resource rather than replacing it entirely.

![A JSON Merge Patch body carrying only changed keys that the server merges onto the existing resource](../images/spring-boot-microservices-a-to-z-patchmapping/1787211619100-964692995.png)

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3.

---

## 8. Basic Implementation

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController { @PatchMapping("/{id}") public Order updateStatus(@PathVariable Long id, @RequestBody Map<String, Object> updates) { return orderService.applyPartialUpdate(id, updates); }
}
```

Accepting a Map here rather than a strongly typed object lets the service layer tell exactly which fields were present in the incoming request versus simply left at a default value.

---

## 9. Advanced Concepts

JSON Patch is a more formal alternative expressing a partial update as an explicit list of operations like replace or remove rather than a simple merged object which gives finer control at the cost of extra complexity.

---

## 10. Practical / Real-World Usage

![A PATCH request updating only the status field while the rest of the order stays untouched](../images/spring-boot-microservices-a-to-z-patchmapping/1787211619158-461170290.png)

Updating just an order's status field as it moves through a workflow is a classic PATCH use case since every other field on that order should stay exactly as it already was.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| A field unexpectedly reset to null | A strongly typed target class treated an omitted field as an explicit null rather than untouched |
| Update silently does nothing | The key name in the request body does not match what the service layer expects |
| 400 Bad Request on a valid partial payload | The endpoint expected a full object rather than accepting a partial one |
| Concurrent PATCH calls conflict unexpectedly | No optimistic locking exists to detect two overlapping partial updates |

---

## 12. Testing Performance & Security

### 12.1 Testing

A useful test sends a partial payload touching only one field and then asserts every other field on the resource remained unchanged after the request completes.

### 12.2 Performance

A smaller partial payload transmits and processes faster than a full PUT replacement which matters for high frequency updates like a status field changing often.

### 12.3 Security

Accepting an arbitrary map of fields for a partial update needs careful validation to prevent a caller from updating a field that was never meant to be client editable in the first place.

---

## 13. Best Practices

- Use PatchMapping whenever a client only needs to change a subset of fields
- Explicitly whitelist which fields a partial update is allowed to touch
- Prefer PutMapping instead when the client always sends the full resource anyway
- Document clearly which fields are safe to omit and which are still required

### Key Takeaway

1. PatchMapping is shorthand for RequestMapping with method fixed to PATCH
2. PATCH applies a partial update where only supplied fields change
3. PATCH is not guaranteed idempotent by specification even though many implementations still are
4. JSON Merge Patch and JSON Patch are two common conventions for expressing a partial update

