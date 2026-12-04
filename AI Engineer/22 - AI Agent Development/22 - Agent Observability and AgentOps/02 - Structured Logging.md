# Structured Logging

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-structured-logging

Most programs start with print lines like processing order or something went wrong. They read well while you watch the screen. In production an agent writes millions of such lines across many runs at the same time. When a user asks what happened to one order those lines are useless. They carry no order id and no run id and no reason. **Structured logging** writes each event as a record with named fields instead of a sentence. A record holds the time and the level and the event name. It also holds ids that tie it to a run and a user and any useful values. Log tools can then filter and count records like rows in a table. Personal data such as phone numbers is masked before the record leaves the agent.

![An agent event becomes one JSON record with named fields. Phone numbers and secrets are masked. The record goes to a log store. People filter by run id or order or level](../images/aad-structured-logging/overview.png)

*Logs you can query like a table.*

This lesson covers what goes into a log record and how to choose levels. It also covers what must never be logged. A Python example then logs a ginger order agent both ways and answers one question from each set of logs.

---

## 1. Understanding Structured Logs

These words describe logs that machines can read.

- **Log record:** One entry describing one event at one moment.
- **Structured log:** A record made of named fields and usually written as JSON.
- **Log level:** How serious an event is such as INFO or WARNING or ERROR.
- **Correlation id:** An id like a run id that links all records of one task.
- **Log store:** A system that keeps logs and lets people search them.
- **Redaction:** Masking personal data or secrets before writing a record.

> 💡 **Think of It Like This**
> 
> Think of the dispatch desk of a ginger cooperative in Kangpokpi. One clerk writes notes like sent a truck today in a diary. Another fills a printed form with columns for date and order number and buyer and kilograms and result.
> 
> When a buyer calls about an order the diary is no help. Yet anyone can search the form in a minute by order number.
> 
> **The diary is free text logging. A printed form with columns is a structured log. Its order number column is the correlation id.**

---

## 2. A Real Story: Processing Order

Kangpokpi is a district headquarters in Manipur on the highway between Imphal and Kohima. Farmers in its hills grow ginger and turmeric.

### 2.1 The Setup

A ginger growers cooperative in Kangpokpi used an agent to take orders from buyers. It checked stock and sent invoices. Chairman Seikhohao Kipgen wanted buyers served without long phone calls. Developer Nengneilhing Lhouvum added print lines while building the agent and left them in.

### 2.2 What Went Wrong

A buyer from Silchar said order G-1043 never got an invoice. The team opened the logs. Every run wrote processing order and stock checked and sometimes something went wrong. Not one line held an order number. Runs for different buyers were mixed together because they ran at the same time.

It took two days of guessing to learn that the order was larger than the stock. The buyer had already placed the order with another seller.

![A buyer asked about order G-1043. The logs said only processing order. No order id was in any line. It took two days of guessing](../images/aad-structured-logging/lost.png)

*Sentences without ids cannot be searched.*

### 2.3 Logs With Fields

Nengneilhing replaced the print lines with structured records.

> 💡 **Step by Step**
> 
> - Every record became one JSON line.
> - Each record carried the time and level and an event name.
> - Each record carried the run id and the order id.
> - Useful values like kilograms and amounts were separate fields.
> - Phone numbers were masked before writing.
> - Failures were logged as ERROR with a reason field.

---

## 3. What Goes Into a Record

Every record should answer when and how serious and what and for whom.

![One log record holds time and level and an event name and the ids of the run and order and extra fields like kg](../images/aad-structured-logging/record.png)

*Same field names in every record.*

| Field | Example | Why |
|---|---|---|
| ts | 2026-11-20T09:01:24 | Order events in time |
| level | ERROR | Filter by seriousness |
| event | run failed | Count events by name |
| run_id | run-1043 | Join every step of a run |
| order_id | G-1043 | Answer user questions |
| reason | not enough ginger | Explain failures |

> **Golden Rule**
> 
> Keep event names short and fixed and put changing values in fields. Then you can count every run failed event without parsing sentences.

---

## 4. Choosing Log Levels

Levels let people see the serious events first.

| Level | Use For | Agent Example |
|---|---|---|
| DEBUG | Detail for developers | Full prompt text in a test setup |
| INFO | Normal steps | Run started or tool called |
| WARNING | Odd but handled | Stock short or retry needed |
| ERROR | A run or step failed | Run failed with a reason |
| CRITICAL | The agent cannot work | Model key missing |

Set the level per environment. A test setup may show DEBUG while production usually starts at INFO. In real projects libraries such as structlog or python-json-logger do the JSON formatting for you. Log stores such as Grafana Loki or Elasticsearch or CloudWatch Logs can then filter and count on any field. Add a trace id field as well and every log record can be joined to the trace of its run which the next lesson covers.

---

## 5. What Never to Log

Logs are read by many people and kept for a long time.

- **Secrets:** API keys and passwords and tokens.
- **Personal data:** Phone numbers and addresses and ID numbers unless masked.
- **Full prompts by default:** They may hold user data so log them only with care.
- **Payment details:** Card numbers and bank accounts.
- **Huge payloads:** Store a size or a hash instead.

---

## 6. Structured Logging in Python

This example processes four ginger orders. Order G-1043 asks for 200 kg when only 150 kg is in stock. The first version logs free text lines. The second uses the logging module with a JSON formatter that adds ids for the run and the order and masks phone numbers. Both are then asked what happened to order G-1043.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. A fake clock keeps the times fixed so the output is the same on every run. In real code take the time from record.created and write it in UTC.

```python
import io
import json
import logging
import re

ORDERS = [
    ("G-1041", "Shillong Spices", "9862011111", 120),
    ("G-1042", "Dimapur Traders", "9436022222", 80),
    ("G-1043", "Silchar Foods", "9401033333", 200),
    ("G-1044", "Imphal Fresh", "8974044444", 60),
]

STOCK_KG = 150
PHONE = re.compile(r"\b\d{10}\b")


class FakeClock:
    def __init__(self):
        self.t = 0

    def now(self):
        self.t += 7
        h, rest = divmod(self.t, 3600)
        m, s = divmod(rest, 60)
        return f"2026-11-20T{9 + h:02d}:{m:02d}:{s:02d}"


class JsonFormatter(logging.Formatter):
    def __init__(self, clock):
        super().__init__()
        self.clock = clock

    def format(self, record):
        data = {
            "ts": self.clock.now(),
            "level": record.levelname,
            "event": record.getMessage(),
        }
        data.update(getattr(record, "fields", {}))
        for key, value in data.items():
            if isinstance(value, str):
                data[key] = PHONE.sub("[phone]", value)
        return json.dumps(data)


def make_logger(name, formatter):
    stream = io.StringIO()
    handler = logging.StreamHandler(stream)
    handler.setFormatter(formatter)
    logger = logging.getLogger(name)
    logger.handlers = [handler]
    logger.setLevel(logging.INFO)
    logger.propagate = False
    return logger, stream


def process(order, emit):
    oid, buyer, phone, kg = order
    run = f"run-{oid[-4:]}"
    emit("info", "run started", run, order_id=oid, buyer=buyer, phone=phone)
    emit("info", "stock checked", run, order_id=oid, kg=kg)
    if kg > STOCK_KG:
        emit("warning", "stock short", run, order_id=oid, kg=kg, available=STOCK_KG)
        emit("error", "run failed", run, order_id=oid, reason="not enough ginger")
        return
    emit("info", "invoice sent", run, order_id=oid, amount=kg * 95)
    emit("info", "run finished", run, order_id=oid)


def text_logs():
    logger, stream = make_logger("text", logging.Formatter("%(message)s"))

    def emit(level, event, run, **fields):
        if event == "run started":
            logger.info("processing order")
        elif event == "stock short":
            logger.warning("not enough stock")
        elif event == "run failed":
            logger.error("something went wrong")
        else:
            logger.info(event)

    for order in ORDERS:
        process(order, emit)
    return stream.getvalue().splitlines()


def json_logs():
    logger, stream = make_logger("json", JsonFormatter(FakeClock()))

    def emit(level, event, run, **fields):
        fields["run_id"] = run
        getattr(logger, level)(event, extra={"fields": fields})

    for order in ORDERS:
        process(order, emit)
    return [json.loads(line) for line in stream.getvalue().splitlines()]


def main():
    print("Question: what happened to order G-1043?")
    print()
    lines = text_logs()
    hits = [line for line in lines if "G-1043" in line]
    print(f"Free text logs: {len(lines)} lines  lines with G-1043: {len(hits)}")
    print("  sample:", " | ".join(lines[8:12]))
    print()
    records = json_logs()
    print(f"Structured logs: {len(records)} records")
    print("  first record:", json.dumps(records[0]))
    print()
    print("  filter order_id == G-1043")
    for r in records:
        if r.get("order_id") == "G-1043":
            extra = {k: v for k, v in r.items() if k not in ("ts", "level", "event", "run_id", "order_id")}
            print(f"    {r['ts']}  {r['level']:<7}  {r['event']:<14} {extra}")
    print()
    errors = [r for r in records if r["level"] == "ERROR"]
    print(f"  filter level == ERROR: {len(errors)} run(s) -> {[r['order_id'] for r in errors]}")
    leaked = sum(bool(PHONE.search(json.dumps(r))) for r in records)
    print(f"  records with a raw phone number: {leaked}")


main()
```

### 6.2 What You Will See

Save the file as structured_logging.py and run `python structured_logging.py`.

```text
Question: what happened to order G-1043?

Free text logs: 16 lines  lines with G-1043: 0
  sample: processing order | stock checked | not enough stock | something went wrong

Structured logs: 16 records
  first record: {"ts": "2026-11-20T09:00:07", "level": "INFO", "event": "run started", "order_id": "G-1041", "buyer": "Shillong Spices", "phone": "[phone]", "run_id": "run-1041"}

  filter order_id == G-1043
    2026-11-20T09:01:03  INFO     run started    {'buyer': 'Silchar Foods', 'phone': '[phone]'}
    2026-11-20T09:01:10  INFO     stock checked  {'kg': 200}
    2026-11-20T09:01:17  WARNING  stock short    {'kg': 200, 'available': 150}
    2026-11-20T09:01:24  ERROR    run failed     {'reason': 'not enough ginger'}

  filter level == ERROR: 1 run(s) -> ['G-1043']
  records with a raw phone number: 0
```

### 6.3 How the Code Works

1. **JsonFormatter.** Turns each log call into one JSON line with time and level and event and fields.
2. **PHONE.** A pattern that finds ten digit numbers so they can be masked.
3. **process.** Runs one order and calls emit for every step.
4. **text_logs.** Logs plain sentences with no ids.
5. **json_logs.** Logs records that carry run_id and order_id.

Look at the free text logs. Sixteen lines and not one holds G-1043. The structured logs answer at once. Filter by order id and four records show the stock was short with 200 kg asked and 150 kg available. Filter by level and the only failed run is G-1043. No record holds a raw phone number.

### 6.4 Try These Changes Yourself

1. Add a DEBUG record with the full order and set the level so it is hidden.
2. Mask email addresses as well as phone numbers.
3. Count records per event name with a dictionary.

---

## 7. Common Mistakes

These mistakes make logs useless when they are needed most.

### 7.1 Mistakes Teams Make

- Free text messages with no ids.
- Changing values inside the event name.
- Everything logged as INFO.
- Phone numbers and keys written in plain text.
- Different field names for the same thing in different places.
- Logging whole prompts and documents every time.

> **Golden Rule**
> 
> Put a run id on every record. One shared id is what lets you pull a single run out of millions of lines.

---

## 8. Interview Questions

These questions check whether you understand structured logging.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is structured logging? | Writing each event as named fields instead of a sentence. |
| What is a correlation id? | An id shared by every record of a task. |
| Why keep event names fixed? | So events can be counted without parsing. |
| When is WARNING right? | Something odd happened but it was handled. |
| Name two things never to log. | Secrets and unmasked personal data. |
| Why JSON lines? | Each line is one record that tools can read. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- One record per event with named fields.
- Run id and business ids on every record.
- Short fixed event names.
- Levels used with care.
- Mask personal data and never log secrets.

### 9.2 What Comes Next

Logs show single events. The next lesson **Agent Execution Traces** covers how to see a whole run as one connected story.

