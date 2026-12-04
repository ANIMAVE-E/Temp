# Action Confirmation

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-action-confirmation

Before an agent books a ticket or places an order it should make sure it understood. People speak loosely. Next Friday can mean two different dates. Ok can mean yes or can be the start of I will check later. Yes but make it two seats is a change and not a yes. **Action confirmation** reads back the exact details to the user and waits for a clear yes before acting. Vague words such as next Friday become exact dates in the read back. Any change to the details means asking again. A confirmation that waits too long expires so nobody books on yesterday's yes.

![A planned action has its vague words resolved into exact values. Every detail is read back. The agent waits for a clear yes. It acts on the confirmed version](../images/aad-action-confirmation/overview.png)

*Say it back and wait for yes.*

This lesson covers what a confirmation should show and how to read replies strictly. It also covers avoiding too many confirmations. A Python example then confirms a bus booking through an unclear reply and a change and a yes.

---

## 1. Understanding Action Confirmation

These words describe checking with the user before acting.

- **Action confirmation:** Reading back an action to the user and waiting for agreement.
- **Read back:** Stating every important detail in exact form.
- **Clear yes:** A reply that only means agreement such as yes or confirm.
- **Vague value:** A word that can mean more than one thing such as next Friday.
- **Re confirm:** Asking again when any detail changes.
- **Expiry:** The time after which a confirmation no longer counts.

> 💡 **Think of It Like This**
> 
> Think of a ticket counter at the bus stand in Hailakandi. The clerk writes the ticket and then reads it out. One seat to Silchar on Friday the 18th at 7 AM for Rs 180. Is that right?
> 
> If the passenger says yes but two seats he rewrites it and reads it again. If the passenger says ok let me ask my wife he does not print. A ticket read out an hour ago is read out again.
> 
> **Reading out the ticket is the read back and Friday the 18th resolves the vague value. Rewriting and reading again is re confirm. Reading out again after an hour is expiry.**

---

## 2. A Real Story: Which Friday

Hailakandi is a district town in the Barak valley of southern Assam. Buses and shared cars connect it to Silchar and Guwahati.

### 2.1 The Setup

A travel agency in Hailakandi ran a booking agent for bus and train tickets. Owner Sajal Nath wanted customers to book by chat at night. Developer Ruma Laskar let the agent book as soon as it had enough details.

### 2.2 What Went Wrong

Customers who said next Friday sometimes got tickets for the wrong Friday. A customer who wrote ok I will check with my wife got a booking because the agent saw the word ok. Another wrote yes but make it two seats and got one seat.

About sixty bookings in one month needed changes. Change and cancellation fees came to around Rs 30,000 and the agency paid most of them to keep its customers.

![Next Friday was booked as the wrong date. Ok I will check was read as yes. Yes but two seats was booked as one. Rs 30,000 went in change fees](../images/aad-action-confirmation/next-friday.png)

*The agent acted on loose words.*

### 2.3 Confirming Before Booking

Ruma added a confirmation step.

> 💡 **Step by Step**
> 
> - Vague dates were turned into exact dates with the weekday.
> - The agent read back seats and route and date and time and total fare.
> - Agreement meant a plain yes or confirm or go ahead.
> - Replies with a change updated the booking and read it back again.
> - Unclear replies got a short request to reply yes or no.
> - Confirmations expired after ten minutes.

---

## 3. What a Confirmation Shows

Every detail that could be wrong belongs in the read back.

| Detail | Example |
|---|---|
| What | Bus ticket |
| How many | 2 seats |
| Where | Hailakandi to Silchar |
| When | Friday 18 December at 7 AM |
| Cost | Rs 360 in total |
| How to answer | Reply yes to book |

> **Golden Rule**
> 
> Turn vague words into exact values in the read back. Show Friday 18 December instead of next Friday so the user can spot a mistake.

---

## 4. Reading the Reply

A reply can be a clear yes or a clear no or a change or something that is not clear yet. A reply that comes too late counts for nothing.

![A user reply can be a clear yes so the agent acts. It can be a clear no so the agent stops. It can be a change so the agent confirms again. It can be unclear so the agent asks again](../images/aad-action-confirmation/reply.png)

*Only a clear yes leads to action.*

- **Strict yes:** Accept short clear replies such as yes or confirm or book it.
- **Watch for but:** Yes but means a change.
- **Unclear means ask:** A plan to think it over is not agreement.
- **Tie to the version:** The yes applies to the details that were read back.
- **Expire:** Ask again if the reply comes too late.

---

## 5. Avoiding Confirmation Fatigue

Asking for confirmation on everything trains people to say yes without reading.

- **Confirm what matters:** Bookings and payments and changes to records.
- **Skip the trivial:** Looking up a timetable needs no yes.
- **One read back:** Combine all details into a single confirmation.
- **Undo windows:** For small actions a short undo period can replace confirmation.

---

## 6. Confirm Actions in Python

This example resolves next Friday into an exact date and builds a read back for a bus booking. Three replies follow. The first is unclear and gets a polite request. The second asks for two seats so the booking changes and is read back again. The third is a clear yes and the booking is made with a fingerprint of the confirmed version. Last a yes that arrives fifteen minutes late is treated as expired.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Today's date and reply times are fixed so the output stays the same.

```python
import datetime
import hashlib
import json
import re

TODAY = datetime.date(2026, 12, 9)
YES = re.compile(r"^\s*(yes|confirm|go ahead|book it)[.!\s]*$", re.I)
NO = re.compile(r"^\s*(no|cancel|stop|wait)\b", re.I)


def resolve_day(phrase):
    days = ["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"]
    target = days.index(phrase.split()[-1].lower())
    ahead = (target - TODAY.weekday()) % 7 or 7
    if phrase.lower().startswith("next"):
        ahead += 7 if ahead < 7 and (target - TODAY.weekday()) % 7 != 0 else 0
    return TODAY + datetime.timedelta(days=ahead)


def fingerprint(booking):
    return hashlib.sha256(json.dumps(booking, sort_keys=True, default=str).encode()).hexdigest()[:8]


def card(b):
    return (f"Please confirm: {b['seats']} seat(s) Hailakandi to {b['to']} on {b['date']:%A %d %B} "
            f"at {b['time']} for Rs {b['seats'] * b['fare']}. Reply yes to book.")


def read_reply(reply, booking, asked_at, now):
    if now - asked_at > 600:
        return "expired", "That confirmation timed out. Here are the details again."
    if YES.match(reply):
        return "confirmed", f"booked with fingerprint {fingerprint(booking)}"
    if NO.match(reply):
        return "cancelled", "Okay. Nothing was booked."
    m = re.search(r"(\d+) seats?", reply)
    if m:
        return "changed", int(m.group(1))
    return "unclear", "Please reply yes to book or no to stop."


def main():
    booking = {"to": "Silchar", "date": resolve_day("next Friday"), "time": "7 AM", "seats": 1, "fare": 180}
    print(f"today is {TODAY:%A %d %B}  next Friday resolves to {booking['date']:%A %d %B}")
    print(card(booking))
    replies = [("ok I will check with my wife", 30), ("yes but make it 2 seats", 60), ("yes", 120)]
    asked = 0
    for reply, now in replies:
        state, detail = read_reply(reply, booking, asked, now)
        print(f"user: {reply!r:<34} -> {state}")
        if state == "changed":
            booking = dict(booking, seats=detail)
            asked = now
            print("  details changed so the agent confirms again:")
            print("  " + card(booking))
        else:
            print(f"  {detail}")
        if state == "confirmed":
            break
    print("late reply after 15 minutes ->", read_reply("yes", booking, 0, 900)[0])


main()
```

### 6.2 What You Will See

Save the file as confirm_action.py and run `python confirm_action.py`.

```text
today is Wednesday 09 December  next Friday resolves to Friday 18 December
Please confirm: 1 seat(s) Hailakandi to Silchar on Friday 18 December at 7 AM for Rs 180. Reply yes to book.
user: 'ok I will check with my wife'     -> unclear
  Please reply yes to book or no to stop.
user: 'yes but make it 2 seats'          -> changed
  details changed so the agent confirms again:
  Please confirm: 2 seat(s) Hailakandi to Silchar on Friday 18 December at 7 AM for Rs 360. Reply yes to book.
user: 'yes'                              -> confirmed
  booked with fingerprint 38ddc9b0
late reply after 15 minutes -> expired
```

### 6.3 How the Code Works

1. **resolve_day.** Turns this or next with a weekday into an exact date.
2. **card.** Builds the read back with seats and route and date and time and total.
3. **YES and NO.** Strict patterns for clear agreement and refusal.
4. **read_reply.** Returns expired or confirmed or cancelled or changed or unclear.
5. **fingerprint.** Ties the booking to the exact details that were confirmed.

Look at the first line. Next Friday became Friday 18 December so the customer could see which Friday was meant. Some people mean Friday 11 December when they say next Friday on a Wednesday. The read back lets such a customer catch the mistake before any money is spent. The reply about checking with his wife was unclear and nothing was booked. The request for 2 seats changed the booking and the total to Rs 360 before asking again. Only the plain yes booked it. The late yes had expired.

### 6.4 Try These Changes Yourself

1. Add this Friday as a phrase and print both dates.
2. Accept a thumbs up reply as yes and think about whether that is safe.
3. Shorten the expiry to two minutes and rerun.

---

## 7. Common Mistakes

These mistakes turn loose words into real actions.

### 7.1 Mistakes Teams Make

- Acting without any read back.
- Showing vague words instead of exact values.
- Treating any reply containing ok as yes.
- Ignoring changes after the word yes.
- Confirmations that never expire.
- Asking for confirmation on trivial actions.

> **Golden Rule**
> 
> Treat yes but as a change and read the new details back. A yes followed by a change does not approve the old version.

---

## 8. Interview Questions

These questions check whether you can design action confirmation.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is action confirmation? | Reading back an action and waiting for a clear yes. |
| Why resolve vague values? | So the user can spot a wrong date or amount. |
| What counts as a clear yes? | Short replies such as yes or confirm or go ahead. |
| What should happen after yes but? | Update the details and confirm again. |
| Why expire confirmations? | Old agreement may not match current wishes. |
| How do you avoid fatigue? | Confirm only actions that matter. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Read back every important detail.
- Turn vague words into exact values.
- Accept only a clear yes.
- Confirm again after any change.
- Let confirmations expire.

### 9.2 What Comes Next

Things can change between yes and action. The next lesson **Revalidation Before Execution** covers checking again right before acting.

