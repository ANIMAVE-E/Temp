# Logging

*AI Engineer › Orchestration Frameworks › Reliability & Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/logging

Monitoring tells you that something is wrong through dashboards and alerts. Logging tells you what actually happened in one specific request. This lesson covers logging for AI applications such as chat assistants and RAG pipelines and agents. It shows what to record at each stage and how to make logs searchable and how to keep personal data out of them.

![System events recorded for later review making debugging much easier](../images/logging/1785845478266-286984390.png)

*This is exactly what logging does: it creates a record of system events that makes debugging and review possible later.*

---

## 1. Introduction

### 1.1 What is it?

Logging records detailed information about each request as it moves through an AI application. For a RAG pipeline that means the question and the retrieved documents with their scores and the model call with its token usage and latency and the final answer. Together these entries create a history you can search later to debug and analyse.

### 1.2 Why does it exist?

Logging exists because understanding exactly what happened in one problem request needs a detailed record and not just an aggregated metric. A dashboard can show that average latency rose. Only logs show that request req-42 retrieved the wrong policy document and then spent 1.8 seconds in the model call.

### 1.3 Why should you learn it?

Logging is essential for debugging any production AI system. LLM output is not deterministic so you often cannot reproduce a bad answer by running the same question again. The log of what was retrieved and which model and prompt version were used is often the only evidence you have.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A flight recorder captures detailed data throughout a flight letting investigators reconstruct exactly what happened if something goes wrong. Logging does this same detailed recording for a RAG system's requests.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user reports that the assistant quoted a 30 day refund window when the real policy is 7 days. Without a record of that request the team can only guess. With structured logs they search by request ID and see that retrieval returned an old policy file with a high score. They fix the index instead of rewriting the prompt.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without logging debugging a specific reported issue would require guessing since there would be no detailed record of what actually happened during that particular request.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Logging | Recording detailed information about individual events for later analysis |
| Structured logging | Logging each event as a consistent machine-readable record such as JSON with named fields |
| Log level | The severity of an entry such as DEBUG or INFO or WARNING or ERROR |
| Request ID | A unique ID attached to every log entry of one request so its entries can be grouped |
| Redaction | Removing or masking personal data such as emails and phone numbers before a log is written |
| Retention | How long logs are kept before they are deleted |

### 3.2 Fundamental principles

What gets logged typically includes the request ID and timestamp and the user question and the retrieved documents with scores and the model name and prompt version and token usage and latency per stage and the final answer or error. Log every stage with the same request ID. Use INFO for normal events and WARNING for suspicious ones such as a low retrieval score and ERROR for failures.

![What gets logged including query and timestamp retrieved context and scores and generated answer and latency](../images/logging/1785797429225-888135056.png)

*Capturing each of these pipeline stages is exactly what makes logging useful for reconstructing and debugging a specific request after the fact.*

### 3.3 Important components

- A logging framework capturing structured events at each pipeline stage.
- A log storage system retaining logs for later search and analysis.
- Consistent structured fields making logs easy to search and filter.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Log the incoming query along with a timestamp and request identifier.
> - Log the retrieved context and its relevance scores as retrieval completes.
> - Log the generated answer and total latency as generation completes.
> - Store these logs for later search analysis and debugging.

### 4.2 Internal processing

When a user reports a bad answer the team looks up all logs for that request ID. It reads the stages in order and finds the first stage where things went wrong. That might be retrieval returning the wrong documents or the model ignoring good context or a guardrail blocking a valid answer.

![A user reporting a bad answer looking up logs for that request tracing through each pipeline stage identifying root cause](../images/logging/1785797430875-556661523.png)

*This debugging flow is exactly why detailed logging matters so much: it turns an otherwise unexplainable complaint into a traceable investigable issue.*

### 4.3 Data flow

Monitoring provides real-time health through aggregated signals such as error rate and p95 latency. Logging provides a detailed record of individual events. In practice metrics tell you when to look and logs tell you where to look. Each application writes logs to standard output and a log shipper sends them to central storage where they can be searched.

![Monitoring covered in previous lesson providing real-time health aggregated signals and logging providing detailed record of individual events](../images/logging/1785797432374-381497508.png)

*This distinction is exactly why both monitoring and logging are needed together each serving a different but complementary purpose in a production system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Structured logging using consistent fields makes logs easy to search filter and analyze later far more so than unstructured free-text logs.

![Structured logging with consistent fields being easy to search filter and analyze later](../images/logging/1785797433992-516065528.png)

*This structured approach is exactly what turns raw logs into a genuinely useful debugging and analysis tool rather than an unsearchable pile of text.*

### 5.2 Component interaction

- Logging complements monitoring by providing the detailed record that aggregated metrics cannot.
- It should capture data from every stage of the pipeline from retrieval and re-ranking through generation and guardrails.
- Observability builds on logs together with metrics and traces to give a fuller picture of system behaviour.

### 5.3 Scalability considerations

Logging volume grows directly with traffic. Full prompts and answers can be several kilobytes per request so logging them all at scale gets expensive. Many teams log metadata for every request and full text only for a sample or for requests that errored or got negative feedback.

### 5.4 Where it fits in production

Logging fits into every production AI system as an essential debugging and analysis tool applied consistently across every stage.

---

## 6. Examples

### 6.1 Beginner example

Adding structured JSON logging to a pipeline so each request writes the question and answer with a request ID.

### 6.2 Intermediate example

Capturing retrieval scores and per stage latency and token usage and adding a warning when the top retrieval score is low. The code in section 7 does this.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Production RAG systems commonly log every stage with a shared request ID and ship the logs to a central store. When a user clicks thumbs down the app records the feedback against the same request ID so the team can pull up exactly what was retrieved and generated.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable structured logging setup built on Python's standard logging module. It writes JSON lines with a request ID from a context variable and redacts emails and phone numbers. A fake timer keeps the printed latencies the same on every run.

```python
import contextvars
import json
import logging
import re
import sys
import time
import uuid

request_id_var = contextvars.ContextVar("request_id", default="-")
EMAIL = re.compile(r"[\w.+-]+@[\w-]+\.[\w.]+")
PHONE = re.compile(r"\b\d{10}\b")


def redact(text):
    return PHONE.sub("[PHONE]", EMAIL.sub("[EMAIL]", text))


class JsonFormatter(logging.Formatter):
    def __init__(self, include_time=True):
        super().__init__()
        self.include_time = include_time

    def format(self, record):
        entry = {"level": record.levelname, "event": record.getMessage(), "request_id": request_id_var.get()}
        if self.include_time:
            entry["ts"] = self.formatTime(record, "%Y-%m-%dT%H:%M:%S")
        entry.update(getattr(record, "fields", {}))
        return json.dumps(entry)


def setup_logger(include_time=True):
    handler = logging.StreamHandler(sys.stdout)
    handler.setFormatter(JsonFormatter(include_time))
    logger = logging.getLogger("ai_app")
    logger.handlers = [handler]
    logger.setLevel(logging.INFO)
    logger.propagate = False
    return logger


def log(logger, event, level=logging.INFO, **fields):
    logger.log(level, event, extra={"fields": fields})


def answer_question(logger, question, timer=time.perf_counter, request_id=None):
    request_id_var.set(request_id or str(uuid.uuid4()))
    start = timer()
    log(logger, "request_received", question=redact(question))

    chunks = [{"doc": "refund-policy.md", "score": 0.82}, {"doc": "faq.md", "score": 0.41}]
    log(logger, "retrieval_done", top_docs=[c["doc"] for c in chunks],
        top_score=chunks[0]["score"], ms=round((timer() - start) * 1000))

    usage = {"input_tokens": 812, "output_tokens": 64}
    log(logger, "llm_call_done", model="gpt-5-mini", **usage, ms=round((timer() - start) * 1000))

    if chunks[0]["score"] < 0.5:
        log(logger, "low_retrieval_score", level=logging.WARNING)
    return "Refunds are processed within 5 to 7 working days."


if __name__ == "__main__":
    logger = setup_logger(include_time=False)
    fake_clock = iter([0.0, 0.120, 1.870])
    answer_question(
        logger,
        "My email is asha@example.com and phone 9876543210. When will my refund come?",
        timer=lambda: next(fake_clock),
        request_id="req-42",
    )

```

### 7.2 Code explanation

- JsonFormatter turns each record into one JSON line and merges in any extra fields passed with the log call.
- request_id_var is a ContextVar so concurrent async requests each see their own request ID.
- redact masks emails and ten digit phone numbers before the question is written.
- Each stage logs its own event name with useful fields such as top_score and token counts and elapsed milliseconds.
- The low_retrieval_score warning fires only when the best chunk scores under 0.5 so it does not appear in this run.
- include_time is turned off in the demo so the output is the same every time. In production keep the timestamp.

```text
{"level": "INFO", "event": "request_received", "request_id": "req-42", "question": "My email is [EMAIL] and phone [PHONE]. When will my refund come?"}
{"level": "INFO", "event": "retrieval_done", "request_id": "req-42", "top_docs": ["refund-policy.md", "faq.md"], "top_score": 0.82, "ms": 120}
{"level": "INFO", "event": "llm_call_done", "request_id": "req-42", "model": "gpt-5-mini", "input_tokens": 812, "output_tokens": 64, "ms": 1870}
```

### 7.3 Best coding practices

- Use structured JSON logs rather than free text messages so they are easy to search and filter.
- Include a unique request ID in every log entry so a request can be traced end to end.
- Redact personal data before writing logs and never log API keys or passwords.
- Log token usage and model name so cost questions can be answered from logs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Python's built-in logging module is enough for structured JSON logs with a custom formatter.
- structlog and loguru make structured logging in Python more convenient.
- The ELK stack which is Elasticsearch and Logstash and Kibana or Grafana Loki store and search logs at scale.

### 8.2 Frameworks

FastAPI and other web frameworks work well with middleware that creates a request ID per request and stores it in a context variable for every log call. OpenTelemetry can attach the same trace ID to logs and traces.

### 8.3 Tools

LLM focused tools such as Langfuse and LangSmith and Arize Phoenix record prompts and responses and token usage per call so you can browse model calls next to your application logs.

### 8.4 When to use each

Use standard logging with a JSON formatter for application events. Send logs to a central store such as Loki or Elasticsearch or a cloud logging service. Add an LLM tracing tool when you need to inspect prompts and responses in detail.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a detailed traceable record for debugging specific reported issues.
- Enables retrospective analysis of patterns across many past requests.

### 9.2 Drawbacks

- Log volume can grow significantly at scale requiring careful storage and retention planning.
- Overly verbose logging can add some latency overhead to each request.

### 9.3 Trade-offs

Logging trades some storage cost and minor overhead for essential debugging and analysis capability.

### 9.4 Common mistakes

- Using unstructured free-text logs that are difficult to search and analyze systematically.
- Not including a request identifier making it hard to trace a single request across multiple log entries.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses structured logging with consistent fields and a unique request identifier for full traceability.

### 10.2 Optimization techniques

Set sensible log retention policies balancing the value of historical data against storage cost.

### 10.3 Performance recommendations

Log asynchronously where possible minimizing the latency impact of logging on the actual request path.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud Logging accepts structured JSON logs and lets you query them by any field. Google's SRE book also discusses the value of structured logs for debugging distributed systems.

### 11.2 OpenAI

The OpenAI API returns a request ID header with every response. Logging it lets you match your own logs to a specific API call when you contact support.

### 11.3 Uber

Uber open sourced zap which is a fast structured logging library for Go.

### 11.4 Grafana Labs

Grafana Labs built Loki which indexes only log labels rather than full text to keep storage costs low at large scale.

### 11.5 Amazon

AWS CloudWatch Logs Insights can query JSON log fields directly which makes structured logs much easier to search than plain text.

### 11.6 Langfuse

Langfuse is an open source LLM engineering platform that records each model call with its prompt and response and token usage and latency.

### 11.7 Production architecture

A typical production AI system logs every stage as structured JSON with a shared request ID. Logs go to standard output and a shipper sends them to central storage with a retention policy. Prompts and answers are redacted and sometimes sampled.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add structured logging to a RAG pipeline and use it to debug a simulated problematic request.

### 12.2 Step-by-step implementation

1. Add the JSON logger from section 7 to a small RAG pipeline.
2. Log retrieval scores and model usage and latency for each request.
3. Run a batch of questions including one that retrieves the wrong document.
4. Use the logs to find that request by its low score and identify the cause.
5. Add redaction tests that confirm emails and phone numbers never reach the log.

### 12.3 Production-ready approach

A production-ready approach uses a dedicated log storage and analysis system with structured consistent fields and sensible retention policies.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not including a request identifier in logs making it difficult to trace a single request's full path through the pipeline.

### 13.2 Debugging techniques

If a specific issue is hard to debug check whether logging captures enough detail at each relevant pipeline stage.

### 13.3 Monitoring

Monitor log volume and storage growth ensuring retention policies remain sustainable as traffic scales.

### 13.4 Logging

Log consistently across every pipeline stage from retrieval through generation and guardrails for complete traceability.

### 13.5 Security

Logs often contain user questions which may include names and phone numbers and account details. Redact personal data before writing and never log API keys or auth tokens. Restrict log access and follow India's Digital Personal Data Protection Act and any other privacy rules that apply to your users.

### 13.6 Cost optimization

Set sensible log retention periods balancing the debugging value of historical logs against ongoing storage cost.

---

## 14. Summary

### 14.1 Key takeaways

- Logging records detailed information about individual requests for later analysis.
- Structured JSON logs with a request ID make one request easy to trace across stages.
- For AI apps log retrieval scores and model name and token usage and latency.
- Redact personal data and set retention limits.

### 14.2 Important points to remember

- Use structured logging with a unique request ID for full traceability.
- Set sensible retention policies to balance value against storage cost.
- Observability builds on logs together with metrics and traces.

### 14.3 Quick revision

Logging records structured details about each request as it moves through an AI application. A shared request ID and fields such as retrieval scores and token usage and latency make it possible to debug a specific bad answer. Redaction and retention limits keep logs safe and affordable.

