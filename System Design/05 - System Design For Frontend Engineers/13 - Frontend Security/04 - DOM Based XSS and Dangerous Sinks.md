# DOM Based XSS and Dangerous Sinks

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/dom-based-xss-and-dangerous-sinks

In **XSS and Sanitization** the bad text came from your server. DOM based XSS needs no server at all. Your own client code takes text from the URL or a message and hands it to an API that parses or runs it.

![Common sources an attacker controls next to the dangerous sinks they flow into](../images/dom-based-xss-and-dangerous-sinks/overview.png)

*A bug exists only when a value from the left column reaches the right column.*

This lesson covers sources and sink families and their safe replacements. It ends with a Node demo that scans code for source to sink flows.

---

## 1. Understanding the Terms

Security reviews use these words all the time.

- **Source:** Any place where outside text enters your script. Examples are `location.hash` and `postMessage` data.
- **Sink:** An API that turns a string into HTML or code or a navigation.
- **Taint:** A label on a value that came from a source and has not been cleaned.
- **Flow:** The path a tainted value takes from a source into a sink.
- **Gadget:** Existing code in your app that an attacker can steer into a sink.

> 💡 **Think of It Like This**
> 
> Picture a small town FM station that runs a song request show.
> 
> Requests arrive by SMS and letters and calls. The jockey reads each one on air as a quote. Trouble starts if a request slip goes straight into the playback desk and the desk obeys whatever it says.
> 
> **The SMS and letters are sources and the playback desk is a sink.** Reading aloud is like `textContent`. A desk that follows any slip is like `innerHTML` with outside text.

---

## 2. Why the Server Never Sees It

The whole attack lives between the address bar and your script.

![Flow of a DOM based XSS attack where the hash never reaches the server](../images/dom-based-xss-and-dangerous-sinks/flow.png)

*The fragment after the hash stays in the browser so server filters cannot help.*

A link like `/halls#<img src=x onerror=alert(1)>` sends only the path to the server. Your router reads the hash and writes it into the page. No server filter ever touched that text so the fix must live in frontend code.

---

## 3. The Sources

Treat every one of these as attacker text until you prove otherwise.

| Source | How the attacker sets it |
|---|---|
| `location.hash` and `location.search` | They craft the link the victim clicks |
| `document.referrer` | They link to you from their own page |
| `window.name` | Their page sets it and then sends the tab to you |
| `postMessage` data | Any frame or window can post to you |
| `localStorage` values | An earlier bug or shared subdomain wrote them |
| API responses | Another user saved the text in a field you render |

For messages always check `event.origin` against a fixed list before you read `event.data`.

---

## 4. The Three Families of Sinks

Sinks group by what the browser does with the string.

- **HTML sinks:** `innerHTML` and `outerHTML` and `insertAdjacentHTML` and `document.write`. The browser parses the string as markup and event handlers run.
- **Code sinks:** These are `eval` and `new Function` plus `setTimeout` or `setInterval` given a string. The string becomes JavaScript.
- **URL sinks:** Watch `location.href` and `a.href` and `iframe.src` and `window.open`. A `javascript:alert(1)` URL runs on navigation.
- **jQuery:** `.html()` parses markup. Passing a string to `$()` can build elements from it too.

---

## 5. Safe Alternatives

Almost every sink has a sibling that treats data as data.

![Each dangerous sink family next to its safe replacement](../images/dom-based-xss-and-dangerous-sinks/sinks.png)

*Pick the API that never parses the string.*

Build nodes with `createElement` and `append` and fill them with `textContent`. Use `setAttribute` only for plain attributes and never for names that start with on. Read stored data with `JSON.parse`. Parse every URL and keep only the protocols you allow.

```js
const ALLOWED = ["https:", "http:"];

function safeUrl(input) {
  try {
    const url = new URL(input, location.origin);
    return ALLOWED.includes(url.protocol) ? url.href : "/";
  } catch {
    return "/";
  }
}

const q = new URLSearchParams(location.search).get("q") ?? "";
const title = document.createElement("h2");
title.textContent = "Results for " + q;
results.append(title);

const next = new URLSearchParams(location.search).get("next");
backLink.setAttribute("href", safeUrl(next));
```

> **Golden Rule**
> 
> Golden Rule: Never pass a string from a source into an API that parses HTML or code or URLs. Use the sibling API that only sets text.

---

## 6. Where These Bugs Hide

A few patterns account for most real reports.

Hash based routers read `location.hash` to pick a tab and sometimes print it in a heading. Search pages echo the query back in a no results message. Login pages redirect to a `next` value. In React the risks are `dangerouslySetInnerHTML` and refs used to write `innerHTML` directly. Third party widgets often read the URL and write markup you never reviewed.

Prototype pollution is a quieter path. A deep merge of URL or JSON data can add keys to `Object.prototype`. Some library later reads a missing option such as a template string and passes it to a sink. That library code is the gadget.

---

## 7. Finding Them Before Attackers Do

Use cheap checks first and tools after.

![Four ways to find DOM based XSS and what each one catches](../images/dom-based-xss-and-dangerous-sinks/finding.png)

*Search and lint catch most bugs while removing the APIs ends the whole problem.*

Grep for every sink name in this lesson. Add the `no-unsanitized` ESLint plugin so new sinks fail the build. In DevTools put breakpoints on sinks and watch what reaches them. DOM Invader style browser tools inject a marker into sources and report where it lands. The long term fix is to stop using string to HTML APIs at all.

---

## 8. A Real Story: The Wedding Hall Search

A small startup in Dhule in Maharashtra runs a site for booking wedding halls across Khandesh.

Frontend lead Dhanashree Pawara owned the web app. Developer Prathamesh Bagul built search and the hall pages. Yogita Ahire ran security checks for the team.

> 💡 **Step by Step**
> 
> - Yogita opened a search link holding an image tag with an onerror alert. It popped while server logs showed a normal search.
> - Prathamesh found the query going into `innerHTML` for the no results message. He built the heading with `textContent` instead.
> - The hall pages used hash tabs. Hash text was added with `insertAdjacentHTML` so Dhanashree mapped the hash to a fixed list of tab names.
> - Yogita then tried a login link with a `javascript:alert(1)` next value. The page assigned it to `location.href` and the alert ran.
> - Prathamesh parsed the value with `URL` and allowed only https on their own origin.
> - Dhanashree added the `no-unsanitized` rule to CI.

![Three DOM based XSS bugs at the Dhule hall booking site with what broke and what changed](../images/dom-based-xss-and-dangerous-sinks/story.png)

*Each fix replaced a parsing sink with an API that treats data as data.*

---

## 9. A Tiny Taint Scanner in Node

This Node.js 18 script uses no packages. It scans nine small snippets in memory. It marks variables that come from a source and reports any line where one reaches a sink. Two snippets are safe and must stay clean.

```js
const SNIPPETS = {
  "search-page": `const params = new URLSearchParams(location.search);
const q = params.get("q");
results.innerHTML = "No results for " + q;`,
  "hash-router": `const tab = decodeURIComponent(location.hash.slice(1));
panel.insertAdjacentHTML("beforeend", "<h2>" + tab + "</h2>");`,
  "referrer-banner": `document.write("You came from " + document.referrer);`,
  "widget-message": `window.addEventListener("message", (event) => {
  setTimeout(event.data.callback, 0);
});`,
  "saved-filters": `const saved = localStorage.getItem("filters");
const filters = eval("(" + saved + ")");`,
  "return-link": `const next = new URLSearchParams(location.search).get("next");
location.href = next;`,
  "jquery-greeting": `const who = window.name;
$("#greeting").html("Hi " + who);`,
  "safe-search": `const q = new URLSearchParams(location.search).get("q");
results.textContent = "No results for " + q;`,
  "safe-return-link": `const next = new URLSearchParams(location.search).get("next");
const target = safeUrl(next, ["https:"]);
const link = document.createElement("a");
link.setAttribute("href", target);
link.textContent = "Continue";
menu.append(link);`,
};

const SOURCES = /location\.(hash|search)|document\.referrer|window\.name|event\.data|localStorage\.getItem/;
const CLEANERS = /safeUrl\(|DOMPurify\.sanitize\(/;

const SINKS = [
  { name: "innerHTML", type: "HTML", re: /\.(innerHTML|outerHTML)\s*=/, fix: "textContent or createElement and append" },
  { name: "insertAdjacentHTML", type: "HTML", re: /\.insertAdjacentHTML\(/, fix: "createElement then insertAdjacentElement" },
  { name: "document.write", type: "HTML", re: /document\.write\(/, fix: "build nodes and set textContent" },
  { name: "jQuery html", type: "HTML", re: /\.html\(/, fix: "jQuery text() instead of html()" },
  { name: "eval", type: "code", re: /\beval\(/, fix: "JSON.parse for data" },
  { name: "new Function", type: "code", re: /new Function\(/, fix: "a lookup table of real functions" },
  { name: "string timer", type: "code", re: /set(Timeout|Interval)\(/, fix: "pass a function and allow list names" },
  { name: "location.href", type: "URL", re: /location(\.href)?\s*=[^=]/, fix: "parse with URL and allow https only" },
  { name: "window.open", type: "URL", re: /window\.open\(/, fix: "parse with URL and allow https only" },
  { name: "setAttribute URL", type: "URL", re: /setAttribute\("(href|src)"/, fix: "parse with URL and allow https only" },
];

const scan = (source) => {
  const tainted = new Set();
  const findings = [];
  source.split("\n").forEach((line, i) => {
    const direct = line.match(SOURCES);
    const viaVar = [...tainted].find((name) => new RegExp(`\\b${name}\\b`).test(line));
    const origin = direct ? direct[0] : viaVar;
    if (!origin || CLEANERS.test(line)) return;
    const assign = line.match(/^\s*(?:const|let|var)\s+([A-Za-z$][\w$]*)\s*=/);
    if (assign) tainted.add(assign[1]);
    for (const sink of SINKS) {
      if (sink.re.test(line)) findings.push({ line: i + 1, sink, origin });
    }
  });
  return findings;
};

const counts = { HTML: 0, code: 0, URL: 0 };
let flagged = 0;
console.log(`Scanning ${Object.keys(SNIPPETS).length} snippets for source to sink flows`);
for (const [name, source] of Object.entries(SNIPPETS)) {
  const findings = scan(source);
  console.log("");
  console.log(name);
  if (findings.length === 0) {
    console.log("  clean");
    continue;
  }
  flagged += 1;
  for (const f of findings) {
    counts[f.sink.type] += 1;
    console.log(`  line ${f.line}  ${f.sink.type} sink ${f.sink.name}  tainted by ${f.origin}`);
    console.log(`    fix: ${f.sink.fix}`);
  }
}
const total = counts.HTML + counts.code + counts.URL;
console.log("");
console.log(`Summary: ${total} flows in ${flagged} snippets and ${Object.keys(SNIPPETS).length - flagged} snippets clean`);
console.log(`By sink type: HTML ${counts.HTML}  code ${counts.code}  URL ${counts.URL}`);
```

Save it as taint.mjs and run `node taint.mjs` to see this output.

```plaintext
Scanning 9 snippets for source to sink flows

search-page
  line 3  HTML sink innerHTML  tainted by q
    fix: textContent or createElement and append

hash-router
  line 2  HTML sink insertAdjacentHTML  tainted by tab
    fix: createElement then insertAdjacentElement

referrer-banner
  line 1  HTML sink document.write  tainted by document.referrer
    fix: build nodes and set textContent

widget-message
  line 2  code sink string timer  tainted by event.data
    fix: pass a function and allow list names

saved-filters
  line 2  code sink eval  tainted by saved
    fix: JSON.parse for data

return-link
  line 2  URL sink location.href  tainted by next
    fix: parse with URL and allow https only

jquery-greeting
  line 2  HTML sink jQuery html  tainted by who
    fix: jQuery text() instead of html()

safe-search
  clean

safe-return-link
  clean

Summary: 7 flows in 7 snippets and 2 snippets clean
By sink type: HTML 4  code 2  URL 1
```

Taint follows `params` into `q` and reaches the HTML sink on line three. The safe search uses `textContent` so nothing fires. The safe link passes through `safeUrl` so the taint is dropped. Real scanners track flows across files but the idea is the same.

---

## 10. Common Mistakes

These come up again and again in reviews.

- **Trusting the hash because the server is safe.** The server never sees it.
- **Reading message data without an origin check.** Any window can post to you.
- **Checking URLs with startsWith.** Parse them and compare the protocol.
- **Passing strings to timers.** Always pass a function.
- **Using a ref to skip React escaping.** It is the same sink with a new name.

---

## 11. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| How is DOM based XSS different from reflected XSS? | The flow from source to sink happens only in browser code. |
| Name three sink families. | Sinks that parse HTML or run code or change the URL. |
| How do you make a redirect value safe? | Parse it with URL and allow only known protocols and origins. |
| What replaces eval for stored data? | JSON.parse because it never runs code. |
| How does prototype pollution lead to XSS? | Polluted keys feed a library gadget that writes into a sink. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- DOM based XSS flows from a source to a sink inside the browser.
- Sources include the URL and referrer and messages and storage.
- Sinks parse markup or run code or follow URLs.
- Use textContent and createElement and setAttribute for plain attributes.
- Parse URLs and allow only https and http.
- Search pages and hash routers and redirects hide most bugs.
- Grep and lint for sinks and test with DevTools.

The next lesson is **Trusted Types**.
