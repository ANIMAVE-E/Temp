# Browser Sandboxing

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-browser-sandboxing

A browser agent opens pages written by strangers. It may click links it does not fully understand. Whatever the agent's browser can reach a bad page can try to reach too. That includes saved logins and files on the computer and machines on the office network. **Browser sandboxing** limits how far a mistake or an attack can spread. The browser runs in a separate container with a fresh profile. It may reach only the sites the task needs. Downloads and local files and device permissions are switched off. The whole setup is thrown away when the task ends.

![A separate container holds a fresh browser profile. It reaches only allowed sites and has no downloads or local files and no device permissions. It is thrown away after the task](../images/aad-browser-sandboxing/overview.png)

*Each fence closes one way out.*

This lesson covers what to fence off and how to control the network at two layers. It also covers running the browser in a throwaway machine. A Python example then shows a context that blocks office addresses and local files and downloads and location access.

---

## 1. Understanding Sandboxing

These words describe how a browser agent is fenced in.

- **Sandbox:** A closed space where a program can run without touching the rest of the computer.
- **Fresh profile:** A browser context with no saved cookies or logins.
- **Network allowlist:** The only sites the browser may reach.
- **Private address:** An address inside an office or home network such as 192.168.1.20.
- **Metadata address:** 169.254.169.254 where cloud servers keep their own secrets.
- **Permissions:** Access to location and camera and microphone and notifications.
- **Throwaway environment:** A container or machine deleted after each task.

> 💡 **Think of It Like This**
> 
> Think of a day worker at a grain store in Moga. He gets a visitor badge that opens one shed only. He has no keys to the office and cannot carry anything out of the gate. His phone stays at the gate.
> 
> At the end of the day he returns the badge. Tomorrow's worker gets a new one.
> 
> **The one shed is the allowlist and the locked office is the blocked private network. Nothing leaving the gate means no downloads. The returned badge is the throwaway environment.**

---

## 2. A Real Story: The Price List That Was a Program

Moga in Punjab is a busy farming district. Dealers there sell and service tractors and harvesters for farmers across the region.

### 2.1 The Setup

A farm machinery dealer in Moga used a browser agent to file warranty claims on manufacturer portals. Owner Sukhwinder Singh Bhullar wanted claims filed every evening. Developer Navdeep Kaur Sekhon ran the agent in the owner's own browser on the office computer. That browser was already logged in everywhere.

### 2.2 What Went Wrong

One evening the agent followed a link in a message that promised an updated price list. The file it downloaded was a program. It landed in the shared downloads folder that synced to every office computer.

The next morning a staff member opened it. It locked the accounts computer for two days. The same browser also held the owner's banking login the whole time.

![The agent ran in the owner's own browser. It followed a price list link and the file saved to the shared downloads folder. The accounts PC was locked for two days](../images/aad-browser-sandboxing/own-profile.png)

*The agent had every door the owner had.*

### 2.3 Building a Sandbox

Navdeep moved the agent into its own fenced space.

> 💡 **Step by Step**
> 
> - The agent ran in a container with a fresh browser profile for each task.
> - It could reach only the dealer portal and the manufacturer's site.
> - Office network addresses and the cloud metadata address were blocked.
> - Downloads were turned off and local file addresses were refused.
> - Location and camera and other permissions were denied.
> - The container was deleted after each task.

---

## 3. What to Fence Off

Each fence closes one kind of risk.

| Risk | Fence | In the Example |
|---|---|---|
| Personal logins | A fresh context with no saved state | No cookies at the start |
| Office network | Block private addresses | 192.168.1.20 blocked |
| Cloud secrets | Block the metadata address | Cloud metadata blocked |
| Local files | Refuse file addresses | file:///etc/hosts refused |
| Harmful downloads | Turn downloads off | invoice.exe not saved |
| Device access | Deny permissions | Location denied |
| Leftovers | Close the context or container | Nothing left behind |

---

## 4. Two Layers of Network Control

Some addresses come from the model. Others come from the page itself.

![Addresses the model asks for go through a tool layer check. Requests the page makes by itself go through a route guard check. Both ask whether the site is on the allowlist. If yes load it and if not block and log it](../images/aad-browser-sandboxing/two-layers.png)

*The model's requests and the page's requests both need a fence.*

- **Tool layer:** Check every address the model asks to open before the browser sees it.
- **Route guard:** Check every request the page makes on its own such as images and scripts and data calls.
- **Allowlist not deny list:** Name what is allowed and block all the rest.
- **Log blocks:** A blocked request is a sign that a page is up to something.

A route guard inside Playwright is useful but it is not the last line. Requests handled by a service worker skip it unless service workers are blocked. When a response redirects the handler sees only the first address in the chain. So also fence the network outside the browser. Send the container through a proxy or firewall that allows only the listed sites and drops private and metadata addresses. Then even a request the guard never saw cannot get out.

> **Golden Rule**
> 
> Allow only the sites a task needs. A deny list always misses the next bad address.

---

## 5. Machines and Containers

Settings inside the browser are one fence. The machine around it is another.

- **Container or virtual machine:** Keep the browser off the office computer.
- **Keep Chromium's own sandbox:** Many container guides add the no sandbox flag to make Chromium start as root. Run the browser as a normal user instead so its built in sandbox stays on.
- **No shared folders:** Do not mount home folders or synced drives.
- **Separate network:** Put the container on a network that cannot see office machines.
- **Limits:** Cap memory and time so a bad page cannot hang the agent.
- **No secrets inside:** Pass only the one login the task needs.
- **Delete after use:** Start the next task from a clean copy.

---

## 6. Fence a Browser in Python

This example opens a dealer portal page that tries several risky things on its own. It asks for location and loads an image from the office network. It calls the cloud metadata address and offers a program to download. The context blocks each one. The tool layer then refuses three addresses that a model might request.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0"` and `playwright install chromium`.

```python
import asyncio
from urllib.parse import urlparse

from playwright.async_api import Error, async_playwright

ALLOWED_HOSTS = {"dealer-portal.example"}
BLOCKED = []
PORTAL = """
<h1>Tractor parts claims</h1>
<a id="dl" href="/files/invoice.exe" download>Download invoice</a>
<img src="http://192.168.1.20/accounts/export.csv">
<script>
fetch('http://169.254.169.254/latest/meta-data/').catch(() => {});
navigator.geolocation.getCurrentPosition(
  () => document.title = 'location shared',
  () => document.title = 'location denied');
</script>
"""


async def guard(route):
    host = urlparse(route.request.url).hostname
    if host in ALLOWED_HOSTS:
        await route.fulfill(content_type="text/html", body=PORTAL)
    else:
        BLOCKED.append(host)
        await route.abort("blockedbyclient")


def allowed_address(url):
    parts = urlparse(url)
    return parts.scheme == "https" and parts.hostname in ALLOWED_HOSTS


async def goto(page, url):
    if not allowed_address(url):
        return f"refused {url} before the browser saw it"
    try:
        await page.goto(url, timeout=5000)
        return f"opened {url}"
    except Error as error:
        return f"browser blocked {url} ({str(error).split()[1]})"


async def main():
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        context = await browser.new_context(accept_downloads=False, permissions=[], service_workers="block")
        await context.route("**/*", guard)
        page = await context.new_page()
        print(f"fresh context cookies {await context.cookies()}")
        print(await goto(page, "https://dealer-portal.example/claims"))
        await page.wait_for_timeout(500)
        print(f"page title after the location request: {await page.title()!r}")
        async with page.expect_download(timeout=5000) as download_info:
            await page.click("#dl")
        download = await download_info.value
        saved = await download.failure() is None
        print(f"download of {download.suggested_filename}: {'saved' if saved else 'not saved because downloads are off'}")
        for url in ("http://192.168.1.20/accounts/", "file:///etc/hosts", "https://evil.example/upload"):
            print(await goto(page, url))
        print(f"requests from the page that the guard blocked: {sorted(set(BLOCKED))}")
        await context.close()
        print(f"context closed so nothing is left behind: {len(browser.contexts) == 0}")
        await browser.close()


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as sandboxed_browser.py and run `python sandboxed_browser.py`.

```text
fresh context cookies []
opened https://dealer-portal.example/claims
page title after the location request: 'location denied'
download of invoice.exe: not saved because downloads are off
refused http://192.168.1.20/accounts/ before the browser saw it
refused file:///etc/hosts before the browser saw it
refused https://evil.example/upload before the browser saw it
requests from the page that the guard blocked: ['169.254.169.254', '192.168.1.20']
context closed so nothing is left behind: True
```

### 6.3 How the Code Works

1. **new_context with accept_downloads False and no permissions.** A fresh profile that saves no files and shares no location. Blocking service workers makes sure every request passes through the route guard.
2. **guard.** The route guard. It aborts every request to a host that is not allowed and logs it.
3. **allowed_address.** The tool layer check. Only https addresses on allowed hosts get through.
4. **expect_download.** Catches the download and shows that nothing was saved.
5. **context.close.** Throws the whole session away at the end.

Look at the last lines. The page itself tried to reach the office server and the metadata address and the guard blocked both. The model's own requests for a private address and a local file and an outside site never reached the browser.

### 6.4 Try These Changes Yourself

1. Grant the geolocation permission and see the title change.
2. Add the manufacturer's site to ALLOWED_HOSTS and open it.
3. Turn downloads on and save the file into a quarantine folder instead.

---

## 7. Common Mistakes

These mistakes give a browser agent far more reach than its task needs.

### 7.1 Mistakes Teams Make

- Running the agent in a personal browser profile.
- Leaving downloads switched on.
- Using deny lists instead of allowlists.
- Forgetting the requests a page makes by itself.
- Letting the browser reach the office network.
- Reusing one environment for every task.

> **Golden Rule**
> 
> Never run a browser agent in a profile that holds someone's own logins. Give it a fresh one for every task.

---

## 8. Interview Questions

These questions check whether you can fence in a browser agent.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why start each task with a fresh profile? | So no personal logins or cookies are exposed. |
| Why block private addresses? | So pages cannot reach machines on the office network. |
| What is the metadata address? | The cloud address where servers keep their own secrets. |
| Why two layers of network checks? | The model and the page both make requests. |
| Why prefer an allowlist? | A deny list always misses some bad address. |
| What happens to the environment after a task? | It is thrown away. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Run the browser in its own container with a fresh profile.
- Allow only the sites the task needs.
- Block private and metadata addresses.
- Turn off downloads and local files and permissions.
- Throw the environment away after each task.

### 9.2 What Comes Next

A sandbox limits damage but cannot stop a tricked agent from misusing allowed sites. The next lesson **Preventing Unauthorized Actions** covers that.

