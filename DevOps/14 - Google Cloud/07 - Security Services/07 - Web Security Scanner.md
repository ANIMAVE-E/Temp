# Web Security Scanner

*Google Cloud › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-web-security-scanner

Dhruv was the DevOps engineer at an edtech startup in Pune that ran a student portal for about 2 lakh learners on Google Kubernetes Engine. In October the company signed its biggest customer yet, a chain of 140 schools, on a contract worth ₹36 lakh a year. Two weeks later the school chain's security auditor sent a report with three red lines: a cross site scripting hole on the search page, a jQuery version from 2016 with known vulnerabilities, and an old login page on a forgotten subdomain that sent passwords over plain HTTP.

The contract gave them 10 days to fix everything. The fixes were not hard. What worried Dhruv was the question the auditor asked at the end of the call: "How will you know if this happens again next month?" The company paid an outside firm ₹2.8 lakh for a penetration test once a year, while the developers shipped about 30 releases a month. Something had to check the app far more often than once a year. Dhruv found that Google Cloud already had a tool for exactly this, sitting unused in the project.

![Map of this topic. A black header node, Web Security Scanner, points to six parts. What it is, a crawler that attacks you. Where it fits, inside Security Command Center. How a scan works, crawl, test and report. Running a scan, with the API, a config and a schedule. Reading findings such as XSS and outdated libraries. And interview questions, what they really ask.](../images/gcp-web-security-scanner/1796026907946-70693587.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Web Security Scanner Actually Is

> 💡 **In one line**
> 
> Web Security Scanner is a Google Cloud service, part of Security Command Center, that crawls your public web application like a real browser and tests it for common vulnerabilities such as cross site scripting, mixed content, outdated JavaScript libraries and clear text passwords.

You give it a starting URL. It opens the page in a real browser engine, follows links, fills in forms, clicks buttons and then tries safe test payloads against every input it found. When a payload actually works, for example a test script really runs in the page, it reports a **finding**.

This is **dynamic application security testing** (DAST): it tests the running app from the outside, as an attacker would, without reading your source code. It complements code scanning tools rather than replacing them.

---

## 2. Where It Fits in Security Command Center

Web Security Scanner lives inside **Security Command Center** (SCC), Google Cloud's central security dashboard. Its findings show up in SCC next to findings from other detectors. There are two ways to use it.

|  | Custom scans | Managed scans |
|---|---|---|
| Who sets it up | You, per app, in the console or API | Google, automatically across your organization |
| SCC tier | Available in the Standard tier and above | Premium and Enterprise tiers |
| Can it log in | Yes, with a test account you provide | No, it scans only what is publicly reachable |
| Schedule | On demand or daily, weekly, every 2 or 4 weeks | Runs on Google's schedule, typically weekly |
| Best for | Deep testing of one app, including logged in pages | A baseline check of every public endpoint |

Custom scans work on apps you run in the same project on App Engine, Google Kubernetes Engine or Compute Engine, as long as they have a public URL or public IP. The scanner runs from Google's infrastructure on the internet, so an app reachable only inside your VPC or behind a firewall that blocks it cannot be scanned.

---

## 3. How a Scan Works

Each scan run goes through the same stages, which explains why scans take hours and can change data.

![Stages of one scan, in two rows. Top row from left to right: the starting URL staging.learnhub.in, then log in with a test account, then crawl links, forms and scripts, highlighted in yellow. The crawl leads to the bottom row: test inputs with harmless attack payloads, highlighted in yellow, then confirm in a browser whether the payload ran, and finally the black outcome node, findings in the console and Security Command Center.](../images/gcp-web-security-scanner/1796026908696-643620920.png)

*The scanner first learns the app, then attacks every input it found, then confirms before it reports.*

- **Crawl:** a headless browser loads the starting URLs and follows every link and form that stays inside those URLs. It runs JavaScript, so single page apps built with React or Angular are explored too.
- **Test:** for each input it found, the scanner sends test payloads. For cross site scripting it injects a harmless script and watches whether the browser runs it.
- **Confirm:** a finding is reported only when the test shows real behaviour, such as the script actually executing.

> **Note**
> 
> The scanner really submits forms. If a page has a "Delete my account" button or a form that sends emails, a scan will press it. Scan a staging copy with a test account, and exclude dangerous URLs, as section 6 explains.

---

## 4. Setting Up a Custom Scan

Dhruv started by enabling the API in the staging project and giving the team the right role. `roles/websecurityscanner.editor` can create and run scans; `roles/websecurityscanner.viewer` can only read results.

```bash
gcloud services enable websecurityscanner.googleapis.com \
  --project=learnhub-staging

gcloud projects add-iam-policy-binding learnhub-staging \
  --member="group:platform-team@learnhub.in" \
  --role="roles/websecurityscanner.editor"
```

*Grant the role to a group, not to individual people, so access follows team membership.*

Most people create the first scan in the console under **Security, Web Security Scanner**. Dhruv wanted it in code, so the team used the REST API. A scan config is a small JSON document.

```json
{
  "displayName": "portal-staging-weekly",
  "startingUrls": ["https://staging.learnhub.in/"],
  "maxQps": 10,
  "userAgent": "CHROME_LINUX",
  "riskLevel": "LOW",
  "blacklistPatterns": [
    "https://staging.learnhub.in/admin/*",
    "https://staging.learnhub.in/account/delete*",
    "https://staging.learnhub.in/logout"
  ],
  "authentication": {
    "customAccount": {
      "loginUrl": "https://staging.learnhub.in/login",
      "username": "wss-tester@learnhub.in",
      "password": "REPLACE_WITH_TEST_PASSWORD"
    }
  },
  "schedule": {
    "scheduleTime": "2026-12-06T20:30:00Z",
    "intervalDurationDays": 7
  },
  "exportToSecurityCommandCenter": "ENABLED"
}
```

*scan-config.json. The v1 API still names the excluded URL list blacklistPatterns; the console calls it Excluded URLs.*

- **startingUrls:** where crawling begins. Only URLs under these are crawled and tested.
- **maxQps:** the maximum requests per second. The API accepts 5 to 20 and uses 15 if you leave it out.
- **riskLevel:** `LOW` uses fewer, gentler requests than `NORMAL`, at the cost of some coverage.
- **customAccount:** a login form the scanner fills in so it can test pages behind login. Use a dedicated test account.
- **schedule:** first run time in UTC and the repeat interval in days. 20:30 UTC is 2 AM IST.

```bash
PROJECT=learnhub-staging
TOKEN=$(gcloud auth print-access-token)
API=https://websecurityscanner.googleapis.com/v1

curl -s -X POST \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" \
  -d @scan-config.json \
  "${API}/projects/${PROJECT}/scanConfigs"
```

*Creates the scan config. The response includes its full name with a numeric ID.*

```bash
CONFIG=projects/learnhub-staging/scanConfigs/5531227463157760

curl -s -X POST \
  -H "Authorization: Bearer ${TOKEN}" \
  "${API}/${CONFIG}:start"
```

*Starts a run now instead of waiting for the schedule.*

The start call returns a scan run. The response looks like this; the IDs and time will differ.

```plaintext
{
  "name": "projects/learnhub-staging/scanConfigs/5531227463157760/scanRuns/6243508826112000",
  "executionState": "QUEUED",
  "startTime": "2026-11-30T09:14:02.511Z",
  "progressPercent": 0
}
```

---

## 5. Reading the Findings

A scan of a mid sized portal can take a few hours. When the run shows `FINISHED`, ask for a summary by finding type.

```bash
RUN=${CONFIG}/scanRuns/6243508826112000

curl -s -H "Authorization: Bearer ${TOKEN}" "${API}/${RUN}"
curl -s -H "Authorization: Bearer ${TOKEN}" "${API}/${RUN}/findingTypeStats"
```

*The first call shows the run status and counts. The second groups findings by type.*

For Dhruv's first staging scan the two responses looked like this:

```plaintext
{
  "name": "projects/learnhub-staging/scanConfigs/5531227463157760/scanRuns/6243508826112000",
  "executionState": "FINISHED",
  "resultState": "SUCCESS",
  "urlsCrawledCount": "412",
  "urlsTestedCount": "388",
  "hasVulnerabilities": true,
  "progressPercent": 100
}
{
  "findingTypeStats": [
    { "findingType": "XSS_CALLBACK", "findingCount": 2 },
    { "findingType": "OUTDATED_LIBRARY", "findingCount": 3 },
    { "findingType": "MIXED_CONTENT", "findingCount": 5 },
    { "findingType": "CLEAR_TEXT_PASSWORD", "findingCount": 1 }
  ]
}
```

Each finding also carries details: the HTTP method, the `fuzzedUrl` that triggered it, the vulnerable parameter, a severity, and for outdated libraries the library name and version. The finding types you will meet most often:

| Finding type | What it means | Typical fix |
|---|---|---|
| XSS_CALLBACK, XSS_ERROR | Input is reflected into the page and a test script ran | Encode output, avoid innerHTML, add a Content Security Policy |
| OUTDATED_LIBRARY | A JavaScript library with known vulnerabilities is loaded | Upgrade the library and rebuild the frontend |
| MIXED_CONTENT | An HTTPS page loads scripts or images over HTTP | Serve every asset over HTTPS |
| CLEAR_TEXT_PASSWORD | A password is sent without encryption | Force HTTPS on the login page and redirect HTTP |
| INVALID_HEADER, MISSPELLED_SECURITY_HEADER_NAME | Security headers are malformed or misspelled | Fix the header names and values in the web server or ingress |
| ACCESSIBLE_GIT_REPOSITORY | The .git folder is downloadable from the site | Remove it from the web root and block the path |

---

## 6. Scanning Safely: Target, Login, Exclusions and Rate

A scanner that submits every form is useful and dangerous at the same time. Dhruv followed a simple order before turning on the weekly schedule.

![Safe scan setup as a top to bottom chain. Pick the target, a staging copy and not production, highlighted in yellow. Then a test account with fake students and fake data. Then exclude risky URLs such as admin, delete and logout. Then limit the load with a lower QPS and the low risk level. The final black node is scan, fix and rescan on a weekly schedule.](../images/gcp-web-security-scanner/1796026909404-419795974.png)

*Every step reduces the chance that a scan changes real data or slows real users.*

- **Target:** scan a staging environment that mirrors production. If you must scan production, use the low risk level and a read only test account.
- **Test account:** the scanner will post comments, upload files and change settings with this account. Give it fake data only, never an admin role.
- **Exclusions:** exclude logout (or the scanner logs itself out and misses everything behind login), delete actions, payment pages and anything that sends real emails or SMS.
- **Load:** even at 10 requests per second a scan sends tens of thousands of requests. Check that Cloud Armor or rate limits will not block it halfway.

> 💡 **Why logout matters so much**
> 
> The crawler clicks every link it finds. If the logout link is not excluded, the scanner logs out early, the rest of the crawl sees only public pages, and the report looks clean when it is not. A suspiciously short scan with few URLs crawled is often this exact problem.

---

## 7. Dhruv's Audit, Fixed Properly

With the scanner in place, the 10 day deadline turned into a checklist the whole team could follow.

1. **Baseline:** the first staging scan reproduced all three auditor findings, plus 5 mixed content pages nobody had noticed.
2. **XSS:** developers stopped writing the search term into the page with `innerHTML` and escaped it instead.
3. **Library:** jQuery was upgraded to the current 3.x release and two plugins that needed the old version were replaced.
4. **Clear text login:** the forgotten subdomain was redirected to the HTTPS login and its old server switched off.
5. **Rescan:** a second run finished with `hasVulnerabilities` set to false, and the run ID went into the reply to the auditor.
6. **Keep it that way:** the weekly schedule stays on, findings export to SCC, and a new finding opens a ticket for the owning team.

The school chain renewed the contract. More importantly, Dhruv now had an answer to "How will you know next month?" A scan runs every Saturday at 2 AM, and the annual pen test now spends its ₹2.8 lakh on deeper business logic testing instead of finding old jQuery again.

---

## 8. Common Myths

**✅ Pros**

- Reality: it finds a well defined set of common web flaws; manual testing is still needed for business logic bugs.
- Reality: it really submits forms, so a careless scan can create, change or delete data.
- Reality: it scans from the internet, so private or firewalled apps are out of reach.
- Reality: a clean result only covers the pages it could crawl and log in to.

**❌ Cons**

- Myth: a clean Web Security Scanner run means the app is secure.
- Myth: a scanner only reads pages, so it is always safe to point at production.
- Myth: it can scan internal apps that run only inside the VPC.
- Myth: if no findings appear, every page was tested.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scanning production with a real user | Fake posts, changed settings or emails to real people | Scan staging with a dedicated test account |
| Not excluding logout | Scanner logs out early and misses most pages | Add the logout URL to the excluded URLs |
| Using an admin test account | Scanner can trigger destructive admin actions | Give the test account normal user rights only |
| Ignoring a run with few URLs crawled | A broken login looks like a clean report | Check urlsCrawledCount and the warnings on every run |
| Treating findings as optional | The same XSS ships again next month | Route new findings to tickets with an owner |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Web Security Scanner? | A DAST tool in Security Command Center that crawls and tests public web apps |
| Custom scans vs managed scans? | Custom: you configure, can log in; managed: automatic, Premium or Enterprise, public only |
| What vulnerabilities does it find? | XSS, mixed content, outdated libraries, clear text passwords, header problems |
| Is it safe to scan production? | It submits forms; prefer staging, test account, exclusions, lower rate |
| What does it not replace? | Code scanning, dependency scanning and manual penetration testing |

#### A weak answer and a strong one

> Web Security Scanner is a Google tool that checks if your website is secure.

> It is the DAST part of Security Command Center. It crawls a public app on App Engine, GKE or Compute Engine with a real browser, tests inputs for things like XSS, outdated libraries and mixed content, and reports confirmed findings to SCC. Because it submits forms, I run it weekly against staging with a test account and excluded logout and delete URLs. It complements code scanning and yearly pen tests rather than replacing them.

---

## 11. Try This Today

- **Deploy a tiny app:** put a one page app on App Engine standard or a free tier `e2-micro` VM in `us-central1` with a public IP. Add a search box that prints the query back to the page without escaping it, on purpose.
- **Enable the API:** run `gcloud services enable websecurityscanner.googleapis.com`.
- **Create a scan:** in the console open Security, Web Security Scanner, create a new scan with your app URL and a max QPS of 5, then run it.
- **Read and fix:** find the XSS finding, escape the output, rescan and confirm it is gone. Then delete the app and the VM.

---

## 12. Key Takeaways

- Web Security Scanner is the DAST tool inside Security Command Center for public web apps on App Engine, GKE and Compute Engine.
- It crawls like a real browser, tests inputs and reports confirmed findings such as XSS, outdated libraries and mixed content.
- Custom scans can log in with a test account; managed scans run automatically in the Premium and Enterprise tiers.
- Scans submit forms, so use staging, a test account, excluded URLs and a sensible request rate.
- A weekly schedule turns a yearly security check into a habit that catches problems early.
- Next up is **Identity-Aware Proxy (IAP)**, which puts a Google login in front of your apps and VMs so only the right people can reach them at all.
