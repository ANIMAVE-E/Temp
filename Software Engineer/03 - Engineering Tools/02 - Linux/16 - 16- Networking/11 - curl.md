# curl

*Linux › 16: Networking*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/curl

`curl` makes HTTP requests from the command line. It is how you test an API, check whether a service is up and download things in a script.

---

## 1. Fetching Something

![curl printing to stdout and wget saving files](../images/curl/1785569602345-726773260.png)

```bash
curl https://example.com              # print the body
curl -o page.html https://example.com # save to a file
curl -O https://example.com/file.zip  # save using the remote name
curl -L https://example.com           # follow redirects
```

`-L` matters more than people expect. Without it, a URL that redirects returns a short redirect page rather than the content you wanted.

---

## 2. Checking a Service

```bash
curl -I https://example.com                    # headers only
curl -s -o /dev/null -w "%{http_code}\n" https://example.com
```

The second line prints just the status code. It is the standard health check in scripts, because it is easy to compare against 200.

---

## 3. A Real-Life Analogy

A browser with no window.

It makes the same request and receives the same response. There is no rendering, so what you see is exactly what the server sent.

---

## 4. Testing an API

```bash
curl -X POST https://api.example.com/users \
     -H "Content-Type: application/json" \
     -H "Authorization: Bearer $TOKEN" \
     -d '{"name":"Asha"}'
```

`-X` sets the method, `-H` adds a header and `-d` sends a body. Note that using `-d` implies POST, so the `-X` is often redundant.

---

## 5. Seeing What Happened

```bash
curl -v https://example.com       # the full exchange
curl -s https://example.com       # silent, no progress meter
curl -w "\nTime: %{time_total}s\n" -o /dev/null -s https://example.com
```

`-v` shows the request headers, the TLS handshake and the response headers. For debugging an API that returns an unexpected error, this is where the answer is.

---

## 6. Useful Flags

| Flag | Does |
|---|---|
| -s | Silent no progress output |
| -f | Fail with an error status on HTTP errors |
| -L | Follow redirects |
| -k | Skip certificate verification |
| --max-time | Give up after N seconds |
| -u | Send basic authentication |

```bash
curl -sfL --max-time 10 https://example.com/api > out.json
```

That combination is the right default in a script. Silent, fails properly on an error, follows redirects and cannot hang forever.

> **Be careful with -k**
> 
> It disables certificate checking entirely that removes the protection TLS was there to give. Fine for a self signed certificate on your own test box never right in production.

---

## 7. curl or wget

`curl` prints to standard output and speaks many protocols, which makes it the better fit for APIs and for pipelines.

`wget` saves files by default, retries on its own and can mirror a whole site. For downloading, it is usually the easier one.

---

