# Browser Automation Architecture

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-browser-automation-architecture

A browser agent looks simple from outside. Underneath the loop sit several layers. The model and its loop call a small **tool layer**. The tool layer drives the browser through an automation library such as Playwright. That library talks to the browser over a control protocol. The browser holds **contexts**. Each context is an isolated session that keeps its cookies and storage to itself. Each context holds pages which are like tabs. How you set up these layers decides whether the agent is safe and steady.

![The model and agent loop call a tool layer with goto and click and type and read. The tool layer uses the Playwright driver to control the browser. The browser holds contexts with one per user and each context holds pages](../images/aad-browser-automation-architecture/overview.png)

*Each layer has one job and passes work down.*

This lesson covers each layer and why contexts keep users apart. It also covers how to design the tool layer. A Python example then runs three isolated contexts in one browser and refuses a tool that is not on the list.

---

## 1. Understanding the Layers

These words describe the parts under a browser agent.

- **Agent loop:** The model and the code that observes and decides and acts.
- **Tool layer:** The fixed set of browser actions the model is allowed to request.
- **Driver:** A library such as Playwright that sends commands to the browser.
- **Control protocol:** The channel the driver uses to steer the browser. Playwright uses the Chrome DevTools Protocol for Chromium and its own protocols for Firefox and WebKit. WebDriver BiDi is the newer cross browser standard.
- **Browser context:** An isolated session with its own cookies and storage.
- **Page:** One tab inside a context.
- **Observation builder:** Code that turns a page into a short summary for the model.

> 💡 **Think of It Like This**
> 
> Think of the office of a cotton trading firm in Khandwa. The manager gives instructions. A clerk carries them out but only does a fixed list of jobs. He uses the office computer to do them.
> 
> Each client has its own locked cabinet with its own papers. The clerk never mixes papers from two cabinets on the same desk.
> 
> **The manager is the model and the clerk is the tool layer. The computer is the driver and browser. Each locked cabinet is a context.**

---

## 2. A Real Story: The Bid on the Wrong Account

Khandwa in the Nimar region of Madhya Pradesh grows a lot of cotton. Ginning units and spinning mills there buy through online cotton portals.

### 2.1 The Setup

A cotton trading firm in Khandwa ran a browser agent for two clients. One was a ginning unit and one was a spinning mill. Both bought on the same cotton portal. Owner Ashok Mahajan wanted bids placed quickly in the morning auction. Developer Ankita Solanki ran both clients in one browser session. She also gave the model a tool that could run any script on the page.

### 2.2 What Went Wrong

One morning the agent logged in for the mill. The next task was for the ginning unit. That login cookie was still in the shared session. The agent placed a bid of 200 bales on the mill's account.

The same week the model used the script tool to tidy a page. Its script cleared the ginning unit's saved delivery addresses.

![Two buyers shared one browser session. The mill login cookie stayed and the ginning task ran as the mill. A bid of 200 bales went on the wrong account](../images/aad-browser-automation-architecture/one-profile.png)

*A session shared between users leaks one user's login into another's work.*

### 2.3 Fixing the Layers

Ankita rebuilt the agent around clear layers.

> 💡 **Step by Step**
> 
> - Each client got its own browser context with its own cookies.
> - Contexts were closed as soon as a task finished.
> - The tool layer offered only goto and click and type and read.
> - The script tool was removed so the model could not run code.
> - Every tool had a timeout and every call was logged.

---

## 3. The Layers

Each layer has one job. Problems usually come from mixing them.

| Layer | Job | Example |
|---|---|---|
| Model and loop | Decide the next step | Bid 200 bales for the ginning unit |
| Tool layer | Offer safe fixed actions | goto and click and type and read |
| Driver | Send commands to the browser | Playwright |
| Browser | Run real pages | Headless Chromium |
| Context | Keep one user's session apart | A separate cookie jar and storage |
| Page | Show one site at a time | A single tab |

The split matters most at the bottom two rows. A browser process is heavy to start and takes a second or more. A context inside it is cheap and starts in a few milliseconds. So a busy agent server usually keeps one long running browser and opens a fresh context for every task. If the browser crashes all of its contexts die with it, so the loop should be ready to relaunch it and retry the task in a new context.

---

## 4. Contexts Keep Users Apart

One browser can hold many contexts. Each behaves like a fresh private window.

![A single browser holds three contexts. The first has the khandwa-ginning cookie and the second has the nimar-spinning cookie and the third has no cookie](../images/aad-browser-automation-architecture/contexts.png)

*Same browser. Separate sessions.*

- **One per user or task:** Never run two customers in the same context.
- **Cheap to create:** A new context is far faster than a new browser.
- **Close when done:** Closing a context throws away its cookies and storage.
- **Same browser is fine:** Contexts share the browser process but not its sessions.

---

## 5. Designing the Tool Layer

The tool layer is the only door between the model and the browser.

- **Small and fixed:** A handful of actions such as goto and click and type and read.
- **Typed inputs:** Each tool takes clear fields such as a URL or a label.
- **Timeouts:** Every action stops after a few seconds if nothing happens.
- **Short results:** Return a brief note or a fresh observation after each action.
- **No raw scripts:** A tool that runs any code gives the model the whole browser.
- **Log everything:** Keep a record of every call and its result.

> **Golden Rule**
> 
> Give the model a small fixed set of browser tools. A tool that runs any script hands it the whole browser.

---

## 6. Build the Layers in Python

This example starts one headless browser and three contexts. Two contexts log in to a cotton portal as different buyers and one stays logged out. A small tool class offers four actions and refuses all other requests.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0"` and `playwright install chromium`.

```python
import asyncio

from playwright.async_api import async_playwright

PORTAL = "https://cotton-portal.example"


async def serve(route):
    url, cookie = route.request.url, route.request.headers.get("cookie", "")
    if "/login?buyer=" in url:
        buyer = url.split("buyer=")[1]
        await route.fulfill(content_type="text/html", body=f"<h1>Welcome {buyer}</h1>",
                            headers={"Set-Cookie": f"session={buyer}; Path=/"})
        return
    buyer = cookie.split("session=")[1] if "session=" in cookie else None
    body = f"<h1>Orders of {buyer}</h1><p>3 open orders</p>" if buyer else "<h1>Please log in</h1>"
    await route.fulfill(content_type="text/html", body=body)


class BrowserTools:
    ALLOWED = {"goto", "click", "type", "read"}

    def __init__(self, page):
        self.page = page

    async def run(self, name, **args):
        if name not in self.ALLOWED:
            return f"refused: {name} is not one of {sorted(self.ALLOWED)}"
        if name == "goto":
            await self.page.goto(args["url"], timeout=10000)
            return f"opened {self.page.url}"
        if name == "click":
            await self.page.get_by_text(args["text"]).click(timeout=5000)
            return f"clicked {args['text']}"
        if name == "type":
            await self.page.get_by_label(args["label"]).fill(args["text"], timeout=5000)
            return f"typed into {args['label']}"
        return await self.page.inner_text("h1", timeout=5000)


async def session(browser):
    context = await browser.new_context()
    await context.route(f"{PORTAL}/**", serve)
    page = await context.new_page()
    return context, BrowserTools(page)


async def main():
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        print(f"browser   chromium {browser.version}")
        ginning, mill, fresh = await session(browser), await session(browser), await session(browser)
        for (context, tools), buyer in ((ginning, "khandwa-ginning"), (mill, "nimar-spinning"), (fresh, None)):
            if buyer:
                await tools.run("goto", url=f"{PORTAL}/login?buyer={buyer}")
            await tools.run("goto", url=f"{PORTAL}/orders")
            cookies = [c["value"] for c in await context.cookies()]
            print(f"context   cookies {str(cookies):<21} sees: {await tools.run('read')}")
        print()
        tools = ginning[1]
        print(f"model asks goto          -> {await tools.run('goto', url=f'{PORTAL}/orders')}")
        print(f"model asks run_script    -> {await tools.run('run_script', code='localStorage.clear()')}")
        print(f"contexts open in browser -> {len(browser.contexts)}")
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as browser_layers.py and run `python browser_layers.py`.

```text
browser   chromium 153.0.8010.12
context   cookies ['khandwa-ginning']   sees: Orders of khandwa-ginning
context   cookies ['nimar-spinning']    sees: Orders of nimar-spinning
context   cookies []                    sees: Please log in

model asks goto          -> opened https://cotton-portal.example/orders
model asks run_script    -> refused: run_script is not one of ['click', 'goto', 'read', 'type']
contexts open in browser -> 3
```

### 6.3 How the Code Works

1. **serve.** Plays the portal. A login sets a session cookie and other pages read it.
2. **BrowserTools.** The tool layer. It allows four actions with timeouts and refuses the rest.
3. **session.** Creates a new context with its own route and one page.
4. **context.cookies.** Shows that each context holds only its own cookie.
5. **run_script.** A request the tool layer refuses because it is not on the list.

Look at the three context lines. Each saw only its own orders and the fresh one was asked to log in. The tool layer turned down the script request with a clear message.

### 6.4 Try These Changes Yourself

1. Run both buyers in one context and see the second login replace the first.
2. Add a select tool for drop down lists with a timeout.
3. Close the mill's context and count the contexts again.

---

## 7. Common Mistakes

These mistakes come from blurring the layers.

### 7.1 Mistakes Teams Make

- **Several users in one context.** Cookies from one login carry into the next task and the agent acts as the wrong person.
- **Letting the model run any script.** One bad or injected instruction can read or wipe anything the page can reach.
- **Tools with no timeouts.** A missing button makes the call wait for Playwright's 30 second default and the whole loop stalls.
- **A new browser for every step.** Startup cost adds seconds per action. Reuse the browser and create contexts instead.
- **Contexts left open after a task ends.** Memory grows and an old logged in session sits waiting to be reused by mistake.
- **Dozens of tools.** The model picks the wrong one more often. Four to eight clear tools are usually enough.

> **Golden Rule**
> 
> Close each context when its task ends. Old sessions left open are the easiest way to act as the wrong user.

---

## 8. Interview Questions

These questions check whether you understand the layers.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the tool layer do? | Offers a small fixed set of safe browser actions. |
| What is a browser context? | An isolated session with its own cookies and storage. |
| What does a driver such as Playwright do? | Sends commands that steer the browser. |
| Why one context per user? | So one user's login never leaks into another's work. |
| Why not give the model a script tool? | It would control the whole browser. |
| Why are contexts better than new browsers? | They are much faster to create and still isolated. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The model talks only to the tool layer.
- A driver steers the browser through its control channel.
- Contexts keep each user's session apart.
- Tools are few and typed and have timeouts.
- Close contexts when tasks end.

### 9.2 What Comes Next

The first thing any agent does is open a page. The next lesson **Navigating Web Pages** covers moving between pages safely.

