# Web App Manifest and Installability

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/web-app-manifest-and-installability

A website normally lives inside the browser's window and the phone has no idea it exists. A **web app manifest** changes that. It is a small JSON file that tells the browser what your site is called and which icon it uses and how it should open. With it a phone can put your site on the home screen and run it in a window of its own.

![A manifest passes the browser rules and you ask at a good moment. The site then gets its own icon and window](../images/web-app-manifest-and-installability/overview.png)

*Four steps turn a browser tab into an installed app.*

This lesson covers the manifest fields and what each one changes on a real phone. It then covers the install rules and the Chromium prompt flow and when to ask. A water tanker startup in Latur shows the traps and a Node script checks three manifests.

---

## 1. Understanding Manifests and Install

Five terms carry this lesson.

- **Web app manifest:** A JSON file that describes your site as an app.
- **Display mode:** The kind of window the app opens in.
- **Scope:** The set of URLs that count as inside the app.
- **Maskable icon:** An icon with room around the logo so the phone can crop it to any shape.
- **App identity:** The value a browser uses to decide that two manifests describe one app.

> 💡 **Think of It Like This**
> 
> Think about a good auto driver outside your railway station. If he pushes his card at you before the first ride you bin it. If he gets you home on time twice and then offers it you save his number.
> 
> The card has his full name and the short name you save him under. It shows his photo and his stand and how far he goes. His permit number stays the same when he changes stand.
> 
> **The card is the manifest and saving the number is the install. His stand is `start_url` and the distance he covers is `scope`. The permit number is `id` and offering the card after the second ride is a good install prompt.**

---

## 2. The Manifest File

The manifest is one static file linked from the head of every page.

```html
<link rel="manifest" href="/manifest.webmanifest">
```

Serve it with the content type `application/manifest+json`. Most browsers forgive plain JSON but the proper type costs one line of server config. The browser fetches this file without cookies by default so it cannot sit behind a login. Keep its cache time short because updates are slow already.

Here is a full manifest for a city bus pass app.

```json
{
  "id": "/",
  "name": "City Bus Monthly Pass",
  "short_name": "Bus Pass",
  "description": "Renew your pass and show it to the conductor even with no signal.",
  "lang": "en-IN",
  "start_url": "/?source=home_screen",
  "scope": "/",
  "display": "standalone",
  "theme_color": "#0B5CAD",
  "background_color": "#FFFFFF",
  "icons": [
    { "src": "/icons/any-192.png", "sizes": "192x192", "type": "image/png", "purpose": "any" },
    { "src": "/icons/any-512.png", "sizes": "512x512", "type": "image/png", "purpose": "any" },
    { "src": "/icons/maskable-512.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable" }
  ],
  "screenshots": [
    { "src": "/shots/pass.png", "sizes": "1080x1920", "type": "image/png", "form_factor": "narrow", "label": "Your pass on one screen" }
  ],
  "shortcuts": [
    { "name": "Show my pass", "short_name": "Pass", "url": "/pass?source=shortcut" },
    { "name": "Renew this month", "short_name": "Renew", "url": "/renew?source=shortcut" }
  ]
}
```

---

## 3. What Each Field Changes on the Phone

Most fields have a visible job. `id` protects you later.

| Field | What Changes on the Phone |
|---|---|
| `name` | Install dialog and splash and app list |
| `short_name` | Text under the icon. Keep it near 12 characters |
| `description` | One line in richer install dialogs |
| `lang` | Helps the system read the name |
| `start_url` | Where a tap on the icon lands |
| `scope` | Links inside stay in the window. Defaults to the folder of `start_url` |
| `id` | Nothing visible. It stops duplicate apps |
| `display` | Whether the address bar goes away |
| `theme_color` | Status bar and app switcher colour |
| `background_color` | Splash screen fill before CSS loads |
| `icons` | Home screen and splash and app list. Each has `sizes` and `purpose` |
| `screenshots` | A store style install dialog in Chromium |
| `shortcuts` | A menu on long press of the icon |

The `display` value decides how much browser stays around your app. A browser that lacks your choice falls to the next row.

| Value | What the User Gets | Good For |
|---|---|---|
| `fullscreen` | Hides the status bar too | Games and kiosks |
| `standalone` | Own window with no address bar | Nearly every app |
| `minimal-ui` | Own window with a small bar for back and reload | Content sites |
| `browser` | A normal tab | Nothing here. It usually rules out install |

---

## 4. How an Install Looks to the User

The user never sees the JSON. Each thing they do see traces back to a field.

![A tap on the icon leads to a splash screen and a window with no address bar and then the first page](../images/web-app-manifest-and-installability/journey.png)

*One tap and the fields behind each step.*

- **Home screen icon.** It sits among other apps with `short_name` under it. Long labels get cut.
- **App list entry.** On Android Chrome builds a small package called a WebAPK so the app shows in the app list. Other browsers may add a plain shortcut.
- **Splash screen.** On Android the browser paints it from `background_color` and your icon and name while the page loads.
- **Standalone window.** The address bar is gone so your own UI must offer a way back and a way to share a link.
- **Status bar.** `theme_color` tints this strip and the card in the app switcher.

Icons do the most visible damage. Android crops them and each phone maker picks its own shape.

- **Purpose any**: Drawn as it is. Android may shrink it onto a white shape.
- **Purpose maskable**: A full square with a solid background. The phone crops it and the logo stays safe.

The safe zone is a centre circle 80% as wide as the icon. Anything outside it may be cut.

![The logo sits in a centre safe zone and the outer edge is plain colour the phone may crop](../images/web-app-manifest-and-installability/safe-zone.png)

*Only plain colour belongs outside the safe zone.*

Ship a separate file for each purpose. DevTools can preview the safe area.

---

## 5. What Makes a Site Installable

No single rule covers every browser and the rules change over time. Treat this list as a guide.

- The site loads over HTTPS. Localhost counts while you build.
- The manifest is valid with a name and icons and `start_url`. Chromium looks for 192 and 512 pixel icons.
- The `display` value asks for an app window.

Chromium used to insist on a service worker with a fetch handler and has since relaxed that. Offline behaviour is still your job. DevTools shows what the browser thinks of your file under Application then Manifest.

| Browser | How Install Starts | What You Control |
|---|---|---|
| Chrome and Edge and Samsung Internet | A menu item plus the `beforeinstallprompt` event | Your own button and its timing |
| Safari on iPhone | Share then Add to Home Screen with no prompt or event | Only a hint card that shows the steps |
| Firefox on Android | A menu item | Nothing because no event fires |

On Safari an `apple-touch-icon` link tag is still the safe route to a sharp icon. A Trusted Web Activity can put the same site on the Play Store.

---

## 6. The Install Prompt in Chromium

You cannot open the browser dialog whenever you like. The browser hands you an event and you choose when to spend it.

![You save the browser event and show a button after the user sees value. A click opens the dialog](../images/web-app-manifest-and-installability/prompt-flow.png)

*You own the timing. The browser owns the dialog.*

```js
let savedPrompt = null;

const offerInstall = () => {
  if (savedPrompt && shouldOffer()) installButton.hidden = false;
};

window.addEventListener("beforeinstallprompt", (event) => {
  event.preventDefault();
  savedPrompt = event;
  offerInstall();
});

onBookingFinished(offerInstall);

installButton.addEventListener("click", async () => {
  installButton.hidden = true;
  savedPrompt.prompt();
  const { outcome } = await savedPrompt.userChoice;
  savedPrompt = null;
  track("install_prompt", { outcome });
  if (outcome === "dismissed") rememberDismissal();
});

window.addEventListener("appinstalled", () => {
  installButton.hidden = true;
  track("app_installed");
});
```

Four details catch people out.

- **Listen early.** The event can fire before your framework mounts. Add the listener in the entry file and not inside a component.
- **Click only.** `prompt()` needs a real user gesture and works once per event.
- **Memory only.** The saved event dies on a full reload. The browser fires a fresh one if the site still qualifies.
- **No promise.** The event may never fire so every page must work with no button at all.

---

## 7. When to Ask

An install is a favour you ask of the user. Ask after they have felt the value.

| Moment | Ask? | Why |
|---|---|---|
| First page of a first visit | Never | They do not know you yet |
| Second visit on another day | Yes | They returned on their own |
| Right after a finished task | Yes | The value is fresh and nothing is interrupted |
| During checkout or a form | No | It competes with the task |
| After a dismissal | Not for 30 days and never after two | A no should buy real silence |

Keep the dismissal count and date in `localStorage` because the browser will not report them. On Safari use the same moments and show a small card that explains the Share menu.

> **Golden Rule**
> 
> Ask at a moment of value and accept a no. An extra ask costs more trust than an install is worth.

---

## 8. Detecting Installed Mode

Your code often needs to know if it runs inside the app window. A media query and one iOS property answer that.

```js
const APP_MODES = ["fullscreen", "standalone", "minimal-ui"];

const currentMode = () => {
  if (navigator.standalone === true) return "standalone";
  return APP_MODES.find((mode) => matchMedia(`(display-mode: ${mode})`).matches) ?? "browser";
};

document.documentElement.dataset.mode = currentMode();
track("session_start", { mode: currentMode() });
```

One CSS rule then hides the install card inside the app.

```css
[data-mode="standalone"] .install-card {
  display: none;
}
```

This only describes the window you are in. An installed user who opens your site in a normal tab still reads as `browser`. Chromium usually stops firing the install event once the app is installed so a button wired to that event stays hidden there.

---

## 9. Manifest Updates and App Identity

Page code updates with your deploy. The name and icon on the phone do not.

- The browser rechecks the manifest on its own schedule and that can be days after a launch.
- Some browsers ask the user before a new name or icon takes over.
- Safari has tended to keep what it saved at install time.

Never depend on a manifest edit for anything urgent. Identity is the bigger risk. To match a new file to an old install the browser uses `id` and falls back to `start_url`.

![With no id a new start_url looks like a different app. With id set old installs stay attached](../images/web-app-manifest-and-installability/identity.png)

*One line of JSON keeps every old install attached.*

An app that shipped without `id` can still be saved. Set `id` to the path of the current `start_url` with its query string. Old installs keep their identity and `start_url` can change from then on.

---

## 10. A Real Story: The Tanker Icon in a White Box

Latur in Marathwada has faced water shortages for years and in 2016 a train carried water to the city. Many housing societies there book private tankers through the dry months.

Society secretaries came back to a tanker startup's website every week so product lead Mahananda Birajdar asked for a home screen icon before the April rush. Frontend developer Sandipan Waghmare shipped a manifest in one afternoon.

The landing page opened with an install popup and most visitors refused it. Those who accepted found a tiny logo in a white box with Latur Wate cut off under it. The icon opened `/app/dashboard?utm_source=pwa` which needed a login. Payment sat at `/pay/` outside the `/app/` scope so a browser bar appeared and people phoned the office to ask if the page was safe.

Then secretary Renuka Kshirsagar stood in her basement pump room with an empty sump. She tapped the icon and got a browser error because that page was never cached. She climbed to the road and booked from a tab.

A week later marketing renamed the campaign tag in `start_url`. With no `id` the browser saw a new app. Old installs stopped getting changes and some phones showed two tanker icons.

> 💡 **Step by Step**
> 
> - Sandipan set `id` to the first `start_url` so launch week installs kept their identity.
> - `start_url` moved to a small cached page that routes to bookings or login.
> - `scope` widened to the whole site so payment stayed in the window up to the gateway.
> - A designer drew a maskable icon and `short_name` became Tanker.
> - The popup went away. A card appeared after a finished booking or on a second day.
> - One dismissal meant 30 quiet days and two meant never.

![Five areas compared between launch week and after the fix](../images/web-app-manifest-and-installability/story.png)

*Same file with every field doing its job.*

By the next dry spell install acceptance rose from 4 in 100 to 31 in 100. Old icons picked up the new look over the following weeks.

---

## 11. Check a Manifest in JavaScript

This demo runs ten rules over three manifests and then replays three users through a prompt policy on a fake clock. The rules copy common Chromium behaviour so treat them as a guide. It needs Node.js 18 or newer.

```js
const ORIGIN = "https://tankers.example";
const MANIFEST_URL = `${ORIGIN}/manifest.webmanifest`;
const APP_MODES = ["standalone", "fullscreen", "minimal-ui"];
const LABEL_LIMIT = 12;

const toUrl = (value) => new URL(value, MANIFEST_URL);
const pathOf = (url) => url.pathname + url.search;

const hasSize = (m, size) => (m.icons ?? []).some((icon) => icon.sizes.split(" ").includes(`${size}x${size}`));
const hasPurpose = (m, purpose) => (m.icons ?? []).some((icon) => (icon.purpose ?? "any").split(" ").includes(purpose));
const label = (m) => m.short_name ?? m.name ?? "";

const outsideScope = (m) => {
  if (!m.start_url || !m.scope) return false;
  const start = toUrl(m.start_url);
  const scope = toUrl(m.scope);
  return start.origin !== scope.origin || !start.pathname.startsWith(scope.pathname);
};

const identity = (m) => {
  if (m.id) return new URL(m.id, ORIGIN).href;
  return m.start_url ? toUrl(m.start_url).href : "unknown";
};

const RULES = [
  { level: "BLOCKER", bad: (m) => !m.name && !m.short_name, problem: () => "No name or short_name", fix: () => "Add name for the splash screen and short_name for the icon" },
  { level: "BLOCKER", bad: (m) => !m.start_url, problem: () => "No start_url", fix: () => "Add the page that a tap on the icon should open" },
  { level: "BLOCKER", bad: (m) => !APP_MODES.includes(m.display), problem: (m) => `display is ${m.display ?? "missing"} so no app window opens`, fix: () => "Use standalone unless you have a clear reason not to" },
  { level: "BLOCKER", bad: (m) => !hasSize(m, 192), problem: () => "No 192x192 icon", fix: () => "Export the icon at 192 pixels" },
  { level: "BLOCKER", bad: (m) => !hasSize(m, 512), problem: () => "No 512x512 icon", fix: () => "Export the icon at 512 pixels" },
  { level: "WARNING", bad: outsideScope, problem: (m) => `start_url ${m.start_url} is outside scope ${m.scope}`, fix: () => "Move start_url inside scope or widen scope. Check the last slash" },
  { level: "WARNING", bad: (m) => !hasPurpose(m, "maskable"), problem: () => "No maskable icon so Android may shrink it into a white box", fix: () => "Add a 512 icon with purpose maskable and keep the logo in the centre 80%" },
  { level: "WARNING", bad: (m) => !m.id && Boolean(m.start_url), problem: () => "No id so any start_url change makes a new app", fix: (m) => `Add "id": "${pathOf(toUrl(m.start_url))}" to keep today's installs` },
  { level: "WARNING", bad: (m) => label(m).length > LABEL_LIMIT, problem: (m) => `Icon label "${label(m)}" has ${label(m).length} characters`, fix: () => `Add a short_name of ${LABEL_LIMIT} characters or fewer` },
  { level: "WARNING", bad: (m) => !m.theme_color || !m.background_color, problem: () => "No theme_color or background_color", fix: () => "Set both so the splash screen and status bar match the app" },
];

const MANIFESTS = [
  {
    title: "First draft",
    manifest: {
      start_url: "/dashboard",
      scope: "/dashboard/",
      display: "browser",
      icons: [{ src: "/logo.png", sizes: "144x144", type: "image/png" }],
    },
  },
  {
    title: "Launch week",
    manifest: {
      name: "Latur Water Tanker Booking",
      start_url: "/app/dashboard?utm_source=pwa",
      scope: "/app/",
      display: "standalone",
      icons: [
        { src: "/icons/192.png", sizes: "192x192", type: "image/png" },
        { src: "/icons/512.png", sizes: "512x512", type: "image/png" },
      ],
    },
  },
  {
    title: "After the fix",
    manifest: {
      id: "/app/dashboard?utm_source=pwa",
      name: "Latur Water Tanker Booking",
      short_name: "Tanker",
      start_url: "/?source=home_screen",
      scope: "/",
      display: "standalone",
      theme_color: "#0B5CAD",
      background_color: "#FFFFFF",
      icons: [
        { src: "/icons/192.png", sizes: "192x192", type: "image/png", purpose: "any" },
        { src: "/icons/512.png", sizes: "512x512", type: "image/png", purpose: "any" },
        { src: "/icons/maskable-512.png", sizes: "512x512", type: "image/png", purpose: "maskable" },
      ],
    },
  },
];

const checkManifest = ({ title, manifest }) => {
  const found = RULES.filter((rule) => rule.bad(manifest));
  const blockers = found.filter((rule) => rule.level === "BLOCKER").length;
  console.log(`\n${title}`);
  console.log(`  Identity: ${identity(manifest)}`);
  for (const rule of found) {
    console.log(`  ${rule.level}  ${rule.problem(manifest)}`);
    console.log(`           Fix: ${rule.fix(manifest)}`);
  }
  const verdict = blockers ? "will not install" : "can install";
  console.log(`  Result: ${verdict} with ${blockers} blockers and ${found.length - blockers} warnings`);
};

const DAY_MS = 24 * 60 * 60 * 1000;
const POLICY = { visitDays: 2, coolDownDays: 30, maxDismissals: 2 };

const clock = { now: 0 };
const moveTo = (day) => {
  clock.now = day * DAY_MS;
};
const today = () => Math.floor(clock.now / DAY_MS);

const newUser = (browser) => ({ browser, days: new Set(), tasks: 0, dismissals: 0, lastDismissedAt: null, installed: false });

const decide = (user) => {
  if (user.installed) return { show: false, why: "already installed" };
  if (user.dismissals >= POLICY.maxDismissals) return { show: false, why: "dismissed twice so never again" };
  if (user.lastDismissedAt !== null) {
    const left = POLICY.coolDownDays - Math.floor((clock.now - user.lastDismissedAt) / DAY_MS);
    if (left > 0) return { show: false, why: `cooling down for ${left} more days` };
  }
  if (user.tasks > 0) return { show: true, why: "finished a booking" };
  if (user.days.size >= POLICY.visitDays) return { show: true, why: "came back on a second day" };
  return { show: false, why: "no sign of value yet" };
};

const ACTIONS = {
  visit: (user) => user.days.add(today()),
  booking: (user) => {
    user.tasks += 1;
  },
  dismiss: (user) => {
    user.dismissals += 1;
    user.lastDismissedAt = clock.now;
  },
  accept: (user) => {
    user.installed = true;
  },
};

const offerFor = (user) => (user.browser === "safari" ? "SHARE HINT" : "BUTTON");

const runUser = ({ title, browser, events }) => {
  const user = newUser(browser);
  let asked = 0;
  console.log(`\n${title}`);
  for (const [day, action] of events) {
    moveTo(day);
    ACTIONS[action](user);
    const { show, why } = decide(user);
    if (show) asked += 1;
    const shown = show ? offerFor(user) : "hidden";
    console.log(`  Day ${String(day).padStart(2)}  ${action.padEnd(9)}${shown.padEnd(12)}${why}`);
  }
  const visits = events.filter(([, action]) => action === "visit").length;
  console.log(`  Times asked: ${asked}. A popup on every visit: ${visits}.`);
};

const USERS = [
  {
    title: "Society secretary on Chrome",
    browser: "chrome",
    events: [[0, "visit"], [0, "visit"], [3, "visit"], [3, "dismiss"], [10, "visit"], [10, "booking"], [33, "visit"], [33, "dismiss"], [70, "visit"], [70, "booking"]],
  },
  {
    title: "Hotel manager on Chrome",
    browser: "chrome",
    events: [[0, "visit"], [0, "booking"], [0, "accept"], [2, "visit"]],
  },
  {
    title: "Society treasurer on an iPhone",
    browser: "safari",
    events: [[0, "visit"], [1, "visit"]],
  },
];

console.log("Manifest check");
MANIFESTS.forEach(checkManifest);
console.log("\nInstall prompt policy");
console.log(`  Needs ${POLICY.visitDays} visit days or a finished booking.`);
console.log(`  Waits ${POLICY.coolDownDays} days after a dismissal and stops after ${POLICY.maxDismissals}.`);
USERS.forEach(runUser);
```

Save it as manifest_check.mjs and run `node manifest_check.mjs` in a terminal.

```plaintext
Manifest check

First draft
  Identity: https://tankers.example/dashboard
  BLOCKER  No name or short_name
           Fix: Add name for the splash screen and short_name for the icon
  BLOCKER  display is browser so no app window opens
           Fix: Use standalone unless you have a clear reason not to
  BLOCKER  No 192x192 icon
           Fix: Export the icon at 192 pixels
  BLOCKER  No 512x512 icon
           Fix: Export the icon at 512 pixels
  WARNING  start_url /dashboard is outside scope /dashboard/
           Fix: Move start_url inside scope or widen scope. Check the last slash
  WARNING  No maskable icon so Android may shrink it into a white box
           Fix: Add a 512 icon with purpose maskable and keep the logo in the centre 80%
  WARNING  No id so any start_url change makes a new app
           Fix: Add "id": "/dashboard" to keep today's installs
  WARNING  No theme_color or background_color
           Fix: Set both so the splash screen and status bar match the app
  Result: will not install with 4 blockers and 4 warnings

Launch week
  Identity: https://tankers.example/app/dashboard?utm_source=pwa
  WARNING  No maskable icon so Android may shrink it into a white box
           Fix: Add a 512 icon with purpose maskable and keep the logo in the centre 80%
  WARNING  No id so any start_url change makes a new app
           Fix: Add "id": "/app/dashboard?utm_source=pwa" to keep today's installs
  WARNING  Icon label "Latur Water Tanker Booking" has 26 characters
           Fix: Add a short_name of 12 characters or fewer
  WARNING  No theme_color or background_color
           Fix: Set both so the splash screen and status bar match the app
  Result: can install with 0 blockers and 4 warnings

After the fix
  Identity: https://tankers.example/app/dashboard?utm_source=pwa
  Result: can install with 0 blockers and 0 warnings

Install prompt policy
  Needs 2 visit days or a finished booking.
  Waits 30 days after a dismissal and stops after 2.

Society secretary on Chrome
  Day  0  visit    hidden      no sign of value yet
  Day  0  visit    hidden      no sign of value yet
  Day  3  visit    BUTTON      came back on a second day
  Day  3  dismiss  hidden      cooling down for 30 more days
  Day 10  visit    hidden      cooling down for 23 more days
  Day 10  booking  hidden      cooling down for 23 more days
  Day 33  visit    BUTTON      finished a booking
  Day 33  dismiss  hidden      dismissed twice so never again
  Day 70  visit    hidden      dismissed twice so never again
  Day 70  booking  hidden      dismissed twice so never again
  Times asked: 2. A popup on every visit: 6.

Hotel manager on Chrome
  Day  0  visit    hidden      no sign of value yet
  Day  0  booking  BUTTON      finished a booking
  Day  0  accept   hidden      already installed
  Day  2  visit    hidden      already installed
  Times asked: 1. A popup on every visit: 2.

Society treasurer on an iPhone
  Day  0  visit    hidden      no sign of value yet
  Day  1  visit    SHARE HINT  came back on a second day
  Times asked: 1. A popup on every visit: 2.
```

Here is what each part does.

1. **RULES.** Each has a level and a test and a fix.
2. **identity.** Uses `id` when present and falls back to `start_url`.
3. **decide.** Checks installed state and then dismissals and then signs of value.
4. **clock.** Moves time by hand so a 30 day wait runs instantly.

Look at the identity lines. Launch week and the fix have different `start_url` values and one identity so old installs survive. In the draft `/dashboard` sits outside `/dashboard/` because of one slash. The secretary visited six times and saw the button twice.

Change `coolDownDays` to 7 and count how often she gets asked.

---

## 12. Common Mistakes

Each trap looks fine on a laptop and fails on a real phone.

| Trap | What Users See | Fix |
|---|---|---|
| `start_url` outside `scope` | The browser swaps your scope for a default | Keep it inside and check the last slash |
| `start_url` needs login or fails offline | A login wall or an error on the first tap | Use a cached page that routes by session |
| No maskable icon | A small logo in a white box | Ship a separate maskable file |
| Query string in `start_url` with no `id` | A tag change creates a second app | Set `id` once and never change it |
| One `theme_color` for both themes | A bright bar over a dark app | Add meta tags for each colour scheme |
| Scope too narrow for real links | A browser bar or a jump to a tab mid flow | Widen scope to cover the whole journey |

These tags override the single manifest colour while a page is open.

```html
<meta name="theme-color" media="(prefers-color-scheme: light)" content="#0B5CAD">
<meta name="theme-color" media="(prefers-color-scheme: dark)" content="#101418">
```

> **Golden Rule**
> 
> Install the app on a real phone and turn the network off before launch. Most of these traps show up in one tap.

---

## 13. Interview Questions

These check that you can explain install beyond the file.

| Question | Short Answer |
|---|---|
| How do `start_url` and `scope` differ? | One is the page that opens. The other is the set of URLs that stay inside the app. |
| Why set `id`? | It keeps the app identity stable when `start_url` changes. |
| How do you show your own install button? | Stop and save `beforeinstallprompt` and call `prompt()` from a click. |
| How does install work on an iPhone? | No prompt. Users go through the Share menu so you show a hint card. |
| When should you ask? | After a second visit or a finished task. Back off after a dismissal. |
| How do you detect installed mode? | The `display-mode` media query and `navigator.standalone` on iOS. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Link one manifest from every page and serve it as `application/manifest+json`.
- `start_url` must open with no login wall and no network.
- Ship a maskable icon with the logo inside the safe zone.
- Install rules differ by browser and keep changing.
- Save `beforeinstallprompt` and call `prompt()` from a click after real value.
- Safari has no prompt so show the Share steps.
- Set `id` early because manifest changes land late and identity must hold.

The next lesson **Web Push Notifications** shows how an app reaches users while it is closed.
