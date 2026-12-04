# Partial Failure Handling

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-partial-failure-handling

Many agent tasks have several parts. An order may go to five vendors and a message may go to two hundred families. Often some parts succeed and some fail. Calling the whole task a failure hides the parts that worked. Someone runs it again and the parts that worked happen twice. Calling it a success hides the parts that failed. **Partial failure handling** records a result for each part. The user is told exactly what worked and what did not. Only the failed parts are retried. For tasks that need every part such as a bus and hotel for the same trip the parts that worked are undone instead.

![A task has many parts. Record a result for each part. Tell the user exactly what worked. Retry only the failed parts. Or undo the done parts if the task needs all of them](../images/aad-partial-failure-handling/overview.png)

*Never call a mixed result a plain fail or pass.*

This lesson covers how to track results per part and how to report them. It also covers choosing between best effort and all or nothing. A Python example then places a school order across five vendors when two cannot be reached.

---

## 1. Understanding Partial Failure

These words describe tasks where only some parts succeed.

- **Partial failure:** Some parts of a task succeed while others fail.
- **Per item result:** The status of each part kept separately.
- **Best effort:** Do as many parts as possible and report the rest.
- **All or nothing:** Either every part succeeds or the done parts are undone.
- **Targeted retry:** Retrying only the parts that failed.
- **Clear summary:** A report that lists what worked and what did not.

> 💡 **Think of It Like This**
> 
> Think of a school office in Jiribam ordering supplies before the new session. The clerk keeps a sheet with one line per vendor and a tick or cross on each.
> 
> When two vendors do not answer she phones only those two again. She tells the headmaster three of five are ordered and which two are pending. She never sends the whole list again.
> 
> **The sheet is the per item result. Phoning only two vendors is the targeted retry. Her note to the headmaster is the clear summary.**

---

## 2. A Real Story: Ordered Twice

Jiribam is a town in western Manipur on the border with Assam. Goods for the district often come by road from Silchar.

### 2.1 The Setup

A school in Jiribam used an agent to order textbooks and uniforms and bags and other supplies from five vendors. Headmaster Loken Singha wanted everything ordered in one go. Developer Rahul Sinha returned one result for the whole order.

### 2.2 What Went Wrong

One vendor could not be reached and the agent replied that the order failed. The office ran the whole order again the next day. Textbooks and uniforms were ordered twice and Rs 73,000 was committed a second time.

Returning the extra stock took weeks. One vendor charged a restocking fee.

![One vendor was not reachable. The agent reported order failed. Staff ran the whole order again. Textbooks and uniforms were ordered twice](../images/aad-partial-failure-handling/reran.png)

*One word hid what had worked.*

### 2.3 Results per Item

Rahul changed the agent to track each item.

> 💡 **Step by Step**
> 
> - Each item got its own status and purchase order number.
> - The reply listed ordered items and failed items with reasons.
> - A retry skipped items already ordered.
> - Failed items were retried later on their own.
> - Items that kept failing were passed to the office.
> - Each item carried its own idempotency key so a retry could never order it twice.

---

## 3. Best Effort or All or Nothing

The right choice depends on whether the parts make sense alone.

![All or nothing suits a bus and hotel for one trip and undoes the rest if one fails. Best effort suits supplies from many vendors and keeps what worked](../images/aad-partial-failure-handling/policy.png)

*Decide the policy before the task runs.*

| Task | Policy | Why |
|---|---|---|
| Supplies from many vendors | Best effort | Each item is useful alone |
| Messages to many families | Best effort | Each message is useful alone |
| Bus and hotel for one trip | All or nothing | A hotel without transport is useless |
| Transfer between two accounts | All or nothing | Money must not vanish |

> **Golden Rule**
> 
> Decide for each task whether partial success is useful. When it is not the parts that worked must be undone.

---

## 4. Reporting Partial Results

The report decides what people do next.

- **Counts first:** Three of five ordered.
- **List failures with reasons:** School bags because the vendor was not reachable.
- **Give the next step:** The agent will retry tonight.
- **Never say only failed:** It invites a full rerun.
- **Keep ids:** Purchase order numbers for every success.

---

## 5. Retrying Only What Failed

Targeted retries need the per item record.

- **Skip done items:** Check the record before each part.
- **Use the same keys:** Send the same idempotency key for an item on every try so a part that silently worked is not repeated.
- **Limit tries per item:** Then hand the item to a person.
- **Update the summary:** Each retry changes what the user sees.

The key matters because a timeout does not tell you whether the vendor got the order. The request may have reached the vendor and only the reply was lost. A key made from the order and the item lets the vendor see the repeat and return the first purchase order instead of making a new one. The code below keeps it simple and skips items that are already marked ordered.

---

## 6. Handle Partial Failure in Python

This example orders five supplies from five vendors. In the first part one vendor is down and the agent returns one result for the whole order. Staff rerun it and two items are ordered twice. In the second part two vendors are down. The agent records a result per item and retries only failed items as vendors come back.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
ITEMS = [
    ("textbooks", "Silchar Book House", 42000),
    ("uniforms", "Jiri Tailors", 31000),
    ("school bags", "Barak Traders", 18000),
    ("sports kit", "Imphal Sports", 9500),
    ("notebooks", "Cachar Paper Mart", 12000),
]


class Vendors:
    def __init__(self, down):
        self.down = set(down)
        self.orders = []

    def order(self, item, vendor, amount):
        if vendor in self.down:
            raise ConnectionError(f"{vendor} not reachable")
        self.orders.append((item, vendor, amount))
        return f"PO-{len(self.orders):02d}"


def all_or_report_failed(v):
    try:
        for item, vendor, amount in ITEMS:
            v.order(item, vendor, amount)
        return "Order placed"
    except ConnectionError:
        return "Order failed"


def per_item(v, results):
    for item, vendor, amount in ITEMS:
        if results.get(item, {}).get("status") == "ordered":
            continue
        try:
            po = v.order(item, vendor, amount)
            results[item] = {"status": "ordered", "po": po}
        except ConnectionError as err:
            results[item] = {"status": "failed", "error": str(err)}
    return results


def summary(results):
    ok = [i for i, r in results.items() if r["status"] == "ordered"]
    bad = [i for i, r in results.items() if r["status"] == "failed"]
    return f"{len(ok)} of {len(results)} ordered  failed {' and '.join(bad) or 'none'}"


def duplicates(v):
    seen = {}
    for item, _, _ in v.orders:
        seen[item] = seen.get(item, 0) + 1
    return {i: n for i, n in seen.items() if n > 1}


def main():
    v = Vendors(down={"Barak Traders"})
    first = all_or_report_failed(v)
    v.down.clear()
    second = all_or_report_failed(v)
    print("One result for the whole order")
    print(f"  first run {first}  staff run it again  {second}")
    print(f"  purchase orders {len(v.orders)}  duplicates {duplicates(v)}")
    extra = sum(a for i, _, a in v.orders) - sum(a for _, _, a in ITEMS)
    print(f"  money committed twice Rs {extra}")
    print()
    v = Vendors(down={"Barak Traders", "Imphal Sports"})
    results = per_item(v, {})
    print("Result per item")
    print(f"  first run  {summary(results)}")
    for item, r in results.items():
        print(f"    {item:<12}{r['status']:<9}{r.get('po', r.get('error'))}")
    v.down.discard("Barak Traders")
    results = per_item(v, results)
    print(f"  retry only failed items  {summary(results)}")
    v.down.clear()
    results = per_item(v, results)
    print(f"  retry next day  {summary(results)}")
    print(f"  purchase orders {len(v.orders)}  duplicates {duplicates(v) or 'none'}")


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as partial_failure.py and run `python partial_failure.py`.

```text
One result for the whole order
  first run Order failed  staff run it again  Order placed
  purchase orders 7  duplicates {'textbooks': 2, 'uniforms': 2}
  money committed twice Rs 73000

Result per item
  first run  3 of 5 ordered  failed school bags and sports kit
    textbooks   ordered  PO-01
    uniforms    ordered  PO-02
    school bags failed   Barak Traders not reachable
    sports kit  failed   Imphal Sports not reachable
    notebooks   ordered  PO-03
  retry only failed items  4 of 5 ordered  failed sports kit
  retry next day  5 of 5 ordered  failed none
  purchase orders 5  duplicates none
```

### 6.3 How the Code Works

1. **Vendors.order.** Records a purchase order unless the vendor is down.
2. **all_or_report_failed.** Stops at the first failure and returns one word.
3. **per_item.** Keeps a status per item and skips items already ordered.
4. **summary.** Counts ordered items and lists failed ones.
5. **duplicates.** Finds items ordered more than once.

Look at the first part. The rerun made seven purchase orders with textbooks and uniforms twice and Rs 73,000 committed again. In the second part three of five were ordered at first with two failures listed. Each retry handled only failed items. All five were ordered with exactly five purchase orders.

### 6.4 Try These Changes Yourself

1. Make the textbooks vendor fail and see the summary.
2. Add a limit of two tries per item and hand the rest to staff.
3. Write an all or nothing version that cancels ordered items when one fails.

---

## 7. Common Mistakes

These mistakes repeat good work or hide bad work.

### 7.1 Mistakes Teams Make

- One pass or fail result for a whole batch.
- Rerunning the whole batch after a partial failure.
- Reporting success when some parts failed.
- No reasons for failed parts.
- Best effort for tasks that need every part.
- Retries that do not skip finished parts.

> **Golden Rule**
> 
> Report exactly which parts worked and which failed. A single word like failed invites someone to run the whole task again.

---

## 8. Interview Questions

These questions check whether you can handle partial failure.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is partial failure? | Some parts of a task succeed and others fail. |
| Why keep a result per item? | To report clearly and retry only failures. |
| What is best effort? | Do what you can and report the rest. |
| When is all or nothing needed? | When parts are useless alone. |
| Why avoid a single failed message? | It leads to full reruns and duplicates. |
| What should a retry skip? | Parts already done. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Track every part on its own.
- Report counts and reasons.
- Retry only failed parts.
- Pick best effort or all or nothing per task.
- Undo done parts when all are needed.

### 9.2 What Comes Next

Undoing done work needs a plan. The next lesson **Compensation and Rollback** covers how to reverse steps safely.

