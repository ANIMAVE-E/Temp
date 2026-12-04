# Compensation and Rollback

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-compensation-and-rollback

A task with several steps can fail halfway. The bus is booked and the hotel is held and then the card is declined. Inside one database a transaction can roll everything back at once. Outside services do not share such a transaction. Each step must be undone by another call. **Compensation** means pairing every step that changes the outside world with an action that reverses it. When a later step fails the agent runs the reversing actions for every finished step in reverse order. Compensations can fail too so they are retried. Steps that cannot be reversed such as a sent message are placed last.

![Book the bus and hold the hotel. When the card charge fails release the hotel and then cancel the bus](../images/aad-compensation-and-rollback/overview.png)

*Undo finished steps in reverse order.*

This lesson covers how compensation differs from rollback and how to design reversing actions. It also covers steps that cannot be undone. A Python example then books a trip whose card is declined.

---

## 1. Understanding Compensation

These words describe undoing steps after a failure.

- **Rollback:** A database undoing every change in a transaction at once.
- **Compensation:** A separate action that reverses an earlier step in another system.
- **Saga:** A chain of steps where each has a compensation.
- **Reverse order:** Undoing the newest finished step first.
- **Irreversible step:** An action that cannot be taken back such as a sent message.
- **Correction:** A follow up that fixes the effect of an irreversible step.

> 💡 **Think of It Like This**
> 
> Think of a travel cooperative office in Thoubal booking a group trip. The clerk books the bus and holds the hotel and then goes to collect the payment. The payment fails.
> 
> She phones the hotel to release the rooms and then the bus company to cancel the seats. If the hotel line is busy she calls again. She only tells the group the trip is confirmed after payment.
> 
> **Each phone call to cancel is a compensation. Calling the hotel first is reverse order. Telling the group last keeps the irreversible step at the end.**

---

## 2. A Real Story: Seats Nobody Used

Thoubal is a district in the Manipur valley south east of Imphal. Groups from there often travel by bus to Guwahati and Kaziranga.

### 2.1 The Setup

A travel cooperative in Thoubal used an agent to book group trips with a bus and a hotel and a card payment. Owner Romendro Thokchom wanted bookings done in one chat. Developer Sanatombi Khumanthem ran the steps in order and stopped when one failed.

### 2.2 What Went Wrong

When a card was declined the agent stopped but the bus and hotel stayed booked. The cooperative found out only when the bus company and the hotel billed for no shows. On some trips the agent had already sent a confirmation SMS before charging the card.

No show charges came to about Rs 60,000 in one season. Families who got a confirmation and then heard nothing were upset.

![The bus and hotel were booked. The card was declined. Nothing was undone. No show charges came for empty seats](../images/aad-compensation-and-rollback/stuck.png)

*Stopping is not the same as undoing.*

### 2.3 Pairing Each Step

Sanatombi gave every step a compensation.

> 💡 **Step by Step**
> 
> - Each step was listed with the action that reverses it.
> - Finished steps were recorded as the task went on.
> - On a failure the reversing actions ran newest first.
> - A failed compensation was retried and then sent to staff.
> - The confirmation SMS was moved to the very end.
> - If a message had gone out early a correction was sent.

---

## 3. Rollback and Compensation

The two ideas solve the same problem in different places.

| Point | Rollback | Compensation |
|---|---|---|
| Where | Inside one database | Across outside services |
| How | Automatic | A separate call per step |
| Timing | All at once | One step at a time |
| Can fail | Rarely | Yes and needs retries |
| Traces left | None | The booking and the cancel both exist |

> **Golden Rule**
> 
> Write the compensation for a step at the same time as the step. A step with no way back is a risk you should see before it runs.

The name saga comes from a 1987 database paper by Hector Garcia-Molina and Kenneth Salem about long transactions. A compensation does not bring back the exact old state. It creates a new fact that cancels the old one. The bus company may keep a cancellation record or charge a small fee. Durable workflow engines such as Temporal let you register each compensation right after its step succeeds. Then even a crash in the middle of the saga does not lose the list of things to undo.

---

## 4. Designing Compensations

Each forward step needs a matching step back.

![Book bus pairs with cancel bus. Hold hotel pairs with release hotel. Charge card pairs with refund card](../images/aad-compensation-and-rollback/pairs.png)

*Every forward step gets a way back.*

- **Idempotent:** Cancelling twice must be harmless because retries happen.
- **Retried:** A failed compensation tries again with backoff. The example below retries at once to keep the output short.
- **Recorded:** Log each compensation so staff can see what was undone.
- **Handed over:** If it keeps failing a person finishes the undo.

---

## 5. Steps That Cannot Be Undone

Some effects cannot be taken back.

- **Put them last:** Send confirmations only after payment succeeds.
- **Prefer holds:** Hold a room instead of buying it until the end.
- **Send corrections:** If a message went out early follow it with a clear correction.
- **Ask first:** For costly irreversible steps get a confirmation from the user.

---

## 6. Compensation in Python

This example books trip KZ-14 with a bus and a hotel and a card charge and an SMS. The card is declined in the first three runs. The first run does no compensation and leaves the bus and hotel booked. The second undoes them in reverse order and retries a hotel release that times out once. The third sends the SMS before charging so it needs a correction. The last run shows a booking where every step works.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
class World:
    def __init__(self, card_ok=True, hotel_release_flaky=0):
        self.bus = set()
        self.hotel = set()
        self.charged = 0
        self.sms = []
        self.card_ok = card_ok
        self.release_failures = hotel_release_flaky

    def book_bus(self, trip):
        self.bus.add(trip)

    def cancel_bus(self, trip):
        self.bus.discard(trip)

    def hold_hotel(self, trip):
        self.hotel.add(trip)

    def release_hotel(self, trip):
        if self.release_failures:
            self.release_failures -= 1
            raise TimeoutError("hotel system timeout")
        self.hotel.discard(trip)

    def charge(self, trip):
        if not self.card_ok:
            raise ValueError("card declined")
        self.charged += 18500

    def refund(self, trip):
        self.charged = max(0, self.charged - 18500)

    def send_sms(self, trip):
        self.sms.append(f"{trip} confirmed")

    def send_correction(self, trip):
        self.sms.append(f"{trip} not confirmed please ignore the earlier message")


def steps_for(world, sms_last):
    steps = [
        ("book bus", world.book_bus, "cancel bus", world.cancel_bus),
        ("hold hotel", world.hold_hotel, "release hotel", world.release_hotel),
    ]
    sms = ("send SMS", world.send_sms, "send a correction SMS", world.send_correction)
    pay = ("charge card", world.charge, "refund card", world.refund)
    return steps + ([pay, sms] if sms_last else [sms, pay])


def run_saga(world, trip, sms_last=True, compensate=True, tries=3):
    done = []
    log = []
    for name, act, undo_name, undo in steps_for(world, sms_last):
        try:
            act(trip)
            done.append((undo_name, undo))
            log.append(f"did {name}")
        except Exception as err:
            log.append(f"FAILED {name}  {err}")
            if not compensate:
                return log
            for done_name, undo_fn in reversed(done):
                for attempt in range(1, tries + 1):
                    try:
                        undo_fn(trip)
                        log.append(f"compensate  {done_name}" + (f" on try {attempt}" if attempt > 1 else ""))
                        break
                    except Exception as e:
                        log.append(f"compensate  {done_name} failed  {e}")
            return log
    return log


def show(title, world, log):
    print(title)
    for line in log:
        print(f"  {line}")
    print(f"  end state  bus {sorted(world.bus) or 'none'}  hotel {sorted(world.hotel) or 'none'}  charged Rs {world.charged}  SMS {len(world.sms)}")
    print()


def main():
    w = World(card_ok=False)
    show("No compensation", w, run_saga(w, "KZ-14", compensate=False))
    w = World(card_ok=False, hotel_release_flaky=1)
    show("Compensation in reverse order", w, run_saga(w, "KZ-14"))
    w = World(card_ok=False)
    show("SMS sent before the charge", w, run_saga(w, "KZ-14", sms_last=False))
    w = World(card_ok=True)
    show("Everything works", w, run_saga(w, "KZ-14"))


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as compensation.py and run `python compensation.py`.

```text
No compensation
  did book bus
  did hold hotel
  FAILED charge card  card declined
  end state  bus ['KZ-14']  hotel ['KZ-14']  charged Rs 0  SMS 0

Compensation in reverse order
  did book bus
  did hold hotel
  FAILED charge card  card declined
  compensate  release hotel failed  hotel system timeout
  compensate  release hotel on try 2
  compensate  cancel bus
  end state  bus none  hotel none  charged Rs 0  SMS 0

SMS sent before the charge
  did book bus
  did hold hotel
  did send SMS
  FAILED charge card  card declined
  compensate  send a correction SMS
  compensate  release hotel
  compensate  cancel bus
  end state  bus none  hotel none  charged Rs 0  SMS 2

Everything works
  did book bus
  did hold hotel
  did charge card
  did send SMS
  end state  bus ['KZ-14']  hotel ['KZ-14']  charged Rs 18500  SMS 1
```

### 6.3 How the Code Works

1. **World.** Holds bus and hotel bookings and charges and sent messages.
2. **steps_for.** Lists each step with its reversing action and puts the SMS first or last.
3. **run_saga.** Runs steps and on failure runs reversing actions newest first.
4. **tries.** Each compensation gets up to three tries.
5. **show.** Prints the log and the final state of every system.

Look at the first run. The bus and hotel stayed booked after the card failed. In the second run the hotel release failed once and worked on the second try and then the bus was cancelled. In the third run the early SMS needed a correction so two messages went out. When every step worked the trip was booked and charged once with one SMS.

### 6.4 Try These Changes Yourself

1. Make the hotel release fail three times and print a handoff to staff.
2. Add a permit step between hotel and charge with its own compensation.
3. Make the bus cancel cost a fee and add it to the final state.

---

## 7. Common Mistakes

These mistakes leave half finished work in the world.

### 7.1 Mistakes Teams Make

- Stopping on failure without undoing.
- Steps with no compensation written.
- Undoing in the wrong order.
- Compensations that are not retried.
- Irreversible steps placed early.
- No record of what was undone.

> **Golden Rule**
> 
> Place steps that cannot be undone at the end. A confirmation sent before payment turns a simple failure into a confusing one.

---

## 8. Interview Questions

These questions check whether you understand compensation.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How is compensation different from rollback? | It is a separate call to undo a step in another system. |
| What is a saga? | A chain of steps each with a compensation. |
| Why undo in reverse order? | Later steps may depend on earlier ones. |
| What if a compensation fails? | Retry it and then hand it to a person. |
| Where do irreversible steps go? | At the end. |
| Why must compensations be idempotent? | They may run more than once. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Pair every outside step with a way back.
- Undo finished steps in reverse order.
- Retry compensations and log them.
- Keep irreversible steps last.
- Send corrections when needed.

### 9.2 What Comes Next

Sometimes the best answer is a smaller one. The next lesson **Graceful Degradation** covers working with reduced features when parts fail.

