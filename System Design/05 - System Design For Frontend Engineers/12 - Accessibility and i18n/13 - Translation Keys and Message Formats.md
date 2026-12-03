# Translation Keys and Message Formats

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/translation-keys-and-message-formats

A button that says Pay now in the JSX is stuck in one language. Every user facing string must live outside the component so a translator can replace it. Naming and writing them well decides how fast a second language ships.

![Four jobs done in the component on the left and four things kept in the translation catalog on the right](../images/translation-keys-and-message-formats/overview.png)

*Components ask for a key and the catalog holds whole sentences per locale.*

This lesson covers keys and catalogs and why gluing fragments fails. Then it explains ICU MessageFormat and the translator workflow and fallback chains with a Node demo.

---

## 1. Understanding the Terms

These words come up the moment strings leave the code.

- **Translation key:** A stable id like `checkout.payButton` that the code looks up.
- **Catalog:** A file that maps keys to messages for one locale and one namespace.
- **Message:** A whole sentence with placeholders that a translator can reorder.
- **ICU MessageFormat:** A standard syntax for placeholders and plural and select branches.
- **Fallback chain:** The list of locales tried in order when a key is missing.
- **TMS:** A translation management system where translators work on the strings.

> 💡 **Think of It Like This**
> 
> Think about the classified ads desk of a district newspaper in Mysuru that prints a Kannada edition and an English edition. A family books a notice for a lost cow with one order slip.
> 
> The slip has fields for the owner name and the village and the reward. The Kannada clerk writes the full notice in proper Kannada order and drops the fields in. Nobody cuts English words and pastes them into the Kannada page.
> 
> **The slip number is the translation key. The fields are placeholders. Each edition writing its own whole sentence is ICU MessageFormat.**

---

## 2. Choosing Translation Keys

Teams pick between two styles and each has a cost.

Semantic keys such as `checkout.payButton` describe where a string lives. English text keys use the sentence itself as the id. They read well in code but a small copy edit creates a new key and drops every translation.

![Semantic namespaced keys compared with using the English sentence as the key across four trade offs](../images/translation-keys-and-message-formats/keys.png)

*Semantic keys survive copy edits and English keys read well in code.*

Most product teams pick semantic keys. Store them as one JSON file per locale and namespace so each page loads only its own strings.

```bash
locales/en/checkout.json
locales/en/cart.json
locales/hi/checkout.json
locales/hi/cart.json
```

---

## 3. Never Glue Fragments Together

Word order changes between languages so fragments fail.

A line like `t("youHave") + n + t("items")` works in English. Hindi puts the verb at the end and Japanese puts the count before a counter word. Always send one whole message with placeholders.

> **Golden Rule**
> 
> Golden Rule: One sentence is one key. Pass values in as named placeholders and let the translator decide where they sit.

---

## 4. ICU MessageFormat

ICU gives one syntax that every major library understands.

![Four ICU argument types with what each one picks](../images/translation-keys-and-message-formats/icu.png)

*Every ICU argument either drops in a value or picks a branch.*

A simple argument looks like `{name}`. A plural argument matches exact values like `=0` first. Then it uses the category from `Intl.PluralRules` that **Internationalization, Plurals and RTL** explained. Inside a branch the `#` sign prints the formatted count. Select picks a branch by a word like a role and always needs an `other` branch.

```js
const messages = {
  "cart.summary": "{name}, you have {count, plural, =0 {no items} one {# item} other {# items}} in your cart.",
  "order.rank": "Your {rank, selectordinal, one {#st} two {#nd} few {#rd} other {#th}} order this month",
  "review.thanks": "{role, select, seller {{count, plural, one {# buyer} other {# buyers}} rated your shop} other {Thanks for rating}}",
  "order.placed": "Placed on {when, date, medium} for {total, number, ::currency/INR}",
};
```

The third message nests a plural inside a select. Number and date arguments format values for the locale. The next lesson covers those formats in depth.

---

## 5. Libraries at a Glance

You rarely write the formatter yourself.

| Library | Message syntax | Good fit |
|---|---|---|
| FormatJS with react intl | ICU built in | React apps that want the standard |
| i18next | Own syntax or ICU through a plugin | Large apps with many namespaces |
| Lingui | ICU with macros compiled at build | Small bundles and text in code |

---

## 6. Context and the Translator Workflow

Translators see a string with no screen around it.

Add a description to every message. Book could be a verb on a button or a noun in a list. Add a character limit for tight buttons and attach a screenshot. An extraction tool collects messages and descriptions from the code into the base catalog. CI then fails when a locale lacks a key.

![From a developer adding a key through extraction and a CI check to translators in a TMS and back into a release](../images/translation-keys-and-message-formats/workflow.png)

*Strings flow from code to translators and back with checks on the way.*

Crowdin and Lokalise and Phrase are common TMS choices. They sync with the repo and keep translation memory.

---

## 7. Fallbacks and Pseudo Localisation

Some key will always be missing on release day.

Look it up along a chain such as `hi-IN` then `hi` then `en`. If the key is missing everywhere show it and log it so the gap gets fixed. A pseudo locale accents and stretches every catalog string. Any plain English left on screen was hard coded.

---

## 8. A Real Story: The Spice Store Launch

A small startup in Madikeri sells Coorg coffee and pepper online. It planned a Kannada and Hindi launch before the harvest season.

Frontend lead Anuja Ponnappa owned the i18n setup. Engineer Keshav Muthanna moved the strings and QA lead Dechamma Bopanna worked with the translators.

> 💡 **Step by Step**
> 
> - Keshav built the Hindi cart line from three fragments. Dechamma saw the verb stuck in the middle of the sentence.
> - Anuja replaced it with one ICU message that held a plural branch.
> - The Kannada Book button came back as the word for a printed book. Keshav added a description and a screenshot and the translator fixed it.
> - A long Kannada label cut off on small phones. Anuja set a character limit on every button key.
> - After one release an offer banner showed English on Kannada screens. The developer had typed the text into the JSX.
> - Keshav added an extraction step and a CI key check. A pseudo locale now runs in every preview build.

![Three problems in the Madikeri spice store with what users saw and what the team changed](../images/translation-keys-and-message-formats/story.png)

*Whole messages and context fixed what word swaps never could.*

---

## 9. A Tiny ICU Formatter in Node

This Node.js 18 script needs no packages. It parses a small ICU subset and formats one cart message in English and Hindi. It also walks a fallback chain and compares glued fragments with a whole message and checks for missing keys.

```js
const parse = (src) => {
  let i = 0;
  const readText = (inPlural) => {
    const nodes = [];
    let buf = "";
    while (i < src.length && src[i] !== "}") {
      if (src[i] === "{") {
        if (buf) nodes.push({ type: "text", value: buf });
        buf = "";
        nodes.push(readArg());
      } else if (src[i] === "#" && inPlural) {
        if (buf) nodes.push({ type: "text", value: buf });
        buf = "";
        nodes.push({ type: "hash" });
        i++;
      } else {
        buf += src[i++];
      }
    }
    if (buf) nodes.push({ type: "text", value: buf });
    return nodes;
  };
  const readWord = () => {
    while (src[i] === " ") i++;
    let w = "";
    while (i < src.length && !" ,{}".includes(src[i])) w += src[i++];
    while (src[i] === " ") i++;
    return w;
  };
  const readArg = () => {
    i++;
    const name = readWord();
    if (src[i] === "}") {
      i++;
      return { type: "arg", name };
    }
    i++;
    const kind = readWord();
    i++;
    const options = {};
    while (src[i] !== "}") {
      const key = readWord();
      i++;
      options[key] = readText(kind === "plural");
      i++;
      while (src[i] === " ") i++;
    }
    i++;
    return { type: kind, name, options };
  };
  return readText(false);
};

const format = (msg, values, locale) => {
  const run = (nodes, count) =>
    nodes
      .map((n) => {
        if (n.type === "text") return n.value;
        if (n.type === "hash") return new Intl.NumberFormat(locale).format(count);
        if (n.type === "arg") return String(values[n.name]);
        const v = values[n.name];
        if (n.type === "plural") {
          const exact = n.options["=" + v];
          const cat = new Intl.PluralRules(locale).select(v);
          return run(exact ?? n.options[cat] ?? n.options.other, v);
        }
        if (n.type === "select") return run(n.options[v] ?? n.options.other, count);
        return "";
      })
      .join("");
  return run(parse(msg));
};

const catalogs = {
  en: {
    "cart.summary": "{name}, you have {count, plural, =0 {no items} one {# item} other {# items}} in your cart.",
    "cart.greeting": "{role, select, seller {Welcome back to your shop} other {Welcome back}}",
    "checkout.payButton": "Pay now",
    "checkout.codNote": "Cash on delivery is available.",
  },
  hi: {
    "cart.summary": "{name}, आपकी कार्ट में {count, plural, =0 {कोई सामान नहीं है} one {# सामान है} other {# सामान हैं}}।",
    "cart.greeting": "{role, select, seller {अपनी दुकान में फिर से स्वागत है} other {फिर से स्वागत है}}",
    "checkout.payButton": "अभी भुगतान करें",
  },
  "hi-IN": {
    "checkout.payButton": "अभी पेमेंट करें",
  },
};

const chainFor = (locale) => {
  const chain = [locale];
  if (locale.includes("-")) chain.push(locale.split("-")[0]);
  if (!chain.includes("en")) chain.push("en");
  return chain;
};

const t = (locale, key, values = {}) => {
  for (const loc of chainFor(locale)) {
    const msg = catalogs[loc]?.[key];
    if (msg !== undefined) return { text: format(msg, values, loc), from: loc };
  }
  return { text: key, from: "missing" };
};

console.log("Same cart message in two locales");
for (const loc of ["en", "hi"]) {
  for (const count of [0, 1, 3]) {
    console.log(`${loc} count=${count}: ${t(loc, "cart.summary", { name: "Anuja", count }).text}`);
  }
}

console.log("");
console.log("Select on role");
for (const role of ["seller", "buyer"]) {
  console.log(`en role=${role}: ${t("en", "cart.greeting", { role }).text}`);
}

console.log("");
console.log("Fallback chain for hi-IN: " + chainFor("hi-IN").join(" > "));
for (const key of ["checkout.payButton", "cart.greeting", "checkout.codNote", "checkout.upiHint"]) {
  const r = t("hi-IN", key, { role: "buyer" });
  console.log(`${key.padEnd(19)} from ${r.from.padEnd(7)} ${r.text}`);
}

console.log("");
console.log("Concatenation bug vs whole message");
const fragments = { en: ["You have ", " items"], hi: ["आपके पास है ", " सामान"] };
for (const loc of ["en", "hi"]) {
  console.log(`${loc} glued: ${fragments[loc][0]}${3}${fragments[loc][1]}`);
}
const whole = { en: "You have {count, plural, one {# item} other {# items}}", hi: "आपके पास {count} सामान हैं" };
for (const loc of ["en", "hi"]) {
  console.log(`${loc} ICU:   ${format(whole[loc], { count: 3 }, loc)}`);
}

console.log("");
console.log("Missing key check against en");
const base = Object.keys(catalogs.en);
const lacks = base.filter((k) => !(k in catalogs.hi));
const extra = Object.keys(catalogs.hi).filter((k) => !base.includes(k));
console.log(`hi missing: ${lacks.join(" ") || "none"}`);
console.log(`hi extra:   ${extra.join(" ") || "none"}`);
console.log(lacks.length > 0 ? `CI result: FAIL with ${lacks.length} missing key` : "CI result: PASS");
```

Save it as messages.mjs and run `node messages.mjs` to see this output.

```plaintext
Same cart message in two locales
en count=0: Anuja, you have no items in your cart.
en count=1: Anuja, you have 1 item in your cart.
en count=3: Anuja, you have 3 items in your cart.
hi count=0: Anuja, आपकी कार्ट में कोई सामान नहीं है।
hi count=1: Anuja, आपकी कार्ट में 1 सामान है।
hi count=3: Anuja, आपकी कार्ट में 3 सामान हैं।

Select on role
en role=seller: Welcome back to your shop
en role=buyer: Welcome back

Fallback chain for hi-IN: hi-IN > hi > en
checkout.payButton  from hi-IN   अभी पेमेंट करें
cart.greeting       from hi      फिर से स्वागत है
checkout.codNote    from en      Cash on delivery is available.
checkout.upiHint    from missing checkout.upiHint

Concatenation bug vs whole message
en glued: You have 3 items
hi glued: आपके पास है 3 सामान
en ICU:   You have 3 items
hi ICU:   आपके पास 3 सामान हैं

Missing key check against en
hi missing: checkout.codNote
hi extra:   none
CI result: FAIL with 1 missing key
```

Hindi puts a count of 1 in the one category and `=0` wins before any category. The glued Hindi line puts the verb too early. The missing key check fails the build before users see English.

---

## 10. Common Mistakes

These appear in almost every first i18n pass.

- **Concatenating translated pieces.** Word order breaks in Hindi and Japanese.
- **English sentences as keys.** A typo fix throws away every translation.
- **No context for translators.** Short words like Book or Open get the wrong meaning.
- **Silent missing keys.** Without a CI check the gap shows up only in production.

---

## 11. Interview Questions

Panels ask these when a design must ship in many languages.

| Question | Short Answer |
|---|---|
| Semantic keys or English text keys? | Semantic keys survive copy edits. English keys break on every edit. |
| Why not concatenate translated strings? | Word order differs by language. Use one message with named placeholders. |
| What does ICU MessageFormat give you? | Placeholders plus plural and select and selectordinal branches in one syntax. |
| What happens when a key is missing? | Walk the fallback chain to the base locale and log the key. CI should catch it first. |
| How do you find hard coded strings? | Run a pseudo locale and look for plain English on screen. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Keep every user facing string out of the components.
- Prefer semantic namespaced keys and one JSON file per locale and namespace.
- Send whole messages with placeholders and never glue fragments.
- ICU handles simple arguments and plural and select and selectordinal.
- Extract messages and fail CI on missing keys.
- Fall back from region to language to English and test with a pseudo locale.

The next lesson is **Date, Time and Number Formatting**.
