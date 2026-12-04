# Introduction to Browser Agents

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-introduction-to-browser-agents

Many useful systems have no API. A results portal or a government form or an old supplier site may offer only web pages. A **browser agent** uses a real web browser to work with such sites. It opens a page and reads it. It types into boxes and presses buttons the way a person would. After each action it looks at the page again and decides the next step. When the goal is reached it returns an answer. The model never touches the browser directly. A tool layer does the clicking.

![The agent observes the page and the model decides on an action. A browser tool runs that action and the loop returns to observe. When the goal is reached the model gives the answer](../images/aad-introduction-to-browser-agents/overview.png)

*Observe and decide and act until the goal is met.*

This lesson introduces the browser agent loop and the two kinds of browser agents. It also covers when a browser agent is the right choice. A Python example then runs a real headless browser that finds an exam result.

---

## 1. Understanding Browser Agents

These words appear in every lesson of this module.

- **Browser agent:** An agent that completes tasks by working inside a web browser.
- **Headless browser:** A real browser that runs without a window on screen.
- **DOM:** The tree of elements that makes up a web page.
- **Element reference:** A short number given to each box or button so the model can name it.
- **Observation:** What the agent reads from the page before each decision.
- **Action:** One step in the browser such as type or click or go to a page.
- **Computer use agent:** An agent that works from screenshots and moves the mouse by position.

> 💡 **Think of It Like This**
> 
> Think of a new assistant at a coaching institute in Itarsi asked to check results online. She looks at the page and reads the labels. She types the roll number into the right box and presses the button.
> 
> Then she reads the marks from the table and writes them in the register. If a page looks odd she stops and asks.
> 
> **Looking at the page is the observation and typing or pressing is an action. Writing in the register is returning the result as data.**

---

## 2. A Real Story: Three Hundred Results Typed by Hand

Itarsi in Madhya Pradesh is one of the busiest railway junctions in India. Students from nearby towns come to its coaching institutes for board exam preparation.

### 2.1 The Setup

A coaching institute in Itarsi had 300 students in the Class 12 board exam. Director Sanjay Chouksey wanted every result in the institute's records by evening. Scholarship forms were due the next day. The results site had no API. Four staff members copied each result by hand.

### 2.2 What Went Wrong

The site was slow on results day and staff worked in a hurry. Two results were copied against the wrong students. One scholarship form went out with 82 percent instead of 62 percent.

The scholarship office found the mismatch a month later and rejected the form. The student had to apply again the next year.

![The results site was slow on results day. Staff copied 300 results by hand and two results went to the wrong students. A scholarship form was rejected](../images/aad-introduction-to-browser-agents/hand-copy.png)

*Hurried copying by hand turned into a wrong record.*

### 2.3 A Browser Agent Instead

Developer Ritu Patel built a browser agent for the next results day.

> 💡 **Step by Step**
> 
> - The agent opened the results page in a headless browser.
> - It listed the boxes and buttons on the page with numbers for the model.
> - The model chose to type the roll number and press Show result.
> - The agent read the marks from the result table and saved them as data.
> - It waited a few seconds between students to keep the load on the site low.
> - Staff checked a sample of ten results against the site.

---

## 3. How a Browser Agent Works

Every browser agent runs the same loop whatever the site.

| Step | What Happens | In the Example |
|---|---|---|
| Observe | Read the page and list its elements | A heading and two numbered elements |
| Decide | The model picks one action | Type the roll number into element 1 |
| Act | A tool runs it in the browser | Fill the input box |
| Repeat | Observe again after each action | The result page loads |
| Finish | The model returns an answer | PASS with 412 of 500 |

In this design the model does not see the raw page code. It sees a short list of numbered elements and some visible text. Many real tools build this list from the browser's accessibility tree. That tree already holds each element's role such as button or textbox and its readable name. Microsoft's Playwright MCP server works this way and gives every element a ref the model can name in its next action.

![The results page becomes an element list with 1 as an input for the roll number and 2 as a button to show the result. The model picks type into 1 and the tool fills the input](../images/aad-introduction-to-browser-agents/element-list.png)

*Numbered elements give the model short and exact names to use.*

> **Golden Rule**
> 
> Give the model numbered elements and visible text. Raw page code wastes tokens and invites wrong guesses.

---

## 4. Two Kinds of Browser Agents

Browser agents differ in how they see the page.

| Kind | Sees | Acts By | Good For |
|---|---|---|---|
| DOM based | Page structure and text | Element references | Most normal websites |
| Vision based | Screenshots | Mouse positions and keys | Pages with no usable structure |

Computer use agents take the vision approach further. They control a whole desktop and not just a browser. Many production agents mix the two kinds. They read the structure when the page has a clean one and fall back to a screenshot when it does not. Later lessons in this module cover both kinds.

---

## 5. When a Browser Agent Fits

A browser agent is powerful but slow and fragile. Choose it with care.

- **No API exists:** The website is the only way to reach the data.
- **Prefer an API:** An API is faster and steadier when one is offered.
- **Respect the site:** Follow its terms and keep requests slow and few. Never try to get past a CAPTCHA or a login you are not allowed to use. A CAPTCHA is the site saying it does not want automated visitors.
- **Pages change:** A new layout can break an agent overnight.
- **Pages can lie:** Text on a page may try to give the agent orders. Later lessons cover that risk.
- **Risky steps need a person:** Payments and submissions need approval. Later lessons cover this too.

> **Golden Rule**
> 
> Use an API when one exists. Reach for a browser agent only when the website is the only way in.

---

## 6. Run a Browser Agent in Python

This example uses Playwright to drive a real headless Chromium browser. Two pages of a results site are served from inside the program so no internet is needed. A scripted stand in for the model reads the numbered elements and decides each step.

### 6.1 The Full Code

The code needs Python 3.10 or newer. Install with `pip install "playwright==1.63.0"` and then run `playwright install chromium` once.

```python
import asyncio
import re

from playwright.async_api import async_playwright

PAGES = {
    "https://exam-results.example/": """
        <h1>Class 12 Results</h1>
        <label for="roll">Roll number</label> <input id="roll">
        <button onclick="location.href='/result?roll=' + document.getElementById('roll').value">Show result</button>
    """,
    "https://exam-results.example/result?roll=241786": """
        <h1>Result for roll 241786</h1>
        <table><tr><th>Name</th><td>Ananya Dubey</td></tr>
        <tr><th>Marks</th><td>412 of 500</td></tr><tr><th>Result</th><td>PASS</td></tr></table>
    """,
}

MARK = """() => {
    const items = [];
    document.querySelectorAll('input, button, a').forEach((el, i) => {
        el.setAttribute('data-ref', i + 1);
        const label = el.labels && el.labels[0] ? el.labels[0].innerText : el.innerText;
        items.push(`[${i + 1}] ${el.tagName.toLowerCase()} "${label.trim()}"`);
    });
    return items;
}"""


async def serve(route):
    html = PAGES.get(route.request.url)
    await route.fulfill(status=200 if html else 404, content_type="text/html", body=html or "Not found")


async def observe(page):
    elements = await page.evaluate(MARK)
    return {"url": page.url, "heading": await page.inner_text("h1"), "elements": elements,
            "text": await page.inner_text("body")}


def llm(goal, seen, history):
    if "Result for roll" in seen["heading"]:
        marks = re.search(r"Marks\s+(.+)", seen["text"]).group(1)
        outcome = re.search(r"Result\s+([A-Z]+)", seen["text"]).group(1)
        return {"done": f"{outcome} with {marks}"}
    if not any(step["action"] == "type" for step in history):
        return {"action": "type", "ref": 1, "text": goal["roll"]}
    return {"action": "click", "ref": 2}


async def act(page, step):
    target = page.locator(f"[data-ref='{step['ref']}']")
    if step["action"] == "type":
        await target.fill(step["text"])
    elif step["action"] == "click":
        await target.click()
        await page.wait_for_load_state()


async def main():
    goal = {"task": "Find the result for roll number 241786", "roll": "241786"}
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        page = await browser.new_page()
        await page.route("https://exam-results.example/**", serve)
        await page.goto("https://exam-results.example/")
        history = []
        for n in range(1, 6):
            seen = await observe(page)
            print(f"step {n}  page: {seen['heading']}")
            print(f"        elements: {seen['elements']}")
            decision = llm(goal, seen, history)
            if "done" in decision:
                print(f"        answer: {decision['done']}")
                break
            print(f"        action: {decision}")
            await act(page, decision)
            history.append(decision)
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as results_agent.py and run `python results_agent.py`.

```text
step 1  page: Class 12 Results
        elements: ['[1] input "Roll number"', '[2] button "Show result"']
        action: {'action': 'type', 'ref': 1, 'text': '241786'}
step 2  page: Class 12 Results
        elements: ['[1] input "Roll number"', '[2] button "Show result"']
        action: {'action': 'click', 'ref': 2}
step 3  page: Result for roll 241786
        elements: []
        answer: PASS with 412 of 500
```

### 6.3 How the Code Works

1. **PAGES and serve.** page.route answers requests to the results site from the program itself.
2. **MARK.** A small script that numbers every input and button and link with a data-ref attribute.
3. **observe.** Returns the address and the heading and the numbered elements with the page text.
4. **llm.** The stand in model. It types the roll number and clicks and then reads the result.
5. **act.** Finds the element by its number and fills it or clicks it.
6. **The loop.** Runs at most five steps so a confused agent cannot run forever.

Look at the steps. The model named elements only by their numbers. After the click the page changed and the model read the marks from the table. In a real agent the stand in would be a model call that receives the same observation.

### 6.4 Try These Changes Yourself

1. Add a second roll number and loop over both students.
2. Make the result page return 404 and have the agent report that clearly.
3. Print how many characters the raw page code has against the element list.

---

## 7. Common Mistakes

These mistakes come from treating a browser agent like a magic reader.

### 7.1 Mistakes Teams Make

- Using a browser agent when an API exists.
- Sending the whole page code to the model.
- Letting the model guess elements by text instead of numbers.
- Running with no limit on steps.
- Hitting a site with many fast requests.
- Trusting extracted numbers without any check.

> **Golden Rule**
> 
> Put a step limit on every browser agent. A page it does not understand can keep it clicking forever.

---

## 8. Interview Questions

These questions check whether you understand the basics.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a browser agent? | An agent that completes tasks by working inside a web browser. |
| What is the browser agent loop? | Observe and decide and act until the goal is met. |
| Why number the elements? | So the model can name them exactly and briefly. |
| How do DOM and vision agents differ? | One reads page structure while the other reads screenshots. |
| When should you avoid a browser agent? | When the system offers an API. |
| Why add a step limit? | So a confused agent stops instead of clicking forever. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Browser agents work with sites that have no API.
- They loop through observe and decide and act.
- Models see a short numbered list of elements.
- Vision agents read screenshots instead of page structure.
- Prefer an API whenever one exists.

### 9.2 What Comes Next

A browser agent has several layers under the loop. The next lesson **Browser Automation Architecture** opens them up.

