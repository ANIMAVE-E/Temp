# HTTP Headers and Security Headers

*Master High Level Design › Networking Fundamentals*

Source: https://algorithmxlr8.io/hld/http-headers-and-security-headers

A university in Ahmedabad hires a security firm to test its results portal before the semester results go live. The portal works well and passes every functional test. The security report still comes back with eleven findings.

None of the findings need a code rewrite. The portal is missing a handful of lines that it should send with every response. One finding shows a fake prize site loading the portal inside an invisible frame and tricking a student into clicking a button that changes their email address.

Those missing lines are **HTTP headers**. A few of them exist only to make the browser defend your users.

![A server response carries HSTS and CSP and frame-ancestors and nosniff and the browser enforces each one](../images/http-headers-and-security-headers/overview.png)

*Security headers are rules the browser enforces for you*

This topic covers what HTTP headers are and the ones that matter in system design. It then goes through the security headers every public website should send.

---

## 1. What Are HTTP Headers?

Every HTTP request and response carries headers. A header is a name and a value that describe the message or give instructions about it. The body carries the data and the headers carry everything about the data.

> 💡 **Think of a Courier Parcel**
> 
> A parcel has the item inside and a label outside. The label says who sent it and where it goes and whether it is fragile and whether a signature is needed.
> 
> The courier never opens the box. It reads the label and follows the instructions on it.
> 
> **Headers are the label on an HTTP message. Browsers and proxies and servers read the label and act on it without looking inside.**

### 1.1 Common Request Headers

The client sends these to tell the server about itself and what it wants.

| Header | Example | Purpose |
|---|---|---|
| Host | results.example.edu | Which website on the server is wanted |
| Authorization | Bearer token | Proves who the caller is |
| Accept | application/json | Formats the client can read |
| Accept-Encoding | gzip, br | Compression the client supports |
| Cookie | session=abc | Sends cookies set earlier |
| If-None-Match | An ETag value | Asks for the body only if it changed |

### 1.2 Common Response Headers

The server sends these to describe the body and tell the client what to do with it.

| Header | Example | Purpose |
|---|---|---|
| Content-Type | application/json | What kind of data the body holds |
| Cache-Control | max-age=300 | How long the response may be cached |
| Set-Cookie | session=abc | Stores a cookie in the browser |
| Location | /login | Where to go for a redirect |
| ETag | A version string | Lets the client check for changes cheaply |
| Retry-After | 30 | How long to wait after a 429 or 503 |

### 1.3 How Headers Travel

In HTTP/1.1 each header is a line of text such as Host followed by a colon and the value. In HTTP/2 and HTTP/3 headers are compressed with HPACK or QPACK so repeated headers such as cookies cost only a few bytes after the first request.

- **Names are case insensitive:** Content-Type and content-type mean the same thing. HTTP/2 sends all names in lowercase.
- **Size is limited:** most servers and proxies reject requests whose headers add up to more than a few kilobytes.
- **Custom headers:** teams can add their own such as a request ID. The old habit of starting custom names with X- is no longer recommended for new headers.
- **Proxies may change them:** load balancers often add or remove headers on the way through so the server may not see exactly what the browser sent.

---

## 2. Headers That Matter in System Design

Many design decisions show up as headers. Knowing them helps you explain how the parts of a system cooperate.

- **Caching:** Cache-Control and ETag decide what CDNs and browsers may store. The **HTTP Cache-Control** topic covers them in depth.
- **Tracing:** a request ID or a traceparent header follows a request through every service so logs can be joined.
- **Client address behind proxies:** X-Forwarded-For and Forwarded carry the original user IP past load balancers.
- **Rate limiting:** a 429 response with Retry-After tells clients when to try again.
- **Safe retries:** an Idempotency-Key header lets a server spot a repeated payment request.
- **Compression:** Accept-Encoding and Content-Encoding agree on gzip or Brotli to cut bytes.

### 2.1 Headers for APIs

APIs use a handful of headers that every backend engineer should know.

| Header | Direction | Purpose |
|---|---|---|
| Authorization | Request | Carries a bearer token or other credentials |
| Content-Type and Accept | Both | Say which format the body uses and which formats the client accepts |
| Idempotency-Key | Request | Lets the server spot a repeated write such as a payment retry |
| Rate limit headers | Response | Tell the client its limit and what is left and when it resets |
| Retry-After | Response | Tells the client when to try again after a 429 or 503 |
| Deprecation and Sunset | Response | Warn that an endpoint is going away and give the date |

GitHub for example returns its rate limit details in headers on every API response. Clients can slow down before they hit the limit instead of after.

---

## 3. Security Headers

Security headers are instructions to the browser. They switch on protections that browsers already have but do not apply unless the site asks. They cost almost nothing and close whole classes of attacks.

| Header | Example Value | What It Stops |
|---|---|---|
| Strict-Transport-Security | max-age=31536000; includeSubDomains | Plain HTTP visits and SSL stripping |
| Content-Security-Policy | default-src 'self'; script-src 'self' | Injected scripts from XSS |
| CSP frame-ancestors | frame-ancestors 'none' | Clickjacking through hidden frames |
| X-Content-Type-Options | nosniff | Browsers guessing a file is a script |
| Referrer-Policy | strict-origin-when-cross-origin | Leaking full URLs to other sites |
| Permissions-Policy | camera=(), geolocation=() | Pages using features they should not |

### 3.1 HSTS

Strict-Transport-Security tells the browser to use only HTTPS for this site for the given number of seconds. Even if a user types the address without https the browser upgrades it before sending anything.

This defeats SSL stripping where an attacker on public Wi-Fi keeps the victim on plain HTTP. A value of 31536000 seconds keeps the rule for one year.

HSTS has one gap. The browser learns the rule only after its first visit over HTTPS. The very first visit can still be attacked. Sites close this gap by joining the **HSTS preload list** that ships inside browsers. Adding **includeSubDomains** applies the rule to every subdomain so test and admin sites must also support HTTPS before you turn it on.

### 3.2 Content Security Policy

CSP lists where scripts and styles and images may load from. If an attacker manages to inject a script tag into a page the browser refuses to run it because the source is not on the list.

![The browser checks whether a script source is in script-src and runs it or blocks it and sends a violation report](../images/http-headers-and-security-headers/csp.png)

*How a browser applies a Content Security Policy*

A policy is made of directives. Each directive controls one kind of resource.

| Directive | Controls | Example Value |
|---|---|---|
| default-src | The fallback for every kind not listed | 'self' |
| script-src | Allowed JavaScript sources | 'self' and a CDN host |
| style-src | Allowed CSS sources | 'self' |
| img-src | Allowed image sources | 'self' and an image CDN |
| connect-src | Where scripts may send requests | 'self' and the API host |
| frame-ancestors | Which sites may frame this page | 'none' |

Inline scripts are the hard part. Instead of allowing every inline script a strict policy gives each allowed script a random **nonce** that changes on every page load or lists the hash of its content. An injected script has neither so it never runs.

A strict CSP is the strongest defence against cross site scripting. It needs care because inline scripts and third party widgets must be listed or moved. A safe rollout follows a few steps.

1. Send the policy as **Content-Security-Policy-Report-Only** so nothing is blocked yet.
2. Collect violation reports for a week or two and fix or list the real sources.
3. Switch to the enforcing header once reports show only attacks or junk.
4. Keep reports on so new violations show up after every release.

### 3.3 Framing Protection

Clickjacking hides your page inside an invisible frame on another site. The victim thinks they are clicking the other site but they are really clicking buttons on yours.

The modern defence is the CSP rule **frame-ancestors 'none'** or a list of trusted parents. The older X-Frame-Options header with the value DENY does the same job and is still sent for old browsers.

![A fake prize site tries to load the results portal in a hidden frame and the browser refuses because of frame-ancestors](../images/http-headers-and-security-headers/clickjacking.png)

*frame-ancestors stops a clickjacking attempt*

### 3.4 Cookie Flags

Session cookies need their own protection through flags on the Set-Cookie header.

- **Secure:** the cookie is sent only over HTTPS.
- **HttpOnly:** JavaScript cannot read the cookie so an XSS bug cannot steal the session.
- **SameSite:** the browser does not send the cookie on most cross site requests which blocks many CSRF attacks.

SameSite has three values. **Strict** never sends the cookie from another site. **Lax** sends it only when the user clicks a normal link to your site and is the default in modern browsers. **None** sends it everywhere and must be paired with Secure. A cookie whose name starts with **__Host-** must also be Secure and cannot be shared with subdomains which makes it harder to steal or overwrite.

The old X-XSS-Protection header is no longer useful. Modern browsers removed the feature it controlled so CSP is the right tool now.

---

## 4. A Worked Example

The portal team adds five headers at the load balancer and reruns the attacks from the security report.

> 💡 **Dry Run**
> 
> - **Plain HTTP visit:** a student types the address without https on cafe Wi-Fi. HSTS was seen on an earlier visit so the browser goes straight to HTTPS.
> - **Clickjacking:** the fake prize site frames the portal. The response carries frame-ancestors 'none' so the browser shows an empty frame.
> - **Stored XSS:** a comment field lets an attacker save a script tag. CSP allows scripts only from the portal itself so the injected script never runs.
> - **Cookie theft:** even if a script did run the session cookie is HttpOnly so JavaScript cannot read it.
> - **MIME confusion:** an uploaded text file is requested as a script. nosniff makes the browser trust the text content type and refuse to run it.

| Finding From the Report | Header Added | Result |
|---|---|---|
| Site reachable over plain HTTP | Strict-Transport-Security | Fixed |
| Portal can be framed | frame-ancestors 'none' | Fixed |
| Injected scripts can run | Content-Security-Policy | Fixed |
| Session cookie readable by scripts | HttpOnly and Secure and SameSite | Fixed |
| Uploads can be run as scripts | X-Content-Type-Options | Fixed |

The headers did not fix the XSS bug in the comment field. That still needs input escaping. They made sure the bug could not hurt students while the team fixed it. Security headers are a second line of defence and not a replacement for safe code.

---

## 5. Where to Set Them

Headers can be added in two places and many teams use both.

| Place | Good For | Watch Out For |
|---|---|---|
| CDN or load balancer | One consistent policy for every service | Per page CSP rules are hard to manage here |
| Application middleware | Per page CSP and cookie flags | Every service must remember to add them |

A common pattern sets HSTS and nosniff and Referrer-Policy at the edge and lets each application send its own CSP. Libraries such as Helmet for Node.js add sensible defaults in one line.

---

## 6. Testing Your Headers

Headers are easy to check and they should be checked after every infrastructure change.

- **Browser developer tools:** the network tab shows every request and response header.
- **curl:** running curl -I with a URL prints the response headers from the command line.
- **Online scanners:** tools such as Mozilla Observatory grade a site's security headers and explain what is missing.
- **Automated tests:** a test in the deploy pipeline can fail the release if a required header disappears.

---

## 7. Common Mistakes

Headers look simple and that is exactly why teams get them wrong.

- **Trusting X-Forwarded-For blindly:** any client can send it. Only trust the value added by your own proxy.
- **Leaking versions:** Server and X-Powered-By headers that reveal exact software versions help attackers pick an exploit.
- **Turning on HSTS preload too early:** browsers hard code the rule and removing a domain takes months.
- **A CSP that allows unsafe-inline scripts:** it looks like protection but lets most XSS through.
- **Giant cookies:** every request carries them and most servers reject headers above a few kilobytes.

---

## 8. Questions Interviewers Ask

Headers come up when a design touches caching or tracing or security. These answers cover the usual questions.

- **How does a server tell browsers and CDNs what to cache?** Cache-Control on the response sets the lifetime and an ETag lets clients check for changes cheaply.
- **How do you trace one request across services?** Add a request ID or traceparent header at the edge and pass it to every service.
- **How do you protect against XSS?** Escape output first. Then add a strict Content Security Policy and HttpOnly cookies as a second line of defence.
- **What is clickjacking and how do you stop it?** Hiding your page in an invisible frame on another site. CSP frame-ancestors or X-Frame-Options stops it.
- **Why can't you trust X-Forwarded-For?** Any client can set it. Only the value added by your own proxy is reliable.

> **Golden Rule**
> 
> Send security headers from day one on every public response. They are a few lines of config and they turn many bugs from a breach into a non event.

---

## 9. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Headers | Name and value pairs that describe a request or response |
| Caching headers | Cache-Control for lifetime and an ETag for cheap checks |
| Tracing | A request ID passed through every service |
| HSTS | Always use HTTPS and join the preload list to protect the first visit |
| CSP | Allow scripts only from listed sources with nonces for inline ones |
| CSP rollout | Report only first then enforce |
| Framing | frame-ancestors none or X-Frame-Options DENY |
| nosniff | Browsers trust the declared content type |
| Cookies | Secure and HttpOnly and SameSite |
| Trust | Only trust client IP headers added by your own proxy |
