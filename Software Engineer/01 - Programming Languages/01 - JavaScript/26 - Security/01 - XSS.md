# XSS

*JavaScript › Security*

Source: https://algorithmxlr8.io/languages/javascript/module-26-security/js-xss

Every previous module in this course treated user input as ordinary data to read transform and pass around without ever questioning whether that data itself could be dangerous.

Cross site scripting flips that assumption entirely since untrusted input rendered carelessly as HTML can let an attacker run their own script directly inside a victim's browser.

![Untrusted input rendered as raw HTML can let a malicious script execute](../images/js-xss/1789586349088-707143697.png)

*This happens directly inside a victim's own browser session*

---

## 1. What XSS Actually Is

Cross site scripting happens whenever an application renders untrusted input in a way that lets an attacker's own script run with the same trust a legitimate page script would have.

```javascript
let userInput = "<script>alert('hacked')</script>";
console.log(userInput.includes("script"));
```

---

## 2. Stored Reflected And DOM Based XSS

Stored XSS saves a malicious payload permanently reflected XSS bounces it straight back from a single request and DOM based XSS never even touches the server since it happens entirely inside client side code.

![XSS splits into stored reflected and DOM based categories](../images/js-xss/1789586350151-953379494.png)

*Each category differs in exactly where the malicious payload actually lives*

| Type | Where The Payload Lives |
|---|---|
| Stored | saved permanently on the server |
| Reflected | bounced back from a single request |

---

## 3. Why Rendering Raw Input Is Dangerous

A browser treats any HTML tag it encounters as real markup rather than plain text so inserting user input directly into a page lets an attacker smuggle in an actual executable script tag.

```javascript
function unsafeRender(input) {
    return "<div>" + input + "</div>";
}
let malicious = "<img src=x onerror=alert(1)>";
console.log(unsafeRender(malicious).includes("onerror"));
```

> 💡 **What Is XSS?**
> 
> Cross site scripting happens when an application renders untrusted input in a way that lets an attacker's own script run inside a victim's browser with a legitimate page's own trust. Escaping and safe rendering methods prevent it.

---

## 4. Escaping User Input

Escaping converts dangerous characters like angle brackets into their harmless text equivalents so a browser renders them as visible text rather than interpreting them as real HTML markup.

![Escaping converts dangerous characters into their harmless text equivalents](../images/js-xss/1789586350934-716636892.png)

*A browser then renders that text safely instead of interpreting it as real markup*

```javascript
function escapeHtml(input) {
    return input
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;");
}
let malicious = "<script>alert(1)</script>";
let safe = escapeHtml(malicious);
console.log(safe.includes("<script>") === false);
console.log(safe.includes("&lt;script&gt;"));
```

---

## 5. innerHTML Versus textContent

innerHTML parses a string as real HTML letting any embedded script actually run while textContent always treats that exact same string as plain visible text with no parsing at all.

![innerHTML parses a string as real HTML while textContent treats it as plain text](../images/js-xss/1789586351633-427425764.png)

*Choosing textContent for untrusted input avoids XSS entirely for that specific case*

```javascript
function safeVersusUnsafe(useTextContent) {
    return useTextContent ? "renders as plain text" : "parses as real HTML";
}
console.log(safeVersusUnsafe(true) === "renders as plain text");
```

---

## 6. Content Security Policy As A Defense Layer

A content security policy header tells a browser exactly which script sources are allowed to run which blocks an injected inline script even if it somehow slipped past every other defense.

```javascript
let cspHeader = "script-src 'self'";
console.log(cspHeader.includes("script-src"));
```

> **Never Trust Client Side Validation Alone**
> 
> Client side input checks help user experience but a determined attacker can bypass them entirely which is exactly why server side escaping and validation remain essential too.

---

## 7. An Analogy For XSS

XSS behaves like slipping a forged official memo into a trusted company's own internal mail system letting it read as genuine simply because of where it physically arrived.

> 💡 **An Analogy For XSS**
> 
> XSS is like slipping a forged memo into a trusted company's own internal mail system. It reads as genuine simply because of where it physically arrived rather than because anyone actually verified its true origin.

---

## 8. Sanitizing Instead Of Escaping For Rich Content

A page that genuinely needs to render some user supplied HTML formatting relies on a sanitizing library stripping out dangerous tags and attributes rather than escaping every character away entirely.

```javascript
function stripScriptTags(input) {
    return input.replace(/<script[^>]*>.*?<\/script>/gi, "");
}
let input = "<b>bold</b><script>alert(1)</script>";
let sanitized = stripScriptTags(input);
console.log(sanitized.includes("<script>") === false);
console.log(sanitized.includes("<b>"));
```

---

## 9. Common Mistakes

- Inserting untrusted input directly into innerHTML without escaping it first
- Trusting client side validation alone without any matching server side check
- Assuming a single escaping pass covers every possible injection context
- Forgetting a content security policy is a defense layer rather than a full fix

---

## 10. Key Takeaways

- XSS lets an attacker's script run inside a victim's own browser session
- Stored reflected and DOM based XSS differ in where the payload actually lives
- Escaping converts dangerous characters into harmless text equivalents
- textContent renders untrusted input as plain text while innerHTML parses it as HTML
- A content security policy adds a defense layer beyond escaping alone

