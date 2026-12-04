# DOM-Based Interaction

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-dom-based-interaction

A DOM based agent finds elements through the structure of the page. How it points at an element decides whether it still clicks the right thing after the site changes. A path such as the first button inside a box breaks quietly when the layout moves. A **locator** built on what a person sees lasts much longer. Examples are a button named Confirm order or a box labelled Bags of. The accessibility tree gives the model a short list of these roles and names. Good locators also wait for elements to be ready and refuse to act when a name matches two elements.

![Here the page becomes an accessibility tree of roles and names. Next the model picks button Confirm order. A locator by role and name finds it and the agent clicks](../images/aad-dom-based-interaction/overview.png)

*The model names what a person would see and the locator finds exactly that.*

This lesson covers the ways to point at elements and why role and name work best. It also covers the accessibility tree and the safety checks built into locators. A Python example then shows a position path failing after a layout change while a role based locator keeps working.

---

## 1. Understanding DOM Interaction

These words describe how an agent finds and uses elements.

- **DOM:** The tree of elements that makes up a page.
- **Locator:** A rule for finding an element such as a button with a given name.
- **Role:** What an element is to a person such as button or link or checkbox.
- **Accessible name:** The text a screen reader would say for an element.
- **Accessibility tree:** A short tree of roles and names built from the page.
- **Strict mode:** Refusing to act when a locator matches more than one element.
- **Auto waiting:** Waiting until an element is visible and enabled before acting.

> 💡 **Think of It Like This**
> 
> Think of a helper at the grain mandi in Neemuch. You can tell him to lift the third bag from the left. Or you can tell him to lift the bag marked Coriander Badami 40 kg.
> 
> If the bags are moved around the first instruction lifts the wrong bag. The second still works. If two bags carry the same mark a careful helper asks which one.
> 
> **The third bag from the left is a position path and the marked bag is a role and name locator. Asking which one is strict mode.**

---

## 2. A Real Story: The First Button Became Cancel

Neemuch in Madhya Pradesh has a large grain and spice mandi. Coriander and fenugreek from the region go to buyers across India.

### 2.1 The Setup

A coriander trading firm in Neemuch used a browser agent to confirm orders on a large buyer's portal. Owner Dinesh Patidar wanted each morning's orders confirmed before 10 AM. Developer Megha Jain pointed the agent at the first button in the actions box with a CSS position path.

### 2.2 What Went Wrong

The portal changed its layout and moved Cancel order to the front of the box. The agent clicked the first button as always. An order for 40 quintals was cancelled.

The buyer filled that slot from another trader the same day. Megha found out only when the payment did not arrive.

![The path said click the first button. The portal moved Cancel order first so the agent cancelled 40 quintals and the buyer filled the slot elsewhere](../images/aad-dom-based-interaction/first-button.png)

*A position on the page is true only until the site changes.*

### 2.3 Pointing at What a Person Sees

Megha changed how the agent found elements.

> 💡 **Step by Step**
> 
> - The agent read the accessibility tree instead of raw page code.
> - The model named elements by role and name such as button Confirm order.
> - Locators used exact names so two similar buttons could never be confused.
> - After each click the agent checked the status text on the page.
> - Position based paths were removed from the tool layer.

---

## 3. Ways to Point at an Element

Some locators follow meaning and some follow layout. Prefer meaning.

| Locator | Example | Survives Layout Changes |
|---|---|---|
| Role and name | button named Confirm order | Yes |
| Label | the box labelled Bags of | Yes |
| Placeholder or text | the box that says Search | Usually |
| Test ID | an element marked confirm by the site | Yes when the site adds them |
| CSS position | the first button inside the actions box | No |

Role and name and label are what a person reads on screen. A site rarely changes them without reason. Positions change whenever someone adds a banner or moves a button.

---

## 4. The Accessibility Tree

The accessibility tree is a ready made summary of the page for the model.

- **Short:** A few lines of roles and names instead of pages of HTML.
- **Meaningful:** It lists headings and buttons and boxes the way a screen reader would.
- **Easy to act on:** The model can say button Confirm order and the tool can find it.
- **In Playwright:** locator.aria_snapshot returns the tree as short text.
- **Unnamed elements:** An icon button with no name is hard for agents and for people who use screen readers.

---

## 5. Safety Built Into Locators

Good locators protect the agent from its own guesses.

![The name Confirm matches two buttons so Playwright refuses to click. Using the exact name Confirm order finds one button and it is clicked](../images/aad-dom-based-interaction/strict.png)

*Strict mode turns a silent mistake into a clear error.*

- **Strict mode:** A locator that matches two elements refuses to act.
- **Exact names:** exact=True stops Confirm from matching Confirm address.
- **Auto waiting:** Playwright waits until the element is visible and enabled and still.
- **Check the result:** Read the page after each action to confirm it did what was meant.

> **Golden Rule**
> 
> Point at elements by role and name. A position on the page is only true until the layout changes.

---

## 6. Find Elements in Python

This example builds an order page in two layouts. The second layout moves Cancel order to the front. The agent prints the accessibility tree. It then clicks with a position path and with a role based locator in both layouts. Last it shows strict mode and a select box found by its label.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0"` and `playwright install chromium`.

```python
import asyncio

from playwright.async_api import Error, async_playwright

BUTTONS = {
    "confirm": "<button onclick=\"done('Order confirmed')\">Confirm order</button>",
    "address": "<button onclick=\"done('Address confirmed')\">Confirm address</button>",
    "cancel": "<button onclick=\"done('Order cancelled')\">Cancel order</button>",
}
FORM = """
<h1>Coriander order 40 quintals</h1>
<div class="actions">{buttons}</div>
<label>Bags of <select id="bags"><option>50 kg</option><option>25 kg</option></select></label>
<p id="status">Waiting</p>
<script>function done(t) { document.getElementById('status').innerText = t; }</script>
"""
OLD = FORM.replace("{buttons}", BUTTONS["confirm"] + BUTTONS["address"] + BUTTONS["cancel"])
NEW = FORM.replace("{buttons}", BUTTONS["cancel"] + BUTTONS["confirm"] + BUTTONS["address"])
CSS_PATH = "div.actions > button:nth-child(1)"


async def status(page):
    return await page.inner_text("#status")


async def main():
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        page = await browser.new_page()
        await page.set_content(OLD)
        print("what the model sees from the accessibility tree")
        for line in (await page.locator("body").aria_snapshot()).splitlines():
            print(f"  {line}")
        print()
        for label, html in (("old layout", OLD), ("new layout", NEW)):
            await page.set_content(html)
            await page.locator(CSS_PATH).click()
            by_position = await status(page)
            await page.set_content(html)
            await page.get_by_role("button", name="Confirm order").click()
            by_role = await status(page)
            print(f"{label}  css position -> {by_position:<17} role and name -> {by_role}")
        print()
        await page.set_content(NEW)
        try:
            await page.get_by_role("button", name="Confirm").click(timeout=2000)
        except Error as error:
            reason = "strict mode violation" if "strict mode violation" in str(error) else "other error"
            count = str(error).split("resolved to ")[1].split(" elements")[0]
            print(f"name 'Confirm' alone  -> {reason} because it matched {count} buttons")
        await page.get_by_role("button", name="Confirm order", exact=True).click()
        print(f"exact name            -> {await status(page)}")
        await page.get_by_label("Bags of").select_option("25 kg")
        print(f"select by label       -> {await page.get_by_label('Bags of').input_value()}")
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as order_locators.py and run `python order_locators.py`.

```text
what the model sees from the accessibility tree
  - heading "Coriander order 40 quintals" [level=1]
  - button "Confirm order"
  - button "Confirm address"
  - button "Cancel order"
  - text: Bags of
  - combobox "Bags of":
    - option "50 kg" [selected]
    - option "25 kg"
  - paragraph: Waiting

old layout  css position -> Order confirmed   role and name -> Order confirmed
new layout  css position -> Order cancelled   role and name -> Order confirmed

name 'Confirm' alone  -> strict mode violation because it matched 2 buttons
exact name            -> Order confirmed
select by label       -> 25 kg
```

### 6.3 How the Code Works

1. **OLD and NEW.** The same three buttons in two different orders.
2. **aria_snapshot.** Prints the accessibility tree that a model would read.
3. **CSS_PATH.** Points at the first button in the actions box by position.
4. **get_by_role.** Points at the Confirm order button by its role and name.
5. **The strict check.** The name Confirm alone matches two buttons and Playwright refuses.
6. **get_by_label.** Finds the bag size box by its label and picks 25 kg.

Look at the two layout lines. In the new layout the position path cancelled the order. The role based locator still confirmed it. The strict check turned a vague name into a clear error instead of a wrong click.

### 6.4 Try These Changes Yourself

1. Add a data-testid to the confirm button and click it with get_by_test_id.
2. Disable the confirm button and watch the click wait and then time out.
3. Remove exact=True and see the strict error come back.

---

## 7. Common Mistakes

These mistakes make agents click the wrong thing without noticing.

### 7.1 Mistakes Teams Make

- Clicking by position paths.
- Sending raw HTML to the model instead of the accessibility tree.
- Using loose names that match two elements.
- Turning off strict checks to make errors go away.
- Not checking the page after a click.
- Choosing elements by colour or size.

> **Golden Rule**
> 
> Check the page after every click. A click that runs without error can still do the wrong thing.

---

## 8. Interview Questions

These questions check whether you can find elements safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why prefer role and name locators? | They follow labels people read and survive layout changes. |
| What is the accessibility tree? | A short tree of roles and names built from the page. |
| What is strict mode? | Refusing to act when a locator matches more than one element. |
| Why use exact names? | So Confirm does not also match Confirm address. |
| What does auto waiting check? | That the element is visible and enabled and still. |
| Why are position paths risky? | A banner or a reorder silently changes what they point at. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Point at elements by role and name or label.
- Give the model the accessibility tree.
- Strict mode stops clicks on vague matches.
- Locators wait for elements to be ready.
- Check the page after every action.

### 9.2 What Comes Next

Many tasks are about reading pages rather than clicking. The next lesson **Extracting Information from Websites** covers pulling clean data out of pages.

