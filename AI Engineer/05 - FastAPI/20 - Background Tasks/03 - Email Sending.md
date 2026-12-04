# Email Sending

*AI Engineer › FastAPI › Background Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/email-sending

Email sending is one of the most common uses for background work. A welcome message after signup or a password reset link or an order confirmation all need to go out without making the user wait. This topic focuses on doing it well.

The previous topic on Long Running Tasks showed how to move slow work out of the request. Here we use BackgroundTasks for the send itself and look at the parts that decide whether an email actually reaches the inbox: the sending service and domain authentication and templates and failure handling.

![A successful signup queuing a welcome email sent via an email service](../images/email-sending/1786058279440-358063399.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team sending emails directly over raw SMTP from their own application server found many of them landing in spam folders. Their server IP had no sending reputation and their domain had no SPF or DKIM records. Moving to a dedicated email API service and adding those DNS records fixed it and their emails started reaching inboxes reliably.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Sending email reliably is harder than it looks. Inbox providers like Gmail check who is sending and whether the domain is authenticated. Content must render well in many email clients. A send that fails quietly can leave a user locked out because their password reset never arrived.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Sending email well means choosing the right sending mechanism and authenticating your domain and handling failures on purpose. Just calling a send function and hoping is not enough for emails that users depend on.

---

## 2. Core Concepts

### 2.1 Raw SMTP versus an email API service

Raw SMTP from your own server gives full control but deliverability suffers because a new server has no sending reputation. A dedicated email API service such as Amazon SES or SendGrid or Postmark sends from warmed up IPs and gives you bounce and complaint tracking. Most of these services offer both an HTTP API and an SMTP endpoint so your code can use either.

### 2.2 Domain authentication with SPF DKIM and DMARC

SPF is a DNS record listing which servers may send mail for your domain. DKIM adds a cryptographic signature to each email that the receiver checks against a public key in your DNS. DMARC tells receivers what to do when SPF or DKIM checks fail. Since February 2024 Gmail and Yahoo require SPF and DKIM for all senders and DMARC as well for bulk senders. Your email service gives you the exact DNS records to add.

### 2.3 Sending as a background task

The actual send call takes anywhere from a few hundred milliseconds to several seconds. Running it through BackgroundTasks from the earlier topic lets the endpoint respond first. The task runs after the response is sent in the same process. If the process crashes before the task runs the email is lost which is why critical emails often go through a task queue instead.

### 2.4 Handling send failures

Network timeouts and provider rate limits happen. A reliable system retries a failed send a few times with a growing wait between attempts and then logs it clearly or flags it for follow-up rather than silently losing it. Permanent failures like an invalid address should not be retried at all.

### 2.5 Templating email content

Building email content from a template rather than string concatenation keeps formatting consistent and easy to change. Jinja2 is the usual choice in Python. Turn on autoescaping for HTML templates so a name like a script tag typed by a user is shown as text instead of being run as markup.

| Approach | Deliverability | Effort |
|---|---|---|
| Raw SMTP from your own server | Harder because there is no established sending reputation | You manage the server and reputation yourself |
| Dedicated email API service | Built-in deliverability tools and reputation management | Add DNS records and an API key |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow sending email reliably**
> 
> - Choose a dedicated email service and add its SPF and DKIM records to your domain.
> - Build content from a template instead of string concatenation.
> - Send it as a background task so the main response stays fast.
> - Retry temporary failures a few times and log any final failure with a follow-up plan.

![Raw SMTP needing more setup and control an email API service needing less setup with built-in deliverability tools](../images/email-sending/1786058281858-676259919.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The endpoint returns immediately and the background task talks to the email service. A failed send is retried and then logged or flagged for manual follow-up so it never disappears silently.

![An email send failing retried automatically or logged for manual follow-up](../images/email-sending/1786058283673-306579676.png)

---

## 5. Examples

### 5.1 A simple example

A welcome email built from a Jinja2 template. Autoescaping turns the angle brackets in the user supplied name into safe text.

```python
from jinja2 import Environment, DictLoader, select_autoescape

env = Environment(
    loader=DictLoader({
        "welcome.html": "<p>Hi {{ name }},</p><p>Welcome to {{ app_name }}. Your plan is {{ plan }}.</p>",
    }),
    autoescape=select_autoescape(["html"]),
)

html = env.get_template("welcome.html").render(name="Priya <script>", app_name="ShopKart", plan="Free")
print(html)
```

Output:

```text
<p>Hi Priya &lt;script&gt;,</p><p>Welcome to ShopKart. Your plan is Free.</p>
```

### 5.2 A slightly bigger example

A password reset email with a time-limited link. The send is retried with a growing wait and every attempt is logged. Here a fake sender fails twice to show the retry path.

```python
import secrets
import time
import logging

logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
logger = logging.getLogger("email")

RESET_TTL_SECONDS = 15 * 60
reset_tokens = {}

def create_reset_link(email: str) -> str:
    token = secrets.token_urlsafe(32)
    reset_tokens[token] = {"email": email, "expires_at": time.time() + RESET_TTL_SECONDS}
    return f"https://example.com/reset?token={token}"

def send_with_retry(send, to: str, subject: str, body: str, attempts: int = 3) -> bool:
    for attempt in range(1, attempts + 1):
        try:
            send(to, subject, body)
            logger.info("sent %r to %s on attempt %d", subject, to, attempt)
            return True
        except Exception as exc:
            logger.warning("attempt %d failed for %s: %s", attempt, to, exc)
            time.sleep(0.1 * 2 ** attempt)
    logger.error("giving up on %r to %s", subject, to)
    return False

calls = {"n": 0}

def flaky_send(to, subject, body):
    calls["n"] += 1
    if calls["n"] < 3:
        raise ConnectionError("provider timeout")

link = create_reset_link("asha@example.com")
send_with_retry(flaky_send, "asha@example.com", "Reset your password", f"Open {link} within 15 minutes")
```

Output:

```text
WARNING attempt 1 failed for asha@example.com: provider timeout
WARNING attempt 2 failed for asha@example.com: provider timeout
INFO sent 'Reset your password' to asha@example.com on attempt 3
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A SaaS platform sent every transactional email such as welcome and password reset and billing notices through a dedicated email service. Every send was logged with the provider message id and any temporary failure was retried up to three times before alerting an engineer. Bounce and complaint webhooks from the provider marked bad addresses so the app stopped sending to them.

---

## 6. Code Implementation

A signup endpoint sending a welcome email as a background task over SMTP to an email service. Amazon SES and SendGrid both accept SMTP with STARTTLS on port 587. Credentials come from environment variables and failures are logged with the full traceback.

```python
import os
import smtplib
import logging
from email.message import EmailMessage
from fastapi import FastAPI, BackgroundTasks

app = FastAPI()
logger = logging.getLogger("email")

SMTP_HOST = os.getenv("SMTP_HOST", "email-smtp.ap-south-1.amazonaws.com")
SMTP_PORT = int(os.getenv("SMTP_PORT", "587"))
SMTP_USER = os.getenv("SMTP_USER", "")
SMTP_PASSWORD = os.getenv("SMTP_PASSWORD", "")
FROM_ADDRESS = os.getenv("FROM_ADDRESS", "no-reply@example.com")

def render_welcome_email(name: str) -> str:
    return f"Hi {name},\n\nWelcome aboard! We're glad to have you."

def send_email(to: str, subject: str, body: str) -> None:
    msg = EmailMessage()
    msg["From"] = FROM_ADDRESS
    msg["To"] = to
    msg["Subject"] = subject
    msg.set_content(body)
    try:
        with smtplib.SMTP(SMTP_HOST, SMTP_PORT, timeout=10) as smtp:
            smtp.starttls()
            smtp.login(SMTP_USER, SMTP_PASSWORD)
            smtp.send_message(msg)
        logger.info("Sent %r to %s", subject, to)
    except (smtplib.SMTPException, OSError):
        logger.exception("Failed to send %r to %s", subject, to)

@app.post("/signup")
def signup(email: str, name: str, background_tasks: BackgroundTasks):
    body = render_welcome_email(name)
    background_tasks.add_task(send_email, email, "Welcome!", body)
    return {"message": "Account created"}
```

---

## 7. Libraries & Ecosystem

- Email services like Amazon SES or SendGrid or Postmark or Resend that provide deliverability infrastructure and bounce tracking.
- Python's built-in smtplib and email.message.EmailMessage for building and sending messages over SMTP.
- Jinja2 for building consistent email content from templates.
- tenacity for retry logic with backoff if you prefer a library over a hand written loop.
- Task queues like Celery or RQ or arq for durable sending that survives a server restart.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A dedicated email service handles deliverability far better than raw SMTP from an application server.
- Background sending keeps the actual endpoint response fast for the user.
- Deliberate failure handling prevents important emails from silently disappearing.

### 8.2 Limitations

- Email services add an external dependency and a cost per email.
- Formatting HTML email well across different email clients takes ongoing attention.
- BackgroundTasks run in the same process so a crash or redeploy can drop a queued email.
- Even with retries email delivery is never guaranteed because the receiving server has the final say.

### 8.3 Alternatives to consider

For critical emails like password resets a task queue with retries such as Celery or RQ gives stronger delivery guarantees than plain BackgroundTasks because the job is stored outside the web process.

---

## 9. Best Practices

- Use a dedicated email service rather than raw SMTP from your app server.
- Add SPF and DKIM records and a DMARC policy before sending any volume.
- Log every send attempt and failure clearly with a retry or follow-up plan.
- Build content from templates with autoescaping turned on.
- Keep SMTP credentials and API keys in environment variables never in code.

---

## 10. Real Company Usage

Most SaaS products send transactional email through a dedicated email service rather than their own SMTP server.

Password reset and account security emails are commonly routed through a task queue for stronger delivery guarantees.

Marketing and transactional email are often sent from separate subdomains or separate accounts so a spam complaint on a promotional campaign does not hurt delivery of password resets.

---

## 11. Hands-on Project

Here is a complete signup flow with a Jinja2 template and retries and a dry run mode for local testing. The deliver function is the only place that talks to a provider so you can swap in SES or SendGrid later without touching the rest. TestClient lets a plain Python script call the app without starting a server. The Testing module covers it in depth later.

```python
import os
import time
import logging
from email.message import EmailMessage
from jinja2 import Environment, DictLoader, select_autoescape
from fastapi import FastAPI, BackgroundTasks
from fastapi.testclient import TestClient

logging.basicConfig(level=logging.WARNING, format="%(levelname)s %(message)s")
logger = logging.getLogger("email")
logger.setLevel(logging.INFO)

DRY_RUN = os.getenv("EMAIL_DRY_RUN", "true") == "true"

templates = Environment(
    loader=DictLoader({
        "welcome.txt": "Hi {{ name }},\n\nWelcome to {{ app_name }}. Start with your first project today.",
    }),
    autoescape=select_autoescape(["html"]),
)

def deliver(msg: EmailMessage) -> None:
    if DRY_RUN:
        logger.info("DRY RUN to=%s subject=%s", msg["To"], msg["Subject"])
        return
    raise RuntimeError("plug in your email provider here")

def send_email(to: str, subject: str, template: str, context: dict, attempts: int = 3) -> None:
    msg = EmailMessage()
    msg["From"] = "no-reply@example.com"
    msg["To"] = to
    msg["Subject"] = subject
    msg.set_content(templates.get_template(template).render(**context))
    for attempt in range(1, attempts + 1):
        try:
            deliver(msg)
            return
        except Exception:
            logger.warning("send attempt %d failed for %s", attempt, to)
            time.sleep(2 ** attempt)
    logger.error("email to %s failed after %d attempts", to, attempts)

app = FastAPI()

@app.post("/signup")
def signup(email: str, name: str, background_tasks: BackgroundTasks):
    background_tasks.add_task(
        send_email, email, "Welcome to ShopKart", "welcome.txt",
        {"name": name, "app_name": "ShopKart"},
    )
    return {"message": "Account created"}

if __name__ == "__main__":
    client = TestClient(app)
    response = client.post("/signup", params={"email": "rahul@example.com", "name": "Rahul"})
    print(response.status_code, response.json())
```

Run the file directly. TestClient runs the background task right after the response is built so you see the dry run log first and then the response:

```text
INFO DRY RUN to=rahul@example.com subject=Welcome to ShopKart
200 {'message': 'Account created'}
```

Now change deliver to raise an error even in dry run mode and run it again. You will see three warning lines and one error line while the endpoint still returns 200. That is the failure path working as designed. Note that the retry loop sleeps inside the background task which is fine for a sync task because FastAPI runs it in a thread pool.

---

## 12. Production Tips & Debugging

- If emails land in spam check that SPF and DKIM pass by opening the received email and viewing the original headers.
- Log every failed send explicitly and never let one silently disappear.
- Move critical emails like password resets to a task queue with retries.
- Handle bounce and complaint notifications from your provider so you stop sending to bad addresses.

> **Common mistake**
> 
> Sending transactional emails directly over raw SMTP from an application server with no sending reputation and no SPF or DKIM records. The result is poor deliverability with emails often landing in spam.

---

## 13. Summary

Reliable email sending means using a deliverability focused service with an authenticated domain and building content from templates and handling failures on purpose.

- Background sending keeps the endpoint response fast for the user.
- Critical emails deserve a task queue with retries and not just plain BackgroundTasks.
- The next topic covers Cleanup Jobs another common use of background work.

