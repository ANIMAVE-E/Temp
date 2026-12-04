# Visual Navigation

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-visual-navigation

A computer use agent acts by position. Getting the position right is harder than it sounds. A screenshot on a sharp screen has two or three pixels for every page point. Screenshots are often shrunk before they reach the model to save tokens. So the model's numbers belong to a small image while clicks happen in page points. A target may also sit below the visible part of the screen. **Visual navigation** is the craft of turning what the model sees into the right click. It means scaling numbers back correctly and scrolling until the target shows. After every click the agent checks that it hit the right thing.

![A screenshot 1200 pixels wide is shrunk to 300 pixels for the model. The model points at 154 by 164. The agent scales that back to page points and clicks at 308 by 328](../images/aad-visual-navigation/overview.png)

*Three sizes of the same screen. The click must use the right one.*

This lesson covers the coordinate spaces in play and how to convert between them. It also covers scrolling to find a target and checking each click. A Python example then shows a click landing on the wrong row until the numbers are scaled.

---

## 1. Understanding Positions on Screen

These words describe where things are on a screen.

- **Page point:** The unit that mouse clicks use in the browser or on the desktop.
- **Screenshot pixel:** One dot in the captured image.
- **Device pixel ratio:** How many screenshot pixels make one page point on a sharp screen.
- **Model image:** The smaller copy of the screenshot sent to the model.
- **Scale factor:** The number that turns model image positions into page points.
- **Viewport:** The part of the page visible without scrolling.

> 💡 **Think of It Like This**
> 
> Think of a canal map of Hanumangarh printed in a small booklet and on a big wall chart. A field marked 4 cm from the edge in the booklet is 40 cm from the edge on the wall chart.
> 
> If you measure on the booklet and walk that distance on the wall chart you end up at the wrong field. If the field is on the next page you must turn the page first.
> 
> **The booklet is the model image and the wall chart is the real screen. The ten times difference is the scale factor and turning the page is scrolling.**

---

## 2. A Real Story: Weights on the Wrong Rows

Hanumangarh in northern Rajasthan grows cotton on canal water. Ginning mills there weigh each farmer's load and pay by the weight.

### 2.1 The Setup

A cotton ginning mill in Hanumangarh entered weighbridge slips into an old desktop program over a remote desktop. Owner Gurmeet Singh Brar wanted farmers paid the same day. Developer Pooja Saharan used a computer use agent. Screenshots from the large screen were shrunk to a quarter of their width before going to the model.

### 2.2 What Went Wrong

The model gave positions in the small image. The agent used those numbers directly as screen points. Every click landed up and to the left of where it was meant to go.

Weights went into the wrong farmers' rows. Rows below the visible part of the list were never reached at all. Six farmers were paid the wrong amount before the error was found.

![The model saw a shrunk screenshot. Its numbers were used as screen points so clicks landed on the wrong rows and six farmers were paid wrong](../images/aad-visual-navigation/unscaled.png)

*Right numbers in the wrong units.*

### 2.3 Getting Positions Right

Pooja fixed the way the agent turned looks into clicks.

> 💡 **Step by Step**
> 
> - The agent recorded the screenshot size and the model image size each time.
> - It read how sharp the screen was from its pixel ratio.
> - Every position from the model was scaled back to page points before a click.
> - When a target was not visible the agent scrolled a little and looked again.
> - After each click it checked the program's status line for the right farmer.

---

## 3. Three Sizes of One Screen

Every click passes through up to three coordinate spaces.

| Space | Example Width | Used For |
|---|---|---|
| Page points | 600 | Mouse clicks |
| Screenshot pixels | 1200 with a ratio of 2 | The captured image |
| Model image | 300 | What the model sees |

To turn a spot the model names into page points multiply its x and y by the screenshot width divided by the model image width. Then divide by the device pixel ratio. In the example 1200 divided by 300 is 4 and 4 divided by 2 is 2. So the model point (154, 164) becomes the page point (308, 328).

Two details save a lot of trouble. If the model image keeps the same shape as the screenshot one factor works for both x and y. If you resize to a fixed width and height the shape changes so work out a separate factor for x and for y. Playwright can also capture with `page.screenshot(scale="css")` which gives one screenshot pixel per page point. Then the device pixel ratio step drops out and only the model resize remains.

> **Golden Rule**
> 
> Convert every position from the model into page points before clicking. A right number in the wrong units still clicks the wrong thing.

---

## 4. Finding Targets Off Screen

The model can only point at what is in the screenshot.

![Take a screenshot. If the target is not visible scroll a little and wait and take another. When it is visible scale the position and click](../images/aad-visual-navigation/scroll-find.png)

*Move a little and look again each time.*

- **Scroll in small steps:** Large jumps can skip past the target.
- **Wait after scrolling:** Smooth scrolling takes a moment to settle.
- **Look again:** Take a new screenshot after every scroll.
- **Cap the scrolls:** Stop and report when the target never appears.

---

## 5. Clicking With Care

Even a correctly scaled position can miss.

- **Aim for the centre:** Edges of a target are easy to miss by a pixel.
- **Avoid moving things:** Wait until animations and popups settle.
- **Check the result:** Look for a change that proves the right thing was hit.
- **Same scale everywhere:** Keep one function that converts positions and use it for every action.

---

## 6. Scale and Scroll in Python

This example shows a list of farmers on a screen with a device pixel ratio of 2. The target row starts below the visible area. The agent shrinks each screenshot to 300 pixels wide for the stand in model. It scrolls until the target appears on screen. It then clicks once with the raw numbers and once with scaled numbers.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0" pillow` and `playwright install chromium`.

```python
import asyncio
import io

from PIL import Image
from playwright.async_api import async_playwright

FARMERS = [f"F-{18 + n}" for n in range(12)]
TARGET = "F-27"
PAGE = "<body style='margin:0;font:16px sans-serif'><p id='status' style='position:fixed;top:0;margin:0;" \
       "background:#eeeeee;width:100%;height:30px'>Selected none</p>" + "".join(
    f"<div onclick=\"document.getElementById('status').innerText='Selected {f}'\" style='height:60px;"
    f"margin-top:{50 if i == 0 else 0}px;border-bottom:1px solid #cccccc;"
    f"background:{'#bbdefb' if f == TARGET else '#ffffff'}'>Farmer {f} weighbridge slip</div>"
    for i, f in enumerate(FARMERS)) + "</body>"
MODEL_WIDTH = 300


def model_view(shot):
    image = Image.open(io.BytesIO(shot)).convert("RGB")
    small = image.resize((MODEL_WIDTH, image.height * MODEL_WIDTH // image.width))
    return image.width, small


def find_target(small):
    hits = [(x, y) for y in range(small.height) for x in range(0, small.width, 4)
            if small.getpixel((x, y))[2] > 220 and small.getpixel((x, y))[0] < 200]
    if not hits:
        return None
    return sum(x for x, _ in hits) // len(hits), sum(y for _, y in hits) // len(hits)


async def main():
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        page = await browser.new_page(viewport={"width": 600, "height": 400}, device_scale_factor=2)
        await page.set_content(PAGE)
        dpr = await page.evaluate("window.devicePixelRatio")
        for attempt in range(1, 6):
            shot_width, small = model_view(await page.screenshot())
            spot = find_target(small)
            print(f"look {attempt}  screenshot {shot_width} px wide shrunk to {small.width} for the model  "
                  f"target {'at ' + str(spot) if spot else 'not visible'}")
            if spot:
                break
            await page.mouse.wheel(0, 300)
            await page.wait_for_timeout(300)
        wrong = spot
        await page.mouse.click(*wrong)
        print(f"click model numbers as they are {wrong}  -> {await page.inner_text('#status')}")
        scale = shot_width / small.width / dpr
        right = (round(spot[0] * scale), round(spot[1] * scale))
        await page.mouse.click(*right)
        print(f"scale by {scale:g} first      {right}  -> {await page.inner_text('#status')}")
        print(f"device pixel ratio {dpr:g} so one page point is {dpr:g} screenshot pixels")
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as weighbridge_clicks.py and run `python weighbridge_clicks.py`.

```text
look 1  screenshot 1200 px wide shrunk to 300 for the model  target not visible
look 2  screenshot 1200 px wide shrunk to 300 for the model  target at (154, 164)
click model numbers as they are (154, 164)  -> Selected F-24
scale by 2 first      (308, 328)  -> Selected F-27
device pixel ratio 2 so one page point is 2 screenshot pixels
```

### 6.3 How the Code Works

1. **device_scale_factor.** Makes the browser behave like a sharp screen with a ratio of 2.
2. **model_view.** Shrinks the screenshot to 300 pixels wide the way many agents shrink theirs.
3. **find_target.** The stand in model. It finds the blue target row in the small image.
4. **mouse.wheel.** Scrolls a little when no blue row is found.
5. **scale.** Screenshot width over model width divided by the pixel ratio.
6. **The status line.** Shows which row was really selected after each click.

Look at the two click lines. Here the raw numbers selected farmer F-24. The scaled numbers selected the intended farmer F-27. The first look also shows why scrolling matters because the target was not on screen yet.

### 6.4 Try These Changes Yourself

1. Set device_scale_factor to 1 and see the scale change.
2. Shrink the model image to 200 pixels and check the clicks still land.
3. Scroll by 1000 at once and see whether the target is skipped.

---

## 7. Common Mistakes

These mistakes make clicks land in the wrong place.

### 7.1 Mistakes Teams Make

- Using the model's numbers directly as screen points.
- Forgetting how sharp the screen is.
- Pointing at targets that are below the visible area.
- Scrolling in big jumps with no new screenshot.
- Clicking while things are still moving.
- Never checking which item a click selected.

> **Golden Rule**
> 
> Check what a click selected before moving on. A wrong row caught at once is a small fix.

---

## 8. Interview Questions

These questions check whether you can turn sight into accurate clicks.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why are model positions not screen points? | The model often sees a shrunk screenshot. |
| What is the device pixel ratio? | How many screenshot pixels make one page point. |
| How do you scale a model position? | Multiply by screenshot width over model width and divide by the ratio. |
| What if the target is not visible? | Scroll a little and take a new screenshot. |
| Where should an agent aim on a target? | At its centre. |
| How do you confirm a click? | Look for a change that proves the right item was hit. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Screens have page points and screenshot pixels and model pixels.
- Convert every model position before clicking.
- Scroll a little at a time until it appears.
- Aim at the centre and wait for things to settle.
- Check what each click selected.

### 9.2 What Comes Next

Clicks still fail for many other reasons. The next lesson **Handling UI Interaction Failures** covers popups and disabled buttons and timeouts.

