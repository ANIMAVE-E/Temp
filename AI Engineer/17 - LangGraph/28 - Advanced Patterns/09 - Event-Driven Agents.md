# Event-Driven Agents

*AI Engineer › LangGraph › Advanced Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/event-driven-agents-2

The previous topic Workflow Automation handled a request that a person started directly. Event-Driven Agents start a different way. The graph wakes up on its own when something happens somewhere else. A file lands in a storage bucket. A row changes in a database. A clock reaches 8 AM. Nobody types a message and nobody waits for a reply. This topic brings together cloud storage from Module 22 and serverless deployment from Module 24 so that the graph runs on those events.

Most of this course so far has been about chat style agents with streaming replies. A lot of valuable automation is not conversational at all. It runs quietly in the background and its output is a database row or an alert or a message in a team channel. The graph code stays almost the same. What changes is how it is triggered and how you make it safe when nobody is watching.

![Event-Driven Agent wakes up when something happens no user sitting at a chat window](../images/event-driven-agents-2/1786095920906-725480524.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An HR team in Hyderabad already had a LangGraph agent that classified and summarised documents. It only ran when someone opened a chat and pasted a file name. So most documents were never processed. The team connected the same graph to an S3 upload event through an AWS Lambda function. Now every offer letter contract and invoice that lands in the bucket is classified and summarised within seconds and the result is stored for search. No one has to remember to start it.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An agent that runs only when a person starts it misses all the work that should happen automatically. New files pile up unprocessed. Daily reports are late when the person who runs them is on leave. The trigger for this kind of work is an event in the system and not a human at a chat window.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Events give you automation that happens on time every time. They also bring new problems that chat agents do not have. Events can arrive twice. Failures happen when nobody is looking. Runs must finish within the limits of the platform that hosts them. Learning to handle these is what turns a demo agent into a background service you can trust.

---

## 2. Core Concepts

### 2.1 The trigger replaces the chat message

In a chat agent an HTTP endpoint from Module 23 receives a user message and passes it to the graph. In an event driven agent the input is an event payload. An S3 upload event carries the bucket name and object key. A scheduled event carries the time it fired. A database change event carries the changed row. Your handler turns that payload into the graph's input state.

### 2.2 Serverless as the natural runtime from Module 24

Serverless functions such as AWS Lambda run only when an event arrives and you pay only for that time. That fits background agents well. Keep the platform limits in mind though. A Lambda invocation can run for at most 15 minutes. A long multi step agent may need a queue and a container service or a durable workflow instead of a single function call.

### 2.3 The result goes somewhere other than a chat reply

There is no user waiting so the graph's output must be written somewhere useful. Typical destinations are a database table from Module 22 or a message to Slack or email. Another option is a new event that triggers the next step. Decide this destination up front because it is the only way anyone will see the work.

### 2.4 Idempotency because events can repeat

Most event systems deliver at least once and not exactly once. AWS documents that S3 event notifications can occasionally be delivered more than once. Lambda also retries an asynchronous invocation that fails. So your handler must be idempotent. Processing the same event twice must leave the same result as processing it once. The usual method is an event id such as bucket plus key plus ETag. You record that id the first time and skip any event whose id was already claimed. This is the same concern you met in the Retry Agent topic.

| Trigger | Example Event | Typical Use |
|---|---|---|
| User message over HTTP from Module 23 | POST /chat with a question | Conversational agent |
| Storage upload | S3 ObjectCreated event | Classify or extract every new file |
| Schedule | EventBridge rule at 08:00 IST | Daily summaries and reports |
| Queue or stream message | SQS message or Kafka record | Steady background processing with retries |
| Webhook from another service | Payment captured or ticket created | React to activity in a third party system |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a complete Event-Driven Agent**
> 
> - Something happens such as a file upload or a scheduled time.
> - The event source invokes a serverless function with the event payload.
> - The handler builds an event id and skips the event if that id was already processed.
> - The handler turns the payload into input state and invokes the graph.
> - The graph stores or forwards its result since nobody is waiting for a reply.
> - Failures are logged with the event id and raise an alert.

![A file uploaded triggering a serverless function invoking the graph automatically storing the result with no human waiting](../images/event-driven-agents-2/1786095923092-871881590.png)

---

## 4. Architecture & System Design

### 4.1 The graph as an event handler

The compiled graph itself does not need to know it is event driven. A thin handler sits in front of it. It parses the event and checks idempotency. It calls graph.invoke and records the outcome. Keeping this layer thin means you can test the graph with plain dictionaries and reuse it behind a chat endpoint as well.

For high volume sources put a queue such as SQS between the event and the function. The queue absorbs bursts and retries failed messages. After a set number of attempts it moves a message that keeps failing to a dead letter queue for a person to inspect. This matters for LLM agents because model APIs have rate limits and a burst of 5,000 uploads should not become 5,000 parallel model calls.

---

## 5. Examples

### 5.1 A simple example

A scheduled trigger is the simplest event. This handler receives an event like the ones an EventBridge schedule sends and works out which day to summarise in Indian time.

```python
from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

IST = ZoneInfo("Asia/Kolkata")

def scheduled_handler(event, context):
    fired_at = datetime.fromisoformat(event["time"].replace("Z", "+00:00")).astimezone(IST)
    report_day = (fired_at - timedelta(days=1)).date()
    print(f"Triggered by {event['source']} at {fired_at:%Y-%m-%d %H:%M} IST")
    print(f"Summarising activity for {report_day}")
    return {"report_day": str(report_day)}

sample_event = {"source": "aws.events", "time": "2026-11-30T02:30:00Z"}
scheduled_handler(sample_event, None)

# Output:
# Triggered by aws.events at 2026-11-30 08:00 IST
# Summarising activity for 2026-11-29

```

The rule fired at 02:30 UTC which is 08:00 IST. Using the event's own time rather than the current clock means a delayed or retried run still summarises the correct day.

### 5.2 A slightly bigger example

S3 upload events need two details right. Object keys arrive URL encoded so spaces become plus signs. The same event can arrive twice. This example handles both.

```python
from urllib.parse import unquote_plus

processed = set()

def handle_s3_event(event):
    for record in event["Records"]:
        bucket = record["s3"]["bucket"]["name"]
        key = unquote_plus(record["s3"]["object"]["key"])
        etag = record["s3"]["object"]["eTag"]
        event_id = f"{bucket}/{key}/{etag}"
        if event_id in processed:
            print(f"Skipped duplicate: {key}")
            continue
        processed.add(event_id)
        print(f"Processing: {key}")

upload = {"Records": [{"s3": {
    "bucket": {"name": "acme-inbox"},
    "object": {"key": "invoices/Nov+2026/bill+no+7.pdf", "eTag": "9b2cf535f27731c9"},
}}]}

handle_s3_event(upload)
handle_s3_event(upload)

# Output:
# Processing: invoices/Nov 2026/bill no 7.pdf
# Skipped duplicate: invoices/Nov 2026/bill no 7.pdf

```

unquote_plus turns the encoded key back into the real file name. The second delivery of the same event is skipped because its event id was already recorded. In production the set would be a database table so that the record survives between function runs.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A compliance team can wire a document classification graph to every upload in a storage bucket. Each run records the event id and the category and a short summary along with a trace id from Module 21. When an auditor asks when a particular file was reviewed the team looks it up by event id instead of searching logs. Files that fail three times land in a dead letter queue that someone checks each morning.

---

## 6. Code Implementation

An AWS Lambda handler triggered by an S3 upload. It decodes the key and claims the event in DynamoDB with a conditional write so duplicates are skipped. It reads the file and invokes the graph. my_agent stands for the module where you build and compile your graph.

```python
from urllib.parse import unquote_plus
import boto3
from botocore.exceptions import ClientError
from my_agent import graph

s3 = boto3.client("s3")
seen = boto3.resource("dynamodb").Table("processed_events")

def first_time(event_id: str) -> bool:
    try:
        seen.put_item(Item={"pk": event_id}, ConditionExpression="attribute_not_exists(pk)")
        return True
    except ClientError as err:
        if err.response["Error"]["Code"] == "ConditionalCheckFailedException":
            return False
        raise

def handler(event, context):
    for record in event["Records"]:
        bucket = record["s3"]["bucket"]["name"]
        key = unquote_plus(record["s3"]["object"]["key"])
        event_id = f"{bucket}/{key}/{record['s3']['object']['eTag']}"
        if not first_time(event_id):
            print(f"Duplicate event skipped: {key}")
            continue
        body = s3.get_object(Bucket=bucket, Key=key)["Body"].read()
        result = graph.invoke({"source": f"s3://{bucket}/{key}", "text": body.decode("utf-8", errors="ignore")})
        print(f"Processed {key}: {result['category']}")

```

The conditional put_item succeeds only if no item with that key exists yet. That makes the duplicate check safe even when two copies of the event run at the same time in different Lambda instances. Raising any other error lets Lambda's retry mechanism try again.

---

## 7. Libraries & Ecosystem

- Serverless platforms from Module 24 such as AWS Lambda and Azure Functions and Google Cloud Run functions (formerly Cloud Functions). All of them support storage queue and schedule triggers.
- Event sources such as S3 event notifications and Amazon EventBridge schedules and SQS queues.
- boto3 for reading the uploaded object and for the DynamoDB idempotency table.
- Tracing from Module 21 such as LangSmith so you can inspect runs that no one watched live.
- An alerting tool such as CloudWatch alarms so failures reach a person.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Work happens automatically and on time without anyone starting it.
- Serverless billing means you pay only when events arrive.
- Capacity scales with the number of events with a queue to smooth out bursts.
- The same graph can serve both a chat endpoint and background events.

### 8.2 Limitations

- No one is watching so failures can go unnoticed without alerting.
- Duplicate deliveries need idempotent handling.
- Function time limits such as 15 minutes on Lambda rule out very long agent runs in a single invocation.
- Bursts of events can hit model rate limits unless a queue controls concurrency.
- Debugging is harder because you must reproduce the exact event payload.

### 8.3 Alternatives to consider

For events that need a long running or multi step process with waits such as approvals use a durable option. LangGraph with a persistent checkpointer from Module 11 or a workflow service such as AWS Step Functions both work. If the challenge is not the trigger but a task that needs several reasoning steps chained together read the next topic Multi-Step Reasoning.

---

## 9. Best Practices

- Build an event id from stable fields and claim it with an atomic write before doing any work.
- Use the event's own timestamp and not the current time when deciding what data to process.
- Put a queue in front of the function when volume is high and set a dead letter queue for repeated failures.
- Write every result somewhere visible and send failures to an alert channel.
- Save sample event payloads from production so you can replay them in tests.

---

## 10. Real Company Usage

S3 event notifications to Lambda is one of the most common serverless patterns and AWS publishes reference examples for image and document processing built on it.

AWS Lambda documentation recommends making functions idempotent because the same event can be delivered more than once. Teams that run background agents follow this advice with an idempotency table or with the idempotency utility in Powertools for AWS Lambda.

Because no user is watching teams treat alerting as part of the feature. A background agent without alerts on failures and dead letter queues is not considered production ready.

---

## 11. Hands-on Project

Here is a complete event driven agent you can run on your laptop. A file upload event is simulated as a dictionary. SQLite stands in for the idempotency table and the results store. The graph classifies the document with an LLM and stores the result. The same event is then delivered twice to show the duplicate being skipped. It needs an OpenAI API key.

```python
import sqlite3
from datetime import datetime, timezone
from typing import Literal, TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

db = sqlite3.connect("events.db")
db.execute("CREATE TABLE IF NOT EXISTS processed (event_id TEXT PRIMARY KEY, received_at TEXT)")
db.execute("CREATE TABLE IF NOT EXISTS documents (source TEXT, category TEXT, summary TEXT, processed_at TEXT)")

class Classification(BaseModel):
    category: Literal["invoice", "contract", "offer_letter", "other"]
    summary: str = Field(description="One sentence summary of the document")

classifier = ChatOpenAI(model="gpt-4o-mini", temperature=0).with_structured_output(Classification)

class State(TypedDict, total=False):
    source: str
    text: str
    category: str
    summary: str

def classify_node(state: State) -> dict:
    result = classifier.invoke("Classify this document and summarise it.\n\n" + state["text"][:8000])
    return {"category": result.category, "summary": result.summary}

def store_node(state: State) -> dict:
    with db:
        db.execute(
            "INSERT INTO documents VALUES (?, ?, ?, ?)",
            (state["source"], state["category"], state["summary"], datetime.now(timezone.utc).isoformat()),
        )
    return {}

builder = StateGraph(State)
builder.add_node("classify", classify_node)
builder.add_node("store", store_node)
builder.add_edge(START, "classify")
builder.add_edge("classify", "store")
builder.add_edge("store", END)
graph = builder.compile()

def claim_event(event_id: str) -> bool:
    with db:
        cur = db.execute(
            "INSERT OR IGNORE INTO processed VALUES (?, ?)",
            (event_id, datetime.now(timezone.utc).isoformat()),
        )
    return cur.rowcount == 1

def on_file_uploaded(event: dict) -> None:
    event_id = f"{event['path']}/{event['etag']}"
    if not claim_event(event_id):
        print(f"Duplicate event skipped: {event['path']}")
        return
    try:
        result = graph.invoke({"source": event["path"], "text": event["text"]})
    except Exception:
        with db:
            db.execute("DELETE FROM processed WHERE event_id = ?", (event_id,))
        raise
    print(f"Processed {event['path']}: {result['category']} | {result['summary']}")

upload = {
    "path": "inbox/offer-letter-priya.txt",
    "etag": "a41f09",
    "text": "Dear Priya, we are pleased to offer you the role of Data Engineer at a CTC of 18 LPA starting 5 January 2027.",
}
on_file_uploaded(upload)
on_file_uploaded(upload)
print(db.execute("SELECT COUNT(*) FROM documents").fetchone()[0], "document row stored")

```

The first call classifies the letter and stores one row. The second call finds the event id already claimed and prints Duplicate event skipped. The final line confirms only one document row was stored. A typical run prints Processed inbox/offer-letter-priya.txt: offer_letter followed by a one line summary. If the graph raises an error the claim is deleted so a retry can process the file again. To run it for real put on_file_uploaded behind the Lambda handler from section 6.

---

## 12. Production Tips & Debugging

- Log the event id with every log line and trace so one search shows everything about a run.
- Alert on failures and on a growing dead letter queue rather than only on crashes.
- Keep handlers short and push heavy work into a queue if a run might exceed the function time limit.
- Replay saved event payloads locally when debugging instead of uploading test files to production buckets.

> **Common mistake**
> 
> Assuming each event arrives exactly once. Then one upload triggers the function twice and the same document is stored as two records or the same email is sent twice. Always claim an event id with an atomic write before acting.

---

## 13. Summary

An Event-Driven Agent runs a graph in response to events such as uploads and schedules instead of chat messages. A thin handler parses the event and checks for duplicates before invoking the graph and stores the result where people will see it.

- Storage triggers from Module 22 and serverless functions from Module 24 are the most common combination.
- Events can repeat so handlers must be idempotent and failures must raise alerts.
- Queues and dead letter queues protect model rate limits and catch repeated failures.
- The last topic in this module Multi-Step Reasoning brings the planning patterns from Module 17 together into one reasoning agent.

