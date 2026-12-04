# Browser Session Management

*AI Engineer › AI Agent Development › Browser and Computer-Use Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-browser-session-management

Most useful sites need a login. Logging in again at every step is slow. It also sends OTPs to people at odd hours and can lock accounts. Keeping one login for everything is worse because users get mixed up. **Browser session management** means saving each user's session once. A later run reuses it in a fresh context. Before acting the agent checks that the page belongs to the right user. It notices when a session has expired. Session files are protected as carefully as passwords.

![Log in once per client and save that session to a file. A fresh context loads the file. The agent checks the page shows that client and then does the work](../images/aad-browser-session-management/overview.png)

*One saved session per user and a check before every task.*

This lesson covers saving and reusing sessions and spotting expiry and mix ups. It also covers keeping session files safe. A Python example then manages two clients on a tax portal and catches a wrong session and an expired one.

---

## 1. Understanding Sessions

These words describe how a browser stays logged in.

- **Session:** The period during which a site remembers that a user has logged in.
- **Cookie:** A small value the site stores in the browser to recognise the session.
- **Storage state:** A saved copy of a context's cookies and local storage.
- **Session expiry:** The point when the site forgets the login and asks again.
- **Two step login:** A login that also needs a code such as an OTP from a phone.
- **Session file:** A file holding storage state that works like a password.

> 💡 **Think of It Like This**
> 
> Think of the locker room at a bank in Tonk. Each customer has a key in a labelled envelope. The clerk checks the locker number on the door before opening it.
> 
> When a key stops working because the lock was changed the clerk calls the customer. The envelopes stay in a safe and never on the counter.
> 
> **Each envelope is a session file and checking the locker number is checking the user on the page. A changed lock is an expired session.**

---

## 2. A Real Story: The Return Sent to the Wrong Client

Tonk in Rajasthan has many small traders and leather workshops. Most of them rely on local chartered accountants for their tax filings.

### 2.1 The Setup

A chartered accountant's office in Tonk handled returns for 60 small businesses through a tax portal. CA Naresh Bairwa wanted each client's filed returns downloaded every week. Developer Afreen Naqvi built a browser agent for the job. At first it logged in fresh for every client on every run.

### 2.2 What Went Wrong

Each login sent an OTP to the client's phone late at night. Clients complained and the portal locked two accounts for too many logins. Afreen then saved one session file and reused it for every client.

The next run downloaded Meena Traders' returns into Rafiq Leather's folder. That file was emailed to Rafiq. Later a session expired partway through a run. The agent saved the login page as the return for 12 clients.

![One session file was used for every client. Meena's login was used for Rafiq's task and Meena's returns were saved for Rafiq. They were sent to the wrong client](../images/aad-browser-session-management/shared-file.png)

*A session belongs to one user. Reusing it for another is a data leak.*

### 2.3 One Session per Client

Afreen rebuilt the agent's handling of logins.

> 💡 **Step by Step**
> 
> - Each client got its own saved session file.
> - Login happened once and the session was reused until it expired.
> - After each page load the agent checked that the page named the right client.
> - A login page meant expiry so the agent logged in again or asked the client for an OTP.
> - Session files were readable only by the agent's own account.
> - Each client's work ran in its own fresh context.

---

## 3. Saving and Reusing a Session

Playwright saves a context's login into a file and loads it back into a new context.

| Step | In Playwright | Note |
|---|---|---|
| Log in | Normal page actions | A person may need to enter an OTP |
| Save | context.storage_state with a path | The whole login kept in one file |
| Reuse | browser.new_context with storage_state | A fresh context that is already logged in |
| Check | Read the page for the user's name | Refuse when it does not match |
| Renew | Log in again after expiry | Stop after a few tries and ask a person |

Storage state holds cookies and local storage. It does not hold session storage. A site that keeps its login token in session storage will look logged out in the new context even with a valid file. For such sites the agent must log in again or copy that value in with a small script. Another option is `launch_persistent_context` with a user data folder. It keeps a full browser profile on disk between runs. That folder is just as sensitive as a session file and should still be one folder per user.

---

## 4. Spotting Expiry and Mix Ups

A saved session can fail in two ways. It can expire or it can belong to a different user.

![Open the page with a saved session. If a login page is shown log in again or ask for the OTP. If not check the client. The wrong client means refuse and the right client means work](../images/aad-browser-session-management/check.png)

*Two quick checks before any work.*

- **Login page means expiry:** Never treat a login page as data.
- **Check the user:** Look for the client's name or ID on the page.
- **Refuse on mismatch:** Stop the task instead of carrying on.
- **OTPs need people:** The agent should ask and wait and never guess.

> **Golden Rule**
> 
> Check that the page shows the right user before every task. A saved session can belong to a different client.

---

## 5. Protecting Session Files

Anyone who copies a session file can act as that user until it expires.

- **Treat them as passwords:** Never put them in code repositories or logs.
- **Owner only access:** Set file permissions so only the agent's account can read them.
- **One per user:** Never share a file between users.
- **Delete when done:** Remove the file when a client leaves or a task ends.
- **Short lives:** Prefer sites and settings where sessions expire in hours and not months.

---

## 6. Manage Sessions in Python

This example plays a tax portal that sets a session cookie on login. The agent logs in once for each of two clients and saves each session to its own file. It then runs twice without logging in again. Last it catches a file loaded for the wrong client and a session the portal has ended.

### 6.1 The Full Code

The code needs Python 3.10 or newer with `pip install "playwright==1.63.0"` and `playwright install chromium`.

```python
import asyncio
import os
import shutil
import tempfile
from urllib.parse import parse_qs, urlparse

from playwright.async_api import async_playwright

SITE = "https://tax-portal.example"
SESSIONS = {}
LOGINS = []


async def serve(route):
    url = urlparse(route.request.url)
    if url.path == "/login":
        client = parse_qs(url.query)["client"][0]
        token = f"tok-{client}-{len(LOGINS) + 1}"
        SESSIONS[token] = client
        LOGINS.append(client)
        await route.fulfill(content_type="text/html", body=f"<h1>Logged in as {client}</h1>",
                            headers={"Set-Cookie": f"session={token}; Path=/; Secure; HttpOnly"})
        return
    cookie = route.request.headers.get("cookie", "")
    client = SESSIONS.get(cookie.replace("session=", ""))
    body = (f"<h1>Returns of {client}</h1><p>3 returns filed this year</p>" if client
            else "<h1>Session expired. Please log in</h1>")
    await route.fulfill(content_type="text/html", body=body)


async def login_and_save(browser, client, path):
    context = await browser.new_context()
    await context.route(f"{SITE}/**", serve)
    page = await context.new_page()
    await page.goto(f"{SITE}/login?client={client}")
    await context.storage_state(path=path)
    os.chmod(path, 0o600)
    await context.close()


async def open_returns(browser, client, path):
    context = await browser.new_context(storage_state=path)
    await context.route(f"{SITE}/**", serve)
    page = await context.new_page()
    await page.goto(f"{SITE}/returns")
    heading = await page.inner_text("h1")
    await context.close()
    if "Please log in" in heading:
        return "expired so log in again"
    if client not in heading:
        return f"refused: page shows {heading!r} but the task is for {client}"
    return heading


async def main():
    folder = tempfile.mkdtemp()
    state = {c: os.path.join(folder, f"{c}.json") for c in ("meena-traders", "rafiq-leather")}
    async with async_playwright() as p:
        browser = await p.chromium.launch()
        for client, path in state.items():
            await login_and_save(browser, client, path)
        print(f"logins so far {len(LOGINS)}  saved files {sorted(os.listdir(folder))}")
        for run in (1, 2):
            for client, path in state.items():
                print(f"run {run}  {client:<14} -> {await open_returns(browser, client, path)}")
        print(f"logins after two runs {len(LOGINS)}")
        print()
        wrong = await open_returns(browser, "rafiq-leather", state["meena-traders"])
        print(f"rafiq task with meena's file -> {wrong}")
        SESSIONS.clear()
        result = await open_returns(browser, "meena-traders", state["meena-traders"])
        print(f"after the portal ends sessions -> {result}")
        await login_and_save(browser, "meena-traders", state["meena-traders"])
        print(f"after a fresh login         -> {await open_returns(browser, 'meena-traders', state['meena-traders'])}")
        print(f"file permissions {oct(os.stat(state['meena-traders']).st_mode)[-3:]}  logins in total {len(LOGINS)}")
        await browser.close()
    shutil.rmtree(folder)
    print(f"session files deleted {not os.path.exists(folder)}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as tax_sessions.py and run `python tax_sessions.py`.

```text
logins so far 2  saved files ['meena-traders.json', 'rafiq-leather.json']
run 1  meena-traders  -> Returns of meena-traders
run 1  rafiq-leather  -> Returns of rafiq-leather
run 2  meena-traders  -> Returns of meena-traders
run 2  rafiq-leather  -> Returns of rafiq-leather
logins after two runs 2

rafiq task with meena's file -> refused: page shows 'Returns of meena-traders' but the task is for rafiq-leather
after the portal ends sessions -> expired so log in again
after a fresh login         -> Returns of meena-traders
file permissions 600  logins in total 3
session files deleted True
```

### 6.3 How the Code Works

1. **serve.** Plays the portal. It sets a cookie on login and shows returns only for a valid session.
2. **login_and_save.** Logs in and saves storage state and then limits the file to its owner.
3. **open_returns.** Opens a fresh context from a session file and checks the page before trusting it.
4. **SESSIONS.clear.** Plays the portal ending every session.
5. **shutil.rmtree.** Deletes the session files when the run is over.

Look at the count of logins. Two runs for two clients needed only two logins. The wrong file was refused because the page named another client. After expiry one fresh login brought the session back.

### 6.4 Try These Changes Yourself

1. Remove the client check and see what Rafiq's task returns.
2. Make the portal end one client's session only and run again.
3. Stop after two failed logins and print a message asking for an OTP.

---

## 7. Common Mistakes

These mistakes leak data or lock accounts.

### 7.1 Mistakes Teams Make

- Logging in again on every run.
- Using one session file for all users.
- Never checking whose page is open.
- Saving a login page as if it were data.
- Keeping session files in the code repository.
- Leaving session files behind after a client leaves.

> **Golden Rule**
> 
> Store session files like passwords. Anyone who copies one can act as that user.

---

## 8. Interview Questions

These questions check whether you can manage sessions safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is storage state? | A saved copy of a context's cookies and local storage. |
| Why not log in on every step? | It is slow and sends OTPs and can lock accounts. |
| Why one session file per user? | So one user's login never reaches another's task. |
| How do you spot an expired session? | The site shows its login page. |
| What should happen on a client mismatch? | The agent refuses the task. |
| How should session files be stored? | Like passwords with owner only access. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Log in once and save the session per user.
- Reuse sessions in fresh contexts.
- Check the user on the page before each task.
- Treat a login page as expiry and never as data.
- Protect and delete session files.

### 9.2 What Comes Next

So far the agent has read page structure. The next lesson **Screenshots and Visual Understanding** looks at reading pages as images.

