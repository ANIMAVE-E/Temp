# Idempotent Tool Execution

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-idempotent-tool-execution

Retries and resumes mean a tool call can reach the tool more than once. A reply can be lost on the network after the work was done. The agent sees a failure and tries again. If the tool simply does the work a second time a supplier is paid twice or an order is placed twice. **Idempotent tool execution** makes repeats harmless. Running an action twice has the same effect as running it once. The common way is an **idempotency key**. The agent makes one key for each real action and sends it on every attempt. The tool stores the key with its result. A repeat with the same key gets the stored result back and nothing is done again.

![The agent makes one key per action and sends it on every attempt. If the key was not seen before the tool does the work and stores the result. If it was seen the tool returns the stored result](../images/aad-idempotent-tool-execution/overview.png)

*One key per action and reused on each attempt.*

This lesson covers why repeats happen and how keys make them safe. It also covers actions that are safe by nature. A Python example then pays a supplier through a lost reply with and without a key.

---

## 1. Understanding Idempotency

These words describe making repeated calls safe.

- **Idempotent:** Doing an action twice has the same effect as doing it once.
- **Idempotency key:** A unique id for one real action sent with every try of it.
- **Lost reply:** The work was done but the answer never reached the caller.
- **Replay:** Returning the stored result for a key already seen.
- **Fingerprint:** A short hash of the request details stored with the key.
- **Key expiry:** How long the tool remembers a key.

> 💡 **Think of It Like This**
> 
> Think of a cashier at a fishery cooperative in Lawngtlai paying a feed supplier. Each payment slip has a printed number. If the supplier's man returns saying he never got the money she checks the number in her book.
> 
> If the slip number is already marked paid she shows him the entry and does not pay again. If someone brings the same slip number with a different amount she refuses.
> 
> **The slip number is the idempotency key. Showing the book entry is the replay. Refusing a changed amount is the fingerprint check.**

---

## 2. A Real Story: Paid Twice for Feed

Lawngtlai is a district in southern Mizoram near the borders with Bangladesh and Myanmar. Fish ponds in its valleys supply markets across the state.

### 2.1 The Setup

A fishery cooperative in Lawngtlai used an agent to pay feed suppliers. Chairman Lalrinpuia Hlychho wanted payments made as soon as feed arrived. Developer Vanlalruati Khiangte set the agent to retry a payment if no reply came back.

### 2.2 What Went Wrong

One evening the network dropped right after a transfer of Rs 45,000 went through. The agent saw no reply and sent the transfer again. The supplier received the money twice.

The same thing happened on three more days that month. Getting the extra money back took weeks of calls.

![A transfer was sent and done. The reply was lost on the network. The agent retried the transfer. The supplier was paid Rs 45,000 twice](../images/aad-idempotent-tool-execution/double.png)

*A retry is only safe if the tool can spot it.*

### 2.3 Keys for Every Payment

Vanlalruati added idempotency keys.

> 💡 **Step by Step**
> 
> - Each payment got one key made from the order number.
> - The same key was sent on every retry of that payment.
> - The payment service stored each key with its result.
> - A repeated key returned the stored result with no new transfer.
> - A key with different details was refused.
> - Keys were kept for thirty days.

---

## 3. Safe by Nature and Unsafe

Some actions are idempotent without any key.

![Setting stock to 40 twice gives 40 so it is safe. Adding 30 to stock twice adds 60 so it is unsafe](../images/aad-idempotent-tool-execution/kinds.png)

*Set is safe and add is not.*

| Action | Safe to Repeat? | Why |
|---|---|---|
| Set status to shipped | Yes | Same final value |
| Set stock to 40 | Yes | Same final value |
| Add 30 to stock | No | Adds again |
| Transfer money | No | Pays again |
| Send a message | No | Sends again |
| Delete record 17 | Yes | Already gone though the second reply may say not found |

> **Golden Rule**
> 
> Prefer actions that set a value over actions that change it by an amount. Setting stock to 40 is safe to repeat while adding 30 is not.

---

## 4. Making Good Keys

A key must stay the same across tries and differ across real actions.

- **Make it once:** Create the key before the first try and save it.
- **Tie it to the action:** Use something like order 912 payment and not a random number per attempt.
- **Let the runtime make it:** Build the key in code from the run id and the step number. Do not ask the model to invent a key because it may write a new one on the next try.
- **Save it in the checkpoint:** Write the key into the agent state before calling the tool so a resumed run sends the same key.
- **Check the details:** Store a fingerprint and refuse a key with new details.
- **Handle a call still in flight:** If a second try arrives while the first is still running the tool should answer busy and not start the work again.
- **Keep keys long enough:** Longer than any retry or resume window.
- **Store atomically:** Save the key and do the work in one transaction.

The model side needs care in an agent. After a lost reply the model may plan again and call the same tool with slightly different arguments such as a rounded amount. A key taken from the run id and step number stays the same in that case. The fingerprint check then refuses the changed call instead of paying twice. The agent should treat that refusal as a signal to stop and ask a person.

---

## 5. When the Tool Has No Key Support

Not every outside service accepts keys.

- **Check first:** Look up whether the payment already exists by reference.
- **Wrap the tool:** Keep your own table of keys and results in front of it.
- **Use the provider's support:** Many payment APIs accept a key in a request header. Stripe for example reads an `Idempotency-Key` header and replays the first result for a repeated key.
- **Avoid blind retries:** For unsafe actions with no check ask a person.

---

## 6. Idempotent Calls in Python

This example has a payment service that drops the reply of the first transfer. The agent retries up to three times. Without a key the retry makes a second transfer. With a key the retry gets the stored result and only one transfer happens. The same key sent a day later is replayed and the same key with a new amount is refused. Last it shows that set is safe to repeat while add is not.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library including hashlib.

```python
import hashlib
import json


class LostReply(Exception):
    pass


class PaymentService:
    def __init__(self, keyed):
        self.keyed = keyed
        self.ledger = []
        self.seen = {}
        self.drop_next_reply = False

    def transfer(self, to, amount, key=None):
        if self.keyed:
            fingerprint = hashlib.sha256(json.dumps([to, amount]).encode()).hexdigest()[:12]
            if key in self.seen:
                stored_fp, result = self.seen[key]
                if stored_fp != fingerprint:
                    return {"error": "key reused with different details"}
                return {**result, "replayed": True}
        txn = f"TX{len(self.ledger) + 1:03d}"
        self.ledger.append((txn, to, amount))
        result = {"txn": txn, "to": to, "amount": amount}
        if self.keyed:
            self.seen[key] = (fingerprint, result)
        if self.drop_next_reply:
            self.drop_next_reply = False
            raise LostReply("network dropped the reply")
        return result


def agent_pay(service, to, amount, key=None, tries=3):
    for attempt in range(1, tries + 1):
        try:
            return attempt, service.transfer(to, amount, key=key)
        except LostReply:
            continue
    return tries, {"error": "gave up"}


def demo(keyed):
    service = PaymentService(keyed)
    service.drop_next_reply = True
    key = "feed-order-0912" if keyed else None
    attempts, result = agent_pay(service, "Tlabung Feeds", 45000, key=key)
    label = "With an idempotency key" if keyed else "No idempotency key"
    print(label)
    print(f"  attempts {attempts}  result {result}")
    total = sum(a for _, _, a in service.ledger)
    print(f"  ledger {len(service.ledger)} transfers  total paid Rs {total}")
    if keyed:
        again = service.transfer("Tlabung Feeds", 45000, key=key)
        print(f"  same key sent next day  {again}")
        wrong = service.transfer("Tlabung Feeds", 54000, key=key)
        print(f"  same key with a new amount  {wrong}")
    print()


def natural():
    stock = {"feed_bags": 10}
    print("Naturally safe and unsafe operations")
    for _ in range(2):
        stock["feed_bags"] = 40
    print(f"  set stock to 40 twice  stock {stock['feed_bags']}")
    stock["feed_bags"] = 10
    for _ in range(2):
        stock["feed_bags"] += 30
    print(f"  add 30 twice  stock {stock['feed_bags']}")


def main():
    demo(keyed=False)
    demo(keyed=True)
    natural()


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as idempotency.py and run `python idempotency.py`.

```text
No idempotency key
  attempts 2  result {'txn': 'TX002', 'to': 'Tlabung Feeds', 'amount': 45000}
  ledger 2 transfers  total paid Rs 90000

With an idempotency key
  attempts 2  result {'txn': 'TX001', 'to': 'Tlabung Feeds', 'amount': 45000, 'replayed': True}
  ledger 1 transfers  total paid Rs 45000
  same key sent next day  {'txn': 'TX001', 'to': 'Tlabung Feeds', 'amount': 45000, 'replayed': True}
  same key with a new amount  {'error': 'key reused with different details'}

Naturally safe and unsafe operations
  set stock to 40 twice  stock 40
  add 30 twice  stock 70
```

### 6.3 How the Code Works

1. **PaymentService.transfer.** Records a transfer and can drop the reply on purpose.
2. **seen.** Maps each key to a fingerprint of the details and the stored result.
3. **agent_pay.** Retries after a lost reply with the same key every time.
4. **demo.** Runs the payment with and without a key and prints the ledger.
5. **natural.** Repeats a set and an add to show which is safe.

Look at the first run. The lost reply led to two transfers and Rs 90,000 paid. With a key the second try returned TX001 marked as replayed and only Rs 45,000 was paid. The same key with a different amount was refused. Setting stock twice gave 40 while adding twice gave 70. Notice that the service saves the key in the same step as the transfer and only then drops the reply. That is why the retry finds the key even though the agent never saw an answer.

### 6.4 Try These Changes Yourself

1. Make a new key on each retry and watch the double payment come back.
2. Drop the reply twice in a row and check the ledger.
3. Add an expiry so keys older than thirty days are forgotten.

---

## 7. Common Mistakes

These mistakes let retries repeat real actions.

### 7.1 Mistakes Teams Make

- Retrying payments with no key.
- Making a fresh key on every retry.
- Not checking the details stored with a key.
- Forgetting keys before retries end.
- Using add when set would work.
- Saving the key and doing the work in separate steps.

> **Golden Rule**
> 
> Create the key once before the first try and reuse it. A new key on every retry is the same as having no key at all.

---

## 8. Interview Questions

These questions check whether you understand idempotent execution.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does idempotent mean? | A repeat leaves things as one run would. |
| What is an idempotency key? | A unique id for one real action reused on each attempt. |
| Why do repeats happen? | Lost replies and retries and resumes. |
| What does the tool do with a known key? | Returns the stored result. |
| Why store a fingerprint? | To refuse a key reused with new details. |
| Which actions are safe by nature? | Ones that set a value. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Expect every call to arrive twice.
- Make one key per real action.
- Reuse the same key on each attempt.
- Store keys with results and fingerprints.
- Prefer setting a value over adding to it.

### 9.2 What Comes Next

Keys guard one tool call. The next lesson **Duplicate Execution Prevention** covers stopping whole tasks from running twice.

