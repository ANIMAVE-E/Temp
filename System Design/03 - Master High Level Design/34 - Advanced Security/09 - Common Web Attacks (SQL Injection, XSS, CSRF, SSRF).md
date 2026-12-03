# Common Web Attacks (SQL Injection, XSS, CSRF, SSRF)

*Master High Level Design › Advanced Security*

Source: https://algorithmxlr8.io/hld/common-web-attacks

A coaching institute in Rohtak runs a website where students check test results and update their profiles. A security researcher sent the team a polite email listing four problems. The team had built the site quickly and never thought like an attacker.

The first problem was the result search. Typing a roll number followed by a short piece of SQL returned the marks of all 25,000 students. The second was the profile page. A student could put a script in the display name and it ran in the browser of every teacher who opened that profile. The third was the email change form. A page on any other site could submit it for a logged in student and quietly change their email. The fourth was the photo upload by link. Giving it a special internal address made the server return its own cloud access keys.

None of these needed clever skills. Ready made tools and public tutorials exist for all four. The team fixed them in two weeks using a few standard defences. Queries now use parameters. Output is escaped by the framework. Cookies carry the SameSite flag and forms carry tokens. The server refuses to fetch internal addresses.

![Four common web attacks where SQL injection turns input into part of a query and XSS turns input into script in a page and CSRF lets another site send a request as the user and SSRF makes the server fetch an internal address](../images/common-web-attacks/overview.png)

*Four attacks that all start with trusting the wrong thing*

This topic explains four of the most **common web attacks**. You will learn how SQL injection and cross site scripting and cross site request forgery and server side request forgery work. For each one you will learn the main defence and the extra layers that back it up. Finally you will see how to build these defences into everyday development.

---

## 1. One Root Cause

All four attacks come from the same mistake. The system treats data from an untrusted source as if it were trusted. In two of them user input becomes code. In the other two the system acts on a request without checking who really wants it.

> 💡 **Think of a Bank Counter**
> 
> A bank clerk reads a deposit slip. A tricky customer writes on the amount line please also transfer all money from account 4412 to mine. A careful clerk treats the slip as data and only reads the number. A careless clerk follows the written instruction.
> 
> Another trick is a forged letter that looks like it came from a known customer. The clerk must check the signature and not just the letterhead.
> 
> **Injection is the instruction hidden in the slip. Forgery is the letter that only looks genuine. Good systems treat input as data and check who really sent each request.**

These attacks appear in the OWASP Top 10 list of web risks year after year. Injection and broken access control and SSRF each have their own entry. The defences below are well known and cheap. The hard part is applying them everywhere.

---

## 2. SQL Injection

SQL injection happens when user input is joined into a SQL query as text. The database cannot tell where the developer's query ends and the attacker's input begins.

### 2.1 How It Works

The Rohtak search built its query by pasting the roll number into a string. A normal search looked for one roll number. An attacker typed a roll number followed by a quote and the words OR 1 equals 1. The quote closed the text and the rest became part of the condition. Since 1 always equals 1 the query matched every student.

| Attack Type | What It Does |
|---|---|
| Tautology | Adds a condition that is always true to return all rows |
| UNION based | Joins a second query to read other tables |
| Blind | Asks yes or no questions through timing or page changes |
| Stacked queries | Adds a new statement such as DROP TABLE where allowed |

### 2.2 The Main Defence

Use **parameterised queries** which are also called prepared statements. The query is sent with placeholders and the values travel separately. The database always treats those values as data and never as SQL. Every mainstream driver and ORM supports placeholders.

### 2.3 Extra Layers

- **Use an ORM or query builder** that parameterises every value.
- **Allow lists for names:** column and table names cannot be parameters so pick them from a fixed list.
- **Least privilege:** the app login cannot drop tables or read unrelated schemas.
- **Validate input:** a roll number should be digits only.
- **Hide errors:** do not show database error messages to users.

NoSQL databases have their own version. Passing a JSON object where a string was expected can turn a MongoDB query into a match for everything. Validate types as well as values. The **Request Validation and Transformation** topic covers input checks.

---

## 3. Cross Site Scripting

Cross site scripting or XSS happens when a page includes user content in a way that the browser runs it as code. The script runs with the same rights as the real site so it can read the page and act as the user.

### 3.1 Three Kinds

| Kind | Where the Script Comes From | Example |
|---|---|---|
| Stored | Saved in the database and shown to others | Script in a display name |
| Reflected | Taken from the URL and echoed back | Search page that prints the query |
| DOM based | Front end code inserts input into the page | Code that sets innerHTML from the URL |

Stored XSS is the most harmful because every viewer is affected. In Rohtak the script in a student's name ran for every teacher and could have sent their session details to the attacker.

### 3.2 The Main Defence

**Escape output for the place it goes.** Text in HTML must have characters such as the less than sign turned into safe codes. Text inside an attribute or a URL or JavaScript needs its own rules. Modern frameworks such as React and Angular and Django templates escape output automatically. Danger appears when developers bypass that with features such as dangerouslySetInnerHTML or innerHTML.

### 3.3 Extra Layers

- **Sanitise rich text:** if users may post formatted text pass it through a library such as DOMPurify.
- **Content Security Policy:** a header that tells the browser which scripts may run and blocks inline scripts.
- **HttpOnly cookies:** scripts cannot read session cookies.
- **Trusted Types:** a browser feature that blocks unsafe DOM writes.

A strict Content Security Policy is a strong backup. Even if escaping is missed in one place the injected script will not run. The **HTTP Headers and Security Headers** topic explains CSP and related headers.

---

## 4. Cross Site Request Forgery

CSRF tricks a logged in user's browser into sending a request the user never meant to send. Browsers attach cookies to requests automatically so the site sees a valid session.

### 4.1 How the Forgery Happens

The attacker builds a page with a hidden form that posts to the target site. When a logged in student visits that page the form submits itself. The browser adds the student's session cookie and the site changes the email. The attacker cannot read the reply but does not need to.

![An evil page gives the victim browser a hidden form that posts a new email then the browser sends a POST to change the email with the session cookie and with SameSite cookies and a CSRF token the results site refuses the request with 403 Forbidden](../images/common-web-attacks/csrf.png)

*Modern defences stop a forged request from another site*

### 4.2 The Main Defences

| Defence | How It Works |
|---|---|
| SameSite cookies | Lax or Strict stops browsers sending the cookie on cross site posts |
| CSRF tokens | A random value in each form that other sites cannot know |
| Check Origin header | Reject state changing requests from other origins |
| Re-authentication | Ask for the password before changing email or payout details |

Modern browsers treat cookies as SameSite Lax by default which blocks the classic attack for POST requests. Still set the flag explicitly and add tokens for important forms because older browsers and some setups behave differently. Never change data with GET requests since links and images can trigger them.

APIs that use a token in the Authorization header are not exposed to CSRF in the same way because browsers do not attach that header automatically. The **CORS** topic explains how browsers limit cross site reads.

---

## 5. Server Side Request Forgery

SSRF happens when an attacker makes your server send a request to a place it should not reach. Servers usually sit inside a trusted network so they can reach things the attacker cannot.

### 5.1 How the Server Is Tricked

Features that fetch a URL are the usual target. Examples include importing a photo from a link and previewing a web page and sending a webhook. In Rohtak the attacker gave the address 169.254.169.254. On cloud servers that address serves instance metadata including temporary access keys. The server fetched it and showed the keys in the error message.

![An attacker enters the URL 169.254.169.254 into the image fetch service and with no checks the cloud metadata returns keys while with an allow list and blocked private ranges the request is refused](../images/common-web-attacks/ssrf.png)

*An SSRF check stops the server from reaching internal addresses*

### 5.2 The Main Defences

- **Allow lists:** fetch only from known domains when possible.
- **Block private ranges:** refuse localhost and 10.0.0.0/8 and 172.16.0.0/12 and 192.168.0.0/16 and 169.254.0.0/16.
- **Check after DNS:** resolve the name and check the IP because a public name can point to a private address.
- **Do not follow redirects blindly:** check each hop.
- **Use IMDSv2:** on AWS it requires a token that simple SSRF cannot obtain.
- **Separate the fetcher:** run URL fetching in an isolated service with no access to internal systems.
- **Never return raw responses:** show only what is needed such as the image.

Capital One's 2019 breach involved SSRF against cloud metadata to obtain credentials. It is why AWS introduced IMDSv2. The **Principle of Least Privilege** topic explains why the role behind those keys should have been narrow.

---

## 6. Comparing the Four

The table sums up each attack and its main fix.

| Attack | Where It Runs | Victim | Main Defence |
|---|---|---|---|
| SQL injection | Database | All stored data | Parameterised queries |
| XSS | User's browser | Users who view the page | Output escaping and CSP |
| CSRF | User's browser to your server | Logged in users | SameSite cookies and tokens |
| SSRF | Your server | Internal systems and cloud keys | Allow lists and blocked ranges |

---

## 7. Building Defences Into Daily Work

One fix is easy. Keeping every endpoint safe as the code grows takes habits.

1. **Safe defaults:** choose frameworks that escape output and parameterise queries.
2. **Code review checklists:** look for raw SQL and innerHTML and URL fetching.
3. **Static analysis:** tools such as Semgrep and CodeQL flag risky patterns in CI.
4. **Dependency scanning:** old libraries often carry known holes.
5. **Dynamic scanning:** OWASP ZAP or Burp Suite test the running site.
6. **Bug bounty or disclosure policy:** give researchers a way to report problems.
7. **Web application firewall:** a helpful extra layer but never a replacement for fixes.

The **DDoS Protection and WAF** topic explains the strengths and limits of a WAF. The **Threat Modeling** topic shows how to find such risks during design.

---

## 8. A Worked Example

Here is the Rohtak site before and after.

> 💡 **Dry Run**
> 
> - **Exposure:** 25,000 student records readable through one search box.
> - **Fix one:** 34 raw SQL queries rewritten with parameters in 3 days.
> - **Fix two:** 2 places used innerHTML. Both now use text and a CSP header blocks inline scripts.
> - **Fix three:** cookies set to SameSite Lax and HttpOnly and Secure. Email and phone changes now need the password.
> - **Fix four:** image import allows only https and blocks private ranges after DNS. The server moved to IMDSv2.
> - **Keys:** the exposed cloud keys were revoked and the role was narrowed to one bucket.
> - **Testing:** Semgrep rules in CI now fail any raw SQL string or innerHTML use.
> - **Cost:** about two weeks for two developers and no new servers.
> - **Result:** a follow up test by the same researcher found none of the four issues.

| Issue | Before | After |
|---|---|---|
| SQL injection in search | All records exposed | Parameterised and blocked |
| Stored XSS in names | Ran for every teacher | Escaped and blocked by CSP |
| CSRF on email change | Any site could change it | SameSite and password check |
| SSRF in image import | Cloud keys exposed | Private addresses refused |

---

## 9. Real World Examples

These attacks have caused well known incidents.

| Incident | Attack |
|---|---|
| TalkTalk in 2015 | SQL injection exposed data of about 1.5 lakh customers |
| MySpace Samy worm in 2005 | Stored XSS spread to over 10 lakh profiles in a day |
| Capital One in 2019 | SSRF against cloud metadata led to a large breach |
| Many router admin pages | CSRF changed DNS settings on home routers |

---

## 10. Common Mistakes

These mistakes keep the four attacks alive.

- **Building SQL with string joins:** the classic injection door.
- **Escaping input instead of output:** data used in many places needs escaping where it is shown.
- **Turning off framework escaping:** one innerHTML can undo the rest.
- **Changing data with GET:** any link or image can trigger it.
- **Relying only on a WAF:** attackers find ways around its rules.
- **Checking the URL text but not the resolved IP:** SSRF slips through.
- **Showing raw errors:** they hand attackers useful details.
- **Broad service rights:** one hole becomes full access.

---

## 11. Questions Interviewers Ask

These questions come up in security and backend rounds.

- **What is SQL injection and how do you stop it?** Input becomes part of a query. Use parameterised queries.
- **What is XSS?** User content runs as script in another user's browser.
- **What stops XSS?** Escape output by context and add a strict Content Security Policy.
- **What is CSRF?** Another site makes the user's browser send a request with their cookies.
- **What stops CSRF?** SameSite cookies and CSRF tokens and origin checks.
- **What is SSRF?** The attacker makes your server fetch internal or cloud addresses.
- **How do you prevent SSRF?** Allow lists and blocking private ranges after DNS and IMDSv2.
- **Is a WAF enough?** No. It is a backup layer and the code must still be fixed.

> **Golden Rule**
> 
> Treat every input as data and never as code. Check who really sent each request and never let your server fetch an address you did not choose.

---

## 12. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Root cause | Trusting untrusted input or requests |
| SQL injection | Input becomes query text |
| Fix | Parameterised queries |
| XSS | Input becomes page script |
| Fix | Output escaping and CSP |
| CSRF | Forged request with real cookies |
| Fix | SameSite and tokens and origin checks |
| SSRF | Server fetches internal addresses |
| Fix | Allow lists and blocked private ranges |
| Cloud | IMDSv2 and narrow roles |
| Process | Safe defaults and scans in CI |
| WAF | Backup and never the only fix |
