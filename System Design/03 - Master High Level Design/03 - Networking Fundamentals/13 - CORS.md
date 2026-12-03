# CORS

*Master High Level Design › Networking Fundamentals*

Source: https://algorithmxlr8.io/hld/cors

Sana is building the web app for a food delivery startup in Lucknow. The website lives on app.cityfood.in and the API lives on api.cityfood.in. She tests the order API in Postman and it works the first time.

She wires it into the website and clicks Place Order. Nothing happens. The browser console shows a red line that says the request was blocked by CORS policy. The API logs show that the server even received the request and answered it.

So the server answered but the browser refused to hand the answer to her code. That refusal is the browser protecting the user and **CORS** is how a server tells the browser it is fine to share.

![The browser checks whether a request is cross origin and whether it needs a preflight and then whether the reply allows the origin](../images/cors/overview.png)

*How a browser decides what to do with a cross origin request*

This topic explains the browser rule that blocks cross origin reads and how CORS relaxes it safely. It also covers the mistakes that make CORS either useless or dangerous.

---

## 1. The Same Origin Policy

Browsers follow a rule called the **same origin policy**. JavaScript loaded from one origin cannot read responses from a different origin unless that origin allows it.

An origin is the combination of three parts. They are the scheme and the host and the port. If any one of them changes the origin changes. Here is how other addresses compare with https://app.cityfood.in.

| What Changed | Example | Same Origin? |
|---|---|---|
| Only the path | app.cityfood.in/menu | Yes |
| The scheme | http instead of https | No |
| The host | api.cityfood.in | No |
| The port | port 8443 instead of 443 | No |
| Subdomain removed | cityfood.in | No |

Without this rule any website you visit could quietly call your bank or email in the background using your cookies and read the replies. This rule stops a random site from reading your private data.

Picture an attack without the rule. You are logged in to your bank in one tab. In another tab you open a page that promises free cricket tickets. That page runs a script that calls the bank API. The browser may attach your bank cookies because the request goes to the bank. Cookies set with SameSite=None travel on such requests. If the script could read the reply it would see your balance and account details.

![An evil page asks the browser to fetch a bank balance and the browser sends it with cookies but hides the response from the evil page](../images/cors/protects.png)

*The browser hides another origin's response from the page*

The bank still receives the request but the page never sees the answer. That is the whole point of the rule and CORS is the controlled way to relax it for origins you trust.

> 💡 **Think of a Hostel Visitor Desk**
> 
> A college hostel does not let visitors walk in and read any room's letters. The desk only lets in people the resident has named on an approved list.
> 
> The letters still arrive at the hostel. What matters is who is allowed to take them away.
> 
> **The browser is the visitor desk. CORS headers are the approved list that the server gives to the desk.**

---

## 2. How CORS Works

CORS stands for Cross Origin Resource Sharing. The server uses response headers to say which other origins may read its responses. The browser enforces the decision.

### 2.1 Simple Requests

Some requests are treated as simple. They use GET or HEAD or POST with only basic headers and a basic content type such as a plain form. For these the browser sends the request straight away with an **Origin** header.

When the response comes back the browser looks for **Access-Control-Allow-Origin**. If it matches the page origin the code gets the response. If it is missing the browser hides the response from the code.

The rules for a simple request are strict. Everything below must be true or the browser sends a preflight first.

| Rule | Allowed Values |
|---|---|
| Method | GET or HEAD or POST |
| Extra headers set by the page | Only Accept and Accept-Language and Content-Language and Content-Type |
| Content-Type | Only form data or multipart form data or plain text |

This explains a common surprise. A POST with a JSON body is not simple because application/json is not on the list. Neither is any request with an Authorization header. Most modern API calls therefore trigger a preflight.

### 2.2 Preflight Requests

Many real API calls are not simple. A JSON body or an Authorization header or a PUT or DELETE method all count as non simple. Before sending such a request the browser asks permission with an **OPTIONS** request called a preflight.

![The browser sends an OPTIONS preflight and only after the API allows it sends the real POST](../images/cors/preflight.png)

*A preflight request asks permission before the real call*

| Preflight Header | Sent By | Meaning |
|---|---|---|
| Origin | Browser | Which site is asking |
| Access-Control-Request-Method | Browser | The method the real request will use |
| Access-Control-Request-Headers | Browser | Extra headers the real request will carry |
| Access-Control-Allow-Origin | Server | Which origin may read responses |
| Access-Control-Allow-Methods | Server | Methods that are allowed |
| Access-Control-Allow-Headers | Server | Headers that are allowed |
| Access-Control-Max-Age | Server | How many seconds the browser may cache this answer |

Browsers cap how long they cache a preflight. Chrome keeps it for at most 2 hours. A sensible Max-Age saves a round trip on every call after the first.

### 2.3 Cookies and Credentials

By default cross origin requests do not carry cookies. If the frontend needs them it must ask for credentials and the server must reply with **Access-Control-Allow-Credentials: true**.

With credentials the server must name the exact origin. The wildcard value * is not accepted. If the server picks the origin from a list it should also send **Vary: Origin** so caches do not serve one origin's answer to another.

### 2.4 Reading Response Headers

Even when a cross origin response is allowed JavaScript can only read a short list of safe response headers such as Content-Type and Cache-Control. A custom header such as a request ID or a rate limit header stays hidden unless the server lists it in **Access-Control-Expose-Headers**. Many teams lose an hour wondering why a header visible in the network tab is missing in their code.

---

## 3. Implementing CORS on the Server

Most frameworks have a CORS library but it helps to know what it must do on every request.

1. Read the Origin header from the request.
2. Check it against an exact allow list such as the production site and the staging site.
3. If it matches set the allow origin header to that exact origin plus a Vary: Origin header.
4. Add Access-Control-Allow-Credentials only if the frontend really sends cookies.
5. Answer OPTIONS preflights early before authentication runs and reply 204 with the allowed methods and headers and a Max-Age.
6. If the origin does not match send no CORS headers at all and let the browser block the response.

Never put the value null in your allow list. Sandboxed frames and local files send Origin: null so allowing it lets pages you do not control read your responses.

---

## 4. A Worked Example

Let us fix Sana's order call. The page on https://app.cityfood.in sends a POST to https://api.cityfood.in/orders with a JSON body and a login token.

> 💡 **Dry Run**
> 
> - **The browser checks the request:** JSON and an Authorization header make it non simple so a preflight is needed.
> - **Preflight goes out:** OPTIONS /orders with the app origin and the requested method POST and the requested headers authorization and content-type.
> - **First server attempt:** the auth middleware rejects the OPTIONS call with 401 because preflights never carry the token. The browser stops here.
> - **Fix one:** let OPTIONS requests pass the auth check and answer them with 204 and the allow headers.
> - **Second server attempt:** the API replies with Allow-Credentials true and the wildcard for Allow-Origin. The browser refuses because a wildcard is not allowed with credentials.
> - **Fix two:** echo the exact origin after checking it against an allow list and add Vary: Origin.
> - **Final run:** the preflight passes and the POST returns 201 and the page shows the order.

| Attempt | What the Server Sent | Browser Result |
|---|---|---|
| No CORS headers | Nothing extra | Blocked |
| Auth on OPTIONS | 401 to the preflight | Blocked |
| Wildcard with credentials | Allow-Origin * and Allow-Credentials true | Blocked |
| Exact origin from an allow list | Allow-Origin set to the app origin and Vary: Origin | Works |

Postman worked from the start because it is not a browser. It does not enforce that browser rule at all. That fact matters for the next section.

---

## 5. What CORS Does Not Do

CORS is often misunderstood as a server security feature. It is a browser feature that protects users.

- **It does not protect your API from other clients:** curl and scripts and mobile apps ignore CORS completely. Real protection needs authentication and authorization.
- **It does not stop requests from being sent:** simple requests still reach the server. CORS only decides whether the page can read the reply.
- **It is not CSRF protection:** a simple form POST from another site still reaches your server with cookies. Use SameSite cookies and CSRF tokens.

---

## 6. Debugging CORS Errors

CORS errors are confusing because the code gets almost no information. The browser hides the details from JavaScript on purpose so a malicious page cannot learn about other sites.

- **Read the console:** the browser console names the missing or wrong header in plain words.
- **Check the network tab:** look for the OPTIONS request first. A 401 or 404 or 500 on the preflight is the most common cause.
- **Compare origins exactly:** a trailing slash or http instead of https or a different port all count as a different origin.
- **Remember the code sees nothing:** fetch fails with a generic network error and no status code. Do not trust error handling that reads the status.
- **Test with curl:** send an OPTIONS request with an Origin header and see exactly which headers the server returns.

### 6.1 WebSockets Are Not Covered

CORS rules do not apply to WebSocket connections. A page from any site can open a WebSocket to your server and the browser sends the user's cookies with it. If the server trusts those cookies an attacker page can act as the user. This is called cross site WebSocket hijacking.

The fix is for the server to check the Origin header of every WebSocket handshake itself and reject origins that are not on its allow list. Tokens sent in the first message instead of cookies also help.

---

## 7. Designing Around CORS

CORS adds a preflight round trip and configuration that can fail. Good designs often avoid it or keep it tidy.

- **Use one origin:** serve the website and the API from the same domain such as cityfood.in and cityfood.in/api through a reverse proxy. No CORS is needed at all.
- **Handle CORS in one place:** configure it at the API gateway instead of in every service.
- **Keep an allow list:** list the exact origins such as the production site and staging site.
- **Cache preflights:** set Access-Control-Max-Age so browsers do not repeat them on every call.

---

## 8. Common Mistakes

Most CORS bugs come from copying a quick fix from a forum.

- **Reflecting any origin with credentials:** echoing whatever Origin arrives lets any website read logged in users' data. This is a serious security hole.
- **Wildcard with cookies:** browsers reject it so the app breaks in a confusing way.
- **Blocking OPTIONS:** auth or firewall rules that reject OPTIONS break every preflight.
- **Forgetting Vary: Origin:** a CDN may cache one origin's CORS answer and serve it to another.
- **Fixing CORS in the browser:** disabling security in a local browser hides the bug until production.

---

## 9. Questions Interviewers Ask

CORS comes up when a design has a separate frontend domain. These answers cover the usual questions.

- **What is an origin?** The scheme and host and port together. Changing any one of them makes a different origin.
- **Why does the browser block the response and not the request?** Simple requests are still sent. The browser protects the user by hiding the answer from the page unless the server allows it.
- **When is a preflight sent?** For anything that is not simple such as JSON bodies or an Authorization header or PUT and DELETE methods.
- **Can you use a wildcard with cookies?** No. With credentials the server must name the exact origin and also send Vary: Origin.
- **Does CORS protect an API from bots?** No. Only browsers enforce it. Use authentication and rate limiting for real protection.

> **Golden Rule**
> 
> CORS is decided by the server and enforced by the browser. Allow only the exact origins you trust and never treat CORS as a replacement for authentication.

---

## 10. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Origin | Scheme and host and port |
| Same origin policy | Pages cannot read responses from other origins by default |
| CORS | Server headers that allow chosen origins to read responses |
| Simple request | GET or HEAD or POST with basic headers and basic content types |
| Preflight | OPTIONS request before non simple calls and cached with Max-Age |
| Credentials | Exact origin plus Allow-Credentials plus Vary: Origin |
| Custom headers | List them in Access-Control-Expose-Headers to read them |
| Never allow | Any origin with credentials or the null origin |
| Not protection | curl and bots ignore CORS and it does not stop CSRF |
| Avoid it | Serve the app and the API from one origin |
