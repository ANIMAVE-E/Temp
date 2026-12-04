# Navigating Web Pages

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-navigating-web-pages

Opening a page sounds like the easiest step for a browser agent. Yet many agent errors start right here. A model may guess an address that does not exist. Sites answer with error pages full of unrelated text. Links redirect or open new tabs. A click may return before the next page has loaded. **Navigating web pages** safely means checking each move. Stay on allowed sites and check the status. Wait for the right signal and confirm where you landed before reading anything.

![Check that the domain is allowed. Go there or follow a link. Check that the status is OK and that the page landed where expected. Only then read the page](../images/aad-navigating-web-pages/overview.png)

*Four checks before a single word is read.*

This lesson covers the ways an agent moves between pages and how to wait for each. It also covers staying inside allowed sites. A Python example then moves through a yarn price portal through an error page and a redirect and a new tab.

---

## 1. Understanding Navigation

These words describe how a browser moves between pages.

- **Navigation:** Loading a new page in a tab by address or by a link.
- **Status code:** The number a server returns such as 200 for fine or 404 for not found.
- **Redirect:** A page that sends the browser on to a different address.
- **Wait condition:** The signal that tells the agent a page is ready to read.
- **Allowlist:** The domains an agent is permitted to visit.
- **Popup:** A new tab opened by a link or a script.
- **History:** The list of pages a tab has visited which supports back and forward.

> 💡 **Think of It Like This**
> 
> Think of a delivery rider in Burhanpur. He follows road signs instead of guessing lanes. When he arrives he checks the name board on the shop before handing over goods.
> 
> If the board says closed he does not take orders there. He never rides out of the city limits for a delivery. When a shop sends him to its new branch he notes the new address.
> 
> **Road signs are links and the name board is the address and title check. A closed board is an error status and the city limits are the allowlist.**

---

## 2. A Real Story: The Rate Read From an Error Page

Burhanpur in Madhya Pradesh is a powerloom town. Hundreds of units weave grey cloth from cotton yarn bought every week.

### 2.1 The Setup

A powerloom unit in Burhanpur used a browser agent to check yarn rates each morning on a supplier portal. Owner Salim Momin priced cloth for buyers from those rates. Developer Pragya Chouhan let the model type page addresses itself.

### 2.2 What Went Wrong

One morning the model guessed an address for today's prices. No such page existed. The site sent back a not found page that also carried an ad for cotton yarn at Rs 180 a kg.

The agent never checked the status and recorded Rs 180 as the day's rate. Salim quoted a buyer on that basis. The real rate was Rs 262 and the unit lost about Rs 1.6 lakh on the order.

![First the model guessed an address. The site returned not found with an ad. Then the agent read the ad as the day's rate so cloth was priced on Rs 180 instead of 262](../images/aad-navigating-web-pages/guessed-url.png)

*An error page looked just like data to an agent that did not check.*

### 2.3 Moving Safely

Pragya changed how the agent moved around the portal.

> 💡 **Step by Step**
> 
> - The agent started from the home page and followed links by their names.
> - It checked the status and never read a page that returned an error.
> - After each move it checked the address and title it expected.
> - Only the supplier's domain was allowed.
> - After a click it waited for the expected address instead of a fixed pause.
> - New tabs were handled on purpose by switching to them.

---

## 3. Ways to Move Between Pages

Each kind of move needs its own check.

| Move | In Playwright | Check After |
|---|---|---|
| Go to an address | page.goto | The status and the final address |
| Follow a link | Click by role and name | Wait for the expected address |
| Go back | page.go_back | The address and title |
| Open a new tab | page.expect_popup | Switch to the new page |
| Reload | page.reload | The status again |

Following a link is safer than typing an address. The link is already on the page so its target is far more likely to exist. Links can still break or move so the status check stays after every move.

---

## 4. Waiting the Right Way

A page is not ready the moment a click returns. The agent must wait for a clear signal.

| Wait Condition | Ready When | Use It For |
|---|---|---|
| domcontentloaded | The page structure has loaded | Most reading and clicking |
| load | Images and other files have also loaded | Pages where pictures matter |
| networkidle | No network traffic for a short time | Rarely because busy pages never go quiet |
| Expected address | The tab shows the address you expect | After clicking a link |

- **No fixed sleeps:** A pause of five seconds is too long on a fast day and too short on a slow one.
- **Timeouts:** Every wait should give up after a set time and report it.
- **New tabs:** Start waiting for the popup before the click that opens it.

![Click a link that opens a new tab. Wait for the new page and read from the new tab. Then close it or switch back](../images/aad-navigating-web-pages/new-tab.png)

*A new tab is a new page that the agent must pick up on purpose.*

> **Golden Rule**
> 
> Never read a page without checking its status and its address. An error page can look exactly like data.

---

## 5. Staying in Bounds

An agent that wanders can land on pages nobody checked.

- **Allowlist domains:** Refuse any address outside the sites the task needs.
- **Skip ads and outside links:** They lead to pages the agent was never meant to read.
- **Limit moves:** Cap the number of page loads per task.
- **Log every address:** A record of the path helps when a result looks wrong.

---

## 6. Move Between Pages Safely in Python

This example serves a small yarn portal from inside the program. The agent tries a guessed address and gets a not found page. It then follows a link through a redirect and refuses an outside site. Last it goes back and picks up a new tab.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0"` and `playwright install chromium`.

```python
import asyncio
from urllib.parse import urlparse

from playwright.async_api import async_playwright

SITE = "https://yarn-portal.example"
ALLOWED = {"yarn-portal.example"}
PAGES = {
    "/rates/today": "<script>location.replace('/rates/2026-11-04')</script>",
    "/": """<title>Yarn Portal</title><h1>Yarn Portal</h1>
            <a href="/rates/today">Today's yarn rates</a>
            <a href="/notice" target="_blank">Supplier notice</a>""",
    "/rates/2026-11-04": "<title>Rates 4 November</title><h1>Rates for 4 November</h1><p>30s count cotton yarn Rs 262 a kg</p>",
    "/notice": "<title>Notice</title><h1>Mill closed for Diwali from 7 to 10 November</h1>",
}


async def serve(route):
    path = urlparse(route.request.url).path
    if path in PAGES:
        await route.fulfill(content_type="text/html", body=PAGES[path])
    else:
        await route.fulfill(status=404, content_type="text/html",
                            body="<h1>Page not found</h1><p>Big sale: cotton yarn Rs 180 a kg</p>")


async def goto(page, url):
    host = urlparse(url).hostname
    if host not in ALLOWED:
        return f"blocked {host} because it is not on the allowed list"
    response = await page.goto(url, wait_until="domcontentloaded", timeout=10000)
    if response.status >= 400:
        return f"HTTP {response.status} so this page must not be read"
    return f"HTTP {response.status} on {urlparse(page.url).path} titled {await page.title()!r}"


async def main():
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        context = await browser.new_context()
        await context.route(f"{SITE}/**", serve)
        page = await context.new_page()
        print(f"guessed address   {await goto(page, f'{SITE}/prices-today')}")
        print(f"home page         {await goto(page, f'{SITE}/')}")
        await page.get_by_role("link", name="Today's yarn rates").click()
        await page.wait_for_url(f"{SITE}/rates/**", timeout=10000)
        print(f"followed link     landed on {urlparse(page.url).path} after a redirect")
        print(f"                  reads {await page.inner_text('p')!r}")
        print(f"outside site      {await goto(page, 'https://ads.example/offer')}")
        await page.go_back()
        print(f"went back         now on {urlparse(page.url).path} titled {await page.title()!r}")
        async with page.expect_popup() as popup_info:
            await page.get_by_role("link", name="Supplier notice").click()
        notice = await popup_info.value
        await notice.wait_for_load_state()
        print(f"new tab opened    {len(context.pages)} pages and the new one says {await notice.inner_text('h1')!r}")
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as safe_navigation.py and run `python safe_navigation.py`.

```text
guessed address   HTTP 404 so this page must not be read
home page         HTTP 200 on / titled 'Yarn Portal'
followed link     landed on /rates/2026-11-04 after a redirect
                  reads '30s count cotton yarn Rs 262 a kg'
outside site      blocked ads.example because it is not on the allowed list
went back         now on / titled 'Yarn Portal'
new tab opened    2 pages and the new one says 'Mill closed for Diwali from 7 to 10 November'
```

### 6.3 How the Code Works

1. **serve.** Plays the portal and answers unknown addresses with a 404 page that carries an ad.
2. **goto.** Refuses domains outside ALLOWED and refuses to read any page with an error status.
3. **The rates link.** Redirects through a script to the dated rates page.
4. **wait_for_url.** Waits for the expected address after the click.
5. **go_back.** Returns to the home page through the tab's history.
6. **expect_popup.** Catches the new tab that the notice link opens.

Look at the first line. The guessed address returned 404 and the agent did not read it. The real rate came only after following the link and waiting for the right address.

### 6.4 Try These Changes Yourself

1. Remove the status check and see what the guessed page would have given.
2. Click the notice link without expect_popup and read the original tab.
3. Add a cap of five page loads and stop the agent when it is reached.

---

## 7. Common Mistakes

These mistakes send agents to the wrong page or read the wrong one.

### 7.1 Mistakes Teams Make

- Letting the model guess addresses.
- Reading a page that returned an error.
- Using fixed sleeps instead of clear waits.
- Ignoring new tabs opened by a click.
- Following links to other domains.
- Not checking where a redirect landed.

> **Golden Rule**
> 
> Follow links that exist on the page instead of typing guessed addresses. A link points to a page the site actually has.

---

## 8. Interview Questions

These questions check whether you can move between pages safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why check the status code? | An error page can carry text that looks like data. |
| Why follow links instead of typing addresses? | Links point to pages that really exist. |
| What should follow a click on a link? | A wait for the expected address. |
| Why avoid fixed sleeps? | They are too long on fast days and too short on slow ones. |
| How do you handle a new tab? | Wait for the popup and switch to the new page. |
| What is an allowlist for? | Keeping the agent on the sites the task needs. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Check the domain before any move.
- Check the status and the address after each move.
- Follow links rather than guessing addresses.
- Wait for clear signals and never fixed pauses.
- Pick up new tabs on purpose.

### 9.2 What Comes Next

Once on the right page the agent must find the right elements. The next lesson **DOM-Based Interaction** covers how.

