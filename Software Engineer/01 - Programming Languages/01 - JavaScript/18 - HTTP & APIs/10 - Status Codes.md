# Status Codes

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-status-codes

Every HTTP method covered earlier in this module mentioned a specific status code in passing without explaining the full system those codes belong to.

A status code is a three digit number in every HTTP response reporting exactly what happened and this topic looks at the full range of codes and what each category actually means.

![A status code reports a request's outcome in three digits](../images/js-status-codes/1789455089316-324268246.png)

*Every single HTTP response carries exactly one of these codes*

---

## 1. The Five Status Code Ranges

Every status code's first digit places it into one of five broad ranges each representing a fundamentally different category of outcome.

> 💡 **What Are HTTP Status Codes?**
> 
> HTTP status codes are three digit numbers in every response reporting the outcome of a request. Their first digit places them into a broad category such as success or client error making it possible to react to a whole class of outcomes without checking every individual code.

![Status codes fall into five ranges based on their first digit](../images/js-status-codes/1789455090131-631318041.png)

*Each range represents a fundamentally different category of outcome*

| Range | Category |
|---|---|
| 1xx | informational responses rarely seen directly in application code |
| 2xx | the request succeeded |
| 3xx | further action such as following a redirect is needed |
| 4xx | the client made a mistake in the request |
| 5xx | the server failed to fulfill a genuinely valid request |

---

## 2. Commonly Seen Status Codes

A handful of specific codes show up constantly in everyday API work far more often than the dozens of other codes that technically exist.

![A handful of specific codes appear constantly in real work](../images/js-status-codes/1789455090748-658080859.png)

*These are worth recognizing immediately without looking them up*

```javascript
function describeStatus(status) {
    if (status === 200) return "OK";
    if (status === 201) return "Created";
    if (status === 404) return "Not Found";
    if (status === 500) return "Internal Server Error";
    return "Other";
}
console.log(describeStatus(200));
console.log(describeStatus(404));
```

---

## 3. Client Errors Versus Server Errors

The distinction between 4xx and 5xx matters a lot since a 4xx means the request itself needs fixing while a 5xx means the problem lives entirely on the server's own side.

```javascript
function whoShouldFix(status) {
    if (status >= 400 && status < 500) return "the client needs to fix the request";
    if (status >= 500) return "the server itself has a problem";
    return "no error occurred";
}
console.log(whoShouldFix(400));
console.log(whoShouldFix(500));
```

> **This Distinction Shapes How To Respond**
> 
> A 4xx typically means retrying the exact same request will fail again until something about it changes while a 5xx might succeed on a later retry since the problem was on the server rather than the request itself.

---

## 4. Reading A Status Code Through fetch

response.status gives the exact numeric code while response.ok is a convenient boolean that's true specifically for any status in the 2xx success range.

![status gives the exact code while ok checks the 2xx range specifically](../images/js-status-codes/1789455091315-560501757.png)

*ok is a convenient shortcut for the single most common check needed*

```javascript
function checkResponse(status) {
    let ok = status >= 200 && status < 300;
    console.log("status:", status, "ok:", ok);
}
checkResponse(200);
checkResponse(404);
```

> 💡 **An Analogy For Status Codes**
> 
> A status code is like a short universally understood signal flag raised at the end of a task rather than a full written report every single time. A quick glance at the flag's color alone tells you the general outcome before reading any further detail.

---

## 5. Redirection Codes In The 3xx Range

A 3xx status tells the client the requested resource is actually somewhere else and fetch normally follows a redirect automatically without any extra code needed at all.

```javascript
function isRedirect(status) {
    return status >= 300 && status < 400;
}
console.log(isRedirect(301));
console.log(isRedirect(200));
```

---

## 6. 401 Versus 403

401 Unauthorized means authentication itself is missing or invalid while 403 Forbidden means the client is properly authenticated but still isn't allowed to access that specific resource.

```javascript
function describeAuthError(status) {
    if (status === 401) return "not authenticated at all";
    if (status === 403) return "authenticated but not permitted";
    return "not an auth related error";
}
console.log(describeAuthError(401));
console.log(describeAuthError(403));
```

---

## 7. Building A Generic Response Handler

A reusable handler that checks the status range once and branches accordingly avoids repeating the same status code logic across every single API call in an application.

```javascript
function handleResponse(status) {
    if (status >= 200 && status < 300) return "success";
    if (status >= 400 && status < 500) return "client error";
    if (status >= 500) return "server error";
    return "other";
}
console.log(handleResponse(201));
console.log(handleResponse(404));
console.log(handleResponse(503));
```

---

## 8. A Quick Reference Table

| Code | Meaning |
|---|---|
| 200 | OK the request succeeded |
| 201 | Created a new resource was successfully created |
| 204 | No Content the request succeeded with nothing to return |
| 400 | Bad Request the request itself was malformed |
| 401 | Unauthorized authentication is required or failed |
| 403 | Forbidden the client is authenticated but not allowed |
| 404 | Not Found the requested resource doesn't exist |
| 500 | Internal Server Error the server failed unexpectedly |

---

## 9. Common Mistakes

- Assuming fetch itself rejects on a 4xx or 5xx status instead of checking response.ok
- Confusing 401 Unauthorized with 403 Forbidden which mean genuinely different things
- Treating every non 200 status as an identical generic failure
- Forgetting a 5xx might succeed on retry while a 4xx generally won't without changes

---

## 10. Key Takeaways

- A status code's first digit places it into one of five broad ranges
- 2xx means success 4xx means a client mistake and 5xx means a server failure
- response.status gives the exact code while response.ok checks the 2xx range
- 4xx and 5xx call for genuinely different kinds of response
- A handful of specific codes like 200 404 and 500 appear constantly in real work

