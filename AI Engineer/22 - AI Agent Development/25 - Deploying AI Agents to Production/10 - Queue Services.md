# Queue Services

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-queue-services

Queues carry jobs from the agent API to workers. A queue you run yourself on one small machine loses jobs when that machine restarts. Cloud providers offer managed queue services that store messages across zones and scale without effort. Amazon SQS and Google Pub/Sub and Azure Service Bus are common ones. Yet each has rules that shape your design. Messages are delivered at least once so a job can arrive twice. A received message is only hidden for a while and comes back if the worker does not delete it in time. Messages have a size limit. **Queue services** work well for agents when settings match the job and workers are ready for repeats.

![A producer sends a small message. The managed queue stores it safely. A worker receives it and it is hidden. The worker deletes it when done. Repeated failures go to dead letters](../images/aad-queue-services/overview.png)

*Managed queues have rules to design around.*

This lesson covers how managed queues deliver messages and which settings matter. It also covers how workers should handle repeats and large payloads. A Python example then runs a small managed queue with three settings and counts duplicate messages.

---

## 1. Understanding Queue Services

These words describe how managed queues behave.

- **Managed queue:** A queue run by the cloud provider and stored across zones.
- **At least once delivery:** Every message arrives but some may arrive twice.
- **Visibility timeout:** How long a received message stays hidden from other workers.
- **Max receives:** How many times a message may be received before it is moved aside.
- **FIFO queue:** A queue that keeps order within a group at lower throughput.
- **Long polling:** Waiting on the queue for a few seconds so empty receives are fewer.

> 💡 **Think of It Like This**
> 
> Think of the token board at the copra market in Tiptur. A clerk takes a token for a lot and turns it face down while he works. If he does not finish within half an hour the token turns face up again and another clerk may pick it.
> 
> A token picked three times without success goes to the manager's box.
> 
> **The board is the queue. Turning the token face down is the visibility timeout. The manager's box holds dead letters.**

---

## 2. A Real Story: Confirmations That Vanished

Tiptur is a town in Tumakuru district of Karnataka. Its market is one of the largest for copra and dry coconut in the country.

### 2.1 The Setup

A copra traders association in Tiptur used an agent to confirm winning bids to farmers by SMS. Secretary Shivakumar Gowda wanted farmers told within minutes of a sale. Developer Ranjitha Swamy kept the job queue as a list on a small server next to the workers.

### 2.2 What Went Wrong

The server restarted one night and every waiting confirmation was lost. Ranjitha moved to a managed queue but trouble followed. Some messages carried whole invoice PDFs and were rejected for size. Jobs took about forty seconds while the visibility timeout was thirty. A second worker picked up the same job and farmers got two messages.

Farmers did not know their lots had sold. Then others got the same message twice and some thought they had sold two lots.

![The queue ran on one small VM. The VM restarted overnight. Bid confirmations vanished. Farmers were never told their lots sold](../images/aad-queue-services/lost.png)

*A queue on one machine dies with the machine.*

### 2.3 Using the Queue Service Well

Ranjitha set up the managed queue with care.

> 💡 **Step by Step**
> 
> - Messages held only the lot and bid and a pointer to the PDF in storage.
> - The visibility timeout was set to three times the longest job.
> - A message was deleted only after the SMS was sent.
> - Workers kept a record of lots already confirmed and skipped repeats.
> - A message received three times went to a dead letter queue.
> - Workers used long polling to cut empty receives.

---

## 3. Settings That Matter

A few settings decide how a queue behaves under trouble.

![Queue settings include visibility longer than the job and max receives then dead letters and small messages with pointers and standard or FIFO order](../images/aad-queue-services/settings.png)

*Set these before the first busy day.*

| Setting | Rule of Thumb |
|---|---|
| Visibility timeout | Longer than the slowest job with room to spare |
| Max receives | Three to five before dead letters |
| Message size | Small and with pointers to large data |
| Retention | Long enough to survive a weekend outage |
| Order | FIFO only where order truly matters |

> **Golden Rule**
> 
> Set the visibility timeout well above the longest job. A job that outlives its timeout is handed to a second worker while the first is still on it.

---

## 4. Handling Repeats

At least once delivery means repeats will happen.

- **Idempotency key:** Each message carries a key such as the lot number.
- **Check before acting:** Skip the side effect if the key is already done. Keep the done keys in the database and not in worker memory so every worker sees them.
- **Delete after success:** Never before the work is finished.
- **Extend when needed:** Long jobs can ask the queue for more hidden time.

Here is how these rules look in a real worker on Amazon SQS with boto3. The visibility timeout and the dead letter redrive policy with a max receive count of three are set on the queue itself. The `app.confirmations` module stands for the code that checks the database and sends the SMS.

```python
import json
import os

import boto3

from app.confirmations import already_confirmed, mark_confirmed, send_bid_sms

sqs = boto3.client("sqs", region_name="ap-south-1")
QUEUE_URL = os.environ["CONFIRMATIONS_QUEUE_URL"]


def worker_loop() -> None:
    while True:
        resp = sqs.receive_message(
            QueueUrl=QUEUE_URL,
            MaxNumberOfMessages=10,
            WaitTimeSeconds=20,
        )
        for msg in resp.get("Messages", []):
            body = json.loads(msg["Body"])
            try:
                if not already_confirmed(body["lot"]):
                    send_bid_sms(body["lot"], body["bid"])
                    mark_confirmed(body["lot"])
            except Exception:
                continue
            sqs.delete_message(QueueUrl=QUEUE_URL, ReceiptHandle=msg["ReceiptHandle"])


if __name__ == "__main__":
    worker_loop()
```

- **WaitTimeSeconds=20:** Long polling. The call waits up to twenty seconds for messages instead of returning empty at once.
- **already_confirmed:** The idempotency check by lot number before the SMS goes out.
- **continue on error:** The message is not deleted. It becomes visible again after the timeout and after three receives SQS moves it to the dead letter queue.
- **delete_message last:** The message is removed only after the work is done.
- **change_message_visibility:** Not used here. A long job can call it with the same receipt handle to ask for more hidden time.

---

## 5. Large Payloads and Fan Out

Queues move pointers better than files.

- **Store large data elsewhere:** Put PDFs and documents in object storage.
- **Send a pointer:** The message holds the storage path.
- **Use topics for fan out:** One event can feed many queues such as SMS and ledger.
- **Keep schemas versioned:** Workers should read old and new message shapes.

Size limits differ by service and they do change. Amazon SQS raised its limit from 256 KB to 1 MB in 2025. Google Pub/Sub accepts messages up to 10 MB. Azure Service Bus Standard allows 256 KB while its Premium tier allows much larger messages. Check the current limit for your service but design for pointers anyway. A small message is cheaper to send and quicker to retry.

---

## 6. A Managed Queue in Python

This example builds a small queue with a 256 KB size limit and visibility timeout and max receives. A full PDF message is rejected and a pointer is accepted. Two workers then process four bid confirmations. One has a bad bid that always fails. Each job takes forty seconds. Three setups are compared for jobs run and SMS sent and duplicates and dead letters.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time moves in steps of ten seconds.

```python
import json

MAX_MESSAGE_BYTES = 256 * 1024


class ManagedQueue:
    def __init__(self, visibility, max_receives):
        self.visibility = visibility
        self.max_receives = max_receives
        self.messages = {}
        self.dead_letters = []
        self.next_id = 1

    def send(self, body):
        data = json.dumps(body)
        if len(data.encode()) > MAX_MESSAGE_BYTES:
            raise ValueError(f"message of {len(data) // 1024} KB is over the 256 KB limit")
        mid = f"m{self.next_id}"
        self.next_id += 1
        self.messages[mid] = {"body": body, "visible_at": 0, "receives": 0}
        return mid

    def receive(self, now):
        for mid, m in self.messages.items():
            if m["visible_at"] <= now:
                m["receives"] += 1
                if m["receives"] > self.max_receives:
                    self.dead_letters.append(m["body"])
                    del self.messages[mid]
                    return self.receive(now)
                m["visible_at"] = now + self.visibility
                return mid, m["body"]
        return None

    def delete(self, mid):
        self.messages.pop(mid, None)


class SmsGateway:
    def __init__(self):
        self.sent = []

    def send(self, key, text):
        self.sent.append((key, text))


def run(visibility, idempotent):
    queue = ManagedQueue(visibility=visibility, max_receives=3)
    sms = SmsGateway()
    done_keys = set()
    for lot in ("L-11", "L-12", "L-13"):
        queue.send({"lot": lot, "bid": 9400, "phone_ref": f"farmer-{lot}"})
    queue.send({"lot": "L-99", "bid": "nine thousand"})
    workers = {"w1": None, "w2": None}
    starts = 0
    for now in range(0, 600, 10):
        for name in workers:
            job = workers[name]
            if job and job["finish"] <= now:
                body = job["body"]
                if isinstance(body["bid"], int):
                    key = body["lot"]
                    if not (idempotent and key in done_keys):
                        sms.send(key, f"Lot {body['lot']} sold at Rs {body['bid']} per quintal")
                    done_keys.add(key)
                    queue.delete(job["mid"])
                workers[name] = None
            if workers[name] is None:
                got = queue.receive(now)
                if got:
                    workers[name] = {"mid": got[0], "body": got[1], "finish": now + 40}
                    starts += 1
    return sms.sent, queue.dead_letters, starts


def main():
    queue = ManagedQueue(visibility=30, max_receives=3)
    try:
        queue.send({"lot": "L-11", "invoice_pdf": "x" * 400_000})
    except ValueError as exc:
        print("Send full PDF:", exc)
    print("Send pointer instead:", queue.send({"lot": "L-11", "invoice_pdf": "s3://invoices/L-11.pdf"}))
    print()
    for visibility, idem in ((30, False), (30, True), (120, True)):
        sent, dead, starts = run(visibility, idem)
        keys = [k for k, _ in sent]
        dupes = len(keys) - len(set(keys))
        print(f"visibility {visibility:>3} s  idempotent {str(idem):<5}  jobs run {starts}  SMS sent {len(sent)}  duplicates {dupes}  dead letters {[d['lot'] for d in dead]}")


main()
```

### 6.2 What You Will See

Save the file as queue_service.py and run `python queue_service.py`.

```text
Send full PDF: message of 390 KB is over the 256 KB limit
Send pointer instead: m1

visibility  30 s  idempotent False  jobs run 8  SMS sent 5  duplicates 2  dead letters ['L-99']
visibility  30 s  idempotent True   jobs run 8  SMS sent 3  duplicates 0  dead letters ['L-99']
visibility 120 s  idempotent True   jobs run 6  SMS sent 3  duplicates 0  dead letters ['L-99']
```

### 6.3 How the Code Works

1. **ManagedQueue.send.** Rejects messages over 256 KB.
2. **ManagedQueue.receive.** Hides a message and moves it to dead letters after too many receives.
3. **Removing.** ManagedQueue.delete drops a message once the job is done.
4. **run.** Two workers take jobs and send SMS and skip repeats when idempotent.
5. **main.** Tries the large message and compares three setups.

Look at the first setup. With a thirty second timeout jobs came back while still running so two farmers got two messages. With an idempotency check the same repeats happened but the second SMS was skipped. With a longer timeout each good job ran exactly once and only the bad bid ran three times. That is why jobs run fell from 8 to 6. The bad bid went to dead letters each time.

### 6.4 Try These Changes Yourself

1. Add a method that extends the hidden time of a running job.
2. Set max receives to one and see what reaches dead letters.
3. Send ten lots with three workers and count jobs run.

---

## 7. Common Mistakes

These mistakes turn a reliable service into a source of trouble.

### 7.1 Mistakes Teams Make

- Running your own queue on one machine.
- Visibility timeouts shorter than jobs.
- Deleting messages before the work is finished.
- Large files inside messages.
- No dead letter queue.
- Workers that assume each message arrives once.

> **Golden Rule**
> 
> Delete a message only after its work is done. Deleting first means a crash loses the job for good.

---

## 8. Interview Questions

These questions check whether you understand queue services.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does at least once mean? | Every message arrives and some may arrive twice. |
| What is the visibility timeout? | How long a received message stays hidden. |
| What happens if a job outlives it? | Another worker may receive the same message. |
| How do you send large data? | Store it elsewhere and send a pointer. |
| When should a message be deleted? | After its work is done. |
| When do you need FIFO? | Only when order within a group matters. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Use a managed queue across zones.
- Set visibility above the slowest job.
- Make workers safe for repeats.
- Send pointers and not files.
- Add a dead letter queue.

### 9.2 What Comes Next

The platform needs to know when a service is unwell. The next lesson **Health Checks** covers how agents report that they are alive and ready.

