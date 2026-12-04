# PATCH

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-patch

PUT in the previous topic replaces an entire resource and generally treats any omitted field as removed.

PATCH takes a lighter approach since it applies a partial update sending only the specific fields that actually need to change while leaving everything else untouched.

![PATCH applies a partial update to an existing resource](../images/js-patch/1789454777208-349571513.png)

*Only the fields that actually need to change are included*

---

## 1. What PATCH Is Meant For

PATCH updates specific fields on an existing resource without requiring the complete representation PUT would need which makes it the better fit for a small targeted change.

> 💡 **What Is A PATCH Request?**
> 
> A PATCH request applies a partial update to an existing resource sending only the fields that actually need to change. Unlike PUT it leaves every field not included in the request completely untouched rather than treating an omission as removal.

---

## 2. PATCH Sends Only What Changed

A PATCH request body typically contains just the specific fields being updated which means everything else on that resource stays exactly as it already was.

![PATCH sends only the fields that actually changed](../images/js-patch/1789454778092-827571070.png)

*Everything else on the resource stays exactly as it was*

```javascript
// PATCH /users/42 with body { email: "newemail@example.com" }
// only updates email leaving name and every other field untouched
console.log("PATCH sends just the fields that actually need to change");
```

---

## 3. PATCH Versus PUT

Choosing between them comes down to whether the update genuinely replaces the whole resource or only touches a small handful of specific fields within it.

![PUT replaces everything while PATCH updates only specific fields](../images/js-patch/1789454778832-195224134.png)

*The right choice depends on the actual shape of the update needed*

| Aspect | PUT | PATCH |
|---|---|---|
| Body content | the complete new representation | only the fields actually changing |
| Omitted fields | treated as removed | left completely untouched |
| Typical use | replacing a resource entirely | a small targeted update |

---

## 4. PATCH Isn't Always Idempotent

Setting a field to a fixed value through PATCH is idempotent the same way PUT is but a PATCH that increments a counter or appends to a list produces a different result every single time it's repeated.

![Whether PATCH is idempotent depends on what the update actually does](../images/js-patch/1789454779974-493188335.png)

*Setting a fixed value differs from an operation like incrementing*

```javascript
function setValue(current, newValue) {
    return newValue; // idempotent since repeating gives the same result
}
function increment(current) {
    return current + 1; // not idempotent since repeating keeps changing the result
}
console.log(setValue(5, 10));
console.log(setValue(5, 10)); // identical
console.log(increment(5));
console.log(increment(6)); // different each time
```

> **Check The Specific API's Own Behavior**
> 
> Whether a given PATCH endpoint is idempotent depends entirely on how that specific API implements it so this isn't a guarantee that automatically applies to every PATCH request.

---

## 5. Sending A PATCH Request With fetch

A PATCH request through fetch looks nearly identical to PUT and POST aside from the method itself with the body containing only the fields actually being updated.

```javascript
async function updateUserEmail(id, email) {
    try {
        // const response = await fetch("https://api.example.com/users/" + id, {
        //     method: "PATCH",
        //     headers: { "Content-Type": "application/json" },
        //     body: JSON.stringify({ email }),
        // });
        console.log("would patch user", id, "with new email:", email);
    } catch (err) {
        console.log("caught:", err.message);
    }
}
updateUserEmail(42, "newemail@example.com");
```

> 💡 **An Analogy For PATCH**
> 
> A PATCH request is like correcting one specific line on an existing form rather than filling out an entirely new one from scratch. Everything else already written on that form stays exactly as it was before.

---

## 6. JSON Patch As A Formal Standard

Some APIs adopt a formal specification called JSON Patch which describes an update as an array of precise operations rather than a plain object of new field values.

```javascript
let jsonPatchOperations = [
    { op: "replace", path: "/email", value: "newemail@example.com" },
    { op: "remove", path: "/nickname" },
];
console.log(jsonPatchOperations);
```

---

## 7. Handling A Failed PATCH Request

Just like every other method covered in this module a PATCH response still needs response.ok checked manually since a validation failure or missing resource still resolves the fetch promise normally.

```javascript
function checkPatchResult(status, ok) {
    if (!ok) {
        console.log("PATCH failed with status:", status);
        return;
    }
    console.log("PATCH succeeded with status:", status);
}
checkPatchResult(422, false);
checkPatchResult(200, true);
```

---

## 8. A Quick Reference Table

| Trait | Detail |
|---|---|
| Purpose | applying a partial update to an existing resource |
| Request body | only the specific fields actually being changed |
| Omitted fields | left completely untouched |
| Idempotent | depends on the specific update being performed |

---

## 9. Common Mistakes

- Sending the complete resource to PATCH when only a small update was intended
- Assuming every PATCH request is automatically idempotent
- Using PUT for a small targeted update where PATCH would be simpler and safer
- Forgetting an omitted field in PATCH stays untouched rather than being cleared

---

## 10. Key Takeaways

- PATCH applies a partial update sending only the fields that actually changed
- Fields left out of a PATCH request stay completely untouched
- PATCH fits a small targeted update better than PUT's full replacement
- Whether a specific PATCH request is idempotent depends on what it actually does
- PATCH looks nearly identical to PUT and POST through fetch aside from the method

