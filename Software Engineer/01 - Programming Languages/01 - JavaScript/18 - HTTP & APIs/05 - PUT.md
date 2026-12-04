# PUT

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-put

POST in the previous topic creates a brand new resource without touching anything that already existed.

PUT works with an existing resource instead since it replaces that resource's entire representation with whatever new data is actually sent.

![PUT replaces a resource entirely with new data](../images/js-put/1789454635512-29028687.png)

*This full replacement is the defining trait behind every other PUT rule*

---

## 1. What PUT Is Meant For

PUT updates an existing resource by replacing it completely with the data sent in the request rather than merging that data into what was already there.

> 💡 **What Is A PUT Request?**
> 
> A PUT request replaces an existing resource entirely with the data sent in its body. Unlike a partial update it's expected to include every field the resource should have afterward since anything left out is typically treated as removed.

---

## 2. PUT Replaces The Entire Resource

Sending a PUT request means providing the complete new representation of that resource since any field left out is generally treated as if it were removed entirely.

![PUT expects the complete new representation of a resource](../images/js-put/1789454636371-374179642.png)

*A field left out is generally treated as removed rather than left unchanged*

```javascript
// PUT /users/42 with body { name: "Maya", email: "maya@example.com" }
// replaces the entire user 42 with exactly this data
console.log("PUT expects the complete new representation of the resource being replaced");
```

---

## 3. PUT Is Idempotent

Sending the exact same PUT request any number of times leaves the resource in the exact same final state which makes PUT idempotent much like GET even though it does actually change data.

![Repeating the same PUT request leaves the same final state](../images/js-put/1789454636955-925265277.png)

*This idempotence holds even though PUT does actually change data*

```javascript
function simulatePut(id, data) {
    return { id, ...data }; // always ends up in this exact same shape
}
console.log(simulatePut(42, { name: "Maya" }));
console.log(simulatePut(42, { name: "Maya" })); // identical result on repeat calls
```

> **Idempotent Doesn't Mean No Effect**
> 
> Idempotent only means repeating the same request produces the same final state rather than meaning the request has no effect at all since PUT genuinely does replace the resource's data.

---

## 4. PUT And Resource Creation

Some APIs treat a PUT to a URL that doesn't exist yet as creating that resource at exactly that URL while others require POST for creation and reserve PUT strictly for updating something that already exists.

![Whether PUT can create a resource depends on the specific API](../images/js-put/1789454637537-22916402.png)

*This is a genuine design decision that varies between different APIs*

---

## 5. Sending A PUT Request With fetch

A PUT request through fetch looks almost identical to POST aside from the method itself since it still needs the Content-Type header and a JSON body.

```javascript
async function replaceUser(id, user) {
    try {
        // const response = await fetch("https://api.example.com/users/" + id, {
        //     method: "PUT",
        //     headers: { "Content-Type": "application/json" },
        //     body: JSON.stringify(user),
        // });
        console.log("would replace user", id, "with:", user);
    } catch (err) {
        console.log("caught:", err.message);
    }
}
replaceUser(42, { name: "Maya", email: "maya@example.com" });
```

> 💡 **An Analogy For PUT**
> 
> A PUT request is like handing in a completely rewritten form to replace an old one on file rather than scribbling a correction onto just one line of it. Whatever isn't written on the new form is treated as no longer part of the record at all.

---

## 6. PUT Versus POST Side By Side

Seeing PUT and POST next to each other makes their core difference clearer since one always targets a specific known resource while the other typically targets a collection to create something new inside it.

| Aspect | POST | PUT |
|---|---|---|
| Typical target | a collection URL like slash users | a specific resource URL like slash users slash 42 |
| Idempotent | no | yes |
| Common status on success | 201 Created | 200 OK or 204 No Content |

---

## 7. Why 204 Is A Common PUT Response

Since a PUT request already sent the full new representation the server sometimes responds with 204 No Content since there's nothing new left to send back that the client doesn't already have.

```javascript
let response = { status: 204, body: null };
console.log("PUT succeeded with no body to return:", response.status);
```

---

## 8. A Quick Reference Table

| Trait | Detail |
|---|---|
| Purpose | replacing an existing resource entirely |
| Request body | the complete new representation of the resource |
| Idempotent | yes repeating it leaves the same final state |
| Omitted fields | generally treated as removed from the resource |

---

## 9. Common Mistakes

- Sending only the changed fields to PUT instead of the complete resource
- Assuming PUT always creates a resource that doesn't already exist
- Confusing PUT's idempotence with having no effect on the resource at all
- Using PUT when only a small partial update was actually intended

---

## 10. Key Takeaways

- PUT replaces an existing resource entirely with the data it's sent
- A field left out of a PUT body is generally treated as removed
- PUT is idempotent since repeating it leaves the resource in the same final state
- Whether PUT can create a new resource depends on the specific API's own design
- PUT looks almost identical to POST through fetch aside from the method itself

