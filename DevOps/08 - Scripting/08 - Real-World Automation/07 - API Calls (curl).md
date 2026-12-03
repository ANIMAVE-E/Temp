# API Calls (curl)

*Scripting › Real-World Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-api-calls-curl

Sia was an SRE at a fintech company in Gurugram that processed UPI payments for about 300 online stores. The deploy pipeline had one safety step: after new servers came up, it ran `curl https://payments.internal.example.in/health && echo healthy`, and if that passed, it shut down the old servers.

One Tuesday a release shipped with a wrong database password. The new servers answered every health check with *503 Service Unavailable*. The pipeline printed "healthy" anyway, terminated the old servers, and for 12 minutes about 2,000 customers saw a broken payment page. Sia spent the evening reading the pipeline log and found the cause in one line. By default, `curl` exits with 0 for any HTTP response, even a 503. It only fails when it cannot connect at all.

A week earlier the same pipeline had hung for 40 minutes because a status API stopped responding and curl had no timeout. Two small flags would have prevented both problems. This topic is about calling APIs from scripts the way production needs, and it ends with the script Sia wrote that night.

![Map of this topic. A black header node API Calls (curl) points to six parts. HTTP basics, methods and status codes. Failures and retries, --fail, timeouts and --retry. GET requests with -s, -i and -v. Deploy check script, health, rollback and notify. Sending data and auth, --json, -d and tokens. And interview questions, what they really ask.](../images/scripting-api-calls-curl/1796026280308-153130371.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an API Call Is

> 💡 **In one line**
> 
> An API call is an HTTP request that one program sends to another program's URL, with a method, headers and sometimes a body, and gets back a status code, headers and usually JSON; curl is the command line tool that sends these requests from a shell or script.

DevOps scripts call APIs all the time: checking a health endpoint after a deploy, posting an alert to a chat webhook, creating a GitHub release, asking a cloud service for status. Every one of these uses the same few pieces of HTTP.

| Method | Meaning | Typical DevOps example |
|---|---|---|
| GET | Read something | Check /health, fetch a release list |
| POST | Create something or trigger an action | Send a chat message, start a pipeline |
| PUT | Replace something | Update a whole config record |
| PATCH | Change part of something | Update one field on an issue |
| DELETE | Remove something | Delete an old artifact or preview environment |

| Status code | Meaning | What your script should do |
|---|---|---|
| 200, 201, 204 | Success | Carry on |
| 301, 302 | Redirect | Follow with -L if you expect it |
| 401, 403 | Not logged in or not allowed | Stop and fix the token, retrying will not help |
| 404 | Wrong URL or missing resource | Stop and check the path |
| 429 | Too many requests | Wait and retry slowly |
| 500, 502, 503, 504 | Server side problem | Retry a few times, then fail loudly |

---

## 2. Your First curl Requests

curl is installed on almost every Linux server and on macOS. The simplest call is a GET to a URL. GitHub's public API is a good place to practise because it needs no login for basic reads.

```bash
curl -s https://api.github.com/repos/curl/curl
```

*`-s` (silent) hides the progress meter, which you never want in scripts or logs.*

```plaintext
{
  "name": "curl",
  "full_name": "curl/curl",
  "private": false,
  "html_url": "https://github.com/curl/curl",
  ...
}
```

The response is JSON, trimmed here. The real one is a few hundred lines; the next topic shows how to pull single fields out of it with jq.

#### Seeing headers and the whole conversation

```bash
curl -s -i https://api.github.com/repos/curl/curl | head -6
```

*`-i` includes the response headers before the body. Use `-I` to send a HEAD request and get only headers.*

```plaintext
HTTP/2 200
date: Sat, 28 Nov 2026 09:12:44 GMT
content-type: application/json; charset=utf-8
cache-control: public, max-age=60, s-maxage=60
x-ratelimit-limit: 60
x-ratelimit-remaining: 59
```

The headers tell you a lot. Unauthenticated callers get 60 GitHub API requests an hour, and 59 are left. When a script suddenly starts failing with 403 or 429, headers like these are the first thing to read.

When something is really wrong, add `-v`. It shows DNS resolution, the TLS handshake, every request header curl sends (lines starting with `>`) and every response header (lines starting with `<`). It is the quickest way to debug certificates, proxies and wrong Host headers.

---

## 3. Sending Data: POST, PUT and DELETE

To send JSON, newer curl has a shortcut. `--json` sends the body as a POST and sets both `Content-Type` and `Accept` to `application/json`. httpbin.org is a free service that echoes back what it receives.

```bash
curl -s --json '{"service":"payments","version":"2.14.0"}' https://httpbin.org/post
```

On Ubuntu 24.04, which ships curl 8.5.0, the echoed request looks like this (trimmed):

```plaintext
{
  "data": "{\"service\":\"payments\",\"version\":\"2.14.0\"}",
  "headers": {
    "Accept": "application/json",
    "Content-Length": "41",
    "Content-Type": "application/json",
    "Host": "httpbin.org",
    "User-Agent": "curl/8.5.0"
  },
  "json": {
    "service": "payments",
    "version": "2.14.0"
  },
  "url": "https://httpbin.org/post"
}
```

`--json` arrived in curl 7.82. Ubuntu 22.04 ships 7.81, so on older systems write the long form:

```bash
curl -s -X POST -H 'Content-Type: application/json' \
  -d '{"service":"payments","version":"2.14.0"}' https://httpbin.org/post

curl -s -X POST -H 'Content-Type: application/json' -d @release.json https://httpbin.org/post

curl -s -X DELETE https://httpbin.org/delete
```

*`-d` sends a body and implies POST. `-d @file` reads the body from a file. `-X` sets any other method, such as PUT, PATCH or DELETE.*

- **-H:** adds a request header. Repeat it for more headers.
- **-d:** sends data as the body. On its own it uses `application/x-www-form-urlencoded`, which is why JSON needs the Content-Type header.
- **-L:** follows redirects. Without it, curl stops at a 301 and prints the redirect body.
- **-o file:** saves the body to a file instead of printing it, for example a release tarball.

#### Authentication

Most APIs want a token in the `Authorization` header. Keep the token out of the script and out of shell history by reading it from an environment variable or a file.

```bash
curl -s -H "Authorization: Bearer $GITHUB_TOKEN" https://api.github.com/user

curl -s -u "sia@example.in:$JIRA_TOKEN" https://example.atlassian.net/rest/api/3/myself

curl -s -H @/etc/deploy/auth.header https://api.example.in/v1/deploys
```

*Bearer tokens, basic auth with `-u`, and `-H @file` to read headers from a root only file so the token never appears on the command line.*

> **Note**
> 
> Anything on a command line can show up in `ps` output and in CI logs. In GitHub Actions, put tokens in repository secrets, and never add `-v` to a request that carries a real token, because verbose output prints the Authorization header.

![Path of one API call in two rows. Top row from left to right: the curl command with URL, method and flags. Connect, covering DNS, TCP and TLS. The HTTP request with method, headers and body, highlighted in yellow. The flow continues to the bottom row: the API server runs the handler. The HTTP response with status, headers and JSON, in yellow. Finally your script reads the status code and exit status, shown as the black outcome node.](../images/scripting-api-calls-curl/1796026280978-326056270.png)

*Every curl call is a request out and a response back. Your script must look at the status, not only the body.*

---

## 4. Failures, Timeouts and Retries

This is the section that would have saved Sia's Tuesday. curl has two kinds of failure, and scripts must handle both.

| Situation | Default curl exit code | With the right flag |
|---|---|---|
| HTTP 200 OK | 0 | 0 |
| HTTP 503 from the server | 0, looks like success | 22 with -f or --fail |
| Cannot connect to the host | 7 | 7 |
| Server never answers | Waits a very long time | 28 with -m or --max-time |
| Name does not resolve | 6 | 6 |

```bash
curl -fsS https://payments.internal.example.in/health; echo "exit=$?"
```

*`-f` fails on HTTP 400 and above, `-s` hides progress, and `-S` still shows the error message when silent.*

```plaintext
curl: (22) The requested URL returned error: 503
exit=22
```

`-f` throws away the response body on errors. When you want to see the API's error message too, use `--fail-with-body`, available since curl 7.76.

#### Reading the status code yourself

```bash
curl -s -o /dev/null -w '%{http_code} %{time_total}\n' https://payments.internal.example.in/health
```

*`-o /dev/null` drops the body and `-w` prints variables after the request finishes.*

```plaintext
503 0.184213
```

If curl cannot connect at all, `%{http_code}` prints `000`. Scripts should treat that as a failure, not as an odd number.

#### Never call an API without a timeout

```bash
curl -fsS --connect-timeout 3 -m 10 --retry 3 --retry-delay 2 https://status.example.in/api/v1/summary
```

*`--connect-timeout` limits only the connection, `-m` limits the whole call. `--retry 3` retries timeouts and HTTP 408, 429, 500, 502, 503 and 504.*

```plaintext
Warning: Problem : HTTP error. Will retry in 2 seconds. 3 retries left.
Warning: Problem : HTTP error. Will retry in 2 seconds. 2 retries left.
{"status":"operational","updated_at":"2026-11-28T09:20:11Z"}
```

Retries cover short blips. They do not retry 401 or 404, because asking again with a bad token or a wrong URL never helps. `--retry-all-errors` exists, but use it carefully on POST requests, because a retried POST can create the same thing twice.

---

## 5. A Health Check and Deploy Notification Script

Here is the script Sia added to the pipeline. It polls the health endpoint for up to a minute, rolls back if the service never becomes healthy, and tells the team either way.

```bash
#!/usr/bin/env bash
set -euo pipefail

BASE_URL="https://payments.internal.example.in"
VERSION="${1:?usage: post-deploy.sh VERSION}"
WEBHOOK_URL=$(< /etc/deploy/webhook)
code="000"

for attempt in $(seq 1 10); do
  code=$(curl -s -o /dev/null -w '%{http_code}' --connect-timeout 3 -m 5 "$BASE_URL/health" || true)
  if [[ "$code" == "200" ]]; then
    echo "healthy after $attempt checks"
    break
  fi
  echo "attempt $attempt: got $code, waiting"
  sleep 6
done

if [[ "$code" != "200" ]]; then
  echo "health check failed with $code, rolling back" >&2
  /opt/deploy/rollback.sh
  curl -fsS --retry 3 -m 10 \
    --json "{\"text\":\"payments $VERSION failed health check ($code), rolled back\"}" \
    "$WEBHOOK_URL" >/dev/null || true
  exit 1
fi

curl -fsS --retry 3 --retry-delay 2 -m 10 \
  --json "{\"text\":\"payments $VERSION is live and healthy\"}" \
  "$WEBHOOK_URL" >/dev/null
```

*/opt/deploy/post-deploy.sh. It passes shellcheck cleanly.*

- **-w '%{http_code}' || true:** captures the status even when curl cannot connect, which prints 000 and exits non zero. Without `|| true`, `set -e` would stop the loop at the first refused connection.
- **--connect-timeout 3 -m 5:** makes each check take at most five seconds, so ten attempts finish in about two minutes in the worst case.
- **Rollback before the alert:** fixes users first. The failure alert uses `|| true` so a broken webhook cannot block the exit 1.
- **-fsS on the success webhook:** makes the pipeline step fail if the notification itself fails, so nobody assumes a message was sent.

A deploy where the new pods take about 15 seconds to become ready prints this:

```plaintext
attempt 1: got 000, waiting
attempt 2: got 503, waiting
healthy after 3 checks
```

![Health check loop from top to bottom. A new version is deployed, payments 2.14.0. A yellow node runs curl on /health with a 3 second connect and 5 second total limit. A yellow decision asks whether the status is 200. If yes, a black node posts success to the webhook with --retry. If no, a node asks whether attempts are left, up to 10 attempts 6 seconds apart. If yes, sleep 6 and check health again. If no, a grey node rolls back, alerts the team and exits 1.](../images/scripting-api-calls-curl/1796026281715-936328602.png)

*The pipeline only moves on when the service proves it is healthy.*

---

## 6. Sia's Deploy, Fixed Properly

Here is the order Sia followed the morning after, before the next release went out.

1. **Reproduce it:** pointed curl at a test endpoint that returns 503 and confirmed `echo $?` printed 0 without `-f`.
2. **Add timeouts everywhere:** searched the pipeline with `grep -rn 'curl ' ci/` and added `--connect-timeout` and `-m` to all 14 curl calls.
3. **Fail on HTTP errors:** added `-fsS` to every call whose result mattered.
4. **Gate the cutover:** the old servers are now terminated only after `post-deploy.sh` exits 0.
5. **Test the bad path:** deployed a build with a wrong password to staging on purpose and watched it roll back in about 70 seconds.
6. **Move tokens out:** the webhook URL now lives in a root only file, not in the script.

Three weeks later another release went out with a broken config. This time the log showed ten failed checks, a rollback and a chat alert, and the old servers kept serving payments. No customer noticed.

> 💡 **What changed**
> 
> The tool was always curl. What changed was treating every API call as something that can fail in three ways: the server says no, the server is slow, or the server is not there. A script that checks the status code and sets a timeout handles all three.

---

## 7. Common Myths

**✅ Pros**

- Reality: curl exits 0 on a 404 or 503 unless you pass -f or check the status code.
- Reality: curl has no total time limit by default, so a hung server can hang your pipeline.
- Reality: --json needs curl 7.82 or newer; older servers need -H and -d.
- Reality: retries help with 5xx and timeouts, but never fix a 401 or a 404.

**❌ Cons**

- Myth: if curl did not print an error, the request worked.
- Myth: curl gives up quickly on its own when a server is slow.
- Myth: every curl on every server supports the same flags.
- Myth: adding --retry makes any failing call succeed in the end.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No -f in scripts | HTTP errors look like success | Use -fsS or check %{http_code} |
| No timeout | One hung API blocks the whole pipeline | Add --connect-timeout and -m to every call |
| Tokens typed in the command | They land in shell history, ps output and CI logs | Read them from env vars, secrets or -H @file |
| Using -v in CI with real tokens | The Authorization header is printed in the log | Use -v only locally, or with a dummy token |
| Building JSON by hand with user input | A quote in the input breaks the JSON | Build JSON with jq, covered in the next topic |

---

## 9. Interview Questions on This Topic

curl questions often hide inside CI/CD or troubleshooting scenarios.

| Question | What a strong answer includes |
|---|---|
| How do you make curl fail a script on HTTP errors? | -f or --fail, exit code 22, or -w '%{http_code}' and compare |
| A pipeline hangs on a curl step. Why and how to fix? | No timeout; add --connect-timeout and -m, plus --retry for transient errors |
| How do you send JSON with curl? | --json on 7.82+, or -X POST with Content-Type header and -d or -d @file |
| How do you debug a TLS or proxy problem? | -v to see DNS, handshake and headers; -I for headers only |
| How do you pass an API token safely? | Env var or secret store, Authorization header, never in the script or in -v output |

#### A weak answer and a strong one

> I use curl with the URL and check if it prints the right thing.

> In scripts I always use -fsS so HTTP errors fail with exit 22 but still print the message, and --connect-timeout plus -m so nothing hangs. For health checks I read %{http_code} with -w and loop with a limit, treating 000 as a connection failure. Transient 5xx and timeouts get --retry, but 401 and 404 fail straight away. Tokens come from CI secrets, never from the script. After adding this to our deploy gate, a bad release rolled back on its own in about 70 seconds.

The strong answer shows knowledge of curl's real defaults, the exact flags, and a measured outcome from real use.

---

## 10. Try This Today

Everything here is free and works on WSL, a Mac or any Linux VM. It takes about 20 minutes.

- **Read an API:** run `curl -s https://api.github.com/repos/kubernetes/kubernetes | head -20`, then add `-i` and find the rate limit headers.
- **See the exit code trap:** run `curl -s https://httpbin.org/status/503; echo $?`, then add `-f` and compare the exit code.
- **Read the status:** run `curl -s -o /dev/null -w '%{http_code}\n' https://httpbin.org/status/404`.
- **Time out on purpose:** run `curl -sS -m 2 https://httpbin.org/delay/5; echo $?` and look for exit code 28.
- **Post JSON:** send your own JSON to `https://httpbin.org/post` with `--json` and find it in the `json` field of the reply.

---

## 11. Key Takeaways

- curl sends HTTP requests from the shell; scripts care about the status code, the body and curl's own exit code.
- By default curl exits 0 even on 404 or 503, so use -fsS or read %{http_code} with -w.
- Always set --connect-timeout and -m, and use --retry only for transient errors.
- Send JSON with --json on curl 7.82 and newer, or with -H and -d on older systems.
- Keep tokens in env vars, secret stores or header files, and never print them with -v in CI.
- Next up is **JSON Parsing (jq)**, which shows how to pull exact fields out of the JSON these API calls return and build safe JSON to send.
