# SEO and Rendering Choices

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/seo-and-rendering-choices

Every public page has two kinds of readers. People read it in a browser. Machines read it too. Search engine crawlers decide whether the page appears in results at all. Link preview bots decide what shows up when someone shares the link on WhatsApp or LinkedIn. Each rendering pattern hands these machines a different first copy of the page. **SEO and rendering choices** is about making sure that copy holds the real content and the right title and links a crawler can follow.

![A person sees a client rendered page after its JavaScript runs while a Google crawler sees it after a wait in a queue and a link preview bot sees an empty shell. A server rendered page gives all three the content and title and image on the first fetch](../images/seo-and-rendering-choices/overview.png)

*The same URL looks very different to each reader depending on where the HTML was built.*

This lesson explains how crawlers read a page and what each rendering pattern gives them. It lists the signals that must sit in the HTML and the single page app habits that hide content from search. You will read how a coaching institute in Kota vanished from search after a rebuild and how it came back. A demo then reads two versions of the same page the way a bot does.

---

## 1. Understanding SEO and Rendering

These terms come up in every conversation between frontend and search teams.

- **Crawler:** A program that fetches pages and follows their links to find more pages. Google's crawler is called Googlebot.
- **Indexing:** Storing what a page is about so it can show up in search results.
- **Rendering for search:** Running a page's JavaScript to see its final content. Google does this in a later step with a recent version of Chromium.
- **Link preview bot:** A program that fetches a shared link and reads its title and description and image to build a preview card.
- **Open Graph tags:** Meta tags such as `og:title` and `og:image` that preview bots read.
- **Canonical URL:** The one address you want search engines to treat as the main copy of a page.
- **Soft 404:** A page that says not found but returns status 200 so it looks like a real page.

> 💡 **Think of It Like This**
> 
> Picture the team that prints a business directory for a town. A surveyor walks down each lane and writes down what every shop's signboard says. Name and trade and phone number.
> 
> One shop keeps its board blank and hangs the real board only after a customer steps inside. The surveyor lists it as an empty shop. The biggest directory sends a second team weeks later that walks inside and looks around. That shop does get listed properly but only after the wait. A friend who sends you a photo of the shop front shows you only the blank board.
> 
> **The signboard is the HTML the server sends. The surveyor is a crawler on its first fetch. The second team is Google rendering the JavaScript later. The friend with the photo is a link preview bot that never steps inside.**

---

## 2. How a Search Engine Reads a Page

Google describes its work on a page in three stages. It crawls the page and then renders it and then indexes it.

![The crawler fetches the URL and reads the HTML and finds links which go back to the crawler. The page then waits in the render queue until Chromium runs the JavaScript. Links found after rendering also go back to the crawler and the rendered page is indexed](../images/seo-and-rendering-choices/pipeline.png)

*Links in the HTML are found at once. Links that only appear after rendering wait for the queue.*

Google says a page may sit in the render queue for a few seconds or longer. Links and text in the server HTML are found on the first pass. Anything that appears only after JavaScript runs waits for the second.

- Google does not click buttons on your page to reveal content.
- It starts every page with empty cookies and storage so content that depends on an earlier visit is missing.
- It cannot render a page properly if `robots.txt` blocks the scripts or CSS that page needs.
- Not every crawler runs JavaScript and most link preview bots read only the raw server response.

---

## 3. What Each Pattern Hands the Crawler

The rendering patterns from this module differ most in what the first HTML holds.

| Pattern | First HTML Holds | Search Risk | Good For |
|---|---|---|---|
| Client rendering | An empty root element and script tags | Content waits for rendering and preview bots see nothing | Pages behind a login |
| Server rendering | Full content built per request | Slow responses can make crawlers fetch fewer pages | Pages that change often such as search results |
| Static generation | Full content built at deploy time | Content stays stale until the next build | Blogs and docs and course pages |
| Incremental regeneration | Full content refreshed in the background | A short window of stale content | Large catalogues |
| Streaming SSR | A shell first and the rest later in the same response | Late chunks need scripts to slot into place | Pages with one slow section |

With streaming keep the title and meta tags in the shell so every reader gets them first. The question that picks a pattern for search is simple.

![If strangers should not find or share the page client rendering is fine. If they should and the page does not change per request use static or ISR built HTML. If it changes per request render it on the server](../images/seo-and-rendering-choices/choose.png)

*Ask who needs to read the page before you pick how to build it.*

---

## 4. Signals That Belong in the First HTML

Some parts of a page matter to machines far more than to people. Put them in the server response itself.

```html
<head>
  <title>NEET 2027 Repeater Batch | Kota coaching</title>
  <meta name="description" content="Daily doubt sessions and weekly all India tests. Classes start in June.">
  <link rel="canonical" href="https://example.com/courses/neet-2027-repeater">
  <meta property="og:title" content="NEET 2027 Repeater Batch">
  <meta property="og:image" content="https://example.com/posters/neet-2027.jpg">
  <script type="application/ld+json">{"@context":"https://schema.org","@type":"Course","name":"NEET 2027 Repeater Batch"}</script>
</head>
```

1. **Title and description.** Unique for every page. They often become the text of the search result.
2. **Canonical link.** Points every copy of the page such as one with tracking parameters to the main URL.
3. **Open Graph tags.** Give preview bots a title and an image with a full URL.
4. **Structured data.** A JSON block that describes the page in a shared vocabulary from schema.org.
5. **Real links.** Navigation built from anchor elements with an href that a crawler can follow.
6. **Correct status codes.** A 404 for a missing page and a 301 for a page that moved.

Google can read a title that JavaScript sets after rendering. Preview bots cannot. Putting these signals in the server HTML works for every reader.

> **Golden Rule**
> 
> If a page should be found or shared then its content and its title must be in the HTML the server sends. Keep client rendering for what lives behind a login.

---

## 5. Single Page App Habits That Hide Content

Most search problems in single page apps come from a few habits. Each one has a plain fix.

| Habit | What the Crawler Gets | Fix |
|---|---|---|
| Routes in the hash such as /#/courses | One page at the root URL | Use real paths with the History API |
| Buttons with click handlers for navigation | No link to follow | Use anchor elements with href and let the router intercept the click |
| Not found shown by the client with status 200 | A soft 404 | Return a real 404 from the server or add a noindex meta tag |
| More items load on scroll with no URL | Only the first batch | Give each batch a page URL and link to it |
| One title for every route | Many pages that look the same | Set a unique title and description per route |

Some teams serve a prerendered copy only to bots and the normal app to people. Google calls this dynamic rendering a workaround and recommends server rendering or static rendering instead. Speed counts as well because Google uses Core Web Vitals in ranking. Those get a module of their own later.

- **Pages That Need Search**: Home and course pages and blog posts and results pages. Build them on the server or at deploy time with full head tags.
- **Pages That Do Not**: Dashboards and test attempts and settings behind a login. Crawlers never see them so client rendering works well.

---

## 6. A Real Story: The Coaching Institute That Vanished From Search

Kota is known across India for coaching students for engineering and medical entrance exams. A mid sized institute there rebuilt its website as one React single page app. The same app served the public course pages and the student portal with its test series.

Two months later director Devendra Meena noticed that new admissions enquiries had dropped. Searches for the institute's batches showed old pages from other sites instead. Parents shared course links in WhatsApp groups and saw a blank card with the word Loading. Frontend developer Ruchi Hada opened the raw HTML of a course page. Every URL returned the same shell with that one title and an empty root div.

Search Console added more bad news. Pages for batches that had ended showed up as soft 404s because the app printed batch not found with status 200. The course list used buttons with click handlers so crawlers found almost no links between pages.

> 💡 **Step by Step**
> 
> - Ruchi split the site in two. Home and courses and faculty and results and blog became static pages built at deploy time.
> - The student portal stayed a client rendered app behind the login.
> - Every public page got its own title and description and canonical link and Open Graph tags with the batch poster.
> - Course cards became real links that the router still handled without a full reload.
> - Old batch URLs now sent a 301 to the current batch and removed pages returned 404.
> - The results page listed toppers in the HTML instead of loading them after a click.
> - A sitemap listing every public page went to Search Console.

![With one app for every page the first fetch showed the title Loading and WhatsApp showed a blank card. Navigation used buttons and old batch URLs gave soft 404s. With static public pages the first fetch showed the batch name and WhatsApp showed the name and poster. Navigation used real links and old URLs gave a 301 or a 404](../images/seo-and-rendering-choices/story.png)

*Same content and same design. Only the HTML the server sent had changed.*

Course pages came back into search results over the next few weeks. Shared links showed the poster again and enquiries recovered before the next admission season. The portal never needed to change.

---

## 7. Read a Page Like a Bot in Code

This demo serves one course page in two ways. It reads each version like a preview bot and like a crawler on its first fetch. It then runs the app as a render queue would and asks both servers for a batch that no longer exists.

The code needs Node.js 18 or newer and uses no packages.

```js
const BATCHES = {
  "neet-2027-repeater": { name: "NEET 2027 Repeater Batch", starts: "June", seats: 120, poster: "https://example.com/posters/neet-2027.jpg" },
  "jee-2028-two-year": { name: "JEE 2028 Two Year Batch", starts: "April", seats: 90, poster: "https://example.com/posters/jee-2028.jpg" },
};

function courseBody(batch) {
  const others = Object.keys(BATCHES).map((slug) => ({ slug, name: BATCHES[slug].name }));
  return [
    `<h1>${batch.name}</h1>`,
    `<p>Classes start in ${batch.starts} with ${batch.seats} seats. Daily doubt sessions and weekly full length tests with all India ranking.</p>`,
    ...others.map((o) => `<a href="/courses/${o.slug}">${o.name}</a>`),
    `<a href="/results">Results</a>`,
  ].join("\n");
}

function spaServer() {
  return { status: 200, html: `<html><head><title>Loading</title></head><body><div id="root"></div><script src="/app.js"></script></body></html>` };
}

function spaApp(path) {
  const batch = BATCHES[path.split("/").pop()];
  if (!batch) return { title: "Not found", body: "<p>Batch not found</p>" };
  const body = courseBody(batch).replace(/<a href="([^"]+)">([^<]+)<\/a>/g, `<button onclick="go('$1')">$2</button>`);
  return { title: batch.name, body };
}

function staticServer(path) {
  const slug = path.split("/").pop();
  const batch = BATCHES[slug];
  if (!batch) return { status: 404, html: `<html><head><title>Page not found</title></head><body><p>Page not found</p></body></html>` };
  const head = [
    `<title>${batch.name} | Kota coaching</title>`,
    `<meta name="description" content="${batch.name} starts in ${batch.starts}">`,
    `<link rel="canonical" href="https://example.com/courses/${slug}">`,
    `<meta property="og:title" content="${batch.name}">`,
    `<meta property="og:image" content="${batch.poster}">`,
  ].join("");
  return { status: 200, html: `<html><head>${head}</head><body>${courseBody(batch)}</body></html>` };
}

const read = (html) => {
  const title = html.match(/<title>(.*?)<\/title>/)?.[1] ?? "none";
  const image = html.match(/property="og:image" content="([^"]+)"/)?.[1] ?? "none";
  const links = [...html.matchAll(/<a href="([^"]+)"/g)].map((m) => m[1]);
  const body = html.match(/<body>([\s\S]*)<\/body>/)?.[1] ?? "";
  const words = body.replace(/<script[\s\S]*?<\/script>/g, " ").replace(/<[^>]+>/g, " ").split(/\s+/).filter(Boolean).length;
  return { title, image, links, words };
};

function renderQueue(res, path) {
  if (!res.html.includes('id="root"')) return res.html;
  const app = spaApp(path);
  return res.html.replace("<title>Loading</title>", `<title>${app.title}</title>`).replace('<div id="root"></div>', `<div id="root">${app.body}</div>`);
}

function report(label, serve) {
  const path = "/courses/neet-2027-repeater";
  const first = serve(path);
  const firstRead = read(first.html);
  const rendered = read(renderQueue(first, path));
  const missing = serve("/courses/neet-2025-old-batch");
  const missingRendered = read(renderQueue(missing, "/courses/neet-2025-old-batch"));
  console.log(label);
  console.log(`  preview bot      title "${firstRead.title}"  image ${firstRead.image}`);
  console.log(`  crawler fetch    ${firstRead.words} words  ${firstRead.links.length} links to follow`);
  console.log(`  after rendering  ${rendered.words} words  ${rendered.links.length} links to follow  title "${rendered.title}"`);
  const soft = missing.status === 200 ? "  a soft 404" : "";
  console.log(`  old batch URL    status ${missing.status}  page says "${missingRendered.title}"${soft}\n`);
}

report("A. One client rendered app serves every URL", spaServer);
report("B. Public pages built as static HTML", staticServer);
```

Save the file as read_like_bot.mjs and run `node read_like_bot.mjs` in a terminal.

```plaintext
A. One client rendered app serves every URL
  preview bot      title "Loading"  image none
  crawler fetch    0 words  0 links to follow
  after rendering  33 words  0 links to follow  title "NEET 2027 Repeater Batch"
  old batch URL    status 200  page says "Not found"  a soft 404

B. Public pages built as static HTML
  preview bot      title "NEET 2027 Repeater Batch | Kota coaching"  image https://example.com/posters/neet-2027.jpg
  crawler fetch    33 words  3 links to follow
  after rendering  33 words  3 links to follow  title "NEET 2027 Repeater Batch | Kota coaching"
  old batch URL    status 404  page says "Page not found"
```

Here is what each part of the code does.

1. **BATCHES.** Two course batches with their start month and poster.
2. **spaServer and spaApp.** The server returns one shell for every URL. The app fills it in the browser and uses buttons for links.
3. **staticServer.** Returns full HTML with head tags for known batches and a real 404 for unknown ones.
4. **read.** Pulls out the title and image and links and word count the way a bot would.
5. **renderQueue.** Runs the app on a shell page to show what a rendering crawler sees later.

The client rendered version gives the preview bot the title Loading and no image. The crawler finds no words and no links until rendering. Even then it finds no links because the app used buttons. The old batch returns status 200 with a not found message. The static version gives every reader the same 33 words and 3 links and returns a real 404.

Try these changes yourself.

1. Make spaApp keep anchor elements and see the links appear after rendering.
2. Add an og:image to the shell and notice that every page now shares one image.
3. Return status 410 for removed batches in staticServer.

---

## 8. Common Mistakes

These mistakes keep good pages out of search.

- Serving public marketing pages from a client rendered app.
- Using one title and one preview image for every route.
- Building navigation from buttons and click handlers.
- Returning status 200 for pages that do not exist.
- Blocking script or CSS folders in robots.txt.
- Loading important text only after a click or a scroll.

---

## 9. Interview Questions

These questions check whether you can connect rendering to search.

| Question | Short Answer |
|---|---|
| Does Google run JavaScript? | Yes. It renders pages later with a recent Chromium but the page may wait in a queue first. |
| Why do WhatsApp previews break on client rendered pages? | Preview bots read only the server HTML and the shell has no real title or image. |
| Which rendering patterns suit public pages? | Static generation and incremental regeneration and server rendering. |
| What is a soft 404? | A page that says not found but returns status 200. |
| Why use anchor elements for navigation? | Crawlers follow href links and do not click buttons. |
| Is serving a prerendered copy only to bots a good plan? | Google calls it a workaround and recommends server or static rendering instead. |
| Where should the title go when you stream? | In the shell so every reader gets it first. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Crawlers and preview bots judge a page by its server HTML first.
- Google renders JavaScript later but most preview bots never run it.
- Public pages need content and head tags in the server HTML.
- Use real links and real status codes and unique titles.
- Pages behind a login can stay client rendered.
- Dynamic rendering is a workaround and not a plan.

The next lesson **Rendering Above the Fold First** shows how to get the part of the page the user sees first onto the screen before the rest.
