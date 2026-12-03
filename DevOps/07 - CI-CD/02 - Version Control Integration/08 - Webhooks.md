# Webhooks

*CI/CD › Version Control Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-webhooks

Saanvi was the only DevOps engineer at an edtech company in Pune that ran online mock exams for about 2 lakh students. Their Jenkins server on a single EC2 instance looked after 60 GitHub repositories, and every job was set to poll GitHub every 5 minutes with the schedule `H/5 * * * *`. That meant 60 repositories asked "anything new?" 288 times a day each, which adds up to 17,280 checks a day, almost all of them answered with "no".

The real pain showed up on result day. A developer pushed a one line fix for a broken score page at 9:02 AM, and nothing happened. The next poll picked it up at 9:06 AM, the build took 7 minutes, and by then the developer had pushed the same fix again, thinking the first push was lost. Two builds fought over the same staging server while 40,000 students refreshed a broken page. Saanvi's manager asked a simple question in the post incident call: "Why does Jenkins wait to be told about a push that GitHub already knows about?" The answer was webhooks.

![Map of this topic. A black header node says Webhooks and points to six parts in a dashed box. Top row: what a webhook is, an HTTP call on an event, in yellow. Polling vs webhooks, why waiting hurts. Inside a delivery, headers and payload. Bottom row: securing the endpoint, secret and HMAC check, in yellow. Failed deliveries, logs and redelivery. Interview questions, what they really ask, in grey.](../images/ci-cd-webhooks/1796033760501-910229868.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Webhook Actually Is

> 💡 **In one line**
> 
> A webhook is an HTTP POST request that one system sends automatically to a URL you choose whenever a specific event happens, such as a push or a pull request on GitHub, so the receiver reacts instantly instead of asking again and again.

Think of the difference between calling a courier company every hour to ask where your parcel is, and getting an SMS the moment it is out for delivery. Polling is the first. A webhook is the SMS.

Every webhook has three parts you configure on the git host:

- **Payload URL:** where the request goes, for example `https://jenkins.example.in/github-webhook/`.
- **Events:** which events fire it, such as `push`, `pull_request` or `release`.
- **Secret:** a shared random string the sender uses to sign each request, so the receiver can prove it is genuine.

If you use GitHub Actions or GitLab CI with your code on the same platform, this wiring already exists inside the platform and you never see it. Webhooks become your job the moment CI lives somewhere else: a self hosted Jenkins, TeamCity, Argo CD, or a small deploy service you wrote yourself.

---

## 2. Polling vs Webhooks

| Point | Polling | Webhook |
|---|---|---|
| Who starts the conversation | CI server asks the git host on a schedule | Git host calls the CI server when something happens |
| Delay before a build starts | Up to one full poll interval, 5 minutes for Saanvi | Usually a few seconds |
| Wasted work | Thousands of checks that find nothing | One request per real event |
| Network needs | Only outbound from CI to the git host | Git host must reach your CI URL over HTTPS |
| Security work | Credentials for reading the repo | Secret, signature check and a public or allow listed endpoint |
| When it still makes sense | CI is on a private network that nothing can reach | Almost every other case |

The network row is the one people forget. A webhook only works if GitHub's servers can reach your Jenkins over the internet, or through a reverse proxy, load balancer or tunnel. A Jenkins box sitting on a private subnet with no inbound path will never receive a delivery, and polling is then the honest fallback.

---

## 3. What Happens on One Push

![Flow of one push in three rows of two. First row: the developer pushes with git push origin main, then GitHub records a push event on refs/heads/main. Second row: GitHub sends an HTTP POST with a JSON body and a signature, then Jenkins receives it on the /github-webhook/ endpoint, both highlighted in yellow. Third row: Jenkins replies with a 2xx status within 10 seconds. The build starts seconds after the push, shown as the final black node.](../images/ci-cd-webhooks/1796033763779-139274619.png)

*From push to running build in a few seconds, with no polling anywhere.*

1. The developer runs `git push origin main`.
2. GitHub accepts the commits and creates a `push` event for `refs/heads/main`.
3. For every active webhook subscribed to `push`, GitHub sends an HTTP POST with a JSON body and a set of headers, including an HMAC signature.
4. The receiver checks the signature, works out which job matches the repository and branch, and queues it.
5. The receiver replies with a 2xx status. GitHub expects that reply within 10 seconds, otherwise it marks the delivery as failed.
6. The build runs in the background and reports its status back to the commit through the GitHub API.

Notice step 5. The receiver must answer quickly and do the slow work later. A receiver that runs the whole build before replying will time out on every delivery, even though the build itself works.

---

## 4. Inside a Delivery: Headers and Payload

Every GitHub delivery carries headers that tell the receiver what happened. This is what one push delivery looks like, as shown under Recent Deliveries in the webhook settings; your IDs will differ.

```plaintext
POST /github-webhook/ HTTP/1.1
Host: jenkins.example.in
User-Agent: GitHub-Hookshot/8c1f2d4
Content-Type: application/json
X-GitHub-Event: push
X-GitHub-Delivery: 7d1e2f30-aa11-11ef-8b5c-1a2b3c4d5e6f
X-GitHub-Hook-ID: 498761234
X-GitHub-Hook-Installation-Target-Type: repository
X-Hub-Signature-256: sha256=3b1f0c9e5a7d2e8f4c6b1a0d9e8f7c6b5a4d3e2f1c0b9a8e7d6c5b4a3f2e1d0c
```

- **X-GitHub-Event:** the event name, such as `push`, `pull_request` or `ping`. Your receiver branches on this.
- **X-GitHub-Delivery:** a unique ID for this delivery. Use it to spot duplicates and to search logs.
- **X-Hub-Signature-256:** an HMAC SHA256 of the raw body using your secret, prefixed with `sha256=`.

The body is JSON. A push payload is long, but a CI system mostly needs a few fields:

```json
{
  "ref": "refs/heads/main",
  "before": "1a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d",
  "after": "9f2c1ab7d4e5f60718293a4b5c6d7e8f90a1b2c3",
  "repository": {
    "full_name": "examly-pune/score-service",
    "clone_url": "https://github.com/examly-pune/score-service.git"
  },
  "pusher": { "name": "rohit-dev" },
  "head_commit": {
    "id": "9f2c1ab7d4e5f60718293a4b5c6d7e8f90a1b2c3",
    "message": "Fix rounding on score page"
  }
}
```

*A trimmed push payload. `ref` is the branch, `after` is the new head commit to build.*

When you first create a webhook, GitHub sends a `ping` event with no `ref` at all. A receiver that blindly reads `payload["ref"]` crashes on the very first request, which is a common reason a brand new webhook shows a red cross.

---

## 5. Setting Up a Webhook for Jenkins

Saanvi's setup used the Jenkins GitHub plugin, which exposes the endpoint `/github-webhook/` (the trailing slash matters). On the Jenkins side, each Pipeline declares that it should start on a GitHub push:

```groovy
pipeline {
  agent any
  triggers {
    githubPush()
  }
  stages {
    stage('Build') {
      steps {
        sh './gradlew build'
      }
    }
  }
}
```

*`githubPush()` comes from the GitHub plugin. The job must have run once so Jenkins registers the trigger.*

On the GitHub side you can click through *Settings, Webhooks, Add webhook*, or script it with the GitHub CLI so 60 repositories get the same setup:

```bash
gh api repos/examly-pune/score-service/hooks --method POST \
  -f name=web \
  -f 'config[url]=https://jenkins.example.in/github-webhook/' \
  -f 'config[content_type]=json' \
  -f "config[secret]=$WEBHOOK_SECRET" \
  -f 'events[]=push' \
  -f 'events[]=pull_request' \
  -F active=true
```

*`-f` sends strings, `-F` turns `true` into a real boolean. The secret comes from an environment variable, never from the command history.*

Then confirm GitHub can reach Jenkins by listing the latest deliveries:

```bash
gh api repos/examly-pune/score-service/hooks/498761234/deliveries \
  --jq '.[] | [.id, .event, .status_code, .delivered_at] | @tsv'
```

```plaintext
93847561203	push	200	2026-11-28T03:32:07Z
93847102119	push	200	2026-11-28T03:12:44Z
93846800541	ping	200	2026-11-28T03:10:02Z
```

A healthy hook shows a `ping` at creation, then pushes with status 200. Status 0 or 502 means GitHub could not reach Jenkins or got an error.

---

## 6. Securing the Endpoint

A webhook URL is a public door into your CI system. Without a check, anyone who learns the URL can send a fake push and start builds, or worse, trigger a deploy job. The secret fixes this. GitHub signs every body with HMAC SHA256, and the receiver repeats the calculation and compares.

![Signature check flow from top to bottom. A request arrives with the raw body and a signature header. The receiver computes HMAC SHA256 of the raw body with the shared secret, in yellow. A yellow decision asks whether the signature matches, using a constant time check. If no, reject with 401, log and alert, in grey. If yes, check whether this delivery ID was already seen to skip duplicates. Finally queue the build and return 202 at once, shown in black.](../images/ci-cd-webhooks/1796033765890-874098430.png)

*Verify first, deduplicate second, reply fast last.*

Here is a small receiver using only the Python standard library. Jenkins does the same check internally when you add the shared secret in the GitHub plugin settings, but writing it once makes the idea concrete.

```python
import hashlib
import hmac
import json
import os
from http.server import BaseHTTPRequestHandler, HTTPServer

SECRET = os.environ["WEBHOOK_SECRET"].encode()
seen = set()


def valid_signature(body, header):
    expected = "sha256=" + hmac.new(SECRET, body, hashlib.sha256).hexdigest()
    return hmac.compare_digest(expected, header or "")


class Hook(BaseHTTPRequestHandler):
    def reply(self, code):
        self.send_response(code)
        self.end_headers()

    def do_POST(self):
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        if not valid_signature(body, self.headers.get("X-Hub-Signature-256")):
            self.reply(401)
            return
        delivery = self.headers.get("X-GitHub-Delivery")
        if delivery in seen:
            self.reply(200)
            return
        seen.add(delivery)
        event = self.headers.get("X-GitHub-Event")
        payload = json.loads(body)
        if event == "push" and payload.get("ref") == "refs/heads/main":
            print(f"queued build for {payload['after'][:7]} (delivery {delivery})", flush=True)
        self.reply(202)


HTTPServer(("0.0.0.0", 8000), Hook).serve_forever()
```

*receiver.py: the signature is computed over the raw bytes, before any JSON parsing.*

- **Raw body:** sign and compare the exact bytes received. Parsing and re dumping the JSON changes spacing and breaks the match.
- **compare_digest:** a constant time comparison, so an attacker cannot guess the signature byte by byte from response timing.
- **Delivery ID set:** a real service keeps this in Redis or a database, because a redelivery carries the same ID.
- **payload.get:** safe for `ping` and other events without a `ref`.

You can test it locally by signing a body yourself, exactly like GitHub does:

```bash
export WEBHOOK_SECRET='s3cr3t-from-vault'
BODY='{"ref":"refs/heads/main","after":"9f2c1ab7d4e5f60718293a4b5c6d7e8f90a1b2c3"}'
SIG="sha256=$(printf '%s' "$BODY" | openssl dgst -sha256 -hmac "$WEBHOOK_SECRET" | awk '{print $NF}')"
curl -si -X POST http://localhost:8000/webhook \
  -H "Content-Type: application/json" \
  -H "X-GitHub-Event: push" \
  -H "X-GitHub-Delivery: 7d1e2f30-aa11-11ef-8b5c-1a2b3c4d5e6f" \
  -H "X-Hub-Signature-256: $SIG" \
  -d "$BODY"
```

With the receiver running under Python 3.12 on an Ubuntu laptop, the reply and the server log look like this:

```plaintext
HTTP/1.0 202 Accepted
Server: BaseHTTP/0.6 Python/3.12.3
Date: Sat, 28 Nov 2026 03:32:07 GMT

queued build for 9f2c1ab (delivery 7d1e2f30-aa11-11ef-8b5c-1a2b3c4d5e6f)
127.0.0.1 - - [28/Nov/2026 03:32:07] "POST /webhook HTTP/1.1" 202 -
```

Change one character of the secret and send again, and the same request gets `HTTP/1.0 401 Unauthorized`. That is the whole point.

> 💡 **Defence in layers**
> 
> The signature is the main lock. Add HTTPS only, keep SSL verification on in the webhook settings, and if your firewall allows it, accept traffic only from the hook IP ranges GitHub publishes at `https://api.github.com/meta` under the `hooks` key. GitLab works the same way in spirit but sends your secret token as plain text in the `X-Gitlab-Token` header, so there you compare the token instead of an HMAC.

---

## 7. When Deliveries Fail

Two weeks after the switch, Saanvi restarted Jenkins during a plugin upgrade at 11 AM. For four minutes, every push got no reply. GitHub does not retry failed deliveries on its own, so those pushes simply never built. This is the part of webhooks that catches teams out.

| Symptom | Likely cause | How to check or fix |
|---|---|---|
| Status 0 or timeout in Recent Deliveries | Endpoint unreachable or slower than 10 seconds | Check DNS, firewall, proxy; reply first, build later |
| Status 401 or 403 | Secret mismatch between GitHub and receiver | Set the same secret on both sides |
| Status 404 | Wrong path, often a missing trailing slash | Use exactly /github-webhook/ |
| Status 200 but no build | No job matches the repo URL or branch | Check the job's repository URL and trigger |
| Builds missing after an outage | Deliveries failed and were never retried | Redeliver from the UI or API |

GitHub keeps delivery history for a few days, so failed ones can be replayed. Saanvi now runs this after every planned Jenkins restart:

```bash
gh api repos/examly-pune/score-service/hooks/498761234/deliveries/93847561203/attempts --method POST
```

The redelivery carries the same `X-GitHub-Delivery` ID as the original, which is why the receiver deduplicates on it.

> **Note**
> 
> Webhooks are fire and forget from the sender's side. Treat your receiver like any other production service: monitor its error rate, and have a way to catch up after downtime, either by redelivering or by running one manual scan of the repositories.

---

## 8. Common Myths

**✅ Pros**

- Reality: GitHub sends each event once and does not retry on its own; you redeliver failures.
- Reality: hosted CI on the same platform wires this internally; you only configure webhooks for outside tools.
- Reality: the secret is only useful if the receiver actually verifies the signature on every request.
- Reality: webhooks need an inbound path; a private Jenkins with no route in must poll or use a relay.

**❌ Cons**

- Myth: GitHub keeps retrying until your server finally answers.
- Myth: every CI tool needs you to add a webhook by hand.
- Myth: setting a secret on GitHub is enough to be safe.
- Myth: webhooks work from anywhere, even a laptop behind office Wi-Fi.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No secret, or secret never checked | Anyone with the URL can start builds or deploys | Verify X-Hub-Signature-256 on every request |
| Running the build before replying | Every delivery times out after 10 seconds | Queue the work and return 202 at once |
| Computing HMAC on parsed JSON | Signatures never match | Use the raw request body bytes |
| Assuming every event has ref | The first ping crashes the receiver | Branch on X-GitHub-Event and use safe lookups |
| Keeping polling on as well | Duplicate builds for the same commit | Turn off SCM polling once the hook is healthy |
| Ignoring Recent Deliveries | Silent missed builds after an outage | Check deliveries and redeliver failures |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a webhook? | Event driven HTTP POST to a configured URL, with event type, payload and signature |
| Webhook or polling, which and why? | Webhook for speed and less waste; polling only when nothing can reach the CI server |
| How do you secure a webhook endpoint? | Shared secret, HMAC SHA256 over raw body, constant time compare, HTTPS, optional IP allow list |
| A push did not trigger a build. How do you debug? | Recent Deliveries status code, receiver logs, job trigger and repo URL match |
| What if the CI server was down for 10 minutes? | No automatic retry from GitHub, redeliver failed ones, deduplicate by delivery ID |

#### A weak answer and a strong one

> A webhook is when GitHub tells Jenkins about a push. You add the Jenkins URL in GitHub settings and it works.

> A webhook is an HTTP POST the git host sends when an event like push or pull_request happens. I configure the payload URL, the events and a secret. The receiver verifies X-Hub-Signature-256 over the raw body with a constant time compare, replies within 10 seconds and queues the build. Because GitHub does not retry failures, I watch Recent Deliveries and redeliver after any Jenkins downtime, and I deduplicate on the delivery ID. Moving 60 repos from 5 minute polling to webhooks cut build start time from minutes to seconds.

The strong answer covers setup, security, timing and failure handling, and ends with a real result.

---

## 11. Try This Today

This takes about 30 minutes and costs nothing.

1. Save the receiver above as `receiver.py`, export `WEBHOOK_SECRET` and run `python3 receiver.py`.
2. Send the signed curl request and confirm you get 202, then break the secret and confirm 401.
3. Open `https://smee.io` and start a new channel. It gives you a free public URL that relays deliveries to your laptop.
4. Run `npx smee-client --url https://smee.io/YOUR_CHANNEL --target http://localhost:8000/webhook`.
5. On a test GitHub repository, add a webhook with the smee URL, content type `application/json`, events `push`, and the same secret.
6. Push a commit and watch *queued build for ...* appear in your receiver log. Then stop the receiver, push again, and use Redeliver in Recent Deliveries to recover it.

Saanvi's team now gets builds within about 5 seconds of a push, the 17,280 daily polls are gone, and a short redeliver step after every Jenkins restart means no push is silently skipped. The next result day fix went from push to staging in under 8 minutes, with exactly one build.

---

## 12. Key Takeaways

- A webhook is an HTTP POST the git host sends to your URL the moment a chosen event happens.
- It replaces slow, wasteful polling, but needs an inbound HTTPS path to your CI server.
- Always set a secret and verify X-Hub-Signature-256 over the raw body with a constant time compare.
- Reply with 2xx within 10 seconds and do the build work asynchronously.
- GitHub does not retry failed deliveries; check Recent Deliveries, redeliver, and deduplicate on X-GitHub-Delivery.
- Next up is **Commit Triggers**, which shows how to decide exactly which pushes, branches, tags and paths should start a pipeline once the event has arrived.
