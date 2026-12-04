# CSRF

*JavaScript › Security*

Source: https://algorithmxlr8.io/languages/javascript/module-26-security/js-csrf

XSS relied on tricking a browser into running an attacker's own script directly inside a victim's page.

CSRF takes a different route entirely by tricking a victim's browser into sending a genuine authenticated request to a trusted site without the victim ever intending to send it at all.

![CSRF tricks a victim's browser into sending an authenticated request](../images/js-csrf/1789586454681-312523658.png)

*That request comes from a malicious page the victim never intended to trust*

---

## 1. What CSRF Actually Is

Cross site request forgery abuses the fact that a browser will happily attach a victim's own valid session cookie to a request no matter which page on the internet actually triggered it.

```javascript
let maliciousForm = '<form action="https://bank.com/transfer" method="POST">';
console.log(maliciousForm.includes("bank.com"));
```

---

## 2. Why Cookies Get Sent Automatically

A browser attaches a matching cookie to a request automatically based purely on the destination domain regardless of which page or site actually triggered that request.

![A browser attaches cookies automatically based on the destination domain alone](../images/js-csrf/1789586455785-355633425.png)

*This holds true even for a request triggered by a completely unrelated site*

```javascript
function willCookieAttach(requestDomain, cookieDomain) {
    return requestDomain === cookieDomain;
}
console.log(willCookieAttach("bank.com", "bank.com") === true);
```

---

## 3. A Basic CSRF Attack Walkthrough

An attacker hosts a page containing a hidden form targeting a trusted site and the instant a logged in victim visits that page the form silently submits using the victim's own valid session.

```javascript
function simulateHiddenFormSubmit(loggedIn) {
    return loggedIn ? "request succeeds using victim's session" : "request fails with no valid session";
}
console.log(simulateHiddenFormSubmit(true) === "request succeeds using victim's session");
```

> 💡 **What Is CSRF?**
> 
> Cross site request forgery tricks a victim's browser into sending a genuine authenticated request to a trusted site from a malicious page the victim never intended to trust. It abuses cookies attaching automatically based on domain alone.

---

## 4. CSRF Tokens As The Main Defense

A CSRF token is a unique unpredictable value the server embeds in a legitimate form and checks against on submission which a malicious external page has no way to actually know or guess.

![The server embeds a unique token and verifies it on submission](../images/js-csrf/1789586458421-534547693.png)

*A malicious external page has no way to know or guess that exact token*

```javascript
function generateToken() {
    return Math.random().toString(36).slice(2);
}
function isValidSubmission(submittedToken, expectedToken) {
    return submittedToken === expectedToken;
}
let token = generateToken();
console.log(isValidSubmission(token, token) === true);
console.log(isValidSubmission("guessed", token) === false);
```

---

## 5. The SameSite Cookie Attribute

Marking a cookie with a SameSite attribute of strict or lax tells the browser to stop automatically attaching it to requests originating from a different site entirely.

![A SameSite cookie stops attaching automatically to cross site requests](../images/js-csrf/1789586456669-871601800.png)

*This closes off much of the mechanism CSRF actually depends on*

```javascript
let cookieHeader = "session=abc123; SameSite=Strict";
console.log(cookieHeader.includes("SameSite"));
```

---

## 6. CSRF Versus XSS

XSS runs an attacker's own script directly inside a trusted page while CSRF never injects any script at all and instead simply rides on a victim's already existing authenticated session.

| Attack | Core Mechanism |
|---|---|
| XSS | runs an injected script inside a trusted page |
| CSRF | rides on an already existing authenticated session |

> **CSRF Requires An Already Logged In Victim**
> 
> CSRF only works against a victim already authenticated with the target site since it depends entirely on that existing session cookie being automatically attached.

---

## 7. An Analogy For CSRF

CSRF behaves like a forger slipping a request form into a stack a manager already trusts to sign counting on the manager's habit of signing without checking each one closely.

> 💡 **An Analogy For CSRF**
> 
> CSRF is like a forger slipping a request form into a stack a manager already trusts to sign. The manager's habit of signing without checking each one closely is exactly the weakness the forger counts on.

---

## 8. Checking The Origin Header As A Secondary Defense

A server can compare a request's Origin or Referer header against its own expected domain rejecting anything that doesn't match as an extra layer beyond the token check alone.

```javascript
function isTrustedOrigin(origin, allowed) {
    return origin === allowed;
}
console.log(isTrustedOrigin("https://bank.com", "https://bank.com") === true);
console.log(isTrustedOrigin("https://evil.com", "https://bank.com") === false);
```

---

## 9. Common Mistakes

- Relying only on a cookie for authentication without any separate CSRF token
- Using a predictable or reused token that an attacker could realistically guess
- Forgetting SameSite alone doesn't cover every possible cross site scenario
- Assuming CSRF requires an XSS vulnerability when it actually needs neither

---

## 10. Key Takeaways

- CSRF tricks a victim's browser into sending an authenticated request unintentionally
- Cookies attach automatically based on the destination domain alone
- A CSRF token is an unpredictable value an attacker cannot realistically guess
- The SameSite cookie attribute stops attaching to many cross site requests
- CSRF rides on an existing session rather than injecting any script at all

