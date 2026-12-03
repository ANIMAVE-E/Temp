# Choosing Between SPA and MPA

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/choosing-between-spa-and-mpa

Every new web product makes one early choice that shapes everything after it. Does the browser load one page once and redraw parts of it as the user moves around? Or does every click fetch a fresh page from the server? The first is a **single page application** or SPA. The second is a **multi page application** or MPA. Neither one is outdated. Each one fits some products well and makes others painful.

![A single page app loads a shell and the app on the first visit. Each click fetches data as JSON and JavaScript redraws the screen in place. A multi page app loads one full page on the first visit. Each click fetches another HTML page and the browser swaps it in](../images/choosing-between-spa-and-mpa/overview.png)

*One loads the app once. The other loads a page every time.*

This lesson explains how each model works and what each one costs. You will get a short set of questions that point to one or the other and a look at the hybrid most large products use. Then you will read how a tea brand rebuilt its store as an SPA and walked half of it back. A small JavaScript model at the end shows when the upfront cost of an SPA starts to pay off.

---

## 1. Understanding SPA and MPA

These words come up whenever a team decides how its pages load.

- **Single page application:** The browser loads one HTML document and the app JavaScript once. After that the app draws each new view itself.
- **Multi page application:** Every navigation asks the server for a new HTML document. The browser throws the old page away and shows the new one.
- **App shell:** The minimal HTML and code an SPA needs before it can draw anything. Think of the header and menu with an empty middle.
- **Client side routing:** The SPA changes the URL through the History API and draws the matching view with no full page load.
- **Session length:** How many pages a person views in one visit. It is the single most useful number for this choice.
- **Hybrid:** A site where some routes are real pages from the server and others behave like an SPA.

> 💡 **Think of It Like This**
> 
> Think about lunch at a thali restaurant. You sit down and wait while the waiter brings one big plate with every bowl already on it. That first wait is longer. After that he walks around and refills only the dal or the rice you finished. Each refill is quick and your plate never leaves the table.
> 
> Now think about an Irani cafe where you order one dish at a time. Each order comes out of the kitchen as a fresh plate. A cup of tea and a bun arrive in two minutes. If you stay for a long meal though every new dish means a new plate and a new wait.
> 
> **The thali is an SPA. The big first plate is the app shell and its JavaScript and the refills are small JSON responses. Ordering one dish at a time is an MPA. Someone who wants only tea and a bun should not wait for a full thali.**

---

## 2. How the Two Models Compare

Both models can build any product. They spend their costs at different moments and they fail in different ways.

| Aspect | SPA | MPA |
|---|---|---|
| First visit | Slower. The app JavaScript must load and run before the page shows | Faster. The server sends HTML that shows at once |
| Moving between pages | Fast. Only data travels and the screen redraws in place | A full page load each time though a small page loads quickly |
| State across pages | Kept in memory so a music player keeps playing | Lost on every load unless saved in storage or on the server |
| Shared links and crawlers | The HTML is an empty shell unless the server renders it | Every URL returns real HTML with its own title |
| Back button and scroll | The router has to manage history and scroll position | The browser handles them on its own |
| Very long sessions | Memory leaks can build up over hours | Every page load starts from a clean slate |

Read the table as two different bills. An SPA asks for a big payment at the door and then charges very little per click. An MPA charges a fair price for every click and nothing at the door.

---

## 3. Questions That Point to One or the Other

You do not pick a model because it feels modern. You pick it from how people actually use the product. These questions settle most cases.

| Question | Points to SPA | Points to MPA |
|---|---|---|
| How long is a typical visit? | Many screens in one long session | One to three pages and then gone |
| Must state survive a click? | Yes such as a player or an editor | No because each page stands alone |
| How do visitors arrive? | They log in and stay | From search and shared links |
| How interactive is each screen? | Drag and drop and live updates | Mostly reading with a few forms |
| What devices do users carry? | Capable phones and laptops | Many budget phones on slow data |

Here is the same thinking as a short path you can draw in an interview.

![If most visitors arrive from search or shared links use real HTML pages for those routes. If not and sessions are long with state that must survive clicks use an SPA for that area. Otherwise use simple pages with small scripts](../images/choosing-between-spa-and-mpa/decide.png)

*Two questions decide most routes.*

Search engines can run JavaScript today. A page that ships real HTML is still the safer bet because many link preview bots read only the HTML the server sends.

---

## 4. The Hybrid Most Products End Up With

Large products rarely pick one model for every route. Pages that people find through search or a forwarded link are served as real pages. The logged in area where people spend long sessions behaves like an app.

![One brand on one domain splits into public pages served as full HTML and an account area that runs as an SPA. Public pages are the home and tea pages and the blog and brewing guides. The account area holds subscription changes and order history and addresses](../images/choosing-between-spa-and-mpa/hybrid.png)

*Real pages where people land. An app where people stay.*

Many modern frameworks blur the line further. They render the first page on the server so it shows at once and then handle later clicks in the browser. Module 3 on rendering patterns covers how those work.

- **One Model for Everything**: Simple to explain and one codebase style. Every visitor pays the same cost whether they read one guide or manage a subscription for an hour.
- **Split by How Pages Are Used**: Link pages stay light and show at once. App screens keep their smooth feel. The team has to manage two styles and the handoff between them.

---

## 5. A Real Story: The Tea Store That Became an App

Guwahati is the gateway to the tea gardens of Assam. A family tea brand there sells loose leaf tea online to customers across India. Most visitors arrive from Instagram posts and WhatsApp forwards. They land on one product page and decide within a minute.

For years the store was a plain multi page site. Founder Rituraj Gogoi wanted it to feel like a modern app. An outside agency rebuilt the whole store as one SPA with smooth transitions and a new dashboard for monthly subscriptions.

Within a month three problems showed up. A product link shared on WhatsApp showed the same generic title and no tea photo. The server now sent the same empty shell for every URL and the preview was built from that shell. On budget phones visitors stared at a spinner for about six seconds while 900 KB of JavaScript loaded and ran. Visits from search to the brewing guides slipped as well.

![As a full SPA a product link on WhatsApp showed the same title and no photo and the first view on a budget phone was about 6 s of spinner. After the split the link shows its own title and photo and the first view takes about 2 s. Pausing or changing a subscription was smooth from day one and stayed an SPA](../images/choosing-between-spa-and-mpa/story.png)

*The split fixed the link pages and kept the app screens smooth.*

Frontend lead Priyanka Baruah was brought in to fix it. She did not throw the SPA away. She asked which pages people land on and which pages people live in.

> 💡 **Step by Step**
> 
> - She sorted every page by how visitors reached it. Home and tea pages and guides came from links and search. The dashboard and order history came after login.
> - The link pages went back to HTML rendered on the server. Each URL now returned its own title and description and preview image.
> - Each link page shipped only the small script it needed such as the add to cart button.
> - The account area stayed an SPA under its own path. Pausing a subscription or changing a blend still felt instant.
> - Moving from a product page into the account area became one normal page load. Customers did not notice it.

Previews on WhatsApp showed the right tea and photo again. The first view of a product page on a budget phone dropped to about two seconds. Subscribers kept the app feel they liked. Before building any new page the team now asks one question. Do people land here or live here?

> **Golden Rule**
> 
> Pages people land on from links should be real pages. Screens people live in for a long session can be an app.

---

## 6. Model the Trade Off in JavaScript

This demo puts rough numbers on the thali and the cafe. It estimates the total waiting time and data for a visit of a given length on a budget phone. One column is an SPA with a 400 KB bundle and the other is an MPA with 50 KB pages.

The code needs Node.js 18 or newer and uses no packages.

```js
const PHONE = { kbPerSec: 200, rttMs: 300, runMsPerKb: 3 };

const SPA = {
  name: "SPA",
  first: { downloadKb: 5 + 400 + 12, requests: 3, runKb: 400, renderMs: 30 },
  next: { downloadKb: 12, requests: 1, runKb: 0, renderMs: 30 },
};

const MPA = {
  name: "MPA",
  first: { downloadKb: 50 + 40, requests: 2, runKb: 40, renderMs: 0 },
  next: { downloadKb: 50, requests: 1, runKb: 40, renderMs: 0 },
};

function viewMs(view) {
  const download = (view.downloadKb / PHONE.kbPerSec) * 1000;
  const waiting = view.requests * PHONE.rttMs;
  const run = view.runKb * PHONE.runMsPerKb + view.renderMs;
  return download + waiting + run;
}

function session(app, views) {
  const ms = viewMs(app.first) + viewMs(app.next) * (views - 1);
  const kb = app.first.downloadKb + app.next.downloadKb * (views - 1);
  return { ms, kb };
}

const sec = (ms) => `${(ms / 1000).toFixed(1)} s`.padStart(7);
const kb = (n) => `${n} KB`.padStart(8);

console.log(`first view   SPA ${sec(viewMs(SPA.first))}   MPA ${sec(viewMs(MPA.first))}`);
console.log(`each next    SPA ${sec(viewMs(SPA.next))}   MPA ${sec(viewMs(MPA.next))}\n`);

console.log(`${"views".padEnd(7)}${"SPA wait".padStart(9)}${"MPA wait".padStart(9)}${"SPA data".padStart(10)}${"MPA data".padStart(10)}   ahead`);
for (const views of [1, 3, 5, 10, 15, 20]) {
  const s = session(SPA, views);
  const m = session(MPA, views);
  console.log(`${String(views).padEnd(7)}${sec(s.ms).padStart(9)}${sec(m.ms).padStart(9)}${kb(s.kb).padStart(10)}${kb(m.kb).padStart(10)}   ${s.ms < m.ms ? "SPA" : "MPA"}`);
}

let views = 1;
while (session(SPA, views).ms >= session(MPA, views).ms) views += 1;
console.log(`\nThe SPA starts to win on wait time at ${views} page views in one visit`);
```

Save the file as spa_vs_mpa.mjs and run `node spa_vs_mpa.mjs` in a terminal.

```plaintext
first view   SPA   4.2 s   MPA   1.2 s
each next    SPA   0.4 s   MPA   0.7 s

views   SPA wait MPA wait  SPA data  MPA data   ahead
1          4.2 s    1.2 s    417 KB     90 KB   MPA
3          5.0 s    2.5 s    441 KB    190 KB   MPA
5          5.8 s    3.9 s    465 KB    290 KB   MPA
10         7.7 s    7.2 s    525 KB    540 KB   MPA
15         9.7 s   10.6 s    585 KB    790 KB   SPA
20        11.6 s   13.9 s    645 KB   1040 KB   SPA

The SPA starts to win on wait time at 12 page views in one visit
```

Here is what each part of the code does.

1. **PHONE.** A budget phone on a weak network with its speed and round trip time and the cost of running each KB of JavaScript.
2. **SPA and MPA.** What the first view and every later view download and how many requests each one makes.
3. **viewMs.** Adds download time and waiting time and the time to run code for one view.
4. **session.** Adds up the first view and all later views for a visit of a given length.
5. **The loop at the end.** Finds the first visit length where the SPA's total wait drops below the MPA's.

The MPA wins clearly for short visits. A WhatsApp visitor who views three pages waits 2.5 s in total on the MPA and 5.0 s on the SPA. The SPA catches up only at 12 page views. That is why the tea store's subscribers were happy with the SPA and its link visitors were not. The model is rough because real sites cache scripts and split bundles. The shape of the trade off is still right.

Try these changes yourself to move the break even point.

1. Raise the SPA bundle from 400 KB to 800 KB and see how far the break even moves.
2. Cut the MPA page from 50 KB to 20 KB and watch the SPA lose ground.
3. Set kbPerSec to 2000 for a fast network and see how much the gap shrinks.

---

## 7. Common Mistakes

These mistakes come from picking a model before looking at how people use the product.

- Choosing an SPA because it feels modern without checking how visitors arrive.
- Shipping the whole app bundle to someone who reads one page and leaves.
- Forgetting titles and preview tags on SPA routes that people share.
- Building an editor or a player as an MPA where state must survive every click.
- Treating the choice as all or nothing for the whole site.
- Ignoring memory leaks in an SPA that stays open all day.

---

## 8. Interview Questions

These questions check whether you can defend the choice in a design round.

| Question | Short Answer |
|---|---|
| What is the main difference between an SPA and an MPA? | An SPA loads once and redraws views in the browser. An MPA loads a new HTML page from the server on every navigation. |
| Why is the first visit to an SPA often slower? | The app JavaScript must download and run before the page can show. |
| When does an SPA pay off? | When users visit many screens in one session and state must survive between them. |
| Why do shared links matter for this choice? | Many preview bots read only the HTML. An empty shell gives them nothing to show. |
| What does a music player tell you about the choice? | Playback must survive navigation so that part suits an SPA. |
| What hybrid do many products use? | Real pages for public content and an SPA for the logged in area. |
| What one question helps split a site? | Do people land on this page or live in it? |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- An SPA loads the app once and redraws views in the browser.
- An MPA asks the server for a fresh page on every click.
- An SPA pays a big cost up front and very little per click.
- An MPA pays a fair cost on every click and nothing up front.
- Pages reached from links should ship real HTML.
- Screens used for long sessions can be an SPA.
- Most large products end up as a hybrid of both.

The next lesson **Designing the Client Data Model** shows how to decide what the browser keeps in memory and in what shape.
