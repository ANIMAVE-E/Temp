# Authentication

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-authentication

Headers earlier in this module mentioned Authorization in passing without explaining exactly what authentication actually means for an API.

Authentication is the process of proving who is actually making a request and this topic covers the common patterns JavaScript code uses to handle it.

![Authentication proves who is actually making a request](../images/js-authentication/1789455259724-533641147.png)

*Every protected endpoint needs some way to verify this first*

---

## 1. What Authentication Actually Means

Authentication verifies the identity behind a request typically through credentials like a username and password or a token proving a previous successful login.

> 💡 **What Is Authentication?**
> 
> Authentication is the process of verifying who is making a request typically through credentials like a password or a token issued after a previous successful login. It answers the question of identity which is distinct from authorization deciding what that identity is actually allowed to do.

---

## 2. Authentication Versus Authorization

Authentication answers who someone is while authorization answers what that specific person is actually allowed to do which is exactly the same distinction behind 401 versus 403 covered in the status codes topic.

![Authentication proves identity while authorization checks permission](../images/js-authentication/1789455260502-361250653.png)

*This distinction mirrors 401 versus 403 from the status codes topic*

```javascript
function checkAccess(isAuthenticated, isAuthorized) {
    if (!isAuthenticated) return "401 not who they claim to be";
    if (!isAuthorized) return "403 known but not permitted";
    return "200 allowed";
}
console.log(checkAccess(false, false));
console.log(checkAccess(true, false));
console.log(checkAccess(true, true));
```

---

## 3. Token Based Authentication

A common pattern issues a token once a login succeeds and the client then includes that same token with every subsequent request to prove it already authenticated successfully.

![A successful login issues a token used on every later request](../images/js-authentication/1789455261084-485933025.png)

*This avoids sending a username and password with every single call*

```javascript
function simulateLogin(username, password) {
    if (username === "maya" && password === "correct") {
        return { token: "abc123token" };
    }
    throw new Error("invalid credentials");
}
console.log(simulateLogin("maya", "correct"));
```

---

## 4. Sending A Token With The Authorization Header

The Bearer scheme is the standard way a token rides along on a request carried inside the Authorization header exactly as mentioned back in the headers topic.

![Authorization Bearer token is the standard pattern](../images/js-authentication/1789455261632-929942704.png)

*Every protected request typically includes this same header*

```javascript
function buildAuthorizationHeader(token) {
    return "Bearer " + token;
}
console.log(buildAuthorizationHeader("abc123token"));
```

---

## 5. Sending The Token With fetch

A protected request through fetch includes the Authorization header alongside whatever other headers the request already needed such as Content-Type for a JSON body.

```javascript
async function fetchProtectedData(token) {
    try {
        // const response = await fetch("https://api.example.com/profile", {
        //     headers: { Authorization: "Bearer " + token },
        // });
        console.log("would fetch protected data using the stored token");
    } catch (err) {
        console.log("caught:", err.message);
    }
}
fetchProtectedData("abc123token");
```

> **Where A Token Is Stored Matters**
> 
> Storing a token in localStorage keeps it accessible to any script running on the page which makes it vulnerable to a cross site scripting attack while an httpOnly cookie covered earlier in this course avoids that exact risk.

---

## 6. Handling An Expired Or Invalid Token

A request with an expired or invalid token typically returns 401 which is the client's cue to redirect back to a login screen rather than continuing to retry the same failing request.

```javascript
function handleAuthResponse(status) {
    if (status === 401) {
        console.log("token invalid or expired, redirecting to login");
        return;
    }
    console.log("request succeeded normally");
}
handleAuthResponse(401);
handleAuthResponse(200);
```

> 💡 **An Analogy For Authentication**
> 
> Authentication is like showing an ID badge at a building's front desk rather than proving your identity all over again at every single door inside. Once verified that badge carries your identity along for the rest of the visit.

---

## 7. Cookie Based Authentication As An Alternative

Instead of manually attaching a token to every request some applications rely on an httpOnly session cookie the browser sends automatically which trades manual header management for the cookie based approach covered earlier in this course.

```javascript
console.log("an httpOnly session cookie is sent automatically without any manual header code needed");
```

---

## 8. A Quick Reference Table

| Concept | Meaning |
|---|---|
| Authentication | verifying who is making a request |
| Authorization | verifying what that identity is allowed to do |
| Bearer token | a token carried in the Authorization header |
| 401 response | the signal a token is missing invalid or expired |

---

## 9. Common Mistakes

- Confusing authentication with authorization as if they meant the same thing
- Storing a sensitive token somewhere freely accessible to any script on the page
- Not handling a 401 response by redirecting back to a login screen
- Sending a token in the wrong header or without the Bearer prefix expected

---

## 10. Key Takeaways

- Authentication verifies who is actually making a request
- It's distinct from authorization which verifies what that identity is allowed to do
- A common pattern issues a token after login used on every later request
- The Bearer scheme carries that token inside the Authorization header
- A 401 response signals a token is missing invalid or expired

