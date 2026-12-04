# Handling UI Interaction Failures

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-handling-ui-interaction-failures

Clicks fail all the time on real pages. A cookie banner or a popup covers the button. A button stays disabled until another field is filled. An element has not appeared yet or has a new name. A naive agent repeats the same click until a long timeout runs out. Worse it may force the click through. **Handling UI interaction failures** means reading the error and sorting it into a kind. The agent applies the fix for that kind and caps the retries. When nothing works it hands over to a person with evidence.

![A click fails and the agent asks what kind of failure it is. If covered it closes the popup and if disabled it fills what the button needs. Both then try again up to three times. If not found it stops and reports with a screenshot](../images/aad-handling-ui-interaction-failures/overview.png)

*Each kind of failure has its own fix.*

This lesson covers the common failures and their fixes and a recovery loop with a limit. It also covers giving up well. A Python example then books a cold store slot past a disabled button and a cookie banner and gives up cleanly on a button that does not exist.

---

## 1. Understanding Interaction Failures

These words describe why clicks fail.

- **Actionability checks:** Playwright's checks that an element is visible and enabled and not covered.
- **Overlay:** A banner or popup that sits on top of the page.
- **Disabled element:** A button or field that cannot be used until a condition is met.
- **Retry limit:** The most attempts allowed before stopping.
- **Force click:** A click that skips the actionability checks.
- **Failure report:** A short record of what failed and what was tried with a screenshot.

> 💡 **Think of It Like This**
> 
> Think of a courier delivering to a farm gate near Fazilka. Sometimes a tractor is parked across the gate. On other days the gate stays locked until he signs the register. Once in a while the address is simply wrong.
> 
> He asks for the tractor to be moved or he signs the register. For a wrong address he calls the office. He never climbs over the wall. After three tries he goes back with a photo and a note.
> 
> **The tractor is an overlay and the locked gate is a disabled button. Climbing the wall is a force click and the photo with a note is the failure report.**

---

## 2. A Real Story: Forty Minutes Behind a Banner

Fazilka in Punjab sits near the border and grows a lot of kinnow. Growers rush to store the fruit in cold stores during the harvest.

### 2.1 The Setup

A group of kinnow growers in Fazilka booked cold store slots on a portal each morning at 7 AM. Group head Jaswinder Singh Dhillon wanted slots booked the minute the portal opened. Developer Ritika Kamboj built a browser agent that clicked Book slot and waited for the default timeout if anything went wrong.

### 2.2 What Went Wrong

One morning the portal added a cookie banner over the whole page. Every click on Book slot hit the banner. The agent retried the same click for 40 minutes without a word. By then the morning slots were gone and 600 crates of kinnow sat in the sun for a day.

Ritika then added force clicks to get past such problems. A force click soon pressed a disabled button. The agent reported a booking that never happened.

![A cookie banner covered Book slot. The same click was retried for 40 minutes and the morning slots were all gone. Then 600 crates waited in the sun](../images/aad-handling-ui-interaction-failures/banner.png)

*The agent kept doing the one thing that could not work.*

### 2.3 Recovering With a Plan

Ritika rebuilt how the agent handled a failed click.

> 💡 **Step by Step**
> 
> - Every click got a short timeout of a second or two.
> - Errors were sorted into covered and disabled and not found.
> - Each kind had a known fix such as closing the banner or filling the needed field.
> - After three tries the agent stopped.
> - It saved a screenshot and a short report for a person.
> - Force clicks were removed from the tool layer.

---

## 3. Common Failures and Fixes

Playwright's error messages say which check failed. Use them. The exact wording can change between Playwright versions so keep all matching in one function and test it again whenever you upgrade.

| Failure | Playwright Says | Fix |
|---|---|---|
| Covered by a popup | Another element intercepts pointer events | Close the popup and try again |
| Disabled button | Element is not enabled | Fill the field the button needs |
| Not found | Timeout waiting for the locator | Look at the page again or report |
| Page still loading | Timeout | Wait for the right signal |
| Wrong page | The expected element is missing | Go back or report |

---

## 4. A Recovery Loop

A good loop changes something between tries. Repeating the same click is not a retry plan.

Playwright already retries inside a single click. It keeps rechecking that the element is visible and enabled and not covered until the timeout runs out. The default timeout is 30 seconds. So with default settings every failed click burns half a minute before your code even sees the error. A short timeout of a second or two hands control back quickly so the agent can fix the cause.

- **Short timeouts:** Fail in seconds so there is time to fix and try again.
- **Sort the error:** Read the message and decide which kind it is.
- **Fix then retry:** Close the popup or fill the field before trying again.
- **Look again:** Read the page after each fix.
- **Cap the tries:** Three is often enough.

> **Golden Rule**
> 
> Never force a click past a failed check. The check failed because a person could not have clicked there either.

---

## 5. Giving Up Well

Some failures have no automatic fix. The agent must stop cleanly.

![The third try fails. The agent saves a screenshot and writes what was tried and what failed. Then it hands over to a person](../images/aad-handling-ui-interaction-failures/give-up.png)

*A clear handover beats a silent failure.*

- **Stop at the cap:** Do not keep trying in a loop.
- **Save evidence:** A screenshot shows exactly what the agent faced.
- **Say what was tried:** List each error and each fix.
- **Never claim success:** Report the task as not done.

---

## 6. Recover From Failures in Python

This example builds a slot booking page with a disabled Book button and a cookie banner on top. The agent's safe click sorts each error and applies the matching fix. It then tries a button that does not exist and stops with a screenshot.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0"` and `playwright install chromium`. It saves failed-step.png in the folder you run it from.

```python
import asyncio

from playwright.async_api import TimeoutError, async_playwright

PAGE = """
<h1>Cold store slot booking</h1>
<label>Date <select id="date" onchange="document.getElementById('book').disabled = !this.value">
  <option value="">Pick a date</option><option>8 January</option></select></label>
<button id="book" disabled onclick="document.getElementById('status').innerText='Slot CS-31 booked for 600 crates'">
  Book slot</button>
<p id="status">No booking yet</p>
<div id="banner" style="position:fixed;inset:0;background:#ffffffee">
  <p style="margin-top:120px">This site uses cookies</p>
  <button onclick="document.getElementById('banner').remove()">Accept</button></div>
"""


def classify(error):
    text = str(error)
    if "intercepts pointer events" in text:
        return "covered by another element"
    if "not enabled" in text:
        return "button is disabled"
    return "element not found"


async def fix(page, problem):
    if problem == "covered by another element":
        await page.get_by_role("button", name="Accept").click(timeout=2000)
        return "closed the cookie banner"
    if problem == "button is disabled":
        await page.get_by_label("Date").select_option("8 January")
        return "picked the date that the button needs"
    return None


async def safe_click(page, name, tries=3):
    for attempt in range(1, tries + 1):
        try:
            await page.get_by_role("button", name=name).click(timeout=1500)
            print(f"  try {attempt}: clicked {name}")
            return True
        except TimeoutError as error:
            problem = classify(error)
            action = await fix(page, problem)
            print(f"  try {attempt}: {problem} -> {action or 'no known fix so stop'}")
            if action is None:
                break
    await page.screenshot(path="failed-step.png")
    print(f"  gave up on {name} and saved failed-step.png for a person")
    return False


async def main():
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        page = await browser.new_page()
        await page.set_content(PAGE)
        print("book the slot")
        await safe_click(page, "Book slot")
        print(f"page says: {await page.inner_text('#status')}")
        print("press a button that does not exist")
        await safe_click(page, "Cancel slot")
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as slot_booking.py and run `python slot_booking.py`.

```text
book the slot
  try 1: button is disabled -> picked the date that the button needs
  try 2: covered by another element -> closed the cookie banner
  try 3: clicked Book slot
page says: Slot CS-31 booked for 600 crates
press a button that does not exist
  try 1: element not found -> no known fix so stop
  gave up on Cancel slot and saved failed-step.png for a person
```

### 6.3 How the Code Works

1. **PAGE.** A Book button that stays disabled until a date is picked and a banner that covers everything.
2. **classify.** Reads the Playwright error and names the kind of failure.
3. **fix.** Closes the banner or picks the date. It has no fix for a missing element.
4. **safe_click.** Tries up to three times with a short timeout and a fix between tries.
5. **screenshot.** Saves the page for a person when the agent gives up.

Look at the first block. The first try found the button disabled and the second found it covered. Each fix changed the page and the third try booked the slot. The missing button was reported at once with a screenshot.

### 6.4 Try These Changes Yourself

1. Remove the date fix and see the agent stop on the first try because it now has no fix for a disabled button.
2. Add a second popup that appears after the first is closed.
3. Write the failure report to a text file beside the screenshot.

---

## 7. Common Mistakes

These mistakes turn a small hitch into a lost morning.

### 7.1 Mistakes Teams Make

- Keeping long default timeouts.
- Retrying the same click with nothing changed.
- Forcing clicks past failed checks.
- Swallowing errors without a word.
- Retrying with no limit.
- Reporting success without checking the page.

> **Golden Rule**
> 
> Change something before every retry. The same click on the same page will fail the same way.

---

## 8. Interview Questions

These questions check whether you can recover from failed clicks.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does intercepts pointer events mean? | Another element such as a popup covers the target. |
| How do you fix a disabled button? | Fill the field or choice it depends on. |
| Why use short timeouts? | To leave time to fix and try again. |
| Why avoid force clicks? | They skip the checks that protect against wrong clicks. |
| How many retries are sensible? | A small cap such as three. |
| What should a failure report hold? | The step and the errors and the fixes tried and a screenshot. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Read the error and sort it into a kind.
- Apply the fix for that kind before retrying.
- Use short timeouts and a retry cap.
- Never force a click.
- Hand over with a screenshot and a report.

### 9.2 What Comes Next

A browser agent can reach the web and the files on its machine. The next lesson **Browser Sandboxing** covers fencing it in.

