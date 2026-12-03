# XSS and Sanitization

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/xss-and-sanitization

In **CORS from the Browser** you saw how a server lets chosen origins read its replies. Cross site scripting skips all of that. The attacker gets their text to run as script inside your own page. To the browser that script is you.

![The three kinds of XSS and where the attacker text comes from in each](../images/xss-and-sanitization/overview.png)

*The source differs but the result is the same script running in your origin.*

This lesson covers the three kinds of XSS and context aware encoding. Then come framework escape hatches and sanitizing user HTML and server rendered pages. It ends with a Node demo of encoding and a tiny sanitizer.

---

## 1. Understanding the Terms

These words come up in every XSS discussion.

- **XSS:** Cross site scripting. Attacker controlled text ends up running as script in your origin.
- **Output encoding:** Turning special characters like `<` into entities so the browser shows them as text.
- **Context:** The exact spot where data lands. Element text and attributes and URLs each need different handling.
- **Sanitizer:** A tool that parses HTML and keeps only tags and attributes on an allow list.
- **Escape hatch:** A framework API that skips its default escaping on purpose.

> 💡 **Think of It Like This**
> 
> Picture the loudspeaker desk at a village kabaddi tournament.
> 
> Visitors hand in slips for the announcer. One slip says the final is cancelled and everyone must go home. Read in his own voice the whole ground believes it.
> 
> **The slip is user input and the announcer is your page.** A careful announcer says a visitor wrote the following and reads it as a quote. That is output encoding.

---

## 2. What a Script in Your Origin Can Do

XSS is serious because the browser cannot tell the attacker apart from your own code.

Injected script can read and change the whole DOM. It can call your APIs with `fetch` and the user's cookies ride along. It can read any cookie without the HttpOnly flag and everything in `localStorage`. A harmless `alert(document.cookie)` test proves it.

---

## 3. Stored and Reflected and DOM Based

The three kinds differ only in how the text reaches the page.

Stored XSS is the worst because a review or a display name holding `<img src=x onerror=alert(1)>` runs for every visitor. Reflected XSS lives in one response such as a search page that prints the query back. DOM based XSS happens when your client code moves URL text into the page. The next lesson covers it in depth.

---

## 4. Encode for the Context

The core defence is to encode data for the exact spot it lands in.

![Four places where data lands in a page and what keeps it inert in each](../images/xss-and-sanitization/contexts.png)

*Element text and quoted attributes are safe with encoding while script blocks are not.*

In element text you encode `&` and `<` and `>` and both quote marks. In attributes you encode the same way and always quote the value. An unquoted value ends at the first space and lets in an event handler. URLs need a scheme check because `javascript:alert(1)` encodes cleanly and still runs on click. Keep user data out of script and style blocks.

> **Golden Rule**
> 
> Golden Rule: Encode at output for the context the data lands in. Input checks help but they never know where the data will be shown later.

---

## 5. Framework Escaping and Its Escape Hatches

Frameworks encode text for you and most bugs come from APIs that turn it off.

| Framework | Safe by default | Escape hatch to review |
|---|---|---|
| React | Text in JSX braces | `dangerouslySetInnerHTML` and `href` with user URLs |
| Vue | Mustache text | `v-html` and bound `href` values |
| Angular | Interpolation and its built in sanitizer | `bypassSecurityTrustHtml` |
| Plain DOM | `textContent` | `innerHTML` |

React escapes text but does not check URLs in links. Grep for every escape hatch in code review.

---

## 6. Sanitizing User HTML

Rich text and markdown need real tags so encoding alone is not enough.

![Decision flow for user content that either renders as text or goes through an allow list sanitizer](../images/xss-and-sanitization/sanitize.png)

*Formatted content is cleaned on the server and again on the client.*

Use a well maintained allow list sanitizer such as DOMPurify in the browser and a matching library on the server. Never write your own regex because HTML parsing has too many odd corners. Sanitize at output and not only at input. Old rows and other services still reach your page. Many markdown renderers pass raw HTML through. Turn that option off and still sanitize the final HTML.

---

## 7. Server Rendering and JSON in Script Tags

Server rendered pages often embed initial state inside a script tag.

Raw `JSON.stringify(data)` in that tag looks safe. A review that contains `</script>` closes the tag early and the rest is parsed as fresh HTML. Escape every `<` as its unicode form before embedding.

```js
const state = JSON.stringify(data).replace(/</g, "\\u003c");
const page = `<script>window.APP_STATE = ${state}</script>`;
```

Server templates have raw output modes too. Review them like client escape hatches.

---

## 8. Defence in Depth

Other layers limit the damage when an attack slips through.

![Four layers against XSS and what each layer limits](../images/xss-and-sanitization/layers.png)

*The first layer stops the attack and the rest shrink the damage.*

HttpOnly cookies keep the session out of reach of script. Content Security Policy and Trusted Types get their own lessons later in this module.

---

## 9. A Real Story: The Food Guide Reviews

A small startup in Valsad in Gujarat runs a food guide for restaurants along the coast.

Frontend lead Khyati Gamit owned the web app. Developer Ronak Tandel built the reviews feature and backend engineer Urvashi Vasava ran the listings API.

> 💡 **Step by Step**
> 
> - Ronak rendered reviews with `dangerouslySetInnerHTML` so bold text would show.
> - A tester posted a review with an image tag and an onerror alert that popped for every visitor.
> - Khyati switched reviews to plain text in JSX and the payload showed as harmless text.
> - An audit then found an owner website link holding a javascript scheme. Urvashi made the API accept only http and https links.
> - Menu notes used markdown with raw HTML on. Ronak turned it off and added DOMPurify on output.
> - Khyati added a lint rule that flags every escape hatch.

![Three XSS problems at the Valsad food guide with what broke and what the team changed](../images/xss-and-sanitization/story.png)

*Each fix moved the app back to safe escaping.*

---

## 10. Encoding and Sanitizing in Node

This Node.js 18 script uses no packages. It encodes text and attributes and checks URLs. A tiny sanitizer knows only four tags. Real apps must use a vetted library like DOMPurify.

```js
const ENTITIES = { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" };
const encodeHtml = (text) => String(text).replace(/[&<>"']/g, (ch) => ENTITIES[ch]);

const review = "<img src=x onerror=alert(1)>";
console.log("Part A: output encoding");
console.log("  raw     :", review);
console.log("  body    :", `<p>${encodeHtml(review)}</p>`);
const name = '" onmouseover="alert(1)';
console.log("  attr    :", `<input value="${encodeHtml(name)}">`);

const safeUrl = (input) => {
  let url;
  try {
    url = new URL(input, "https://valsad.example");
  } catch {
    return null;
  }
  return url.protocol === "https:" || url.protocol === "http:" ? url.href : null;
};

console.log("");
console.log("Part B: URL allow list");
for (const link of ["https://valsad.example/menu", "/reviews/42", "javascript:alert(1)", " JaVaScRiPt:alert(1)", "data:text/html,hello"]) {
  const result = safeUrl(link);
  console.log(`  ${JSON.stringify(link).padEnd(32)} ${result ? "allow " + result : "block"}`);
}

const ALLOWED = { b: [], i: [], p: [], a: ["href"] };

const sanitize = (input) => {
  let out = "";
  const re = /<(\/?)([a-zA-Z0-9]+)([^>]*)>|([^<]+)/g;
  let skipDepth = 0;
  for (const m of input.matchAll(re)) {
    if (m[4] !== undefined) {
      if (skipDepth === 0) out += encodeHtml(m[4]);
      continue;
    }
    const closing = m[1] === "/";
    const tag = m[2].toLowerCase();
    if (tag === "script" || tag === "style") {
      skipDepth += closing ? -1 : 1;
      continue;
    }
    if (skipDepth > 0 || !(tag in ALLOWED)) continue;
    if (closing) {
      out += `</${tag}>`;
      continue;
    }
    let attrs = "";
    for (const a of m[3].matchAll(/([a-zA-Z]+)\s*=\s*"([^"]*)"/g)) {
      const attr = a[1].toLowerCase();
      if (!ALLOWED[tag].includes(attr)) continue;
      const url = safeUrl(a[2]);
      if (url) attrs += ` href="${encodeHtml(url)}" rel="noopener noreferrer"`;
    }
    out += `<${tag}${attrs}>`;
  }
  return out;
};

console.log("");
console.log("Part C: tiny allow list sanitizer (teaching only, use DOMPurify in real apps)");
const inputs = [
  '<p>Great <b>thali</b> at <i>Tithal</i></p>',
  '<p onclick="alert(1)">Nice <script>alert(document.cookie)</script>place</p>',
  '<a href="javascript:alert(1)">menu</a> and <a href="https://valsad.example">site</a>',
  '<img src=x onerror=alert(1)><b>ok</b>',
];
inputs.forEach((html, i) => {
  console.log(`  in ${i + 1}  : ${html}`);
  console.log(`  out ${i + 1} : ${sanitize(html)}`);
});
```

Save it as xss.mjs and run `node xss.mjs` to see this output.

```plaintext
Part A: output encoding
  raw     : <img src=x onerror=alert(1)>
  body    : <p>&lt;img src=x onerror=alert(1)&gt;</p>
  attr    : <input value="&quot; onmouseover=&quot;alert(1)">

Part B: URL allow list
  "https://valsad.example/menu"    allow https://valsad.example/menu
  "/reviews/42"                    allow https://valsad.example/reviews/42
  "javascript:alert(1)"            block
  " JaVaScRiPt:alert(1)"           block
  "data:text/html,hello"           block

Part C: tiny allow list sanitizer (teaching only, use DOMPurify in real apps)
  in 1  : <p>Great <b>thali</b> at <i>Tithal</i></p>
  out 1 : <p>Great <b>thali</b> at <i>Tithal</i></p>
  in 2  : <p onclick="alert(1)">Nice <script>alert(document.cookie)</script>place</p>
  out 2 : <p>Nice place</p>
  in 3  : <a href="javascript:alert(1)">menu</a> and <a href="https://valsad.example">site</a>
  out 3 : <a>menu</a> and <a href="https://valsad.example/" rel="noopener noreferrer">site</a>
  in 4  : <img src=x onerror=alert(1)><b>ok</b>
  out 4 : <b>ok</b>
```

The image payload becomes plain text and the attribute stays inside its quotes. Both javascript links and the data URL are blocked. The sanitizer drops the script and the click handler but keeps safe formatting.

---

## 11. Common Mistakes

These show up in real code reviews.

- **Writing a regex sanitizer.** Attackers find the gap within days.
- **Sanitizing only on input.** Old rows and other services skip that check.
- **Leaving attributes unquoted.** A space lets an event handler in.
- **Trusting framework escaping for links.** URLs still need a scheme check.
- **Embedding raw JSON in a script tag.** A closing script sequence breaks the page open.

---

## 12. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| What makes XSS so dangerous? | The script runs with your origin and the user's session. |
| How do stored and reflected XSS differ? | Stored is saved and hits every visitor while reflected comes back in one reply. |
| Why is encoding context aware? | Element text and attributes and URLs follow different parsing rules. |
| When do you need a sanitizer? | When users must submit real HTML such as rich text or markdown. |
| Why sanitize at output too? | Data may arrive from paths that skipped the input check. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- XSS runs attacker text as script in your origin.
- Stored and reflected and DOM based differ only in the source.
- Encode for the context and always quote attributes.
- Allow only http and https in user links.
- Frameworks escape text and their escape hatches need review.
- Sanitize user HTML with DOMPurify on client and server.
- Escape the closing script sequence in embedded JSON.
- HttpOnly cookies and CSP and Trusted Types limit damage.

The next lesson is **DOM Based XSS and Dangerous Sinks**.
