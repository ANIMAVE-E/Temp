# Translating Dynamic Content

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/translating-dynamic-content

Your translators can only translate what lives in the code. Most of what users read arrives later from a database or a CMS or another user.

![Four kinds of dynamic content on the left with who translates each one on the right](../images/translating-dynamic-content/overview.png)

*Each kind of content needs its own owner for translation.*

This lesson builds on **Translation Keys and Message Formats** and moves past static strings. It covers locale negotiation and data modelling and error codes and user content and caching and SEO and ends with a Node demo.

---

## 1. Understanding the Terms

These words come up whenever content leaves the code.

- **Dynamic content:** Text that comes from data and not from the frontend bundle. Products and banners and reviews are examples.
- **Locale negotiation:** Picking the best language the server has from the list the user prefers.
- **Fallback chain:** The ordered list of locales to try when a translation is missing.
- **User generated content:** Reviews and chat messages and questions written by users in their own language.
- **hreflang:** A link that tells search engines which URL holds which language of a page.

> 💡 **Think of It Like This**
> 
> Picture a guide at a big temple in Madurai who meets pilgrims from every state. He first asks which language they prefer. If he speaks it he explains in it. If not he moves to Hindi and then to English.
> 
> The visitor book is different. When a pilgrim asks what a Telugu note says he reads it out and clearly says he is translating it. He never claims he wrote it.
> 
> **The guide doing negotiation with fallback is your API. The visitor book is user content that you may translate but must label.**

---

## 2. Ask the API for the Right Language

The server should return content that is already localised.

The browser sends `Accept-Language` with weights such as `hi-IN,hi;q=0.9,en;q=0.8`. The server picks the best match it has. A logged in user may also have a saved language and the app can pass it as a `locale` query parameter. The reply carries `Content-Language` so the frontend knows what it got. It also sends `Vary: Accept-Language` so caches keep one copy per language.

![The server sorts the browser language list by weight and picks the first available match or falls back to English](../images/translating-dynamic-content/negotiate.png)

*Always end the chain with a fallback locale that is fully translated.*

---

## 3. Modelling Translations in Data

Translated fields need a home in the database.

| Approach | Shape | Good for |
|---|---|---|
| Translations table | Rows keyed by product id and locale | Many locales and translator workflows |
| JSON field per locale | `name: { en, hi, or }` on the product | Few locales and simple reads |
| Separate entry per locale | One CMS entry for each language | Pages that differ a lot by market |

Keep prices and stock and ids outside the translated part. Only words change per locale. When a row is missing the API walks the fallback chain and still returns something readable.

---

## 4. Error Codes and Notifications

A server that writes English sentences forces English on every user.

Return a stable code such as `OUT_OF_STOCK` with params like the count and the item. The frontend keeps a message for each code in its normal catalog and fills in the params. Logs and analytics also become easier because codes never change wording.

![The server sends an error code with params and the frontend fills them into a sentence for the user locale](../images/translating-dynamic-content/errors.png)

*The server says what happened and the frontend says it in the right words.*

Emails and push notifications are built away from the browser. Store the language on the user profile and let the sender render each message in that language.

> **Golden Rule**
> 
> Golden Rule: The backend sends facts and codes. The frontend or the sender turns them into sentences for one locale.

---

## 5. CMS Content and User Content

Editors and users create text in very different ways.

A good CMS keeps one entry per locale with a publishing workflow. The English banner can go live while the Tamil copy waits for review. The frontend shows the fallback until the translated entry is published.

Reviews and chat are written in the writer's own language. Machine translation helps readers but it must never replace the text silently. Show a small label that says translated from Hindi and a see original toggle. Store the original and cache translations per target locale.

---

## 6. Caching and SEO per Locale

Shared caches and search engines can undo all the work above.

![Four delivery concerns on the left with the safe design for each on the right](../images/translating-dynamic-content/delivery.png)

*Locale must travel with the URL or the cache key everywhere.*

If the CDN cache key ignores locale then the first visitor decides the language for everyone. A Hindi page then reaches a Tamil user. Give each locale its own URL like `/hi/` or a subdomain and add hreflang links between them. Do not redirect by IP address because travellers and search crawlers end up stuck in one language.

Sorting needs care too. Use `Intl.Collator` with the user locale because each language orders letters its own way. When the language of user text is known set the `lang` attribute. Use `dir="auto"` so Urdu or Arabic reviews flow in the right direction.

---

## 7. A Real Story: The Lamp Store That Spoke the Wrong Language

A small company in Dhenkanal in Odisha sells Dhokra brass lamps and figures online to buyers across India.

Frontend lead Tapas Mallick owned the product pages. Engineer Prangya Parida built checkout and content lead Gyanaranjan Samal ran the CMS and buyer reviews.

> 💡 **Step by Step**
> 
> - Buyers in Chennai saw lamp names in Hindi. The CDN had stored the first Hindi reply and served it to everyone.
> - Tapas added the locale to the cache key and turned on `Vary` at the origin.
> - Checkout showed English stock errors inside a Hindi screen. The API sent ready made sentences.
> - Prangya switched the API to error codes with params and moved the sentences into the frontend catalog.
> - Buyers complained that some reviews read strangely. Machine translation had replaced them silently.
> - Gyanaranjan added a translated label and a see original toggle. Complaints stopped within a week.

![Three translation problems in the Dhenkanal craft store with what buyers saw and what the team changed](../images/translating-dynamic-content/story.png)

*Each fix kept the language choice explicit.*

---

## 8. Negotiating a Product Locale in Node

This Node.js 18 script needs no packages. It parses the header and picks a locale and translates an error code and sorts names.

```js
const products = {
  p101: {
    price: 2499,
    translations: {
      en: { name: "Dhokra Elephant Lamp", description: "Hand cast brass lamp from Odisha." },
      hi: { name: "ढोकरा हाथी दीपक", description: "ओडिशा का हाथ से ढला पीतल का दीपक।" },
      or: { name: "ଢୋକରା ହାତୀ ଦୀପ", description: "ଓଡ଼ିଶାର ହାତ ତିଆରି ପିତଳ ଦୀପ।" },
    },
  },
};

const errors = {
  en: { OUT_OF_STOCK: "Only {count} left of {item}.", PINCODE_UNSERVED: "We do not deliver to {pincode} yet." },
  hi: { OUT_OF_STOCK: "{item} के केवल {count} बचे हैं।", PINCODE_UNSERVED: "{pincode} पर अभी डिलीवरी नहीं है।" },
};

const FALLBACK = "en";

const parseAcceptLanguage = (header) =>
  header
    .split(",")
    .map((part, index) => {
      const [tag, ...params] = part.trim().split(";");
      const q = params.find((p) => p.trim().startsWith("q="));
      return { tag: tag.trim().toLowerCase(), q: q ? Number(q.trim().slice(2)) : 1, index };
    })
    .filter((x) => x.tag && x.q > 0)
    .sort((a, b) => b.q - a.q || a.index - b.index);

const negotiate = (header, available) => {
  const chain = [];
  for (const { tag } of parseAcceptLanguage(header)) {
    const base = tag.split("-")[0];
    for (const candidate of [tag, base]) {
      if (available.includes(candidate) && !chain.includes(candidate)) chain.push(candidate);
    }
  }
  if (!chain.includes(FALLBACK)) chain.push(FALLBACK);
  return chain;
};

const getProduct = (id, header) => {
  const product = products[id];
  const available = Object.keys(product.translations);
  const chain = negotiate(header, available);
  const locale = chain[0];
  return {
    headers: { "Content-Language": locale, Vary: "Accept-Language" },
    body: { id, price: product.price, ...product.translations[locale] },
    chain,
  };
};

const translateError = (error, locale) => {
  const table = errors[locale] || errors[FALLBACK];
  const template = table[error.code] || errors[FALLBACK][error.code];
  return template.replace(/\{(\w+)\}/g, (m, key) => String(error.params[key] ?? m));
};

const cacheKey = (path, locale) => `${locale}:${path}`;

const requests = [
  "hi-IN,hi;q=0.9,en;q=0.8",
  "ta-IN,ta;q=0.9,en-GB;q=0.7",
  "or;q=0.6,hi;q=0.9",
  "fr-FR",
];

console.log("Product p101 per Accept-Language header");
for (const header of requests) {
  const res = getProduct("p101", header);
  console.log("  " + header.padEnd(28) + "chain " + res.chain.join(" > "));
  console.log("    Content-Language: " + res.headers["Content-Language"] + "  Vary: " + res.headers.Vary);
  console.log("    " + res.body.name + "  Rs " + res.body.price);
  console.log("    cache key " + cacheKey("/api/products/p101", res.headers["Content-Language"]));
}
console.log("");

const apiError = { code: "OUT_OF_STOCK", params: { count: 2, item: "Dhokra Elephant Lamp" } };
console.log("API error " + JSON.stringify(apiError));
for (const locale of ["en", "hi", "ta"]) {
  console.log("  " + locale + "  " + translateError(apiError, locale));
}
const pinError = { code: "PINCODE_UNSERVED", params: { pincode: "759001" } };
console.log("  hi  " + translateError(pinError, "hi"));
console.log("");

const names = ["Zoya", "Ärla", "Adil", "Örjan", "Oscar"];
for (const locale of ["de", "sv"]) {
  const sorted = [...names].sort(new Intl.Collator(locale).compare);
  console.log("Sorted for " + locale + ": " + sorted.join(", "));
}
```

Save it as locale.mjs and run `node locale.mjs` to see this output.

```plaintext
Product p101 per Accept-Language header
  hi-IN,hi;q=0.9,en;q=0.8     chain hi > en
    Content-Language: hi  Vary: Accept-Language
    ढोकरा हाथी दीपक  Rs 2499
    cache key hi:/api/products/p101
  ta-IN,ta;q=0.9,en-GB;q=0.7  chain en
    Content-Language: en  Vary: Accept-Language
    Dhokra Elephant Lamp  Rs 2499
    cache key en:/api/products/p101
  or;q=0.6,hi;q=0.9           chain hi > or > en
    Content-Language: hi  Vary: Accept-Language
    ढोकरा हाथी दीपक  Rs 2499
    cache key hi:/api/products/p101
  fr-FR                       chain en
    Content-Language: en  Vary: Accept-Language
    Dhokra Elephant Lamp  Rs 2499
    cache key en:/api/products/p101

API error {"code":"OUT_OF_STOCK","params":{"count":2,"item":"Dhokra Elephant Lamp"}}
  en  Only 2 left of Dhokra Elephant Lamp.
  hi  Dhokra Elephant Lamp के केवल 2 बचे हैं।
  ta  Only 2 left of Dhokra Elephant Lamp.
  hi  759001 पर अभी डिलीवरी नहीं है।

Sorted for de: Adil, Ärla, Örjan, Oscar, Zoya
Sorted for sv: Adil, Oscar, Zoya, Ärla, Örjan
```

The Tamil buyer falls back to English because no Tamil row exists. Swedish places names with umlauts after Z while German keeps them beside the plain vowel.

---

## 9. Common Mistakes

These show up in most first versions of a multilingual store.

- **English error sentences from the API.** Users see mixed languages on one screen.
- **Cache keys without locale.** One visitor picks the language for everyone.
- **Silent machine translation.** Readers lose trust in reviews they cannot verify.
- **Redirecting by IP address.** Travellers and crawlers cannot reach other languages.

---

## 10. Interview Questions

Panels ask these when a design serves users in many languages.

| Question | Short Answer |
|---|---|
| How does the API pick a language? | It reads the header weights or a saved preference and walks a fallback chain. |
| How do you store product translations? | A table keyed by product id and locale or a JSON field per locale. |
| What should an API error contain? | A stable code plus params that the frontend turns into a sentence. |
| How do you show a translated review? | With a translated label and a toggle to see the original. |
| How do you avoid serving the wrong language from a CDN? | Put the locale in the URL or cache key and send Vary. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Dynamic content needs translation outside the code bundle.
- Negotiate the locale from the header or profile and always keep a fallback.
- Store translations per entity and locale and keep prices outside them.
- Send error codes with params and never ready made English text.
- Label machine translated user content and keep the original one tap away.
- Give each locale its own URL and cache key with hreflang links.

The next lesson is **Fonts and Layout for Many Languages**.
