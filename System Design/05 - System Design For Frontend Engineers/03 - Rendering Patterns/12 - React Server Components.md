# React Server Components

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/react-server-components

In a classic React app every component ships to the browser. That includes components that only format text and never respond to a tap. Their libraries ship too. **React Server Components** split components into two kinds. Server Components run only on the server and send their output but never their code. Client Components are the familiar kind with state and event handlers. One tree can mix both.

![The article page and the markdown parser and the code highlighter stay on the server and only their finished output goes out. The search box and the helpful buttons and the copy button ship to the browser with the React runtime](../images/react-server-components/overview.png)

*Heavy formatting stays on the server. Only the parts that respond to the user ship code.*

This lesson explains the two kinds of components and the rules that connect them. It shows what actually travels to the browser and how this differs from SSR. You will read how a software company in Raipur cut the JavaScript on its help pages by more than three quarters. A demo then builds a tiny version of the payload and compares bundle sizes.

---

## 1. Understanding Server Components

These terms appear in every discussion of Server Components.

- **Server Component:** A component that runs only on the server or at build time. It can be async and read data directly. Its code never reaches the browser.
- **Client Component:** A component that also runs in the browser so it can hold state and handle events. On the first visit it is still rendered to HTML on the server.
- **use client:** A directive at the top of a file. It marks the point where the tree crosses into Client Components.
- **RSC payload:** The compact description of the rendered tree that the server sends. It holds finished output plus references to Client Components and their props.
- **Serializable props:** Values React can write into the payload. Functions are not among them.
- **Server only module:** Code such as a database client that must never end up in the browser bundle.

> 💡 **Think of It Like This**
> 
> Think about the pani puri seller at the corner of your street. The heavy work happens at home in the morning. He fries hundreds of puris and boils the potatoes and grinds the mint for the water. The big frying pan and the gas stove and the mixer grinder never leave his kitchen.
> 
> At the cart he does only what must happen in front of you. He cracks a puri and fills it and dips it and hands it over. He adds more spice when you ask and stops when you say enough. The cart carries finished puris and a few small tools.
> 
> **The home kitchen is the server and the cart is the browser. The frying and boiling at home are Server Components. The pan and stove that stay home are server code and libraries that never ship. The finished puris on the cart are the RSC payload. Filling each puri to your taste is a Client Component.**

---

## 2. Server and Client Components Side by Side

The two kinds differ in where they run and what they are allowed to touch.

| Ability | Server Component | Client Component |
|---|---|---|
| Where it runs | Server at request or build time | Server for the first HTML and then the browser |
| Code sent to the browser | Never | Yes |
| Async and reads a database | Yes | No. It calls an API instead |
| useState and useEffect | No | Yes |
| Event handlers such as onClick | No | Yes |
| Browser APIs such as localStorage | No | Yes |

Here is one of each. The Server Component reads the article and formats it with heavy libraries. The Client Component holds the state for two buttons.

```js
import { db } from "../lib/db";
import { renderMarkdown } from "../lib/markdown";
import HelpfulButtons from "./HelpfulButtons";

export default async function ArticlePage({ slug }) {
  const article = await db.article.findUnique({ where: { slug } });
  const body = await renderMarkdown(article.body);
  return (
    <article>
      <h1>{article.title}</h1>
      <div dangerouslySetInnerHTML={{ __html: body }} />
      <HelpfulButtons articleId={article.id} />
    </article>
  );
}
```

The buttons live in their own file with the directive on its first line.

```js
"use client";
import { useState } from "react";

export default function HelpfulButtons({ articleId }) {
  const [answer, setAnswer] = useState(null);
  const send = (value) => {
    setAnswer(value);
    fetch("/api/feedback", { method: "POST", body: JSON.stringify({ articleId, value }) });
  };
  if (answer) return <p>Thanks for telling us</p>;
  return (
    <p>
      Was this helpful? <button onClick={() => send("yes")}>Yes</button> <button onClick={() => send("no")}>No</button>
    </p>
  );
}
```

A Server Component needs no directive. In a framework built on Server Components every component is a server one unless its file is marked or is imported from a marked file. The `"use server"` directive has a different job. It marks server functions and those are the subject of the next lesson.

---

## 3. How the Two Kinds Fit in One Tree

The `"use client"` line marks a boundary and not a single component. Every module that a client file imports becomes client code as well.

- A Server Component can import and render a Client Component.
- A Client Component cannot import a Server Component.
- A Client Component can still show Server Component output passed in as children or as another prop.
- Every prop that crosses from server to client must be serializable.

![ArticleLayout is a Server Component. It renders ArticleBody which is also a Server Component and a SidebarToggle marked use client. ArticleBody renders a CopyButton and HelpfulButtons which are both marked use client](../images/react-server-components/tree.png)

*Server Components sit at the top. Small Client Components hang off them like leaves.*

The children pattern keeps heavy content on the server even inside an interactive wrapper.

```js
"use client";
import { useState } from "react";

export default function Collapsible({ title, children }) {
  const [open, setOpen] = useState(true);
  return (
    <section>
      <button onClick={() => setOpen(!open)}>{title}</button>
      {open && children}
    </section>
  );
}
```

A Server Component can then pass its own output in. Here `ArticleBody` stays on the server and Collapsible only decides whether to show what it received.

```js
<Collapsible title="Steps">
  <ArticleBody slug={slug} />
</Collapsible>
```

Strings and numbers and booleans and plain objects and arrays can cross the boundary. So can dates and maps and sets and promises and JSX. A plain function or a class instance cannot.

---

## 4. What Travels to the Browser

The server never sends the code of a Server Component. It sends the RSC payload instead.

![A request reaches the server and Server Components run and read their data. They produce an RSC payload that holds the output and client links. On a first visit it is turned into HTML and only client parts hydrate. On a later navigation it is merged into the page and client state stays](../images/react-server-components/payload.png)

*One payload serves both the first visit and every navigation after it.*

1. **First visit.** The framework turns the payload into HTML with SSR so the page shows at once.
2. **Hydration.** The payload also goes into the page. Only Client Components hydrate because only they have code in the bundle.
3. **Navigation.** The browser fetches just the payload for the new route. React merges it into the page and keeps the state of Client Components that stay on screen.

- **SSR**: Turns components into HTML for the first load. Every component it renders still ships to the browser and hydrates.
- **Server Components**: Decide which components ship at all. Server Components send only output and keep doing so on navigations. The two are used together.

Server Components need support from the bundler and the router so you normally use them through a framework. The Next.js App Router is the best known one.

---

## 5. Costs and Limits

Server Components move work off the phone. They also bring new rules to learn.

| Concern | What to Watch |
|---|---|
| Server waterfalls | Nested async components that each wait in turn. Start independent fetches together |
| Round trips | Fresh server output needs a request. Instant feedback must live in Client Components |
| Leaking data | Every prop given to a Client Component is visible in the browser. Pass ids and not whole records |
| Server only code | Add import "server-only" to modules like the database client so a client import fails the build |
| A boundary set too high | use client on a layout turns everything it imports into client code |

> **Golden Rule**
> 
> Keep components on the server by default and push the use client line as far down the tree as you can. Only what the user touches should ship code.

---

## 6. A Real Story: The Help Centre That Shipped Its Own Printing Press

Raipur is the capital of Chhattisgarh and a busy trading city. A software company there makes billing and stock software for small shops across central India. Its help centre has about six hundred articles. Many include sample request bodies for the invoice upload API that accountants plug into their own tools.

Each article was stored as markdown. The help centre rendered on the server and then hydrated as one React app. A markdown parser and a code highlighter and a date library all shipped to the browser so the article could render again there. A help page carried about 420 KB of JavaScript. Shop owners opened it on budget phones from inside the app and waited close to four seconds before the search box responded. Founder Abhishek Sahu asked frontend developer Priyanka Chandrakar to make the help centre feel instant.

Priyanka moved it to the Next.js App Router. Her first build barely changed the bundle. The shared article layout had a sidebar toggle so she had put `"use client"` at the top of the layout file. That pulled the body and both heavy libraries back into the bundle.

> 💡 **Step by Step**
> 
> - She moved the toggle into its own small SidebarToggle file and removed the directive from the layout.
> - She kept the article and markdown rendering and highlighting and related links as Server Components. Articles change rarely so their pages were rendered ahead of time.
> - She marked only the search box and the copy buttons and the helpful buttons as Client Components.
> - A review caught a teammate passing the whole user record into the feedback buttons. It held an internal API key so they passed only the user id.
> - She added import server-only to the database module so this kind of slip would now fail the build.
> - She started the article query and the related links query together instead of one after the other.

![JavaScript on a help article fell from about 420 KB to about 95 KB. Markdown and highlighting moved from the phone after hydration to the server once per article. The article responded after about 1.4 s instead of about 3.8 s on a budget phone. A private key that slipped into client props was caught in review and now only ids cross the boundary](../images/react-server-components/story.png)

*The phone stopped carrying the printing press. It now gets the printed page.*

Support calls about slow help pages stopped within a month. The markdown parser and highlighter still run on every new article. They just run once on the server instead of on every phone.

---

## 7. Build a Tiny Payload in Code

This demo copies the core idea with plain objects. Server Components are async functions that run and disappear. Client Components stay in the tree as references with their props. It prints the payload and compares the browser bundle with a version where every component is a Client Component. Then it tries to pass a callback across the boundary.

The code needs Node.js 18 or newer and uses no packages.

```js
const LIB_KB = { "react runtime": 45, "markdown parser": 74, "code highlighter": 160, "date library": 18 };

const DB = {
  "e-invoice": { title: "Send an e-invoice", updated: "2026-10-28", body: "## Steps\nOpen Bills and tap Send\n`POST /v1/einvoice`" },
};

const shortDate = new Intl.DateTimeFormat("en-IN", { day: "numeric", month: "short", year: "numeric", timeZone: "UTC" });

const h = (type, props, ...children) => ({ type, props: props ?? {}, children });
const server = (name, kb, libs, render) => ({ kind: "server", name, kb, libs, render });
const client = (name, kb, libs) => ({ kind: "client", name, kb, libs });

const markdown = (text) => text.split("\n").map((line) =>
  line.startsWith("## ") ? h("h2", null, line.slice(3)) : line.startsWith("`") ? h("pre", null, h("code", { class: "hl-http" }, line.slice(1, -1))) : h("p", null, line));

const SearchBox = client("SearchBox", 6, []);
const HelpfulButtons = client("HelpfulButtons", 3, []);
const CopyButton = client("CopyButton", 2, []);

const Related = server("Related", 2, [], async () => h("ul", null, h("li", null, "Cancel an e-invoice"), h("li", null, "Fix a GSTIN error")));

const ArticlePage = server("ArticlePage", 9, ["markdown parser", "code highlighter", "date library"], async ({ slug, onHelpful }) => {
  const doc = await Promise.resolve(DB[slug]);
  return h("main", null,
    h(SearchBox, { placeholder: "Search help" }),
    h("article", null, h("h1", null, doc.title), h("small", null, `Updated ${shortDate.format(new Date(doc.updated))}`), ...markdown(doc.body), h(CopyButton, { text: "POST /v1/einvoice" })),
    h(HelpfulButtons, { articleId: slug, ...(onHelpful ? { onHelpful } : {}) }),
    h(Related, null));
});

const COMPONENTS = [ArticlePage, Related, SearchBox, HelpfulButtons, CopyButton];

function checkProps(name, props) {
  for (const [key, value] of Object.entries(props)) {
    if (typeof value === "function") throw new Error(`${name} got a function in prop ${key}. Only serializable values can cross to the browser`);
  }
}

async function toPayload(node) {
  if (typeof node === "string") return node;
  const kids = await Promise.all(node.children.map(toPayload));
  if (typeof node.type === "string") return { el: node.type, ...(Object.keys(node.props).length ? { props: node.props } : {}), ...(kids.length ? { kids } : {}) };
  if (node.type.kind === "server") return toPayload(await node.type.render(node.props));
  checkProps(node.type.name, node.props);
  return { client: node.type.name, props: node.props };
}

const sumKb = (names) => names.reduce((n, x) => n + x.kb, 0);
const libsOf = (list) => [...new Set(["react runtime", ...list.flatMap((c) => c.libs)])];
const libKb = (names) => names.reduce((n, x) => n + LIB_KB[x], 0);

function bundle(title, comps, extraKb) {
  const libs = libsOf(comps);
  const total = sumKb(comps) + libKb(libs) + extraKb;
  console.log(title);
  console.log(`  components  ${comps.map((c) => `${c.name} ${c.kb} KB`).join("  ")}`);
  console.log(`  libraries   ${libs.map((l) => `${l} ${LIB_KB[l]} KB`).join("  ")}`);
  if (extraKb) console.log(`  page data   the article again as JSON ${extraKb} KB`);
  console.log(`  total       ${total} KB\n`);
}

function printTree(node, depth = 1) {
  const pad = "  ".repeat(depth);
  if (typeof node === "string") return console.log(`${pad}"${node}"`);
  if (node.client) return console.log(`${pad}client ${node.client} ${JSON.stringify(node.props)}`);
  const kids = node.kids ?? [];
  const head = `${pad}${node.el}${node.props ? ` ${JSON.stringify(node.props)}` : ""}`;
  if (kids.length === 1 && typeof kids[0] === "string") return console.log(`${head} "${kids[0]}"`);
  console.log(head);
  kids.forEach((k) => printTree(k, depth + 1));
}

const payload = await toPayload(h(ArticlePage, { slug: "e-invoice" }));
console.log("RSC payload for the article page");
printTree(payload);
console.log();

bundle("Browser bundle with Server Components", COMPONENTS.filter((c) => c.kind === "client"), 0);
bundle("Browser bundle when every component is a Client Component", COMPONENTS, 12);

const serverOnly = COMPONENTS.filter((c) => c.kind === "server");
console.log(`Never sent to the browser: ${serverOnly.map((c) => c.name).join(" and ")} plus ${libsOf(serverOnly).filter((l) => l !== "react runtime").join(" and ")}\n`);

try {
  await toPayload(h(ArticlePage, { slug: "e-invoice", onHelpful: () => console.log("thanks") }));
} catch (error) {
  console.log(`Passing a callback from a Server Component\n  Error: ${error.message}`);
}
```

Save the file as rsc_payload.mjs and run `node rsc_payload.mjs` in a terminal.

```plaintext
RSC payload for the article page
  main
    client SearchBox {"placeholder":"Search help"}
    article
      h1 "Send an e-invoice"
      small "Updated 28 Oct 2026"
      h2 "Steps"
      p "Open Bills and tap Send"
      pre
        code {"class":"hl-http"} "POST /v1/einvoice"
      client CopyButton {"text":"POST /v1/einvoice"}
    client HelpfulButtons {"articleId":"e-invoice"}
    ul
      li "Cancel an e-invoice"
      li "Fix a GSTIN error"

Browser bundle with Server Components
  components  SearchBox 6 KB  HelpfulButtons 3 KB  CopyButton 2 KB
  libraries   react runtime 45 KB
  total       56 KB

Browser bundle when every component is a Client Component
  components  ArticlePage 9 KB  Related 2 KB  SearchBox 6 KB  HelpfulButtons 3 KB  CopyButton 2 KB
  libraries   react runtime 45 KB  markdown parser 74 KB  code highlighter 160 KB  date library 18 KB
  page data   the article again as JSON 12 KB
  total       331 KB

Never sent to the browser: ArticlePage and Related plus markdown parser and code highlighter and date library

Passing a callback from a Server Component
  Error: HelpfulButtons got a function in prop onHelpful. Only serializable values can cross to the browser
```

Here is what each part of the code does.

1. **LIB_KB and DB.** Made up library sizes and one help article stored as markdown.
2. **server and client.** Two helpers that mark a component as one kind or the other with its own size and libraries.
3. **ArticlePage.** An async Server Component that reads the article and turns the markdown into elements on the server.
4. **toPayload.** Runs Server Components until only plain elements and client references are left. It rejects a function prop on any Client Component.
5. **bundle.** Adds up what the browser must download in each setup.

The payload holds finished headings and paragraphs and a code block that already carries its highlight styling. The three client entries carry only small props. The browser downloads 56 KB instead of 331 KB because the parser and highlighter and date library never leave the server. The last line shows the boundary rule at work since a callback cannot be written into the payload.

Try these changes yourself.

1. Turn Related into a client component and see the bundle grow by its size.
2. Give CopyButton the markdown parser as a library and watch 74 KB come back.
3. Pass a Date object as a prop and check that it is allowed.

---

## 8. Common Mistakes

These mistakes undo most of what Server Components offer.

- Putting use client at the top of a layout or page file.
- Passing callbacks from a Server Component to a Client Component.
- Passing whole records with private fields as props to Client Components.
- Importing the database client from a file that a Client Component also imports.
- Awaiting one fetch after another in nested Server Components.
- Confusing use server with the way to mark a Server Component.

---

## 9. Interview Questions

These questions check whether you can explain Server Components and place the boundary well.

| Question | Short Answer |
|---|---|
| What is a React Server Component? | A component that runs only on the server or at build time. It sends its output and never its code. |
| How is it different from SSR? | SSR makes HTML for the first load but every component still ships. Server Components decide which components ship at all. |
| What does use client do? | It marks a file as the start of client code. Everything that file imports joins the client bundle. |
| Can a Client Component render a Server Component? | Not by importing it. It can receive Server Component output as children or another prop. |
| What can be passed from server to client? | Serializable values such as strings and plain objects and arrays and JSX. Functions cannot. |
| What does the browser get on a navigation? | Only the RSC payload for the new route. React merges it and keeps client state. |
| How do you stop server code from leaking into the bundle? | Import server-only in such modules and pass only the fields the client needs. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Server Components run on the server and ship no code.
- Client Components hold state and events and still render to HTML on the first visit.
- use client marks a boundary and pulls in everything that file imports.
- Client Components can show server output passed in as children.
- Props across the boundary must be serializable and are visible in the browser.
- Push the boundary low so only interactive leaves ship code.

The next lesson **Server Actions and Form Mutations** shows how a form can call a function on the server directly and refresh the page with new data.
