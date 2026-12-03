# curl

*Linux › Networking Basics on Linux*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-curl

Diya ran the DevOps side of a cloud kitchen brand in Hyderabad that took about 40,000 online orders a day. The CI pipeline had one safety check after every deploy: `curl -s https://api.example.com/health`. If the step was green, the deploy was done. One Friday at 12:30 PM, right at the lunch rush, a release went out with a missing environment variable on two of the four backend servers.

The pipeline stayed green. The load balancer still sent traffic to the broken servers, and they answered with *502 Bad Gateway*. For 18 minutes about half of all order requests failed, roughly 1,100 orders worth ₹4.4 lakh, until a manager noticed the drop on the sales dashboard. The curl check had passed every time, because by default curl treats a 502 page as a perfectly successful download.

![Map of this topic. A black header node named curl points to six parts. What curl does, requests from the terminal. Exit codes and -f, why green can lie. Reading -v output, DNS, TLS and headers. Talking to APIs, POST, headers and tokens. Timing a request, -w and --resolve. And interview questions, what they really ask.](../images/linux-curl/1796022488284-683544635.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What curl Actually Does

> 💡 **In one line**
> 
> curl is a command line tool that sends a request to a URL over HTTP, HTTPS and many other protocols, and prints what the server sends back, so you can test, debug and script any web service from a terminal.

curl stands for client URL. It is built on **libcurl**, the same library used inside countless apps and devices. By default it sends a GET request and writes the response body to standard output. It is preinstalled on Ubuntu, RHEL, Amazon Linux and macOS, and most container base images either include it or install it with one package.

For a DevOps engineer, curl is how you check health endpoints, call cloud and CI APIs, test load balancers, debug TLS certificates and write smoke tests. It shows you the raw truth of what a server returns, without a browser's cache, cookies or automatic retries in the way.

---

## 2. How a curl Request Travels

Every HTTPS request goes through the same stages, and curl can time each one.

![Stages of one curl request in two rows. First row: DNS lookup, timed by time_namelookup. TCP connect, timed by time_connect. TLS handshake, timed by time_appconnect, in yellow. Second row: request sent and the server works on it, until the first byte arrives at time_starttransfer, in yellow. Body received, at time_total, in black.](../images/linux-curl/1796022489096-41324662.png)

*Each stage has its own timer, so you can see exactly where the slowness lives.*

```bash
curl -s -o /dev/null -w 'dns        %{time_namelookup}\nconnect    %{time_connect}\ntls        %{time_appconnect}\nfirst byte %{time_starttransfer}\ntotal      %{time_total}\ncode       %{http_code}\n' https://api.example.com/health
```

*-o /dev/null throws the body away and -w prints the timers after the transfer. All times are seconds from the start.*

```plaintext
dns        0.004
connect    0.011
tls        0.038
first byte 0.164
total      0.165
code       200
```

Read the gaps. Here TLS finished at 38 ms, but the first byte came at 164 ms, so the server spent about 126 ms thinking. A slow DNS or connect number points at the network instead of the app.

---

## 3. Your First Requests and the -v Output

`-v` (verbose) prints the whole conversation. Lines starting with `*` are curl's own notes, `>` is what you sent and `<` is what came back. The output below is trimmed, from curl 8.5 on Ubuntu 24.04; your addresses and dates will differ.

```bash
curl -v https://api.example.com/health
```

```plaintext
*   Trying 203.0.113.20:443...
* Connected to api.example.com (203.0.113.20) port 443
* ALPN: curl offers h2,http/1.1
* SSL connection using TLSv1.3 / TLS_AES_128_GCM_SHA256 / X25519 / RSASSA-PSS
* ALPN: server accepted h2
* Server certificate:
*  subject: CN=api.example.com
*  start date: Oct  2 00:00:00 2026 GMT
*  expire date: Dec 31 23:59:59 2026 GMT
*  issuer: C=US; O=Let's Encrypt; CN=R11
*  SSL certificate verify ok.
> GET /health HTTP/2
> Host: api.example.com
> User-Agent: curl/8.5.0
> Accept: */*
>
< HTTP/2 200
< content-type: application/json
< content-length: 15
<
{"status":"ok"}
```

In one screen you learn the IP curl connected to, the TLS version, the certificate's expiry date, the HTTP version and every header. Use `-I` to fetch only the headers with a HEAD request, or `-i` to print headers above the body.

#### Checking a redirect

Redirects are a classic source of confusion after a TLS or domain change. Ask for headers only, and curl shows the redirect instead of silently following it.

```bash
curl -sI http://api.example.com/health
```

*A plain HTTP request to a site that should push everyone to HTTPS.*

```plaintext
HTTP/1.1 301 Moved Permanently
Server: nginx
Content-Type: text/html
Content-Length: 162
Location: https://api.example.com/health
```

The `Location` header shows where the client is sent next. Add `-L` to follow it, and `-v` with `-L` to watch every hop, which is how you spot a redirect loop between a load balancer and the app.

---

## 4. The Flags You Will Actually Use

| Flag | What it does | Typical use |
|---|---|---|
| -s / -S | Silent; -S still shows errors | Scripts: use -sS together |
| -f | Exit with code 22 on HTTP 400 or above | Health checks and smoke tests |
| -o file / -O | Save to a file / keep the remote name | Downloading artifacts |
| -L | Follow redirects | URLs that answer 301 or 302 |
| -X POST | Set the request method | PUT, PATCH, DELETE calls |
| -H 'Name: value' | Add a request header | Auth tokens, content type |
| -d / --json | Send a body; --json also sets JSON headers | Calling REST APIs |
| --max-time 10 | Give up on the whole request after 10 s | Never hang a pipeline |
| --retry 3 | Retry temporary failures | Services that are still starting |
| -w '%{http_code}' | Print values after the transfer | Status codes and timings |
| --resolve host:443:IP | Use this IP for that host name | Test a server before DNS points to it |
| -k | Skip certificate checks | Almost never; only for a throwaway lab |

> **Note**
> 
> `-k` turns off the protection that makes HTTPS worth using. If a certificate check fails, fix the certificate or point curl at the right CA bundle with `--cacert`.

---

## 5. Talking to APIs

Most cloud, CI and internal APIs take JSON and a token in a header. Keep tokens in environment variables, never typed into the command, so they do not land in shell history or logs.

```bash
curl -sS -X POST https://api.example.com/v1/orders \
  -H "Authorization: Bearer $API_TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"item": "veg biryani", "qty": 2}'
```

*A POST with a JSON body. The backslashes continue the command on the next line.*

```plaintext
{"id":"ord_81723","status":"accepted","eta_minutes":32}
```

Since curl 7.82, `--json` does the same with less typing: it sets the body, the Content-Type and the Accept header. Pipe the result to `jq` to pull out one field.

```bash
curl -fsS --json '{"item": "veg biryani", "qty": 2}' -H "Authorization: Bearer $API_TOKEN" https://api.example.com/v1/orders | jq '.id'
```

```plaintext
"ord_81724"
```

---

## 6. Exit Codes and Why -f Matters

This is the lesson Diya learned the hard way. Without `-f`, any complete HTTP response counts as success, even a 500 or 502.

```bash
curl -s -o /dev/null https://api.example.com/health; echo "exit=$?"
curl -fsS -o /dev/null https://api.example.com/health; echo "exit=$?"
```

*The same broken endpoint, first without -f and then with it.*

```plaintext
exit=0
curl: (22) The requested URL returned error: 502
exit=22
```

The exit code tells you which stage failed, which is far more useful than "it did not work".

![Ladder of curl exit codes in two rows, starting from curl failed, read the exit code, shown in black. Exit 6, could not resolve, means DNS or a typo. Exit 7, cannot connect, means the port is closed or blocked. Second row: exit 28, timed out, in yellow, means packets were dropped or the server is too slow. Exit 35 or 60, TLS, a problem with the handshake or certificate. Exit 22, HTTP error, in yellow, means a status of 400 or above, and appears only with -f.](../images/linux-curl/1796022489784-420690871.png)

*Each exit code points at one stage of the request.*

```plaintext
curl: (6) Could not resolve host: api.exmaple.com
curl: (7) Failed to connect to 10.0.3.14 port 8080 after 2 ms: Couldn't connect to server
curl: (28) Operation timed out after 10002 milliseconds with 0 bytes received
curl: (60) SSL certificate problem: unable to get local issuer certificate
```

*Typical messages for each code, as curl 8 prints them.*

Use `--fail-with-body` instead of `-f` when you also want to see the error page the server sent back.

---

## 7. Diya's Incident, Replayed Properly

After the post mortem, Diya rebuilt the smoke test. The goal: no deploy is green unless every backend answers 200 on its own.

```bash
#!/usr/bin/env bash
set -euo pipefail

backends=("10.0.3.14" "10.0.3.15" "10.0.4.21" "10.0.4.22")
failed=0

for ip in "${backends[@]}"; do
  if result=$(curl -fsS --retry 3 --retry-all-errors --retry-delay 2 --max-time 5 \
    -o /dev/null -w '%{http_code} %{time_total}s' "http://$ip:8080/health"); then
    echo "ok   $ip $result"
  else
    echo "FAIL $ip"
    failed=1
  fi
done

exit "$failed"
```

*smoke.sh checks each backend directly, retries while the app starts, and exits 1 if any backend fails.*

```plaintext
ok   10.0.3.14 200 0.021s
ok   10.0.3.15 200 0.019s
curl: (22) The requested URL returned error: 502
FAIL 10.0.4.21
curl: (22) The requested URL returned error: 502
FAIL 10.0.4.22
```

*What the Friday deploy would have printed. The pipeline step fails and the rollback job runs.*

1. **Check each backend:** hit every server's `/health` directly, not only the load balancer, so one bad node cannot hide behind good ones.
2. **Fail on HTTP errors:** `-f` turns 502 into exit code 22, which fails the pipeline step.
3. **Never hang:** `--max-time 5` caps each attempt.
4. **Allow a slow start:** `--retry 3 --retry-all-errors` gives a booting app a few seconds.
5. **Check the public path too:** after the backends, `curl -fsS https://api.example.com/health` confirms DNS, TLS and the load balancer.
6. **Test before DNS changes:** for a new load balancer, `curl -fsS --resolve api.example.com:443:203.0.113.45 https://api.example.com/health` tests it with the real host name and certificate first.

The next release with a bad config failed the smoke step in 14 seconds and rolled back automatically. Customers never saw a single 502.

> 💡 **What changed**
> 
> Diya stopped trusting curl's default idea of success. With -f, a time limit, retries and one check per backend, the pipeline finally tested what customers actually experience.

---

## 8. Common Myths

**✅ Pros**

- Reality: without -f, curl exits 0 for a 500 or 502 response.
- Reality: curl does not follow redirects unless you pass -L.
- Reality: -k hides real certificate problems that users will hit.
- Reality: curl has no default total timeout, so set --max-time yourself.

**❌ Cons**

- Myth: if curl exits 0, the endpoint is healthy.
- Myth: curl behaves like a browser and follows redirects on its own.
- Myth: -k is a harmless fix for certificate errors.
- Myth: curl gives up quickly if a server stops responding.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Health check without -f | 502 and 500 pages pass as success | Use curl -fsS |
| Using -s alone | Errors vanish, logs say nothing | Use -sS so errors still print |
| Typing tokens into the command | Secrets end up in shell history and CI logs | Read them from environment variables |
| No --max-time in pipelines | A stuck server hangs the job for an hour | Always set --max-time |
| Adding -k to make errors go away | Broken or fake certificates go unnoticed | Fix the chain or use --cacert |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you check an endpoint in a CI pipeline? | curl -fsS with --max-time, --retry and a non zero exit on failure |
| curl returns 0 but the site is down. Why? | No -f, so HTTP errors still count as success |
| How do you find where a request is slow? | -w with time_namelookup, time_connect, time_appconnect, time_starttransfer |
| How do you test a server before DNS points to it? | --resolve host:port:IP keeps the host name and certificate |
| What does -k do and when is it okay? | Skips certificate checks; only in a throwaway lab |

#### A weak answer and a strong one

> I run curl on the health URL, and if it returns something the service is up.

> I use curl -fsS with --max-time and a few retries, so any HTTP error, timeout or TLS failure gives a non zero exit and fails the pipeline. I check each backend directly as well as the load balancer, because one bad node can hide behind healthy ones. If it is slow, -w with the timing variables tells me whether DNS, TLS or the app is the problem.

The strong answer knows curl's default behaviour, builds a check that cannot pass by accident and explains how to debug slowness.

---

## 11. Try This Today

Use WSL, a Multipass VM or a free tier Ubuntu instance. Plan 20 minutes.

- **Verbose:** run `curl -v https://example.com -o /dev/null` and find the TLS version and certificate expiry.
- **Exit codes:** run `curl -s -o /dev/null https://httpbin.org/status/502; echo $?`, then add `-f` and compare.
- **Timing:** use the `-w` timing command from section 2 on three different sites and compare where the time goes.
- **POST:** send `curl -sS --json '{"name":"test"}' https://httpbin.org/post` and read the echoed body.
- **Script:** save `smoke.sh`, point it at a local `python3 -m http.server 8080` and run `shellcheck` on it.

---

## 12. Key Takeaways

- curl sends requests from the terminal and shows exactly what a server returns.
- Without -f, curl exits 0 even for 500 and 502; scripts should use curl -fsS.
- -v shows DNS, TLS, the certificate and every header; -w times each stage of the request.
- Always set --max-time in pipelines, and keep tokens in environment variables.
- --resolve tests a new server with the real host name before DNS changes.
- Next up is **wget**, which focuses on downloading files, resuming large transfers and mirroring sites from the command line.
