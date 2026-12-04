# Filling Forms

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-filling-forms

Forms are where a browser agent changes things in the world. Every field type has its own rules. Text boxes may expect a pattern. Date boxes take one fixed format. Drop downs accept only their listed options. Checkboxes must really end up ticked. Sites check the values and show errors on the page. **Filling forms** well means filling each field by its label in the format it expects. The agent then reads every error the page shows and fixes it. It reviews the values and then submits only once. Last it saves the confirmation as proof.

![Fill each field by its label and submit. If the page shows errors read them and fix them and submit again. If not save the confirmation](../images/aad-filling-forms/overview.png)

*The page answers every submit. The agent must read that answer.*

This lesson covers field types and how to read what a page says back. It also covers a last review of the values. A Python example then books a truck entry pass that fails the first time and succeeds after the agent reads the errors.

---

## 1. Understanding Forms

These words describe the parts of a web form.

- **Field:** One place to enter a value such as a text box or a drop down.
- **Input format:** The exact shape a field expects such as YYYY-MM-DD for a date.
- **Drop down:** A field that accepts only one of its listed options.
- **Checkbox:** A field that is either ticked or not.
- **Validation message:** Text the page shows when a value is wrong or missing.
- **Review step:** Reading back every value before the final submit.
- **Confirmation:** The number or message that proves the form went through.

> 💡 **Think of It Like This**
> 
> Think of filling a form at the post office in Chittorgarh. You write in the boxes and put the date in the format printed above it. You tick the boxes that apply.
> 
> The clerk hands it back with red marks on two boxes. You fix only those. You read the whole form once more before handing it over. Then you keep the receipt.
> 
> **The red marks are validation messages and reading it once more is the review step. The receipt is the confirmation.**

---

## 2. A Real Story: Fourteen Trucks Turned Back

Chittorgarh in Rajasthan is known for its fort and also for its cement plants. Hundreds of trucks load cement there every day.

### 2.1 The Setup

A transport contractor in Chittorgarh booked truck entry passes on a cement plant's dispatch portal. Owner Mahendra Singh Ranawat wanted passes for 14 trucks booked each evening. Developer Nikita Sukhwal built an agent that typed each value into the form and pressed Book.

### 2.2 What Went Wrong

The date field took dates month first and the agent typed them day first. Five passes were booked for 11 June instead of 6 November. Vehicle numbers also needed spaces in a set pattern. For the other nine trucks the page showed error lines. The agent never read them and reported every pass as booked.

The next morning all 14 trucks reached the gate. None of them could enter. A full day of loading was lost.

![Dates were typed day first. The portal read them month first and the error lines were never read. Then 14 trucks were turned back at the gate](../images/aad-filling-forms/wrong-format.png)

*The page said no. The agent never looked.*

### 2.3 Filling Forms Properly

Nikita rebuilt how the agent filled the form.

> 💡 **Step by Step**
> 
> - Each field was found by its label.
> - Dates were converted to the format the field expected.
> - Vehicle numbers were tidied to the pattern the form showed.
> - After each submit the agent read every error and fixed what it named.
> - It read back every field and logged a review before pressing Book.
> - The pass number on the confirmation was saved as proof.

---

## 3. Field Types

Each kind of field needs its own action and its own care.

| Field | Playwright Action | Watch For |
|---|---|---|
| Text box | fill | Patterns such as spaces in a vehicle number |
| Date box | fill with YYYY-MM-DD | The order of day and month |
| Drop down | select_option | Only listed options are accepted |
| Checkbox | check | Confirm it really is ticked |
| Radio button | check | Only one in a group can be chosen |
| File upload | set_input_files | Size and type limits |

Find every field by its label. Labels tell the agent what a field means. Positions only say where it happens to sit today.

The actions in this table work on native HTML fields. Many sites build drop downs and date pickers out of plain div elements styled to look like fields. On those `select_option` fails and a typed date may be ignored. For such custom widgets click the field to open it and then click the option by its visible text. Then read the shown value back to confirm the pick.

---

## 4. Reading the Page's Answer

After a submit the page says yes or no. The agent must read which.

- **Alerts:** Many pages show errors with the alert role. Read all of them.
- **Field messages:** Some errors sit right under the field they belong to.
- **Fix only what was named:** Change the fields the errors mention and keep the rest.
- **Cap the attempts:** Stop after a few rounds and ask a person.
- **Need proof:** Success means a confirmation number and not just no errors.

> **Golden Rule**
> 
> Read what the page says after every submit. A form that refused you can look almost the same as one that accepted you.

---

## 5. Review Before the Final Submit

A short review catches mistakes before they reach the other side.

![Read back every field. If the values match the source data submit once. If not stop and report](../images/aad-filling-forms/review.png)

*One read back costs a second and saves a day.*

- **Read back values:** Get each field's value from the page and not from your own variables.
- **Compare with the source:** The date and the vehicle must match the task.
- **Submit once:** Pressing submit again can create duplicate records.
- **Check before retrying:** Look for an existing booking before trying again.
- **Ask a person for risky forms:** Payments and legal forms need approval. A later lesson covers approvals.

---

## 6. Fill a Form in Python

This example builds a truck pass form with its own checks. The agent first types a date in the wrong format and sees Playwright refuse it. It then submits with a badly written vehicle number and no tick. It reads the two errors and fixes them and reviews every field. Last it submits once.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0"` and `playwright install chromium`.

```python
import asyncio
import re

from playwright.async_api import Error, async_playwright

FORM = """
<h1>Truck entry pass</h1>
<form onsubmit="return check(event)">
  <label>Vehicle number <input name="vehicle"></label>
  <label>Pickup date <input type="date" name="date"></label>
  <label>Gate <select name="gate"><option>Gate 1</option><option>Gate 2</option></select></label>
  <label><input type="checkbox" name="safety"> Driver has done the plant safety training</label>
  <button>Book pass</button>
</form>
<div id="errors"></div><p id="done"></p>
<script>
let submissions = 0;
function check(e) {
  e.preventDefault();
  const f = e.target, errors = [];
  if (!/^[A-Z]{2}\\d{2} [A-Z]{2} \\d{4}$/.test(f.vehicle.value)) errors.push('Vehicle number must look like RJ09 GB 4512');
  if (!f.date.value) errors.push('Pickup date is required');
  if (!f.safety.checked) errors.push('Safety training must be confirmed');
  document.getElementById('errors').innerHTML = errors.map(x => `<p role="alert">${x}</p>`).join('');
  if (!errors.length) {
    submissions += 1;
    document.getElementById('done').innerText =
      `Pass TP-2207 for ${f.vehicle.value} on ${f.date.value} at ${f.gate.value}. Submissions ${submissions}`;
  }
  return false;
}
</script>
"""
TRUCK = {"vehicle": "rj09gb4512", "date": "06/11/2026", "gate": "Gate 2"}


def tidy_vehicle(raw):
    v = raw.upper().replace(" ", "")
    return f"{v[:4]} {v[4:6]} {v[6:]}"


def iso_date(day_first):
    d, m, y = re.split(r"[/-]", day_first)
    return f"{y}-{m}-{d}"


async def main():
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        page = await browser.new_page()
        await page.set_content(FORM)
        try:
            await page.get_by_label("Pickup date").fill(TRUCK["date"])
        except Error as error:
            print(f"typing {TRUCK['date']} into a date box -> {str(error).splitlines()[0].split(': ')[-1]}")
        await page.get_by_label("Pickup date").fill(iso_date(TRUCK["date"]))
        await page.get_by_label("Vehicle number").fill(TRUCK["vehicle"])
        await page.get_by_label("Gate").select_option(TRUCK["gate"])
        await page.get_by_role("button", name="Book pass").click()
        errors = await page.get_by_role("alert").all_inner_texts()
        print(f"first try errors shown on the page: {errors}")
        await page.get_by_label("Vehicle number").fill(tidy_vehicle(TRUCK["vehicle"]))
        await page.get_by_label("Driver has done the plant safety training").check()
        review = {
            "vehicle": await page.get_by_label("Vehicle number").input_value(),
            "date": await page.get_by_label("Pickup date").input_value(),
            "gate": await page.get_by_label("Gate").input_value(),
            "safety": await page.get_by_label("Driver has done the plant safety training").is_checked(),
        }
        print(f"review before submit: {review}")
        await page.get_by_role("button", name="Book pass").click()
        print(f"errors now: {await page.get_by_role('alert').all_inner_texts()}")
        print(f"page says: {await page.inner_text('#done')}")
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as truck_pass.py and run `python truck_pass.py`.

```text
typing 06/11/2026 into a date box -> Malformed value
first try errors shown on the page: ['Vehicle number must look like RJ09 GB 4512', 'Safety training must be confirmed']
review before submit: {'vehicle': 'RJ09 GB 4512', 'date': '2026-11-06', 'gate': 'Gate 2', 'safety': True}
errors now: []
page says: Pass TP-2207 for RJ09 GB 4512 on 2026-11-06 at Gate 2. Submissions 1
```

### 6.3 How the Code Works

1. **FORM.** A page with four fields and checks that show alert messages.
2. **iso_date.** Turns a day first date into YYYY-MM-DD for the date box.
3. **tidy_vehicle.** Writes the vehicle number in the pattern the form wants.
4. **get_by_role alert.** Reads every error the page shows after a submit.
5. **check.** Ticks the safety box and is_checked confirms it.
6. **review.** Reads each value back from the page before Book is pressed.

Look at the first two lines. Playwright refused the day first date with a clear message. The page itself refused the first submit and named two problems. After the fixes the review matched the task and one submit booked the pass.

### 6.4 Try These Changes Yourself

1. Pick Gate 3 which is not in the list. select_option waits for that option to appear and fails with a timeout. Pass timeout=2000 to see the failure in two seconds instead of thirty.
2. Click Book twice after the fix and watch the submission count.
3. Stop the agent after three failed rounds and print the last errors.

---

## 7. Common Mistakes

These mistakes make forms fail quietly.

### 7.1 Mistakes Teams Make

- Filling fields by position instead of label.
- Typing dates in the wrong order.
- Ignoring the error messages on the page.
- Pressing submit again and again.
- Reporting success without a confirmation number.
- Skipping the last review of values.

> **Golden Rule**
> 
> Treat a confirmation number as the only proof of success. No visible error is not the same as done.

---

## 8. Interview Questions

These questions check whether you can fill forms reliably.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How should an agent find form fields? | By their labels. |
| What format does a date box take in Playwright? | YYYY-MM-DD. |
| What should follow every submit? | Reading all error messages on the page. |
| What proves a form went through? | A confirmation number shown by the site. |
| Why read back values before sending? | To catch wrong values before they reach the other side. |
| Why not press submit several times? | It can create duplicate records. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Fill fields by label in the expected format.
- Read every error after a submit.
- Fix only what the errors name.
- Review values and submit once.
- Keep the confirmation as proof.

### 9.2 What Comes Next

Many pages change after they load. The next lesson **Handling Dynamic Web Pages** covers content that appears late.

