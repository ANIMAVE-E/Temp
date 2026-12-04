# Error Monitoring

*AI Engineer › Deployment & LLMOps › Monitoring & Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/error-monitoring

Cost Monitoring covered in the previous lesson tracked what the system spends. This lesson covers Error Monitoring which catches failures the moment they happen and groups them and alerts the right person with enough context to fix them. LLM apps fail in two ways. Some failures raise exceptions such as timeouts and rate limits. Others return a normal looking response that is still wrong such as broken JSON or a refusal. Good error monitoring catches both.

![A request failing somewhere inside a running system error monitoring catching that failure and surfacing it immediately the team learning about a real problem fast not days later](../images/error-monitoring/1785948012084-123928727.png)

*This is exactly what error monitoring provides: immediate actionable visibility into a real failure the moment it happens.*

---

## 1. Introduction

### 1.1 What is it?

Error Monitoring is the practice and tooling that captures every failure with its stack trace and request context and groups repeated failures into one issue. It tracks error rates over time and alerts when a new kind of error appears or when the rate crosses a threshold.

For LLM applications errors fall into two families. Hard errors are exceptions such as HTTP 429 rate limits and 5xx provider errors and timeouts and context length exceeded and authentication failures. Soft errors are responses that came back successfully but cannot be used. Examples are output that fails JSON or schema validation and empty answers and refusals and tool calls with invalid arguments and guardrail blocks. Soft errors never raise an exception unless you check for them so they need explicit validation.

### 1.2 Why does it exist?

Without error monitoring the first alert is an angry user. Logs contain the evidence but nobody reads millions of lines in real time. A failure that happens 500 times also looks like 500 separate problems in logs when it is really one bug. Error monitoring exists to turn raw failures into a short ranked list of real problems with context and to tell the team immediately.

### 1.3 Why should you learn it?

LLM providers have outages and rate limits. Models change behaviour between versions. Prompts break parsers. Knowing which errors to retry and which to alert on and how to capture context without leaking user data is everyday work for an AI engineer running anything in production.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hospital nurse station does not wait for patients to complain. Monitors beep the moment a reading crosses a limit and show which bed and which reading. Several alarms from the same bed are treated as one situation. Error monitoring is that nurse station for your application.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Jaipur e-commerce company used an LLM to extract order details from customer emails as JSON. After a model version upgrade about 8 percent of responses started wrapping the JSON in extra text. The parser failed and the code quietly fell back to manual handling. No exception reached any dashboard. Three days later the support backlog had doubled. Once they captured parse failures as errors tagged with model version the same problem would have triggered an alert within an hour.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Logging and Metrics and Tracing covered earlier in this module record what happened. Error Monitoring turns failures in that data into grouped issues and alerts so someone acts on them quickly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hard error | An exception or failed HTTP status such as a timeout or 429 or 500 |
| Soft error | A successful response that is unusable such as invalid JSON or a refusal or an empty answer |
| Error rate | Failed requests divided by all requests over a time window |
| Fingerprint or grouping | Turning similar error messages into one issue by removing changing parts such as IDs and numbers |
| Transient error | A failure likely to succeed on retry such as a rate limit or a brief provider outage |
| Retry with backoff | Retrying after increasing delays such as 1 then 2 then 4 seconds usually with random jitter |
| Error budget | The amount of failure an SLO allows. A 99.5 percent success target allows 0.5 percent errors |

### 3.2 Fundamental principles

Capture every failure once with context. Group similar failures so people see problems and not noise. Alert on what users feel which is a rising error rate or a brand new error in a key path. Do not alert on every single exception.

Handle errors by type. Transient errors such as 429 and 503 and timeouts should be retried a few times with backoff before they count as failures. Permanent errors such as 400 bad request or context length exceeded will fail again on retry so report them immediately and fix the cause. Soft errors need a fallback such as a repair prompt or a safe default and they must still be recorded.

![A silent failure discovered only when a user complains being slow reactive and embarrassing compared with error monitoring notifying the team the moment the failure actually happens](../images/error-monitoring/1785948014020-930430943.png)

*This comparison shows exactly why error monitoring matters more than waiting for a user to report a problem.*

### 3.3 Important components

- Validation of model output against a schema so soft errors become visible.
- An error tracking tool such as Sentry that captures exceptions with stack traces and groups them.
- Tags on every error such as model and prompt version and feature and release.
- Error rate metrics by type from the Metrics lesson for dashboards and alerts.
- Scrubbing of personal data before errors leave your system.
- Alert routing so the owning team is notified with a link to the issue.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A model call or a later step fails or returns output that fails validation.
> - The code classifies the failure as transient or permanent or soft.
> - Transient failures are retried with backoff. Others go straight to handling.
> - The final failure is captured with tags and scrubbed context and counted in an error metric.
> - The error tool groups it with similar failures and marks whether it is new.
> - Alerts fire for new issues in key paths or for error rates above the threshold.

### 4.2 Internal processing

An error tracking SDK hooks into your application. When you call capture_exception or an unhandled exception occurs it builds an event with the exception type and message and stack trace and the current tags. A before_send hook lets you scrub or drop the event. The event is sent in the background to the error service which computes a fingerprint from the stack trace and message and attaches it to an existing issue or opens a new one.

![A request failing somewhere inside the system the failure captured along with its full error context the error recorded and grouped with similar errors automatically the team alerted and able to investigate with full context right away](../images/error-monitoring/1785948015632-129114010.png)

*This flow is exactly the practical process behind catching and responding to a real production failure quickly.*

### 4.3 Data flow

Failure details flow from the application through the SDK to the error service and the error count flows into your metrics system. Each event carries a release tag so the service can show which deploy introduced an issue. Trace IDs link the error to the full trace from the Tracing lesson. Prompt and response text should stay in your own controlled log store and not in the error event unless it is scrubbed.

![Why error monitoring matters for fast reliable operations including surfacing a real failure immediately instead of waiting for a user complaint grouping similar errors together revealing the real scale of a problem and providing full context speeding up investigation and fixing](../images/error-monitoring/1785948017334-36843869.png)

*Recognizing these benefits together is exactly why error monitoring is treated as essential for any team running a production model.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

API servers and workers include the error SDK and an output validator. Errors go to an error tracking service and error counters go to Prometheus. The error service sends new issue alerts to the team chat and the metrics system sends error rate alerts to on call. Both link back to traces and logs for the same request.

![A production deployment handling real traffic continuously every failure captured with full context as it happens an error monitoring system grouping and aggregating similar failures together the team receiving an alert with enough detail to investigate immediately](../images/error-monitoring/1785948019537-500431616.png)

*This end-to-end view is exactly how error monitoring turns a raw failure into a fast actionable alert for the team.*

### 5.2 Component interaction

- This closes the Monitoring and Observability module and uses Logging and Metrics and Tracing from earlier lessons as context for every error.
- Cost Monitoring from the previous lesson shows the money side of errors since failed calls and retries still use tokens.
- The next module covers Evaluation and Reliability starting with Continuous Evaluation which catches answers that are valid but wrong.
- Rollbacks later in that module give a fast fix when a new release causes an error spike.

### 5.3 Scalability considerations

A broken release can produce thousands of identical errors per minute. Error tools sample and rate limit events and grouping keeps the issue list short. Set client side sampling for very noisy errors and make sure your own retry logic does not multiply load on a provider that is already failing. Circuit breakers stop calling a dependency for a short time after many failures.

### 5.4 Where it fits in production

Every production service should send exceptions to an error tracker and expose error rate metrics by type. LLM features should also validate outputs and record soft errors. Alerts should cover provider failures and new issues after a deploy and error rates that threaten the SLO.

---

## 6. Examples

### 6.1 Beginner example

Start by deciding which failures to retry. This sketch maps HTTP status codes from a model provider to an error type and a retry decision and shows exponential backoff delays.

```python
RETRYABLE = {408, 429, 500, 502, 503, 504}


def classify(status):
    if status == 429:
        return "rate_limited", True
    if status in (408, 504):
        return "timeout", True
    if status >= 500:
        return "provider_error", True
    if status == 400:
        return "bad_request", False
    if status in (401, 403):
        return "auth_error", False
    return "other", status in RETRYABLE


def backoff_delays(attempts, base=1.0, cap=20.0):
    return [min(cap, base * 2 ** i) for i in range(attempts)]


for status in [429, 503, 504, 400, 401]:
    kind, retry = classify(status)
    print(f"HTTP {status}: {kind:<14} retry={retry}")
print("retry delays in seconds:", backoff_delays(5))
```

Output:

```text
HTTP 429: rate_limited   retry=True
HTTP 503: provider_error retry=True
HTTP 504: timeout        retry=True
HTTP 400: bad_request    retry=False
HTTP 401: auth_error     retry=False
retry delays in seconds: [1.0, 2.0, 4.0, 8.0, 16.0]

```

Real code adds random jitter to each delay so many clients do not retry at the same instant. Official SDKs such as the OpenAI Python SDK already retry some of these errors a small number of times by default so check before adding your own loop on top.

### 6.2 Intermediate example

Grouping turns many similar messages into a few issues. A fingerprint removes the parts that change such as numbers and request IDs.

```python
import re
from collections import Counter


def fingerprint(message):
    message = re.sub(r"[0-9a-f]{8}-[0-9a-f-]{27}", "<id>", message)
    message = re.sub(r"\d+", "<n>", message)
    return message


errors = [
    "Context length exceeded: 131204 tokens > 128000 for request 3f2a1c9e-1b2c-4d5e-8f90-1234567890ab",
    "Context length exceeded: 140551 tokens > 128000 for request 9a8b7c6d-1b2c-4d5e-8f90-abcdefabcdef",
    "Tool search_orders failed: HTTP 502 after 3 attempts",
    "Context length exceeded: 129003 tokens > 128000 for request 0f0e0d0c-1b2c-4d5e-8f90-0a0b0c0d0e0f",
    "Tool search_orders failed: HTTP 502 after 3 attempts",
    "Model output failed schema: missing field 'label'",
]

for group, count in Counter(fingerprint(e) for e in errors).most_common():
    print(count, "x", group)
```

Output:

```text
3 x Context length exceeded: <n> tokens > <n> for request <id>
2 x Tool search_orders failed: HTTP <n> after <n> attempts
1 x Model output failed schema: missing field 'label'

```

Six raw errors become three issues ranked by count. The top one is a permanent error. Retrying will not help so the fix is to trim retrieved context or summarise long conversations before calling the model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team running an AI support agent tags every error with model and prompt version and tool name and release. One evening a new issue appeared in Sentry within minutes of a release. Tool refund_status failed because the model now sent order IDs as numbers instead of strings. The error rate alert fired at 3 percent and the team rolled back in ten minutes and then fixed the tool schema.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a ticket router that reports both hard and soft errors to Sentry. Tags carry model and prompt version and feature. A before_send hook scrubs emails and phone numbers. Invalid output falls back to a safe label but is still reported. Timeouts are reported and passed up so the API can return an error status. The demo sets SENTRY_DEMO so the hook prints the event instead of sending it.

```python
import json
import os
import re

import sentry_sdk

EMAIL = re.compile(r"[\w.+-]+@[\w-]+\.[\w.]+")
PHONE = re.compile(r"\b\d{10}\b")


def scrub(text):
    return PHONE.sub("[phone]", EMAIL.sub("[email]", text))


def before_send(event, hint):
    for exc in event.get("exception", {}).get("values", []):
        exc["value"] = scrub(exc.get("value", ""))
    if "message" in event:
        event["message"] = scrub(event["message"])
    if os.environ.get("SENTRY_DEMO"):
        exc = event.get("exception", {}).get("values", [{}])[-1]
        print("would send:", event["level"], event.get("tags"), exc.get("type") or event.get("message"), exc.get("value", ""))
        return None
    return event


sentry_sdk.init(
    dsn=os.environ.get("SENTRY_DSN"),
    release=os.environ.get("APP_RELEASE", "ticket-router@1.4.0"),
    environment=os.environ.get("APP_ENV", "production"),
    before_send=before_send,
)


class InvalidModelOutput(Exception):
    pass


def parse_label(raw):
    try:
        label = json.loads(raw)["label"]
    except (json.JSONDecodeError, KeyError):
        raise InvalidModelOutput(f"model returned non JSON output of {len(raw)} chars")
    if label not in {"billing", "technical", "other"}:
        raise InvalidModelOutput(f"unknown label {label!r}")
    return label


def route_ticket(ticket, call_model, model="small-chat-v1", prompt_version="v7"):
    with sentry_sdk.new_scope() as scope:
        scope.set_tag("model", model)
        scope.set_tag("prompt_version", prompt_version)
        scope.set_tag("feature", "ticket_router")
        try:
            return parse_label(call_model(ticket))
        except InvalidModelOutput as error:
            sentry_sdk.capture_exception(error)
            return "other"
        except TimeoutError as error:
            sentry_sdk.capture_exception(error)
            raise


if __name__ == "__main__":
    outputs = iter(['{"label": "billing"}', "Sure! This looks like billing.", "timeout"])

    def fake_model(ticket):
        out = next(outputs)
        if out == "timeout":
            raise TimeoutError("provider timed out for user ravi@example.com 9876543210")
        return out

    for ticket in ["charged twice", "refund pending", "app crash"]:
        try:
            print(ticket, "->", route_ticket(ticket, fake_model))
        except TimeoutError:
            print(ticket, "-> failed, returned 504 to the client")
```

Output when run with SENTRY_DEMO=1 and any DSN:

```text
charged twice -> billing
would send: error {'model': 'small-chat-v1', 'prompt_version': 'v7', 'feature': 'ticket_router'} InvalidModelOutput model returned non JSON output of 30 chars
refund pending -> other
would send: error {'model': 'small-chat-v1', 'prompt_version': 'v7', 'feature': 'ticket_router'} TimeoutError provider timed out for user [email] [phone]
app crash -> failed, returned 504 to the client

```

### 7.2 Code explanation

- sentry_sdk.init reads the DSN and release and environment from environment variables so each deploy reports its own release.
- before_send runs on every event before it leaves the process. It scrubs emails and phone numbers from messages and can drop events entirely by returning None.
- new_scope keeps the tags for this request separate from other requests running at the same time.
- parse_label turns invalid or unexpected output into an InvalidModelOutput exception so a soft error becomes visible. The message records the output length and not the text itself.
- The soft error returns a safe default of other so the user still gets a result while the team gets an issue.
- The timeout is captured and then raised again so the caller can return a 504 and the request is counted as failed.

### 7.3 Best coding practices

- Validate every structured model output against a schema and treat failures as errors.
- Retry only transient errors and cap attempts and add jitter.
- Tag errors with model and prompt version and feature and release.
- Scrub personal data and never send full prompts or responses to third party error tools without a review.
- Never swallow an exception without recording it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- sentry-sdk for Python which captures exceptions and supports tags and scopes and before_send scrubbing.
- Pydantic for validating model output against a schema so soft errors raise clear exceptions.
- tenacity for retries with exponential backoff and jitter.
- The built in retry settings of provider SDKs such as max_retries and timeout in the OpenAI client.

### 8.2 Frameworks

Error tracking services include Sentry and Rollbar and Bugsnag and the error tracking features in Datadog and New Relic and Grafana. LLM observability tools such as Langfuse and LangSmith also mark failed generations inside traces which helps with soft errors such as invalid tool calls.

### 8.3 Tools

Prometheus alert rules on error rate by type and Alertmanager or PagerDuty for routing. Status pages of model providers and their API status feeds help confirm whether an error spike is on their side.

### 8.4 When to use each

| Error | Handling |
|---|---|
| 429 rate limit | Retry with backoff and jitter. Alert if sustained since you may need a higher quota |
| 5xx or timeout from provider | Retry a few times then fall back to another model or region if available and alert on rate |
| 400 or context length exceeded | Do not retry. Report and fix the input size or request format |
| Invalid JSON or schema failure | Try one repair or re-ask then use a safe default and report as a soft error |
| Refusal or guardrail block | Count and sample for review since a rise may mean a prompt or model change |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Problems are found in minutes instead of from user complaints.
- Grouping turns floods of errors into a short ranked list.
- Release tags show which deploy introduced an issue.
- Soft error tracking reveals quality problems that never raise exceptions.

### 9.2 Drawbacks

- Captured context can leak personal data if not scrubbed.
- Too many alerts cause fatigue and ignored alerts.
- Soft errors need explicit validation code.
- Hosted error tools add cost at high event volumes.

### 9.3 Trade-offs

More context in each error speeds up debugging but raises privacy risk. Aggressive retries hide transient failures from users but add latency and cost and can overload a struggling provider. Alerting on every new issue catches problems early but can be noisy. Most teams alert on new issues only in critical paths.

### 9.4 Common mistakes

- Catching exceptions and returning a fallback without reporting anything.
- Retrying permanent errors such as context length exceeded.
- Sending full prompts with customer data to an external error service.
- Alerting on single errors instead of rates.
- Not tagging errors with model and prompt version so regressions cannot be traced.

---

## 10. Best Practices

### 10.1 Industry standards

Teams typically report every unhandled exception to an error tracker and keep error rate SLOs with alerts. They review new issues after each release and scrub personal data before events leave their systems.

### 10.2 Optimization techniques

Use structured output features or constrained decoding where your provider or serving engine supports them to cut schema failures. Trim context before calls to avoid context length errors. Add a fallback model for provider outages.

### 10.3 Performance recommendations

Keep retry budgets small so users do not wait through long retry chains. Send error events asynchronously which error SDKs do by default so reporting never slows the request.

---

## 11. Real Company Usage

### 11.1 Sentry

Sentry is a widely used open source error tracking platform. Its SDKs capture exceptions with stack traces and tags and releases and its before_send hook is the documented way to scrub data before events are sent.

### 11.2 OpenAI

The OpenAI API documents error codes such as 429 for rate limits and 5xx for server errors and recommends retrying with exponential backoff. Its Python SDK retries some errors automatically with a configurable max_retries.

### 11.3 Anthropic

Anthropic's API documents an overloaded error and rate limit responses that clients should retry with backoff which is the same transient versus permanent split this lesson uses.

### 11.4 Google SRE

Google's Site Reliability Engineering books introduced error budgets which tie how many errors are acceptable to an SLO and guide when to alert.

### 11.5 AWS

The AWS Architecture Blog article on exponential backoff and jitter explains why randomised delays prevent many clients from retrying at the same moment.

### 11.6 Pydantic

Pydantic is the standard Python library for validating structured data and is widely used to validate LLM output so schema failures surface as clear errors.

### 11.7 Production architecture

A typical setup validates outputs and classifies errors in a shared model client. Transient errors are retried and final failures go to an error tracker with tags and to error rate metrics. Alerts route to the owning team and every issue links to its trace and release.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add error monitoring to an LLM feature that returns structured output and make sure both a provider failure and a bad output are caught and reported.

### 12.2 Step-by-step implementation

1. Define a Pydantic model or JSON schema for the expected output.
2. Wrap the model call with retry for transient errors only as in section 6.1.
3. Set up Sentry or another error tracker with before_send scrubbing and tags as in section 7.1.
4. Add an error counter by type from the Metrics lesson.
5. Force a soft error with a prompt that returns plain text and a hard error by setting a tiny timeout.
6. Confirm both appear as separate grouped issues and that the error rate alert fires.

### 12.3 Production-ready approach

A production ready setup reviews new issues after every deploy and keeps a runbook per common error type. It has alerts on error rate by type and a documented fallback for provider outages and a policy on what data error events may contain.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include broad except blocks that hide failures and retry loops that never stop. Another is fingerprints that include request IDs so every error becomes a new issue and the list grows without limit.

### 13.2 Debugging techniques

Start from the grouped issue and its first seen time and release. Open the linked trace to see the inputs size and model version and tool calls. Compare a failing request with a successful one from the same minute.

### 13.3 Monitoring

Watch error rate by type and model and feature. Watch soft error rates such as schema failure rate and refusal rate. A slow rise in soft errors after a model upgrade is a common warning sign.

### 13.4 Logging

Log the error type and trace ID and model and prompt version for every failure. Keep raw prompt and response text only in a controlled store with access limits and retention rules.

### 13.5 Security

Scrub personal data before events leave your system and restrict who can view error details. Authentication failures in bulk can mean a leaked or revoked key so alert on them. A burst of refusals or guardrail blocks may indicate prompt injection attempts.

### 13.6 Cost optimization

Errors waste tokens. Track retries and failed calls in Cost Monitoring and fix the top error groups first. Lower event volume to the error service with sampling for very noisy known issues.

---

## 14. Summary

### 14.1 Key takeaways

- LLM apps have hard errors that raise exceptions and soft errors that return unusable output.
- Validate outputs so soft errors become visible.
- Retry only transient errors with backoff and report the rest with context.
- Group errors and alert on rates and new issues rather than single events.

### 14.2 Important points to remember

- Never send unscrubbed prompts or personal data to external error tools.
- Tag every error with model and prompt version and release.
- Context length errors are permanent so do not retry them.
- The next module covers Evaluation and Reliability starting with Continuous Evaluation which checks answers that look fine but are wrong.

### 14.3 Quick revision

Error Monitoring captures hard and soft failures with scrubbed context and groups them and alerts on rates and new issues. Retries cover transient errors while permanent ones are fixed at the source. This completes the Monitoring and Observability module. The next module covers Evaluation and Reliability starting with Continuous Evaluation.

