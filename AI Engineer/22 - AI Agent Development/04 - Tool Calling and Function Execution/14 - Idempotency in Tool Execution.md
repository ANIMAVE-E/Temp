# Idempotency in Tool Execution

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-idempotency-in-tool-execution

Retries are only safe if running an action twice does no harm. An action with that property is called idempotent. Reading data is always idempotent. Writing data often is not. Adding loyalty points twice gives too many points. Sending a ticket twice spams the guest. Since retries are unavoidable in agents every write tool must be made idempotent before it can be retried.

![A tool call arrives with the key BK-551 send_ticket. If the key was not seen before the tool runs and the key and result are saved. If it was seen with the same input the saved result is returned and nothing runs again. If it was seen with new input the call is refused because the key was reused](../images/aad-idempotency-in-tool-execution/overview.png)

*Three paths for every keyed call. Only the first one actually runs the tool.*

This lesson shows two ways to make tools idempotent. Design them so repeats are harmless and protect the rest with a key store.

---

## 1. Understanding Idempotency

An operation is idempotent when doing it once or many times leaves the world in the same state.

### 1.1 Why Agents Need It

Agents retry tool calls after timeouts. The runtime may also replay steps after a restart. Sometimes a model calls the same tool twice by mistake. In each case the same action can reach the outside system more than once. Without idempotency every one of these becomes a duplicate.

### 1.2 Two Ways to Get It

Some tools can be designed to be naturally idempotent. Setting a value is idempotent while adding to it is not. Other tools such as sending a message cannot be designed that way. For those a key store remembers what has already been done.

> 💡 **Think of It Like This**
> 
> Think of a school in Agra. The class teacher marks present in the attendance register. If she marks the same student present twice the register still says present. Nothing changes.
> 
> Now think of the tally the canteen keeps for laddoos given out on Diwali. Every tick adds one more laddoo. Two ticks for one child means the count is wrong.
> 
> **Marking present is a set operation and is idempotent. Ticking the laddoo tally is an add operation and is not. Agent tools should work like the attendance register wherever possible.**

---

## 2. A Real Story: The Sunrise Tour Bookings

Sunrise tours of the Taj Mahal start before dawn. Guests check their phones for the ticket while it is still dark.

### 2.1 The Setup

Farah runs the booking agent for a tour operator in Agra. After a booking the agent adds loyalty points to the guest's account and sends an e-ticket on WhatsApp. Both tools sometimes time out and the runtime retries them.

### 2.2 What Went Wrong

When the points tool timed out after it had already worked the retry added the points again. Some guests earned three times the points. The ticket tool sent the same e-ticket three times to one guest at four in the morning. Then a bug reused one booking's key for another guest and a simple cache returned the first guest's ticket number to the second.

### 2.3 Idempotent Tools

Farah changed the points tool to set the final balance instead of adding. She put the ticket tool behind a key store. Each key is made from the booking ID and the action name. The store also saves a fingerprint of the input so a key that arrives with someone else's details is turned away.

![Comparison of retries with no protection which added points three times and sent three tickets and gave a guest the wrong ticket against idempotent tools that set balances and send one ticket and refuse reused keys](../images/aad-idempotency-in-tool-execution/idempotency-compare.png)

*The network still failed and retries still happened. They just stopped causing damage.*

> 💡 **Step by Step**
> 
> - Kavita Sharma books a sunrise tour as booking BK-551.
> - The agent asks to send her e-ticket with the key BK-551 send_ticket.
> - The key is new so the store runs the tool and saves the result WA-001 with a fingerprint of the input.
> - The reply is lost and the runtime retries twice with the same key and input.
> - Both retries get WA-001 back from the store and no new message is sent.
> - Later a bug sends the same key with Daniel Weber's details and the store refuses it.

---

## 3. Designing Naturally Idempotent Tools

The cheapest protection is a tool that cannot do harm when repeated.

![Adding 100 points three times gives 1400 points which is wrong. Setting the balance to 1200 three times gives 1200 points which is right](../images/aad-idempotency-in-tool-execution/add-vs-set.png)

*Set the final value instead of adding to it. Repeats then change nothing.*

Look for these patterns when you design write tools.

| Not Idempotent | Idempotent Version |
|---|---|
| add_points of 100 | set_points to 1200 |
| create_booking every time | create_booking with the booking ID as the key |
| append a note to the history | save the note with its own ID |
| move status forward by one | set status to shipped |

> **Golden Rule**
> 
> Prefer set over add when you design write tools. A tool that sets a final value is safe to retry without any extra code.

---

## 4. Protecting Other Tools With a Key Store

Sending a message or charging a card cannot be turned into a set operation. Wrap these tools with a key store.

- **Build the key from the task:** Use the booking ID followed by the action name. Never use a new random key for each attempt.
- **Save the result with the key:** A repeat returns the saved result and does not run the tool again.
- **Save a fingerprint of the input:** A key reused with different input is refused instead of returning someone else's result.
- **Expire old keys:** Keep keys for as long as a retry could arrive such as a day and then remove them.
- **Pass the key to the outside service:** Many payment and messaging APIs accept an idempotency key with the request. Stripe for example reads an Idempotency-Key header and returns the first result for a repeat. This covers the case where the service did the work but its reply was lost before your store could save it.
- **Claim the key before running:** Write the key as in progress before the tool runs. A second retry that arrives while the first is still running then waits or is told to try later instead of running the tool again.
- **Check before acting when there is no store:** Look up whether a ticket was already sent before sending again.

---

## 5. Build a Key Store in Python

Here is Farah's code. It shows add and set running three times and then the ticket tool with and without a key store. The last part shows a reused key being refused.

### 5.1 The Full Code

```python
import hashlib
import json

points = {"G-1042": 1100}
sent_messages = []


def add_points(guest, amount):
    points[guest] += amount
    return {"guest": guest, "balance": points[guest]}


def set_points(guest, balance):
    points[guest] = balance
    return {"guest": guest, "balance": points[guest]}


def send_ticket(guest, phone, tour):
    sent_messages.append((guest, phone, tour))
    return {"message_id": f"WA-{len(sent_messages):03d}", "to": phone}


class IdempotencyStore:
    def __init__(self):
        self.entries = {}

    def run(self, key, action, args):
        fingerprint = hashlib.sha256(json.dumps(args, sort_keys=True).encode()).hexdigest()[:12]
        if key in self.entries:
            saved_fingerprint, saved_result = self.entries[key]
            if saved_fingerprint != fingerprint:
                return {"error": "KEY_REUSED_WITH_DIFFERENT_INPUT", "key": key}
            return {**saved_result, "replayed": True}
        result = action(**args)
        self.entries[key] = (fingerprint, result)
        return result


if __name__ == "__main__":
    print("Loyalty points after a call that ran 3 times because of retries:")
    for _ in range(3):
        add_points("G-1042", 100)
    print(f"  add 100 each time -> {points['G-1042']} points")
    points["G-1042"] = 1100
    for _ in range(3):
        set_points("G-1042", 1200)
    print(f"  set to 1200 each time -> {points['G-1042']} points")

    print()
    print("Sending the e-ticket with 3 tries and no key:")
    for _ in range(3):
        send_ticket("Kavita Sharma", "9837012345", "Taj sunrise tour")
    print(f"  messages sent: {len(sent_messages)}")

    sent_messages.clear()
    store = IdempotencyStore()
    ticket = {"guest": "Kavita Sharma", "phone": "9837012345", "tour": "Taj sunrise tour"}
    print()
    print("Sending the e-ticket with 3 tries and the key BK-551:send_ticket:")
    for attempt in range(1, 4):
        print(f"  try {attempt} -> {store.run('BK-551:send_ticket', send_ticket, ticket)}")
    print(f"  messages sent: {len(sent_messages)}")

    print()
    print("A bug reuses the same key for a different guest:")
    other = {"guest": "Daniel Weber", "phone": "9837098765", "tour": "Taj sunrise tour"}
    print(f"  -> {store.run('BK-551:send_ticket', send_ticket, other)}")
```

### 5.2 What You Will See

Save the file as `tour_idempotency.py` and run `python tour_idempotency.py`.

```text
Loyalty points after a call that ran 3 times because of retries:
  add 100 each time -> 1400 points
  set to 1200 each time -> 1200 points

Sending the e-ticket with 3 tries and no key:
  messages sent: 3

Sending the e-ticket with 3 tries and the key BK-551:send_ticket:
  try 1 -> {'message_id': 'WA-001', 'to': '9837012345'}
  try 2 -> {'message_id': 'WA-001', 'to': '9837012345', 'replayed': True}
  try 3 -> {'message_id': 'WA-001', 'to': '9837012345', 'replayed': True}
  messages sent: 1

A bug reuses the same key for a different guest:
  -> {'error': 'KEY_REUSED_WITH_DIFFERENT_INPUT', 'key': 'BK-551:send_ticket'}
```

### 5.3 How the Code Works

1. **add_points and set_points.** The same change written two ways. Only set gives the right balance after three runs.
2. **send_ticket.** Records every message it sends so you can count them.
3. **IdempotencyStore.run.** Runs the tool only for a new key. It saves the result with a fingerprint of the input.
4. **The replay.** Tries two and three return the saved WA-001 marked as replayed.
5. **The reused key.** Different input with an old key returns KEY_REUSED_WITH_DIFFERENT_INPUT.

### 5.4 Limits of This Store

Farah's store is a Python dictionary so it is lost when the process restarts and it is not shared between two servers. In production the keys live in a shared database such as Redis or Postgres with an expiry time on each row.

There are two more gaps. First the store saves the result only after the tool returns. If WhatsApp sends the message but the reply times out the store has nothing saved and the next retry sends again. The fix is to also send the key to the outside service when it supports one. Second two retries that arrive at the same moment can both see a new key and both run. The fix is an atomic insert of the key with the status in progress before the tool runs so only one caller wins.

### 5.5 Try These Changes Yourself

1. Give Daniel his own key BK-552 send_ticket and see his ticket go out normally.
2. Add an expiry time to each saved key and remove keys older than a day.
3. Wrap add_points with the store and check that three tries add the points only once.

---

## 6. Common Mistakes

Idempotency bugs show up as duplicates that users notice before the team does.

### 6.1 Mistakes Teams Make

- Designing write tools as add or append when set would work.
- Making a new random key for every attempt so every retry looks like a fresh request.
- Caching results by key without checking the input.
- Keeping keys for less time than a retry can take.
- Assuming a timeout means the action did not happen.
- Saving the key only after the tool finishes so two parallel retries both run the tool.
- Keeping keys in process memory so a restart or a second server forgets them.

> **Golden Rule**
> 
> Store a fingerprint of the input with every key. A reused key must never hand one person's result to another.

---

## 7. Interview Questions

Idempotency is a favourite interview topic because it links agents with solid backend design.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does idempotent mean? | Running an operation many times has the same effect as running it once. |
| Why do agent tools need idempotency? | Retries and replays and repeated model calls can run the same action twice. |
| How can a tool be naturally idempotent? | Set a final value instead of adding to it. |
| What makes a good idempotency key? | Something stable from the task such as the booking ID and action. |
| Why save an input fingerprint with the key? | So an old key sent with new details cannot return the wrong result. |
| What if the service did the work but the reply was lost? | Send the same idempotency key to the service itself so it returns the first result instead of acting again. |
| How do you stop two parallel retries from both running? | Insert the key atomically as in progress before running the tool. Only the caller that inserts it first runs the tool. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Idempotent actions are safe to repeat.
- Agents repeat actions through retries and replays.
- Prefer set over add when designing write tools.
- Protect other writes with a key store.
- Build keys from the task and save an input fingerprint.
- Refuse a reused key with different input.
- Claim the key before running and pass it to outside services that support keys.

### 8.2 What Comes Next

Safe tools still need to be used only by the right people. In the next lesson **Tool Permissions and Access Control** you will decide who can use which tool on which data.

