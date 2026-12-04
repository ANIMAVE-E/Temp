# DELETE

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-delete

PATCH in the previous topic applied a small targeted update without removing the resource itself.

DELETE covers the opposite action entirely since it removes a specific resource from the server identified directly through the URL alone.

![DELETE removes a specific resource from the server](../images/js-delete/1789454855753-909655408.png)

*This removal is the single defining trait behind every other DELETE rule*

---

## 1. What DELETE Is Meant For

DELETE removes the resource identified by a given URL and is the natural method reached for whenever something genuinely needs to stop existing on the server.

> 💡 **What Is A DELETE Request?**
> 
> A DELETE request removes the resource identified by its URL. It typically carries no request body since the URL alone is enough to identify exactly what to remove and is idempotent since deleting an already deleted resource leaves the server in the same final state.

---

## 2. DELETE Typically Has No Body

Unlike POST PUT or PATCH a DELETE request usually needs nothing beyond the URL itself since there's no new data to send since the entire point is removal rather than providing content.

![A DELETE request typically has no request body at all](../images/js-delete/1789454856546-396331687.png)

*The URL alone identifies exactly what should be removed*

```javascript
// DELETE /users/42 removes user 42 with no request body needed at all
console.log("DELETE typically needs nothing beyond the URL identifying what to remove");
```

---

## 3. DELETE Is Idempotent

Deleting a resource that has already been deleted leaves the server in the exact same final state as the very first deletion did which makes DELETE idempotent even though the very first call did change something.

![Deleting an already deleted resource changes nothing further](../images/js-delete/1789454857147-143290479.png)

*The server ends up in the same final state either way*

```javascript
let deletedIds = new Set();
function simulateDelete(id) {
    deletedIds.add(id); // adding an id already present changes nothing
    return deletedIds.has(id);
}
console.log(simulateDelete(42));
console.log(simulateDelete(42)); // same final result on repeat calls
```

> **A Second DELETE Might Return A Different Status**
> 
> While the underlying state ends up the same a second DELETE on an already removed resource often returns a 404 instead of a success status which is a subtle distinction between idempotence and an identical response.

---

## 4. A Successful DELETE Commonly Returns 204

Since a removed resource has nothing left to return a successful DELETE commonly responds with 204 No Content though some APIs return 200 along with a confirmation message instead.

![A successful DELETE commonly returns 204 No Content](../images/js-delete/1789454857712-627161608.png)

*There's simply nothing left to send back once removal succeeds*

---

## 5. Sending A DELETE Request With fetch

A DELETE request through fetch usually needs nothing more than specifying the method itself against the correct URL with no body or Content-Type header required.

```javascript
async function deleteUser(id) {
    try {
        // const response = await fetch("https://api.example.com/users/" + id, { method: "DELETE" });
        console.log("would delete user with id:", id);
    } catch (err) {
        console.log("caught:", err.message);
    }
}
deleteUser(42);
```

> 💡 **An Analogy For DELETE**
> 
> A DELETE request is like shredding a specific file from a cabinet rather than editing or replacing its contents. Trying to shred that exact same file again afterward simply finds nothing left there to shred.

---

## 6. Soft Deletes Versus Real Removal

Some APIs implement DELETE as a soft delete marking a resource hidden or inactive rather than truly erasing it which lets that same data potentially be recovered later if needed.

```javascript
function softDelete(resource) {
    return { ...resource, deletedAt: new Date().toISOString(), active: false };
}
console.log(softDelete({ id: 42, name: "Maya", active: true }));
```

---

## 7. Cascading Deletes

Deleting a resource that other resources genuinely depend on such as a post with existing comments raises a real design question about whether those dependents should also be removed automatically.

- Cascading deletion removes every dependent resource automatically alongside the parent
- Restricting deletion blocks removal entirely until every dependent is handled first
- Nullifying references clears the relationship but leaves the dependent resources intact

---

## 8. A Quick Reference Table

| Trait | Detail |
|---|---|
| Purpose | removing a specific resource identified by the URL |
| Request body | typically not needed since the URL identifies the target |
| Idempotent | yes repeated deletion leaves the same final state |
| Typical success status | 204 No Content or sometimes 200 |

---

## 9. Common Mistakes

- Sending an unnecessary request body with a DELETE request
- Assuming a second DELETE on an already removed resource always returns success
- Forgetting to confirm a destructive DELETE action before actually sending it
- Not handling the case where the resource was already removed by something else

---

## 10. Key Takeaways

- DELETE removes the resource identified by its URL
- It typically needs no request body since the URL alone identifies the target
- DELETE is idempotent since repeated deletion leaves the same final state
- A successful DELETE commonly returns 204 No Content
- A DELETE request through fetch usually just needs the method and URL

