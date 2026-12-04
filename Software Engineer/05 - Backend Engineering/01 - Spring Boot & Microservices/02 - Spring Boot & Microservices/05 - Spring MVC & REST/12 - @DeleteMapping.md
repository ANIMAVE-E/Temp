# @DeleteMapping

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-deletemapping

*GetMapping PostMapping PutMapping and PatchMapping covered the four preceding HTTP verbs. This final topic in the family covers the one dedicated purely to removing something that already exists.*

![A DELETE request to orders 5 handled by DeleteMapping removing the order](../images/spring-boot-microservices-a-to-z-deletemapping/1787211758275-734016813.png)

---

## 1. What is @DeleteMapping?

DeleteMapping is the shortcut annotation equivalent to RequestMapping with method fixed to DELETE used for an endpoint whose job is removing an existing resource.

> 💡 **Definition**
> 
> DeleteMapping is a shortcut annotation for RequestMapping with method fixed to DELETE conventionally used to remove an existing resource and typically returning 204 No Content on success.

---

## 2. Why Do We Need It?

Removal is a distinct operation from every other verb covered in this module and deserves its own clear semantics rather than being folded into POST as a generic catch all action.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Throwing Away A Used Item**
> 
> Throwing an already discarded item away a second time does nothing new. It was already gone the first time and remains exactly as gone the second time. DELETE behaves the same way by convention. Calling it once removes the resource. Calling it again on the same identifier leaves the resource in exactly the same gone state which is why DELETE is considered idempotent.

![An already thrown away item being thrown away again with no new effect mirroring DELETE being idempotent](../images/spring-boot-microservices-a-to-z-deletemapping/1787211758568-598996605.png)

---

## 4. Core Concepts

- Idempotent since the end state after any number of calls stays the same removed resource
- 204 No Content is the conventional success response since there is nothing left to return
- Resource gone describes the final state a successful DELETE leaves behind

![DELETE being idempotent returning 204 No Content and leaving the resource gone](../images/spring-boot-microservices-a-to-z-deletemapping/1787211758619-936660385.png)

---

## 5. How It Works

DeleteMapping resolves through the exact same matching mechanism covered in the RequestMapping topic since it is nothing more than that same annotation with method already fixed.

![DeleteMapping shown as shorthand for RequestMapping with method fixed to DELETE](../images/spring-boot-microservices-a-to-z-deletemapping/1787211758675-238896048.png)

---

## 6. Architecture & Components

A soft delete flags a row as inactive without physically removing it while a hard delete removes the row permanently and both are legitimate choices behind a single DeleteMapping endpoint depending on what a project needs.

![A soft delete flagging a row inactive compared to a hard delete removing the row permanently](../images/spring-boot-microservices-a-to-z-deletemapping/1787211758729-44516188.png)

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3.

---

## 8. Basic Implementation

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController { @DeleteMapping("/{id}") public ResponseEntity<Void> deleteOrder(@PathVariable Long id) { orderService.delete(id); return ResponseEntity.noContent().build(); }
}
```

---

## 9. Advanced Concepts

Whether a second DELETE call on an already removed resource should return 204 again or 404 varies across real APIs. Both choices remain arguably idempotent since the resource state itself never changes between the two calls.

---

## 10. Practical / Real-World Usage

![A cancel order button triggering a DELETE request that marks the order cancelled](../images/spring-boot-microservices-a-to-z-deletemapping/1787211758779-752891179.png)

A cancel button in a real application often maps to DELETE under the hood even when the actual implementation performs a soft delete marking the order cancelled rather than physically removing any data.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 404 on a resource believed to still exist | It was already deleted by an earlier request or a different caller |
| Related data still visible after a delete | A soft delete flag was set but dependent queries never filter on it |
| Delete succeeds but a foreign key constraint fails elsewhere | A hard delete left a dangling reference some other table still depends on |
| Accidental permanent data loss | A hard delete was used where a soft delete would have been the safer choice |

---

## 12. Testing Performance & Security

### 12.1 Testing

A useful test calls delete twice on the same identifier and confirms the resource ends up gone either way regardless of exactly which status code the second call happens to return.

### 12.2 Performance

A soft delete avoids the cascading cost a hard delete can trigger across related tables which matters for any resource with significant downstream dependencies.

### 12.3 Security

A delete endpoint needs the same authorisation check as any other mutating endpoint confirming the caller owns or is allowed to remove the specific resource being targeted.

---

## 13. Best Practices

- Return 204 No Content on a successful delete with no meaningful body to send back
- Prefer a soft delete over a hard delete whenever recoverability matters
- Confirm the caller is authorised to remove the specific resource being targeted
- Decide deliberately whether repeating a delete returns 204 or 404 and document that choice clearly

### Key Takeaway

1. DeleteMapping is shorthand for RequestMapping with method fixed to DELETE
2. DELETE is idempotent by convention since the end state stays the same regardless of repeated calls
3. 204 No Content is the conventional success response for a delete
4. A soft delete and a hard delete are both legitimate implementations behind the exact same endpoint

