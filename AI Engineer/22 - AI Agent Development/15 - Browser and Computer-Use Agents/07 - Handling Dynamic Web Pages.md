# Handling Dynamic Web Pages

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-handling-dynamic-web-pages

Modern pages build themselves after they load. A page may show a spinner first and fill its table a moment later from a data request. It may show ten rows and add more only when you scroll. Values may change while the page is open. An agent that reads the instant the load event fires reads an empty page or half a page. **Handling dynamic web pages** means waiting for the exact element or state the task needs. It also means loading everything the task needs and reading values close to when they are used.

![The page load event fires while the data is still on the way. The agent waits for the rows or for the spinner to go. It scrolls until no new rows appear and only then reads](../images/aad-handling-dynamic-web-pages/overview.png)

*A loaded page can still be an empty page.*

This lesson covers the common ways content arrives late and the right signal to wait for each. A Python example then reads a dispatch board that loads its orders after the page and adds more on scroll.

---

## 1. Understanding Dynamic Pages

These words describe pages that change after loading.

- **Dynamic page:** A page that adds or changes content with scripts after it loads.
- **Spinner:** A loading sign shown while data is on its way.
- **Infinite scroll:** A list that loads more items as you reach the bottom.
- **Element state:** Whether an element is present or visible or hidden.
- **Wait for function:** Waiting until a check on the page passes.
- **Stale value:** A value read earlier that the page has since changed.

> 💡 **Think of It Like This**
> 
> Think of the display board at the goods shed in Bhilwara. When it refreshes it shows Updating for a moment and then fills in. It shows ten wagons at a time and you press a button to see the rest.
> 
> A clerk who copies the board while it says Updating writes nothing. One who never presses for the next ten misses half the wagons.
> 
> **Updating is the spinner and the next ten is infinite scroll. Copying too early is reading before the right signal.**

---

## 2. A Real Story: Nothing Dispatched Today

Bhilwara in Rajasthan is known as a textile city. Its mills send suiting fabric to dealers across India every day.

### 2.1 The Setup

A suiting mill in Bhilwara used a browser agent to read its transporter's dispatch board each evening. It then messaged dealers about their orders. Owner Ramesh Kabra wanted dealers to know before dinner. Developer Shikha Sodani had the agent read the board right after it loaded.

### 2.2 What Went Wrong

The board first showed a loading line and filled its table a moment later. On busy evenings the agent read the page before the table arrived. It saw no rows and told dealers that nothing was dispatched.

Three dealers cancelled orders that were already on trucks. The board also showed only ten orders until someone scrolled. Five orders further down never got a message at all.

![The agent read the page the moment it loaded. The table still said loading so dealers were told nothing was dispatched. Three orders were cancelled](../images/aad-handling-dynamic-web-pages/empty-read.png)

*The page had loaded. Its data had not.*

### 2.3 Waiting for the Right Signal

Shikha changed when and how the agent read the board.

> 💡 **Step by Step**
> 
> - The agent waited for the loading line to disappear.
> - It waited for a real order row instead of a fixed pause.
> - It scrolled to the end and stopped only when no new rows appeared.
> - Scrolling was capped at a set number of rounds.
> - Statuses were read again just before each message went out.

---

## 3. Ways Content Arrives Late

Each pattern needs its own signal.

| Pattern | What You See First | How to Wait |
|---|---|---|
| Data fetched after load | A spinner or an empty table | Wait for the spinner to hide or a row to appear |
| Infinite scroll | The first batch of rows | Scroll and wait for the count to grow |
| Load more button | A button at the end of the list | Click it until it disappears |
| Live updates | Values that keep changing | Read again just before use |
| Late elements | Nothing yet | Wait for that element with a timeout |

---

## 4. Waiting on the Right Signal

Wait for the exact thing the task needs and give every wait a limit.

![Count the rows and scroll down. If the count grew go back and count again. If not the list is complete](../images/aad-handling-dynamic-web-pages/scroll-loop.png)

*Stop scrolling when the page stops adding.*

- **Auto waiting:** Playwright actions such as click and fill already wait for their element to be visible and ready. Reads such as count and all_inner_texts do not wait. That is why the early read in the example below finds zero rows.
- **Element waits:** wait_for with state hidden or visible watches one element.
- **Condition waits:** wait_for_function waits until a check on the page is true such as more rows.
- **Response waits:** expect_response waits for a known data request to finish.
- **Timeouts:** Every wait should give up after a set time and report it.
- **Network idle:** Pages that poll never go quiet so this signal can hang.
- **No fixed sleeps:** They are too short on slow days and wasteful on fast ones.
- **Timeout too short:** A wait that gives up early looks the same as a list that has ended. Set each limit above the slowest reply you expect.

> **Golden Rule**
> 
> Wait for the thing you need and not for the page. A page that has loaded can still be empty.

---

## 5. Values That Change

Some pages keep updating while the agent works.

- **Read close to use:** Fetch a status again just before acting on it.
- **Read in one pass:** Take the whole list at once so rows do not shift between reads.
- **Do not hold old handles:** Find elements again after the page changes.
- **Record the time:** Note when each value was read.

---

## 6. Read a Dynamic Page in Python

This example serves a dispatch board whose script fetches orders from a slow data endpoint. The first ten orders arrive after the page loads. More arrive when the page is scrolled. The agent reads too early once to show the problem. It then waits properly and scrolls until the list stops growing.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0"` and `playwright install chromium`.

```python
import asyncio
import json
from urllib.parse import parse_qs, urlparse

from playwright.async_api import TimeoutError, async_playwright

SITE = "https://suiting-mill.example"
ORDERS = [f"ORD-{500 + n} {'Dispatched' if n % 3 else 'Packing'}" for n in range(1, 16)]
PAGE = """
<h1>Dispatch board</h1><p id="spinner">Loading orders</p><table id="list"></table>
<script>
let next = 1, busy = false;
async function more() {
  if (busy || next === 0) return;
  busy = true;
  const reply = await fetch('/api/orders?page=' + next);
  const data = await reply.json();
  data.orders.forEach(o => {
    const row = document.createElement('tr');
    row.className = 'order';
    row.style.height = '60px';
    row.innerHTML = '<td>' + o + '</td>';
    document.getElementById('list').appendChild(row);
  });
  document.getElementById('spinner').style.display = 'none';
  next = data.more ? next + 1 : 0;
  busy = false;
}
window.addEventListener('scroll', () => {
  if (window.innerHeight + window.scrollY >= document.body.scrollHeight - 50) more();
});
more();
</script>
"""


async def serve(route):
    url = urlparse(route.request.url)
    if url.path == "/api/orders":
        n = int(parse_qs(url.query)["page"][0])
        await asyncio.sleep(0.4)
        chunk = ORDERS[(n - 1) * 10:n * 10]
        body = json.dumps({"orders": chunk, "more": n * 10 < len(ORDERS)})
        await route.fulfill(content_type="application/json", body=body)
    else:
        await route.fulfill(content_type="text/html", body=PAGE)


async def main():
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        page = await browser.new_page(viewport={"width": 800, "height": 400})
        await page.route(f"{SITE}/**", serve)
        rows = page.locator("tr.order")
        await page.goto(f"{SITE}/dispatch")
        print(f"read right after load   rows {await rows.count()}  page says {await page.inner_text('#spinner')!r}")
        await page.locator("#spinner").wait_for(state="hidden", timeout=10000)
        print(f"after the spinner hides rows {await rows.count()}")
        for attempt in range(1, 6):
            before = await rows.count()
            await page.mouse.wheel(0, 3000)
            try:
                await page.wait_for_function(f"document.querySelectorAll('tr.order').length > {before}", timeout=2000)
                print(f"scroll {attempt}                rows {await rows.count()}")
            except TimeoutError:
                print(f"scroll {attempt}                no new rows so the list is complete")
                break
        texts = await rows.all_inner_texts()
        packing = [t.split()[0] for t in texts if "Packing" in t]
        print(f"all {len(texts)} orders read  still packing {packing}")
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as dispatch_board.py and run `python dispatch_board.py`.

```text
read right after load   rows 0  page says 'Loading orders'
after the spinner hides rows 10
scroll 1                rows 15
scroll 2                no new rows so the list is complete
all 15 orders read  still packing ['ORD-503', 'ORD-506', 'ORD-509', 'ORD-512', 'ORD-515']
```

### 6.3 How the Code Works

1. **PAGE.** A board whose script fetches orders and fetches more when the bottom is reached.
2. **serve.** Answers the data endpoint after a short delay with ten orders at a time.
3. **The early read.** Counts rows right after goto and finds none.
4. **wait_for hidden.** Waits until the loading line has gone.
5. **The scroll loop.** Scrolls and waits for the row count to grow. It stops when it does not or after five rounds.
6. **all_inner_texts.** Reads every row in one pass at the end.

Look at the first line. Right after loading there were no rows and the page still said Loading orders. After waiting there were ten. One scroll brought the total to fifteen and the next scroll proved the list was complete.

### 6.4 Try These Changes Yourself

1. Raise the data delay to three seconds. The spinner wait still works because it allows ten seconds. The scroll wait allows only two seconds so it gives up early and wrongly reports ten rows as the complete list. Raise that timeout above the slowest expected reply to fix it.
2. Remove the scroll loop and count how many Packing orders are missed.
3. Replace the spinner wait with expect_response on the orders request.

---

## 7. Common Mistakes

These mistakes make agents read pages that are not finished.

### 7.1 Mistakes Teams Make

- Reading right after the load event.
- Using fixed sleeps instead of waits.
- Never scrolling to load the rest of a list.
- Scrolling with no limit.
- Waiting for network idle on pages that keep polling.
- Acting on values read long ago.

> **Golden Rule**
> 
> Cap every scroll loop. A page that keeps adding items can keep an agent scrolling forever.

---

## 8. Interview Questions

These questions check whether you can handle dynamic pages.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why is the load event not enough? | Scripts may still be fetching the data. |
| How do you wait for a spinner? | Wait for it to reach the hidden state. |
| How do you know a scrolled list is complete? | The row count stops growing after a scroll. |
| Why avoid network idle on some pages? | Pages that poll never go quiet. |
| Why read values close to use? | They may change while the page is open. |
| Why cap scroll loops? | So an endless list cannot trap the agent. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Pages often fill in after they load.
- Wait for the element or state the task needs.
- Scroll until the count stops growing and cap it.
- Give every wait a timeout.
- Read changing values just before use.

### 9.2 What Comes Next

Most real sites need a login that lasts across steps. The next lesson **Browser Session Management** covers keeping and separating sessions.

