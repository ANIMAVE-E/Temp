# Environment Variables in Frontend Builds

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/environment-variables-in-frontend-builds

The last lesson showed how CSS and images move through the build. Config values move through it too. An API address or an analytics ID gets written straight into your JavaScript as plain text. That makes every frontend env value public whether you meant it or not.

![Public URLs and analytics IDs are safe in the bundle while payment secrets and private keys stay on the server](../images/environment-variables-in-frontend-builds/overview.png)

*What can and cannot live in a frontend bundle.*

This lesson covers how build time env vars get baked in and why prefixes exist. It explains the .env file load order and where secrets belong. It then compares rebuilds per environment with runtime config. Define replacement and dead code removal came in an earlier lesson so here we stay with config and safety.

---

## 1. Understanding Env Variable Terms

These words come up in framework config docs.

- **Environment variable:** A named value set outside your code such as an API URL.
- **Build time value:** A value read once by the bundler and written into the output.
- **Public prefix:** A name start like `VITE_` that marks a value as safe to ship.
- **Mode:** The build flavour such as development or production that picks which files load.
- **Runtime config:** Values the app reads after it starts instead of at build time.
- **Secret:** Any value that grants access or costs money if someone copies it.

> 💡 **Think of It Like This**
> 
> Think of printing wedding cards at the local press. Whatever you print goes to every guest and you cannot take it back.
> 
> If the venue changes you must print fresh cards. A family message on the morning of the function can share the final hall without reprinting.
> 
> **The card is the bundle and the morning message is runtime config. The locker key of the house never goes on a card.**

---

## 2. Values Get Baked Into the JavaScript

A browser has no environment of its own so the bundler copies values in.

![Env files feed the bundler which keeps prefixed keys and turns each reference into a string literal that ships to the browser](../images/environment-variables-in-frontend-builds/bake.png)

*A build time value ends up as plain text in the bundle.*

When you write `import.meta.env.VITE_API_URL` the bundler swaps it for the actual string. The shipped file holds `"https://api.example.test"` and the variable name is gone. Minifying never hides it from anyone who searches the sources in DevTools.

> **Golden Rule**
> 
> Golden Rule: Every frontend env value is visible to the world. If a screenshot of it would hurt you then keep it out of the bundle.

---

## 3. Public Prefixes and How to Read Them

Frameworks only expose names with a known prefix as a safety net.

| Tool | Prefix and how code reads it |
|---|---|
| Vite | VITE_ read through import.meta.env |
| Next.js | NEXT_PUBLIC_ read through process.env |
| Create React App | REACT_APP_ read through process.env |
| Built in values | MODE and DEV and PROD in Vite |

A key without the prefix is simply left out and reads as undefined. The prefix is only a label though. If someone names a secret `VITE_PAY_SECRET` the bundler ships it without a warning.

---

## 4. The .env Files and Their Load Order

Most tools read several files and later ones override earlier ones.

![Vite loads .env then .env.local then the mode file then the mode local file and shell variables from CI win last](../images/environment-variables-in-frontend-builds/loadorder.png)

*Later files override earlier ones and the shell wins.*

Commit `.env` and `.env.production` with safe defaults. Keep every `.local` file in .gitignore since it holds personal overrides. In CI the shell variables win so the pipeline can inject the real API URL for each target.

---

## 5. Where Secrets Actually Belong

A payment secret key or a private API key must never reach the browser.

- **Payment secrets:** Your server creates the order and signs requests with the secret.
- **Private API keys:** A backend for frontend calls the third party and returns only the data.
- **Publishable keys:** Keys meant for browsers like a payment publishable key are fine to ship.
- **SSR frameworks:** Server only env in Next.js stays in server code and never enters client chunks.

In Next.js a value without `NEXT_PUBLIC_` can be read inside a server component or a route handler. It never lands in the client bundle.

---

## 6. Rebuild per Environment or Runtime Config

Baked values mean staging and production need separate builds.

![A build per environment bakes values and needs a rebuild while runtime config ships one bundle that fetches config.json at startup](../images/environment-variables-in-frontend-builds/runtime.png)

*Runtime config lets one tested build go to production.*

With runtime config the server writes a small `config.json` or injects `window.__CONFIG__` into the HTML at serve time. The app reads it before rendering. So the exact bundle you tested on staging goes to production unchanged. You pay with one small request or a tiny inline script.

---

## 7. Validate Early and Scan the Output

Two cheap checks catch most env mistakes early.

- **Schema at build start:** Check required keys and formats with a small schema and stop the build on failure.
- **Secret scan in CI:** Search the built files for patterns like `sk_live_` and fail the job on a match.

---

## 8. A Real Story: The Marble Order App That Shipped Its Payment Key

Kishangarh in Rajasthan is a big marble market. A local startup runs an app where builders order slabs and pay online.

Founder Wasim Chhipa got an email from a student who had found their payment secret key in the site's JavaScript. Developer Tanuja Khandelwal searched the bundle and found it too.

> 💡 **Step by Step**
> 
> - Tanuja saw the key was named `VITE_PAY_SECRET` so Vite had shipped it.
> - She rotated the key with the payment provider within the hour.
> - She moved order creation to a server endpoint that holds the new secret.
> - Staging had once charged real cards because its build used the production URL.
> - Lead Lokendra Sankhla switched to a config.json and added a schema check plus a secret scan in CI.

![The payment key moved to the server and staging read config.json while CI gained a schema check and a secret scan](../images/environment-variables-in-frontend-builds/story.png)

*Two config changes and two CI checks closed the gap.*

---

## 9. A Tiny Env Build in JavaScript

This script validates an env object and replaces only prefixed keys in a source string. It then scans the output for secret patterns. It needs Node.js 18 or newer and no packages.

```js
const PREFIX = "VITE_";
const SECRET_PATTERNS = [/sk_live_[A-Za-z0-9_]{8,}/g, /rzp_secret_[A-Za-z0-9_]{8,}/g];

const source = `const api = import.meta.env.VITE_API_URL;
const mode = import.meta.env.MODE;
const pay = import.meta.env.VITE_PAY_SECRET;
const db = import.meta.env.DB_PASSWORD;
fetch(api + "/orders", { headers: { "x-key": pay } });`;

function validate(env) {
  const errors = [];
  const url = env.VITE_API_URL;
  if (!url) errors.push("VITE_API_URL is missing");
  else if (!url.startsWith("https://")) errors.push("VITE_API_URL must start with https://");
  return errors;
}

function build(name, env, mode) {
  console.log(`Build: ${name}`);
  const errors = validate(env);
  if (errors.length) {
    errors.forEach((e) => console.log(`  schema error: ${e}`));
    console.log("  build stopped before bundling\n");
    return;
  }
  const exposed = { MODE: mode };
  for (const [key, value] of Object.entries(env)) if (key.startsWith(PREFIX)) exposed[key] = value;
  const output = source.replace(/import\.meta\.env\.([A-Z_]+)/g, (_, key) => {
    const known = key in exposed;
    console.log(`  ${key.padEnd(16)} ${known ? "replaced" : "undefined"}`);
    return known ? JSON.stringify(exposed[key]) : "undefined";
  });
  console.log("  bundle:");
  output.split("\n").forEach((line) => console.log(`    ${line}`));
  const leaks = SECRET_PATTERNS.flatMap((re) => output.match(re) || []);
  if (leaks.length) {
    leaks.forEach((l) => console.log(`  SECRET SCAN: leak found ${l.slice(0, 12)}...`));
    console.log("  CI result: FAIL\n");
  } else {
    console.log("  SECRET SCAN: clean");
    console.log("  CI result: PASS\n");
  }
}

build("missing API url", { VITE_PAY_SECRET: "sk_live_FAKE_DEMO_0000" }, "production");

build("secret with public prefix", {
  VITE_API_URL: "https://api.example.test",
  VITE_PAY_SECRET: "sk_live_FAKE_DEMO_0000",
  DB_PASSWORD: "fake-db-pass-123",
}, "production");

build("secret kept on the server", {
  VITE_API_URL: "https://api.example.test",
  PAY_SECRET: "sk_live_FAKE_DEMO_0000",
  DB_PASSWORD: "fake-db-pass-123",
}, "production");
```

Save it as envbuild.mjs and run `node envbuild.mjs` in a terminal.

```plaintext
Build: missing API url
  schema error: VITE_API_URL is missing
  build stopped before bundling

Build: secret with public prefix
  VITE_API_URL     replaced
  MODE             replaced
  VITE_PAY_SECRET  replaced
  DB_PASSWORD      undefined
  bundle:
    const api = "https://api.example.test";
    const mode = "production";
    const pay = "sk_live_FAKE_DEMO_0000";
    const db = undefined;
    fetch(api + "/orders", { headers: { "x-key": pay } });
  SECRET SCAN: leak found sk_live_FAKE...
  CI result: FAIL

Build: secret kept on the server
  VITE_API_URL     replaced
  MODE             replaced
  VITE_PAY_SECRET  undefined
  DB_PASSWORD      undefined
  bundle:
    const api = "https://api.example.test";
    const mode = "production";
    const pay = undefined;
    const db = undefined;
    fetch(api + "/orders", { headers: { "x-key": pay } });
  SECRET SCAN: clean
  CI result: PASS
```

The first build stops at once because the API URL is missing. In the second the fake secret carries the public prefix so it ships and the scan fails the job. The third keeps the secret unprefixed so it reads as undefined and the scan passes.

---

## 10. Common Mistakes

These turn up in code reviews often.

- **Adding a public prefix to make an error go away.** The secret now ships to every visitor.
- **Committing .env.local.** Personal tokens land in repo history.
- **Assuming minified code hides values.** Strings survive minification as plain text.
- **Reusing one bundle with baked URLs.** Staging quietly talks to the production API.
- **No check for missing keys.** The app ships with undefined in every API call.

---

## 11. Interview Questions

Expect these when an interviewer asks how config reaches the browser.

| Question | Short Answer |
|---|---|
| Are frontend env vars secret? | No because they are written into public JavaScript. |
| Why do public prefixes exist? | Unprefixed keys stay out of the bundle by default. |
| Where should a payment secret live? | On the server or a backend for frontend only. |
| How do you ship one build to all environments? | Load runtime config from config.json or window.__CONFIG__. |
| Which .env file wins in Vite? | The mode local file and then shell variables above all. |
| How do you catch a leaked key? | Scan the built files in CI for secret patterns. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Build time env values become plain strings in the shipped JavaScript.
- VITE_ and NEXT_PUBLIC_ and REACT_APP_ mark what may be exposed.
- Later .env files override earlier ones and CI shell variables win.
- Secrets stay on the server or a backend for frontend.
- Runtime config lets one tested build serve staging and production.
- Validate env at build start and scan bundles for secrets in CI.

The next lesson **Content Hashing and Cache Busting** shows how file names change so browsers fetch fresh code.
