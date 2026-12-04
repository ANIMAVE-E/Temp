# Screenshots and Visual Understanding

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-screenshots-and-visual-understanding

Not everything on a page is text. Status dots and charts carry meaning in colour and shape. So do icons and photos and the layout itself. Page text misses all of it. A model that can see images can read a **screenshot** instead. When numbered marks are drawn over buttons and other elements the model can also point at one by its number. Screenshots have costs though. They use many tokens and can blur small text. They may also capture private data. So they must be sized with care and masked before they leave the machine.

![The page gives a text and element list and also a screenshot with numbered marks. The model reads both and the tool acts on mark 3](../images/aad-screenshots-and-visual-understanding/overview.png)

*Text for words and a picture for the rest.*

This lesson covers what screenshots add and how numbered marks link a picture to elements. It also covers cost and privacy. A Python example then reads stock status that appears only as coloured dots and masks a phone number in the screenshot.

---

## 1. Understanding Visual Input

These words describe how agents read pages as pictures.

- **Screenshot:** An image of the visible page or the full page or one element.
- **Vision model:** A model that can take images as input along with text.
- **Set of marks:** Numbered tags drawn over elements so the model can name them.
- **Bounding box:** The position and size of an element on the page.
- **Mask:** A solid box drawn over part of a screenshot to hide it.
- **Image tokens:** The cost of an image in the model's input.

> 💡 **Think of It Like This**
> 
> Think of a craft shop in Barmer selling to a buyer over the phone. Describing each item in words loses the colours of the labels. Sending a photo with a numbered sticker on each item works far better.
> 
> The buyer can say send number 3. Before taking the photo the shopkeeper covers the notebook with customer phone numbers.
> 
> **The photo is the screenshot and the stickers are the set of marks. Covering the notebook is masking.**

---

## 2. A Real Story: The Dots Nobody Read

Barmer in western Rajasthan is known for Ajrakh printing and applique work. Exporters there source from many small workshops.

### 2.1 The Setup

A handicraft exporter in Barmer reserved stock through a supplier's portal. Owner Gulab Khan wanted reservations made every morning before calls with buyers. Developer Neelam Bishnoi built a browser agent that read the page text and the list of buttons.

### 2.2 What Went Wrong

The portal showed stock as a green or red dot beside each product with no words at all. To the agent every product looked the same. It reserved and promised 500 applique cushion covers that were out of stock.

A buyer in Jaipur got the covers three weeks late and cut the next order. Later Neelam added screenshots. One screenshot carried a buyer's phone number to an outside model service.

![Stock was shown only as coloured dots. The agent read text only so an out of stock item was reserved and promised. Then 500 covers came three weeks late](../images/aad-screenshots-and-visual-understanding/colour-only.png)

*The meaning lived in a colour the agent could not see.*

### 2.3 Adding Eyes Carefully

Neelam added screenshots with the right guards.

> 💡 **Step by Step**
> 
> - Each step sent a screenshot along with the page text.
> - Numbered marks were drawn on buttons and status dots.
> - The model named a mark and the agent mapped it to the element behind it.
> - Phone numbers and addresses were masked before any screenshot left the machine.
> - Screenshots covered only the visible area to keep them small.

---

## 3. What Screenshots Add

Some meaning exists only in the picture.

| Information | In Page Text | In a Screenshot |
|---|---|---|
| Status shown by colour | No | Yes |
| Charts and graphs | No | Yes |
| Icons without labels | Often missing | Yes |
| Layout and grouping | Hard to see | Yes |
| Very small text | Yes | Often unreadable |

Use both together. Text is exact for words. The picture carries what the words leave out. Before paying for a screenshot check the page structure once. A coloured dot often carries its meaning in a class name such as `status-out` or in an `aria-label` or `title`. Its colour can also be read from the element's computed style. When that works it is cheaper and more exact than a picture. Screenshots are for meaning that truly exists only on screen such as charts or canvas drawings.

---

## 4. Set of Marks

A general vision model can describe a picture well and still struggle to say exactly where to click. Numbered marks solve that. Models trained for computer use can return pixel positions directly and the next lesson covers them. Even then marks make the model's choice easy to check against a known element.

![Find buttons and dots and draw numbered tags. Take the screenshot. The model says mark 3 and the agent maps mark 3 to its element](../images/aad-screenshots-and-visual-understanding/marks.png)

*Numbers turn a picture into something the agent can act on.*

- **Tag what matters:** Buttons and inputs and any status icons.
- **Keep a list too:** Send the mark numbers with their element names as text.
- **Small tags:** Place them beside elements so they do not hide content.
- **Remove before acting:** Clear the tags or redraw them after each change.
- **Positions from the page:** Each element's bounding box gives its place.

---

## 5. Cost and Privacy

Every screenshot costs money and may carry more than you meant.

- **Size:** Prefer the visible area or one element over a full page.
- **Frequency:** Take a screenshot only when text alone is not enough.
- **Masking:** Playwright can draw solid boxes over chosen elements in the screenshot.
- **Storage:** Delete screenshots once the step is done unless you must keep them.
- **Small text:** Do not trust a model to read tiny numbers from an image.

> **Golden Rule**
> 
> Mask personal data before any screenshot leaves the machine. A picture can leak far more than the text you meant to send.

---

## 6. Read a Page Visually in Python

This example builds a stock page where status is shown by colour alone. The text view finds no stock words at all. The agent then draws numbered marks and takes a screenshot with the phone line masked. A stand in for a vision model reads the colour under each dot from the screenshot pixels.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0" pillow` and `playwright install chromium`.

```python
import asyncio
import io

from PIL import Image
from playwright.async_api import async_playwright

PRODUCTS = [("Ajrakh bedsheet", "#2e9e44"), ("Applique cushion cover", "#d93025"), ("Kashida stole", "#2e9e44")]
PAGE = "<h1>Supplier stock</h1><p class='phone'>Buyer contact 98290 33117</p>" + "".join(
    f"<div class='row'><span class='dot' style='display:inline-block;width:18px;height:18px;"
    f"border-radius:9px;background:{colour}'></span> {name} <button>Reserve</button></div>"
    for name, colour in PRODUCTS)
MARKS = """() => {
  const found = [];
  document.querySelectorAll('.dot, button').forEach((el, i) => {
    const r = el.getBoundingClientRect();
    const tag = document.createElement('div');
    tag.textContent = i + 1;
    tag.style.cssText = `position:absolute;left:${r.right + 2}px;top:${r.top - 10}px;font:bold 11px sans-serif;
      background:#1565c0;color:white;padding:0 3px`;
    document.body.appendChild(tag);
    found.push({mark: i + 1, kind: el.tagName === 'BUTTON' ? 'button' : 'status dot',
                x: Math.round(r.x + r.width / 2), y: Math.round(r.y + r.height / 2)});
  });
  return found;
}"""


def colour_name(rgb):
    r, g, b = rgb[:3]
    return "green" if g > r else "red"


async def main():
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        page = await browser.new_page(viewport={"width": 520, "height": 220})
        await page.set_content(PAGE)
        print("text only view")
        for row in await page.locator(".row").all_inner_texts():
            print(f"  {row.strip()}")
        print(f"  stock words found in the text: {[w for w in ('in stock', 'out of stock') if w in await page.inner_text('body')]}")
        print()
        marks = await page.evaluate(MARKS)
        phone = await page.locator(".phone").bounding_box()
        shot = await page.screenshot(mask=[page.locator(".phone")], mask_color="#000000")
        image = Image.open(io.BytesIO(shot)).convert("RGB")
        print(f"marked screenshot {image.width} x {image.height} pixels with the phone line masked")
        rows = [name for name, _ in PRODUCTS]
        for m in marks:
            if m["kind"] == "status dot":
                seen = colour_name(image.getpixel((m["x"], m["y"])))
                product = rows[(m["mark"] - 1) // 2]
                print(f"  mark {m['mark']}  {product:<23} dot at ({m['x']}, {m['y']}) looks {seen:<5} -> "
                      f"{'in stock' if seen == 'green' else 'out of stock so do not reserve'}")
        centre = (int(phone["x"] + phone["width"] / 2), int(phone["y"] + phone["height"] / 2))
        print(f"pixel in the middle of the phone line {image.getpixel(centre)} so the number is blacked out")
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as stock_vision.py and run `python stock_vision.py`.

```text
text only view
  Ajrakh bedsheet Reserve
  Applique cushion cover Reserve
  Kashida stole Reserve
  stock words found in the text: []

marked screenshot 520 x 220 pixels with the phone line masked
  mark 1  Ajrakh bedsheet         dot at (17, 109) looks green -> in stock
  mark 3  Applique cushion cover  dot at (17, 133) looks red   -> out of stock so do not reserve
  mark 5  Kashida stole           dot at (17, 157) looks green -> in stock
pixel in the middle of the phone line (0, 0, 0) so the number is blacked out
```

### 6.3 How the Code Works

1. **PAGE.** Three products whose stock shows only as a green or red dot.
2. **The text view.** Prints each row and finds no stock words.
3. **MARKS.** Draws numbered tags beside dots and buttons and returns their centres.
4. **screenshot with mask.** Takes the picture with the phone line covered in black.
5. **Image.getpixel.** Reads the colour at each dot's centre the way a vision model would see it.

Look at the two halves of the output. Here the text view could not tell the products apart. The screenshot showed the cushion cover in red and so out of stock. The last line confirms the phone number was blacked out.

### 6.4 Try These Changes Yourself

1. Save the screenshot to a file and open it to see the marks.
2. Take a full page screenshot and compare its size with the visible one.
3. Add an address line and mask it too.

---

## 7. Common Mistakes

These mistakes leave meaning unseen or leak data.

### 7.1 Mistakes Teams Make

- Relying only on page text when meaning is in colour or icons.
- Sending screenshots with no marks so the model guesses positions.
- Taking a full page screenshot at every step.
- Sending screenshots that show personal data.
- Trusting a model to read tiny text from an image.
- Leaving marks on the page while clicking.

> **Golden Rule**
> 
> When a general vision model must choose an element draw numbered marks on the screenshot. Such a model can name a number far more reliably than it can give a position.

---

## 8. Interview Questions

These questions check whether you understand visual input.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What do screenshots add over text? | Meaning in colour and icons and charts and layout. |
| What is a set of marks? | Numbered tags drawn over elements so the model can name them. |
| Why send a text list with the screenshot? | So each mark number maps to a known element. |
| How do you hide private data in a screenshot? | Mask those elements before taking it. |
| Why keep screenshots small? | Images cost many tokens and take time. |
| What should not be read from images? | Very small text and exact numbers. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Screenshots carry meaning that text misses.
- Numbered marks link the picture to elements.
- Send the picture and the text together.
- Keep screenshots small and few.
- Mask personal data every time.

### 9.2 What Comes Next

Screenshots can drive a whole computer and not just a browser. The next lesson **Computer-Use Agents** covers agents that work by sight alone.

