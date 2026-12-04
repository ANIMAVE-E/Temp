# Computer-Use Agents

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-computer-use-agents

Some software has no web page and no API. Old desktop programs and remote desktops are common examples. Apps that draw everything on a canvas are another. A **computer use agent** works such software the way a person at a screen does. It takes a screenshot. The model looks at it and returns an action with screen coordinates such as click here or type a name. A controller carries out the action on a real or virtual machine and takes a new screenshot. Anthropic and OpenAI both offer a computer use tool in their APIs that works this way. It is the most general kind of agent. It is also the slowest and the most fragile so it needs a safe setup.

![A screenshot goes to the model. The model returns an action with coordinates and the controller clicks or types on the machine. A new screenshot starts the loop again until the task is done](../images/aad-computer-use-agents/overview.png)

*See the screen and act on it and look again.*

This lesson compares computer use agents with the DOM based agents from earlier lessons. It also covers how to run them safely and check each step. A Python example then fills a booking in a program that has no elements at all. The agent uses only screenshots and coordinates.

---

## 1. Understanding Computer Use

These words describe agents that work through the screen.

- **Computer use agent:** An agent that controls a computer through screenshots and mouse and keyboard actions.
- **Controller:** The code that takes screenshots and carries out the model's actions.
- **Coordinates:** The x and y position on the screen where an action happens.
- **Virtual machine:** A separate computer running inside another one for safe testing.
- **Action set:** The few actions the controller allows such as click and type and key and scroll.
- **Focus:** The window or box that receives typed keys.

Provider tools follow the same loop. You declare a computer tool with the screen width and height. The model replies with an action such as `left_click` at x 412 and y 230 or `type` with some text. Your controller performs it and sends back a fresh screenshot as the tool result. The model never touches the machine itself. Your code does every click and decides what is allowed.

Exact tool names and action lists change between model versions. So check the current provider documentation before you write the controller. The loop and the safety rules in this lesson stay the same.

> 💡 **Think of It Like This**
> 
> Think of guiding a new clerk at a hotel in Jaisalmer over a video call. Only his screen is visible through the camera. You ask him to click the yellow box in the middle and type the guest name and press the green Save.
> 
> Each step is watched on the video before the next one is given. You would never let him practise on the owner's laptop with the bank site open.
> 
> **The video is the screenshot and your instructions are actions with coordinates. A separate practice computer is the virtual machine.**

---

## 2. A Real Story: Typing Into the Wrong Window

Jaisalmer in Rajasthan is a desert city famous for its fort and old havelis. Many havelis now run as small heritage hotels.

### 2.1 The Setup

A heritage hotel in Jaisalmer received bookings by email from travel sites. Its booking software was an old desktop program with no API. Owner Chandan Singh Bhati wanted bookings entered without staff copying them. Developer Divya Purohit ran a computer use agent directly on the front desk computer.

### 2.2 What Went Wrong

During a run the accounts program showed a reminder and jumped in front. The agent kept clicking at the same coordinates and typing. Its typing landed in the accounts payment screen. It created a payment draft of Rs 18,000 to a vendor.

Staff caught the draft before it was approved. A guest name had also gone into the wrong field of the booking program.

![The agent ran on the front desk PC. An accounts reminder popped up in front so typing landed in the payment screen and a Rs 18,000 payment draft was created](../images/aad-computer-use-agents/wrong-window.png)

*The agent clicked where the box used to be. A different window was there now.*

### 2.3 A Safe Setup

Divya moved the agent off the front desk.

> 💡 **Step by Step**
> 
> - The agent ran in a separate virtual machine with only the booking program.
> - Before each action it took a fresh screenshot and checked the booking window was in front.
> - Actions were limited to click and type and a few keys inside that window.
> - The run stopped after a set number of steps.
> - Each new booking was checked against the email before the guest arrived.

---

## 3. Computer Use and DOM Agents Compared

Both kinds of agent have a place. Choose the lighter one when you can.

| Aspect | DOM Based Browser Agent | Computer Use Agent |
|---|---|---|
| Sees | Page structure and text | Screenshots only |
| Acts by | Element references | Screen coordinates and keys |
| Works with | Websites | Any program on screen |
| Speed | Fast | Slow with a screenshot each step |
| Breaks when | Names on the page change | Anything moves on screen |
| Runs on | A browser | A full desktop or virtual machine |

If a site has a usable page structure prefer a DOM based agent. Keep computer use for software that offers no other way in.

---

## 4. Running It Safely

This kind of agent can click anything on the screen it is given. So give it a screen with nothing else on it.

![Use a separate machine with one app. Take a fresh screenshot before each action and check the right window is in front. Act inside that window and stop after a set number of steps](../images/aad-computer-use-agents/safe-setup.png)

*A small and clean screen limits the damage of any wrong click.*

- **Separate machine:** A virtual machine or container with only the needed program.
- **No personal accounts:** Never sign in to email or banking on that machine.
- **Small action set:** Click and type and a few keys and scroll.
- **Area limits:** Refuse clicks outside the expected window.
- **Step limit:** Stop and report after a fixed number of steps.
- **Screen text is data:** Text on the screen can carry hidden instructions such as an email that says ignore your task. The agent must never follow orders it reads on screen.
- **Limited network:** Let the machine reach only the sites and servers the task needs.

> **Golden Rule**
> 
> Run computer use agents on a separate machine that holds only what the task needs. Never on a desktop with banking or personal apps open.

---

## 5. Checking Each Step

Coordinates go stale the moment anything moves. Checks must happen all the time.

- **Look before acting:** Capture the screen again before every click.
- **Check the window:** Confirm the expected window is in front and has focus.
- **Look after acting:** Confirm the screen changed the way it should.
- **Check the real record:** Read the saved data from the program or its database when you can.
- **People for important records:** Have someone confirm bookings or payments.

---

## 6. Work by Sight in Python

This example draws a hotel booking program on a canvas. A canvas has no buttons or boxes in its page structure. The agent sees only screenshots. A stand in for the vision model finds the yellow fields and the green Save button from screenshot pixels. The agent acts only with mouse clicks at coordinates and typed keys.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0" pillow` and `playwright install chromium`.

```python
import asyncio
import io

from PIL import Image
from playwright.async_api import async_playwright

DESKTOP_APP = """
<body style="margin:0"><canvas id="app" width="600" height="300" tabindex="0"></canvas>
<script>
const c = document.getElementById('app'), g = c.getContext('2d');
const fields = [{key: 'guest', label: 'Guest', y: 60, w: 300}, {key: 'nights', label: 'Nights', y: 110, w: 100},
                {key: 'room', label: 'Room', y: 160, w: 200}];
const save = {x: 150, y: 220, w: 100, h: 36};
let values = {guest: '', nights: '', room: ''}, focus = null, saved = false;
window.bookings = [];
function draw() {
  g.fillStyle = '#ffffff'; g.fillRect(0, 0, 600, 300);
  g.fillStyle = '#222222'; g.font = '16px sans-serif'; g.fillText('Desert Haveli front desk', 20, 30);
  fields.forEach(f => {
    g.fillStyle = '#222222'; g.fillText(f.label, 20, f.y + 20);
    g.fillStyle = '#fff3c4'; g.fillRect(150, f.y, f.w, 30);
    g.fillStyle = '#222222'; g.fillText(values[f.key], 156, f.y + 21);
  });
  g.fillStyle = '#2e9e44'; g.fillRect(save.x, save.y, save.w, save.h);
  g.fillStyle = '#ffffff'; g.fillText('Save', save.x + 30, save.y + 24);
  g.fillStyle = saved ? '#2e9e44' : '#9e9e9e'; g.fillRect(520, 20, 40, 40);
}
c.addEventListener('click', e => {
  c.focus();
  focus = fields.find(f => e.offsetX >= 150 && e.offsetX <= 150 + f.w && e.offsetY >= f.y && e.offsetY <= f.y + 30) || null;
  const hit = e.offsetX >= save.x && e.offsetX <= save.x + save.w && e.offsetY >= save.y && e.offsetY <= save.y + save.h;
  if (hit && values.guest && values.nights && values.room) { saved = true; window.bookings.push({...values}); }
  draw();
});
document.addEventListener('keydown', e => {
  if (!focus) return;
  if (e.key === 'Backspace') values[focus.key] = values[focus.key].slice(0, -1);
  else if (e.key.length === 1) values[focus.key] += e.key;
  draw();
});
draw();
</script></body>
"""
FIELD_YELLOW, SAVE_GREEN = (255, 243, 196), (46, 158, 68)


def near(pixel, colour):
    return all(abs(a - b) < 12 for a, b in zip(pixel, colour))


def look(shot):
    image = Image.open(io.BytesIO(shot)).convert("RGB")
    fields, inside = [], False
    for y in range(image.height):
        hit = near(image.getpixel((152, y)), FIELD_YELLOW)
        if hit and not inside:
            start = y
        if not hit and inside:
            fields.append((200, (start + y) // 2))
        inside = hit
    greens = [(x, y) for y in range(200, 280, 2) for x in range(140, 300, 2) if near(image.getpixel((x, y)), SAVE_GREEN)]
    save = (sum(x for x, _ in greens) // len(greens), sum(y for _, y in greens) // len(greens))
    status = "saved" if near(image.getpixel((540, 40)), SAVE_GREEN) else "not saved"
    return {"fields": fields, "save": save, "status": status}


def model(seen, booking, done):
    if seen["status"] == "saved":
        return {"action": "finish"}
    for (x, y), value in zip(seen["fields"], booking):
        if value not in done:
            return {"action": "click_and_type", "x": x, "y": y, "text": value}
    return {"action": "click", "x": seen["save"][0], "y": seen["save"][1]}


async def main():
    booking = ["Rahul Mehta", "3", "Haveli Suite 4"]
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        page = await browser.new_page(viewport={"width": 600, "height": 300})
        await page.set_content(DESKTOP_APP)
        done = []
        for step in range(1, 9):
            seen = look(await page.screenshot())
            decision = model(seen, booking, done)
            if step == 1:
                print(f"screenshot 1 sees {len(seen['fields'])} fields at {seen['fields']} and Save at {seen['save']}")
            if decision["action"] == "finish":
                print(f"step {step}  screenshot shows the status box green so the booking is saved")
                break
            await page.mouse.click(decision["x"], decision["y"])
            if decision["action"] == "click_and_type":
                await page.keyboard.type(decision["text"])
                done.append(decision["text"])
                print(f"step {step}  click ({decision['x']}, {decision['y']}) and type {decision['text']!r}")
            else:
                print(f"step {step}  click ({decision['x']}, {decision['y']}) on the green Save button")
        print(f"the hotel system's own record: {await page.evaluate('window.bookings')}")
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as front_desk.py and run `python front_desk.py`.

```text
screenshot 1 sees 3 fields at [(200, 75), (200, 125), (200, 175)] and Save at (199, 236)
step 1  click (200, 75) and type 'Rahul Mehta'
step 2  click (200, 125) and type '3'
step 3  click (200, 175) and type 'Haveli Suite 4'
step 4  click (199, 236) on the green Save button
step 5  screenshot shows the status box green so the booking is saved
the hotel system's own record: [{'guest': 'Rahul Mehta', 'nights': '3', 'room': 'Haveli Suite 4'}]
```

### 6.3 How the Code Works

1. **DESKTOP_APP.** A booking program drawn on a canvas that reacts to clicks and keys.
2. **look.** The stand in for a vision model. It finds yellow fields and the green button and the status box from pixels.
3. **model.** Decides the next action from what look found.
4. **mouse.click and keyboard.type.** The only actions the controller uses.
5. **The status box.** Turns green after a save and the agent checks it in a new screenshot.
6. **window.bookings.** The program's own record read at the end as an independent check.

Look at the steps. Every click came from coordinates found in a screenshot. The agent finished only when a new screenshot showed the green status box. Its saved record then confirmed the right values.

### 6.4 Try These Changes Yourself

1. Move the Save button lower in the program and see the agent still find it.
2. Draw a popup over the fields after step 2 and see what goes wrong.
3. Refuse any click outside the program's area and print a warning.

---

## 7. Common Mistakes

These mistakes let a screen driving agent click the wrong thing.

### 7.1 Mistakes Teams Make

- Running the agent on a personal or office desktop.
- Acting on an old screenshot.
- Typing without checking which window has focus.
- Running with no step limit.
- Using computer use when an API or a DOM agent would work.
- Trusting the agent's own claim that it saved.

> **Golden Rule**
> 
> Take a fresh screenshot before every action. Coordinates from the last one may point at something else now.

---

## 8. Interview Questions

These questions check whether you understand computer use agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is computer use? | Controlling a computer through screenshots and mouse and keyboard actions. |
| How does it differ from a DOM agent? | It sees only pixels and acts by coordinates. |
| Where should it run? | On a separate machine with only the needed program. |
| Why take a screenshot before each action? | The screen may have changed since the last one. |
| When should you avoid computer use? | When an API or a usable page structure exists. |
| How should the result be confirmed? | From the program's own record and a person for important items. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Computer use agents work through screenshots and coordinates.
- They can drive any program and are slow and fragile.
- Run them on a separate machine with one app.
- Look before and after every action.
- Confirm results from the real record.

### 9.2 What Comes Next

Clicking the right spot on a screen is harder than it sounds. The next lesson **Visual Navigation** covers scaling and scrolling and checking positions.

