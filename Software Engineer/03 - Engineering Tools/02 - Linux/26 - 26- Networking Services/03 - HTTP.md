# HTTP

*Linux › 26: Networking Services*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/http

HTTP is the protocol behind the web. It is plain text, request and response, and simple enough to speak by hand.

---

## 1. A Request and a Response

![A browser requesting a page and the server responding](../images/http/1785571018856-521409286.png)

```bash
curl -v http://example.com
> GET / HTTP/1.1
> Host: example.com
<
< HTTP/1.1 200 OK
< Content-Type: text/html
```

A method, a path, some headers. The response is a status code, headers and a body. That is the entire protocol.

---

## 2. Methods

| Method | Means |
|---|---|
| GET | Fetch something no side effects |
| POST | Send data usually creating something |
| PUT | Replace something |
| DELETE | Remove something |
| HEAD | Headers only no body |

```bash
curl -I https://example.com          # HEAD
curl -X POST -d 'a=1' https://api.example.com
```

---

## 3. Status Codes

| Range | Means |
|---|---|
| 2xx | Success |
| 3xx | Redirect look elsewhere |
| 4xx | The client got it wrong |
| 5xx | The server got it wrong |

The 4xx and 5xx split matters when something is broken. A 404 is your URL and a 502 is the server, and they need different people to fix them.

---

## 4. A Real-Life Analogy

Ordering by post.

You send a form stating what you want. Something comes back with a note saying here it is, or we moved, or that item does not exist.

---

## 5. It Is Stateless

Each request stands alone. The server does not remember the previous one.

Cookies and tokens exist to work around that, by having the client send something on every request that identifies the session.

```bash
curl -c cookies.txt -b cookies.txt https://example.com/login
```

---

## 6. Never Over the Internet

HTTP is unencrypted. Passwords, session cookies and page contents are all readable by anyone on the path.

Modern browsers mark it as not secure and increasingly refuse features on it. It is still fine for a service listening on localhost or behind a load balancer that terminates TLS.

---

## 7. Debugging

```bash
curl -v https://example.com
curl -s -o /dev/null -w "%{http_code} %{time_total}s\n" https://example.com
sudo tail -f /var/log/nginx/access.log
```

The access log is where you confirm a request even reached the server. If it is not there, the problem is DNS, the firewall or a proxy in front.

---

