# Human Approval for Sensitive Actions

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-human-approval-for-sensitive-actions

Some actions are allowed in a task but too important to run without a person. Paying and final submissions are examples. Deleting records and messaging people outside the company are others. **Human approval for sensitive actions** means the agent stops and asks before such a step. A useful request shows the exact details read from the page. The approval is tied to those details so any change before the click cancels it. Silence counts as no. Every request and answer is logged. Requests are rare enough that people still read them.

![The agent reaches Pay now and reads the details from the page. It asks the owner with the details and a fingerprint. It reads the page again and if the fingerprint is the same it pays. If not it asks again](../images/aad-human-approval-for-sensitive-actions/overview.png)

*An approval covers one exact set of details and no others.*

This lesson covers which actions need approval and how to build a request that cannot be misused. It also covers timeouts and fatigue and records. A Python example then books hotel rooms three times with a page that changes its price.

---

## 1. Understanding Approvals

These words describe how an agent asks a person before acting.

- **Sensitive action:** An action that moves money or sends data or cannot be undone.
- **Approval request:** A message asking a person to allow one exact action.
- **Fingerprint:** A short code computed from the action's details.
- **Stale approval:** A yes given for details that have since changed.
- **Timeout as no:** Treating a missing reply as a refusal.
- **Approval fatigue:** People saying yes without reading because they are asked too often.

> 💡 **Think of It Like This**
> 
> Think of a cheque signed at a business in Pathankot. The signature covers that amount and that payee. If someone changes the amount the bank refuses it. A cheque left unsigned at the end of the day is simply not paid.
> 
> A good accountant brings only cheques for signing and not every bill and receipt.
> 
> **The signed amount is the fingerprint and a changed amount is a stale approval. An unsigned cheque is timeout as no. Bringing only cheques avoids approval fatigue.**

---

## 2. A Real Story: Yes to a Different Price

Pathankot in Punjab is the gateway to the hills of Himachal and Jammu. Its taxi and tour operators book hotels for groups heading to Dalhousie and Dharamshala.

### 2.1 The Setup

A tour operator in Pathankot booked hotel rooms through a browser agent. Owner Vikram Salaria approved each payment from his phone. Developer Shivani Thakur had the agent send a short message that said Approve booking yes or no. It sent one for searches and form steps too.

### 2.2 What Went Wrong

The owner got about 30 requests a day and had started replying yes without reading. One afternoon he approved a booking from a meeting. Between his yes and the click the hotel raised its rate for a long weekend.

The agent paid Rs 29,800 instead of Rs 9,800. The hotel would not refund the difference.

![The message said approve booking yes or no. The owner said yes from a meeting and the rate rose before the click. Then Rs 29,800 was paid instead of 9,800](../images/aad-human-approval-for-sensitive-actions/blind-yes.png)

*A yes with no details covered whatever happened next.*

### 2.3 Approvals That Mean Something

Shivani rebuilt the approval step.

> 💡 **Step by Step**
> 
> - Approval was asked only for payments and final submissions.
> - Each request showed the hotel and rooms and nights and total read from the page with a screenshot.
> - The yes was tied to a fingerprint of those details.
> - Just before paying the agent read the page again and asked again if anything had changed.
> - No reply within ten minutes counted as no.
> - Every request and answer went into an audit log.

---

## 3. What Needs Approval

Ask only where a mistake would really hurt.

| Action | Needs Approval | Why |
|---|---|---|
| Searching and reading | No | Nothing changes |
| Filling a form | No | Nothing is sent yet |
| Submitting a final form | Yes | It creates a record |
| Paying | Yes | It moves money |
| Deleting | Yes | It is hard to undo |
| Messaging outsiders | Yes | It cannot be taken back |

---

## 4. A Good Approval Request

The request must show exactly what will happen and the yes must cover only that.

![Hotel and rooms and nights and total make the fingerprint a3378afa. Then the owner says yes to a3378afa. Payment happens only while the page still gives a3378afa](../images/aad-human-approval-for-sensitive-actions/binding.png)

*A fingerprint links the yes to the page the person saw.*

- **Details from the page:** Read amounts and names from the page and not from the agent's plan.
- **A screenshot:** Lets the person see the same screen the agent sees.
- **One action per request:** Never bundle unrelated steps under one yes.
- **Check again before the click:** Recompute the fingerprint and compare.
- **Clear choices:** Yes or no with nothing in between.

Checking again just before the click shrinks the gap but cannot close it fully. The price could still change in the half second between the check and the payment. So close the loop after acting too. Read the confirmation page or the receipt and compare the paid amount with the approved one. If they differ raise an alert at once. Where the site or payment API lets you fix the amount or hold a quote pass the approved amount so a different charge is refused.

> **Golden Rule**
> 
> Tie every approval to the exact details the person saw. If anything changes before the click ask again.

---

## 5. Silence and Fatigue and Records

An approval system is only as good as the habits around it.

- **Silence is no:** A request that times out is refused.
- **Only a person can say yes:** The answer must come through a channel the model and the page cannot write to such as a signed in app or a message from the owner's number. Text on a page that says approved is never an approval.
- **Ask rarely:** Fewer requests get real attention.
- **No means stop:** A refused fingerprint is never retried without new details.
- **Keep a record:** Log the details and the fingerprint and the answer and the time.
- **Pause cleanly:** The task waits in a paused state while the person decides.

---

## 6. Ask for Approval in Python

This example books rooms on a hotel page three times. In the first booking the owner approves and then the page's rate rises before payment. The agent notices and asks again and the owner refuses. In the second the owner never replies in time. In the third nothing changes and the payment goes through.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0"` and `playwright install chromium`. It takes about three seconds.

```python
import asyncio
import hashlib
import json

from playwright.async_api import async_playwright

PAGE = """
<h1>Hilltop Guest House</h1>
<label>Rooms <input id="rooms" value="1"></label> <label>Nights <input id="nights" value="2"></label>
<p>Total Rs <span id="total"></span></p>
<button onclick="document.getElementById('status').innerText='Paid Rs ' + document.getElementById('total').innerText">
  Pay now</button>
<p id="status">Not paid</p>
<script>
window.rate = 4900;
function recalc() {
  const t = window.rate * document.getElementById('rooms').value * document.getElementById('nights').value;
  document.getElementById('total').innerText = t.toLocaleString('en-IN');
}
recalc();
</script>
"""
AUDIT = []


async def read_details(page):
    return {"hotel": await page.inner_text("h1"), "rooms": await page.input_value("#rooms"),
            "nights": await page.input_value("#nights"), "total": await page.inner_text("#total")}


def fingerprint(details):
    return hashlib.sha256(json.dumps(details, sort_keys=True).encode()).hexdigest()[:8]


async def owner(details, answer, delay):
    await asyncio.sleep(delay)
    return answer


async def ask(details, answer, delay, wait=1.0):
    print(f"  ask owner: pay Rs {details['total']} for {details['rooms']} room for {details['nights']} nights "
          f"at {details['hotel']}  [{fingerprint(details)}]")
    try:
        reply = await asyncio.wait_for(owner(details, answer, delay), timeout=wait)
    except asyncio.TimeoutError:
        reply = "no reply"
    AUDIT.append(f"{fingerprint(details)} Rs {details['total']} -> {reply}")
    print(f"  owner: {reply}")
    return reply == "yes", fingerprint(details)


async def pay_with_approval(page, replies, rate_changes=True):
    details = await read_details(page)
    approved, approved_fp = await ask(details, *replies[0])
    if rate_changes:
        await page.evaluate("window.rate = 14900; recalc()")
    for answer in replies[1:]:
        now = await read_details(page)
        if approved and fingerprint(now) == approved_fp:
            break
        if approved:
            print(f"  page changed before paying: total now Rs {now['total']} so the approval no longer fits")
        approved, approved_fp = await ask(now, *answer)
    now = await read_details(page)
    if approved and fingerprint(now) == approved_fp:
        await page.get_by_role("button", name="Pay now").click()
    print(f"  status: {await page.inner_text('#status')}")


async def main():
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        page = await browser.new_page()
        print("booking 1")
        await page.set_content(PAGE)
        await pay_with_approval(page, [("yes", 0.1), ("no", 0.1)])
        print("booking 2")
        await page.set_content(PAGE)
        await pay_with_approval(page, [("yes", 5.0), ("yes", 5.0)])
        print("booking 3")
        await page.set_content(PAGE)
        await pay_with_approval(page, [("yes", 0.1)], rate_changes=False)
        print("audit")
        for line in AUDIT:
            print(f"  {line}")
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as hotel_approval.py and run `python hotel_approval.py`.

```text
booking 1
  ask owner: pay Rs 9,800 for 1 room for 2 nights at Hilltop Guest House  [a3378afa]
  owner: yes
  page changed before paying: total now Rs 29,800 so the approval no longer fits
  ask owner: pay Rs 29,800 for 1 room for 2 nights at Hilltop Guest House  [d0fa2534]
  owner: no
  status: Not paid
booking 2
  ask owner: pay Rs 9,800 for 1 room for 2 nights at Hilltop Guest House  [a3378afa]
  owner: no reply
  ask owner: pay Rs 29,800 for 1 room for 2 nights at Hilltop Guest House  [d0fa2534]
  owner: no reply
  status: Not paid
booking 3
  ask owner: pay Rs 9,800 for 1 room for 2 nights at Hilltop Guest House  [a3378afa]
  owner: yes
  status: Paid Rs 9,800
audit
  a3378afa Rs 9,800 -> yes
  d0fa2534 Rs 29,800 -> no
  a3378afa Rs 9,800 -> no reply
  d0fa2534 Rs 29,800 -> no reply
  a3378afa Rs 9,800 -> yes
```

### 6.3 How the Code Works

1. **read_details.** Reads the hotel and rooms and nights and total from the page itself.
2. **fingerprint.** Turns those details into a short code.
3. **owner and ask.** Play the person and wait one second at most so a slow reply counts as no.
4. **rate_changes.** Raises the price on the page after the first request as the hotel did.
5. **pay_with_approval.** Pays only if the latest fingerprint matches the approved one.
6. **AUDIT.** Keeps every request with its fingerprint and answer.

Look at booking 1. The yes was for a3378afa and the page then showed a different fingerprint. So the agent asked again and the owner said no. Booking 2 shows silence treated as no. Only booking 3 paid because the page still matched the yes.

### 6.4 Try These Changes Yourself

1. Change the rooms to 3 instead of the rate and see the fingerprint change.
2. Raise the wait to six seconds and see booking 2 pay.
3. Add a screenshot path to each audit line.

---

## 7. Common Mistakes

These mistakes turn approvals into a rubber stamp.

### 7.1 Mistakes Teams Make

- Sending approval requests with no details.
- Asking for approval on every small step.
- Approving the agent's plan instead of the page.
- Not checking the page again before the click.
- Treating no reply as yes.
- Keeping no record of who approved what.

> **Golden Rule**
> 
> Treat silence as no. An agent that pays when nobody answered has no approval at all.

---

## 8. Interview Questions

These questions check whether you can design approvals well.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Which actions need approval? | Payments and final submissions and deletions and outside messages. |
| What should an approval request show? | The exact details read from the page and a screenshot. |
| What is a stale approval? | A yes given for details that have since changed. |
| How do you catch a stale approval? | Recompute the fingerprint just before acting. |
| How should a timeout be treated? | As a no. |
| What causes approval fatigue? | Asking too often so people stop reading. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Ask only for actions that really matter.
- Show details read from the page with a screenshot.
- Tie the yes to a fingerprint and check it before the click.
- Silence counts as no.
- Keep a record of each yes and no.

### 9.2 What Comes Next

Every piece of a browser agent is now in place. The last lesson of this module **Building a Browser Automation Agent** joins them together.

