# POST

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-post

GET in the previous topic covered pure retrieval that never changes anything on the server.

POST is the method for creating something entirely new and it carries the data for that new resource in its own request body rather than the URL.

![POST creates a new resource on the server](../images/js-post/1789454556478-327250202.png)

*This creation is the defining trait that shapes every other rule about POST*

---

## 1. What POST Is Meant For

POST sends data to a server specifically to create a new resource which is why it's used for actions like registering a new user or submitting a new order.

> 💡 **What Is A POST Request?**
> 
> A POST request sends data to a server to create a new resource. Unlike GET it carries that data in a request body rather than the URL and is not idempotent since sending the same POST request twice can create two separate resources.

---

## 2. POST Carries Data In Its Body

Unlike GET which never has a body a POST request carries the actual data for the new resource in its body typically formatted as JSON.

![POST carries the new resource's data in its request body](../images/js-post/1789454557289-59439589.png)

*This is exactly where GET and POST diverge most noticeably*

```javascript
let newUser = { name: "Maya", email: "maya@example.com" };
console.log(JSON.stringify(newUser)); // this is what a POST request's body would carry
```

---

## 3. Sending A POST Request With fetch

fetch's options object specifies method as POST sets a Content-Type header describing the body's format and includes the actual body itself as a JSON string.

```javascript
async function createUser(user) {
    try {
        // const response = await fetch("https://api.example.com/users", {
        //     method: "POST",
        //     headers: { "Content-Type": "application/json" },
        //     body: JSON.stringify(user),
        // });
        console.log("would send a POST request creating:", user.name);
    } catch (err) {
        console.log("caught:", err.message);
    }
}
createUser({ name: "Maya", email: "maya@example.com" });
```

---

## 4. POST Is Not Idempotent

Sending the exact same POST request twice typically creates two separate resources rather than producing the same single result which is the opposite of GET's idempotent behavior covered in the previous topic.

![Repeating the same POST request can create two separate resources](../images/js-post/1789454557954-301542886.png)

*This is the direct opposite of GET's idempotent behavior*

> **This Is Why Double Submission Is A Real Risk**
> 
> A person accidentally clicking submit twice on a slow form can trigger two separate POST requests creating two duplicate resources which is exactly why many real applications disable a submit button immediately after the first click.

---

## 5. A Successful POST Typically Returns 201

A well designed API responds to a successful POST with a 201 Created status along with the newly created resource including whatever id the server assigned it.

![A successful POST typically returns a 201 status](../images/js-post/1789454558605-968117441.png)

*The response commonly includes the newly created resource itself*

```javascript
let response = { status: 201, body: { id: 42, name: "Maya" } };
console.log("created with id:", response.body.id);
```

> 💡 **An Analogy For POST**
> 
> A POST request is like submitting a brand new application form to an office rather than looking up an existing record. Submitting that same form twice by accident really does create two separate applications rather than just checking the same one again.

---

## 6. POST Responses Aren't Typically Cached

Since POST creates something new and isn't idempotent browsers don't cache its response the way they commonly do for a GET request since caching a creation action wouldn't make sense at all.

```javascript
console.log("POST responses aren't cached the way GET responses commonly are");
```

---

## 7. Preventing Accidental Duplicate Submissions

A common client side pattern disables a submit button the instant it's clicked and only re enables it once the POST request actually finishes which directly guards against the double submission risk covered earlier.

```javascript
let isSubmitting = false;
async function handleSubmit(data) {
    if (isSubmitting) {
        console.log("already submitting, ignoring this extra click");
        return;
    }
    isSubmitting = true;
    console.log("submitting:", data);
    isSubmitting = false;
}
handleSubmit({ name: "Maya" });
handleSubmit({ name: "Maya" });
```

---

## 8. A Quick Reference Table

| Trait | Detail |
|---|---|
| Purpose | creating a new resource on the server |
| Request body | carries the new resource's data typically as JSON |
| Idempotent | no repeating it can create separate resources |
| Typical success status | 201 Created along with the new resource |

---

## 9. Common Mistakes

- Forgetting to set the Content-Type header when sending a JSON body
- Assuming POST is idempotent the same way GET is
- Not disabling a submit button and risking an accidental duplicate POST
- Expecting a POST response to be cached the way a GET response commonly would be

---

## 10. Key Takeaways

- POST creates a new resource and carries its data in the request body
- It's not idempotent since repeating it can create separate resources
- A successful POST typically returns 201 Created along with the new resource
- The Content-Type header describes the body's format such as application/json
- POST responses aren't typically cached the way GET responses commonly are

