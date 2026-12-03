# Clickjacking and iframe Sandboxing

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/clickjacking-and-iframe-sandboxing

In **Secure Cookie Flags** you limited where a cookie travels. Clickjacking skips that fight. The attacker never steals the cookie. They borrow the user's own click on your real page while it sits hidden inside their frame.

![Flow of a clickjacking attempt from a harmless looking button to a real action on the hidden framed page](../images/clickjacking-and-iframe-sandboxing/overview.png)

*The user clicks something harmless and your hidden page receives the click.*

This lesson covers the trick and the headers that stop other sites from framing you. Then it flips to frames you embed and the sandbox attribute. A Node script checks both.

---

## 1. Understanding the Terms

Learn these words first.

- **Clickjacking:** Another site loads your page in a transparent frame and lines up your real button under its fake one.
- **Framing:** Showing one page inside another with an `iframe`. The outer page is the parent or ancestor.
- **Frame ancestors:** The CSP directive `frame-ancestors` that lists which parents may frame your page.
- **Sandbox:** An attribute on an `iframe` that strips powers from the content inside it.
- **Opaque origin:** A unique origin that matches nothing. A frame with one cannot read cookies or storage of any real site.

> 💡 **Think of It Like This**
> 
> At a wedding a cousin asks you to sign a greeting card for the couple.
> 
> The card has a small window cut out of it. Under the card sits a guarantor form for his bike loan and the window lines up with the signature line. You write your name on the card and it lands on the form.
> 
> **The card is the attacker page and the window is the invisible frame.** Frame ancestors is you refusing to sign anything placed on top of another paper. The sandbox is giving a guest only a crayon so they cannot sign for you.

---

## 2. How Clickjacking Works

The attack needs only CSS and an iframe.

Picture a harmless demo. A quiz page says tap to see your score. It loads your wallet page in an iframe at zero opacity with your pay button right under the score button. The signed in user taps and the payment goes through.

![Five clickjacking variants with what the user believes they are doing](../images/clickjacking-and-iframe-sandboxing/variants.png)

*Every variant hides a real action behind a fake one.*

Likejacking hides a follow button. Cursor tricks draw a fake pointer offset from the real one. Drag and drop tricks move text into a framed page.

---

## 3. Stopping Other Sites from Framing You

The browser enforces your framing rules when it reads the response headers.

```plaintext
Content-Security-Policy: frame-ancestors 'none'
X-Frame-Options: DENY

Content-Security-Policy: frame-ancestors 'self' https://partner.example
X-Frame-Options: SAMEORIGIN
```

**Content Security Policy** listed `frame-ancestors` and this is where it matters. Use `'none'` for pages nobody should frame and `'self'` for your own shell. Add exact origins for trusted partners. When this directive is present the browser ignores `X-Frame-Options` completely.

`X-Frame-Options` is the legacy header. It supports only `DENY` and `SAMEORIGIN` because `ALLOW-FROM` is dead in every modern browser. Send both headers so very old browsers still get some protection. **Security Headers for Frontends** showed where to set them once at the edge.

![Five clickjacking defences with how much each one helps](../images/clickjacking-and-iframe-sandboxing/defences.png)

*Headers do the real work and the other layers reduce the damage.*

Frame busting JavaScript compares `window.top` with `window.self` and redirects. A sandboxed frame that blocks top navigation defeats it.

**CSRF and SameSite Cookies** helps too. A frame on another site is cross site so a `SameSite=Lax` session is not sent. Add a confirm step and ignore clicks that arrive the instant a button appears.

The newer Intersection Observer v2 adds `trackVisibility`. A framed widget can ask if it is truly visible and refuse clicks when something covers it. Support is limited to Chromium browsers.

> **Golden Rule**
> 
> Golden Rule: Send frame ancestors none on every page by default and open it only for pages that must be framed.

---

## 4. Sandboxing Frames You Embed

Now you are the parent and the content inside is the risk.

**Iframe Based Integration** introduced sandbox for micro frontends. A bare `sandbox` with no value blocks scripts and forms and popups and top navigation and plugins. It also gives the frame an opaque origin. Each token gives back one power.

![Sandbox settings with what each one gives the framed content](../images/clickjacking-and-iframe-sandboxing/sandbox.png)

*Start from an empty sandbox and add only the tokens the content needs.*

- **`allow-scripts`:** Scripts run but the origin stays opaque.
- **`allow-forms` and `allow-popups`:** Form submits and new windows.
- **`allow-top-navigation-by-user-activation`:** The frame may move the whole tab only after a real click.
- **`allow-downloads`:** Files may download from the frame.
- **`allow-same-origin`:** The frame keeps its real origin with its cookies and storage.

Never combine `allow-scripts` with `allow-same-origin` for untrusted content served from your own origin. The script reaches into the parent and removes the sandbox attribute from its own iframe. Then it reloads with full power.

```html
<iframe
  src="https://usercontent.rentkart-sandbox.example/review/812"
  sandbox="allow-scripts allow-popups"
  allow="camera 'none'; payment 'none'"
  referrerpolicy="no-referrer"
  loading="lazy"></iframe>

<iframe sandbox srcdoc="<p>Great tractor and a polite driver</p>"></iframe>
```

Use `srcdoc` with an empty sandbox for previews of user HTML. The `allow` attribute is the permissions policy for the frame and turns off camera and payment. A `credentialless` iframe loads with no cookies and fresh storage but only in Chromium. Serve uploaded user files from their own sandbox domain so even a full escape finds nothing to steal.

---

## 5. A Real Story: The Tractor Rental Wallet

A small farm equipment startup in Jhunjhunu in Rajasthan rents tractors and threshers by the hour.

Frontend lead Bhawna Kulhari owned the web app. Developer Yuvraj Poonia built the wallet. Tejal Shekhawat ran security reviews.

> 💡 **Step by Step**
> 
> - A farmer said his wallet paid for a booking he never made after he played a crop quiz.
> - Tejal opened the quiz page and found the wallet pay page inside a transparent frame.
> - Yuvraj added `frame-ancestors 'none'` and `X-Frame-Options: DENY` to every wallet page.
> - Bhawna found review previews sandboxed with scripts and same origin on the main domain and moved them to their own domain.
> - The team added a confirm step for every wallet payment and the complaints stopped.

![Three framing findings at the Jhunjhunu tractor rental app with what was found and what changed](../images/clickjacking-and-iframe-sandboxing/story.png)

*Two headers and one new domain closed both holes.*

---

## 6. Checking Frames in Node

This Node.js 18 script uses no packages. Part A decides if each parent may frame each page and uses frame ancestors when present. Part B checks what sandboxed frames can do and flags the dangerous pair.

```js
const pageOrigin = "https://app.rentkart.example";

const pages = [
  { name: "wallet pay page", headers: { "content-security-policy": "frame-ancestors 'none'", "x-frame-options": "DENY" } },
  { name: "booking widget", headers: { "content-security-policy": "frame-ancestors 'self' https://partner.example", "x-frame-options": "SAMEORIGIN" } },
  { name: "help center", headers: { "x-frame-options": "SAMEORIGIN" } },
  { name: "old promo page", headers: {} },
];

const parents = ["https://app.rentkart.example", "https://partner.example", "https://quiz.example"];

function frameAncestors(csp) {
  if (!csp) return null;
  const part = csp.split(";").map((s) => s.trim()).find((s) => s.startsWith("frame-ancestors"));
  if (!part) return null;
  return part.split(/\s+/).slice(1);
}

function mayFrame(page, parent) {
  const list = frameAncestors(page.headers["content-security-policy"]);
  if (list) {
    if (list.includes("'none'")) return ["blocked", "csp none"];
    if (list.includes("'self'") && parent === pageOrigin) return ["allowed", "csp self"];
    if (list.includes(parent)) return ["allowed", "csp list"];
    return ["blocked", "csp not listed"];
  }
  const xfo = (page.headers["x-frame-options"] || "").toUpperCase();
  if (xfo === "DENY") return ["blocked", "xfo deny"];
  if (xfo === "SAMEORIGIN") return parent === pageOrigin ? ["allowed", "xfo sameorigin"] : ["blocked", "xfo sameorigin"];
  return ["allowed", "no header"];
}

console.log("Part A: who may frame each page");
for (const page of pages) {
  for (const parent of parents) {
    const [verdict, reason] = mayFrame(page, parent);
    console.log(`${page.name.padEnd(16)} in ${parent.padEnd(30)} ${verdict.padEnd(8)} ${reason}`);
  }
}

const needs = {
  "run script": "allow-scripts",
  "submit form": "allow-forms",
  "open popup": "allow-popups",
  "navigate top": "allow-top-navigation-by-user-activation",
  "read parent cookies": "allow-same-origin",
};

const frames = [
  { name: "plain sandbox", tokens: [], sameOriginSrc: false },
  { name: "review preview", tokens: ["allow-scripts"], sameOriginSrc: false },
  { name: "payment form", tokens: ["allow-scripts", "allow-forms", "allow-popups"], sameOriginSrc: false },
  { name: "user theme page", tokens: ["allow-scripts", "allow-same-origin"], sameOriginSrc: true },
];

console.log("");
console.log("Part B: what each sandboxed frame can do");
for (const frame of frames) {
  const can = Object.entries(needs).map(([action, token]) => {
    let ok = frame.tokens.includes(token);
    if (action === "read parent cookies") ok = ok && frame.sameOriginSrc;
    return `${action}=${ok ? "yes" : "no"}`;
  });
  console.log(`${frame.name.padEnd(16)} [${frame.tokens.join(" ") || "no tokens"}]`);
  console.log(`  ${can.join(" | ")}`);
  const origin = frame.tokens.includes("allow-same-origin") ? "real origin" : "opaque origin";
  console.log(`  origin: ${origin}`);
  if (frame.tokens.includes("allow-scripts") && frame.tokens.includes("allow-same-origin") && frame.sameOriginSrc) {
    console.log("  DANGER: scripts plus same origin lets the frame remove its own sandbox");
  }
}
```

Save it as frames.mjs and run `node frames.mjs` to see this output.

```plaintext
Part A: who may frame each page
wallet pay page  in https://app.rentkart.example   blocked  csp none
wallet pay page  in https://partner.example        blocked  csp none
wallet pay page  in https://quiz.example           blocked  csp none
booking widget   in https://app.rentkart.example   allowed  csp self
booking widget   in https://partner.example        allowed  csp list
booking widget   in https://quiz.example           blocked  csp not listed
help center      in https://app.rentkart.example   allowed  xfo sameorigin
help center      in https://partner.example        blocked  xfo sameorigin
help center      in https://quiz.example           blocked  xfo sameorigin
old promo page   in https://app.rentkart.example   allowed  no header
old promo page   in https://partner.example        allowed  no header
old promo page   in https://quiz.example           allowed  no header

Part B: what each sandboxed frame can do
plain sandbox    [no tokens]
  run script=no | submit form=no | open popup=no | navigate top=no | read parent cookies=no
  origin: opaque origin
review preview   [allow-scripts]
  run script=yes | submit form=no | open popup=no | navigate top=no | read parent cookies=no
  origin: opaque origin
payment form     [allow-scripts allow-forms allow-popups]
  run script=yes | submit form=yes | open popup=yes | navigate top=no | read parent cookies=no
  origin: opaque origin
user theme page  [allow-scripts allow-same-origin]
  run script=yes | submit form=no | open popup=no | navigate top=no | read parent cookies=yes
  origin: real origin
  DANGER: scripts plus same origin lets the frame remove its own sandbox
```

The booking widget sends `SAMEORIGIN` yet the partner may frame it because the CSP list wins. The old promo page has no header and anyone can frame it. Only the user theme page keeps its real origin and gets flagged.

---

## 7. Common Mistakes

These show up in most framing reviews.

- **Relying on frame busting scripts.** A sandboxed parent frame switches them off.
- **Using ALLOW-FROM for partners.** Browsers ignore it so use a frame ancestors list.
- **Protecting only the home page.** Every page with an action needs the header.
- **Scripts plus same origin on your domain.** The frame escapes its sandbox.
- **User HTML on the main origin.** Give it a domain of its own.

---

## 8. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| What is clickjacking? | Another site frames your page invisibly and tricks the user into clicking a real button. |
| Which header stops it today? | CSP frame ancestors with none or self or a list. X Frame Options is the fallback. |
| Why is frame busting weak? | A sandboxed frame blocks the redirect so the script does nothing. |
| What does an empty sandbox block? | Scripts and forms and popups and top navigation. The frame gets an opaque origin. |
| Why avoid scripts plus same origin? | Same origin content can remove its own sandbox and run with full power. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

- Clickjacking borrows a real click through an invisible frame.
- Frame ancestors is the modern control and beats X Frame Options.
- Send both headers and forget ALLOW FROM and frame busting.
- SameSite cookies and confirm steps reduce the damage.
- An empty sandbox removes every power and gives an opaque origin.
- Add tokens one at a time and never pair scripts with same origin on your own origin.
- Serve user content from a separate sandbox domain.

Sandboxed frames still talk to their parent through messages. The next lesson is **postMessage Security**.
