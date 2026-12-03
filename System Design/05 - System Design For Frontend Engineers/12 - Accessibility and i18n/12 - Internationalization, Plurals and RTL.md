# Internationalization, Plurals and RTL

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/internationalization-plurals-and-rtl

India has twenty two scheduled languages and more than ten scripts. An English only app leaves most of the country outside. More languages means more than translation because counts change grammar and some scripts run right to left.

![Four internationalization tasks done once on the left with four localization tasks done per locale on the right](../images/internationalization-plurals-and-rtl/overview.png)

*Engineers build the slots once and translators fill them per locale.*

This lesson opens the i18n part of the module. We cover locale tags and plural rules and right to left layout. We finish with pseudo locales and a Node script that prints real plural categories.

---

## 1. Understanding the Terms

These words come up whenever a team adds a second language.

- **Internationalization (i18n):** Building the app so it can be localised.
- **Localization (l10n):** Doing the translation and checks for one locale.
- **Locale:** A language plus an optional region and script. It is written as a BCP 47 tag like `en-IN` or `ta-IN`.
- **CLDR:** The Unicode data set that defines plural rules and formats for each locale.
- **RTL:** Scripts that read right to left. Arabic and Urdu and Hebrew and Persian are the common ones.
- **Pseudo locale:** A fake locale that stretches and accents every string so layout bugs show up early.

> 💡 **Think of It Like This**
> 
> Think about a car plant near Chennai that builds one model for India and for Europe. Indian cars need the steering on the right and European cars need it on the left.
> 
> Engineers design the dashboard so the steering fits on either side. The plant fits the right one per market. Nobody flips the badge on the bonnet.
> 
> **The flexible design is internationalization. Fitting the steering for one market is localization. The badge that stays put is your logo in an RTL layout.**

---

## 2. Locales and the lang Attribute

Every localised page starts with a correct locale tag.

A BCP 47 tag has a language and an optional region. Hindi in India is `hi-IN` and Urdu in India is `ur-IN`. Plain `ar` means Arabic with no region. Put the tag on the root as `<html lang="hi-IN">`. Screen readers pick a voice from it and browsers pick fonts. That is why **Automated Accessibility Testing** flagged a missing lang.

A Hindi page that quotes an English product name should mark that span with `lang="en"` too.

```html
<html lang="hi-IN" dir="ltr">
  <body>
    <p>आपका ऑर्डर <span lang="en">Paracetamol 500</span> भेज दिया गया।</p>
  </body>
</html>
```

---

## 3. Plurals Are Not Just One and Many

English has two plural forms and many languages have more.

CLDR defines six categories called zero and one and two and few and many and other. English uses one and other. Hindi treats both 0 and 1 as one. Arabic uses all six.

![Four language groups with the plural categories each one uses from just other up to all six](../images/internationalization-plurals-and-rtl/plurals.png)

*The number of forms depends on the language.*

So a line like `count === 1 ? "item" : "items"` breaks the moment a second language arrives. Ask the platform for the category and look up the form a translator wrote for it.

```js
const rules = new Intl.PluralRules("ar");
rules.select(0);
rules.select(2);
rules.select(11);

const ordinal = new Intl.PluralRules("en", { type: "ordinal" });
const suffix = { one: "st", two: "nd", few: "rd", other: "th" };
const label = (n) => n + suffix[ordinal.select(n)];
```

The first three calls return zero and two and many. The `ordinal` type handles ranks and gets 11th and 21st right.

> **Golden Rule**
> 
> Golden Rule: Never decide a plural form with an if on the count. Ask `Intl.PluralRules` for the category and let translators supply a string for every category their language uses.

---

## 4. Right to Left Layout

Urdu users in India expect the whole screen to read from the right.

![From the chosen locale decide the direction then set dir and lang and let logical properties flip the layout](../images/internationalization-plurals-and-rtl/direction.png)

*Direction comes from the locale and the CSS follows it.*

Set `dir="rtl"` on the html element and text and flex rows and grid columns flip. For user text such as reviews use `dir="auto"` so the browser guesses from the first strong character.

The Unicode bidi algorithm orders mixed text inside a line. A number or Latin word next to Urdu can confuse it. Wrap such parts in `<bdi>` to isolate them.

The **Flexbox and Grid Layout Systems** lesson introduced logical properties. In an RTL product they become the rule.

| Need | Physical | Logical |
|---|---|---|
| Outer gap before | `margin-left` | `margin-inline-start` |
| Inner gap after | `padding-right` | `padding-inline-end` |
| Pin to the start | `left: 0` | `inset-inline-start: 0` |
| Align text | `text-align: left` | `text-align: start` |

Icons need care too. Arrows that mean back or next must flip. Logos and play buttons and phone numbers must not.

![Directional items that should mirror in RTL on the left and items that must stay as they are on the right](../images/internationalization-plurals-and-rtl/mirror.png)

*Mirror what points along the reading direction and keep the rest.*

```css
.back-icon:dir(rtl) {
  transform: scaleX(-1);
}

.list-row {
  padding-inline-start: 16px;
  border-inline-start: 4px solid #FACC15;
}
```

---

## 5. Testing with Pseudo Locales

You should not wait for real translations to find layout bugs.

A pseudo locale turns Save into something like [Šåvéé ŝåvéé]. Tamil and German strings often run longer than English so the padding shows truncation. Accents show font gaps and missing brackets reveal hard coded strings. A mirrored pseudo locale sets `dir="rtl"` with English text so developers can read the flipped screen and spot stuck margins.

---

## 6. A Real Story: The Medicine Delivery App

A pharmacy startup in Tonk in Rajasthan delivers medicines across the district. Its customers read Urdu or Hindi.

Frontend lead Zeeshan Usmani planned the launch. Engineer Rehana Nizami owned the layout and QA lead Devraj Kharol tested every screen.

> 💡 **Step by Step**
> 
> - The cart badge used a count check from the English build. Devraj saw an empty Hindi cart use the wrong form.
> - Rehana moved every count message to forms keyed by plural category.
> - The Urdu checkout screen flipped but the back arrow pointed away from the home screen. Rehana mirrored it with the `:dir(rtl)` selector.
> - A first try mirrored the whole header and the logo turned backwards. Zeeshan rolled it back the same day.
> - Order numbers inside Urdu sentences jumped to the wrong end. Wrapping each number in `<bdi>` fixed it.
> - Devraj added a mirrored pseudo locale to the test run and caught old left margins in three cards.

![Three problems in the Tonk medicine app with what users saw and what the team changed](../images/internationalization-plurals-and-rtl/story.png)

*Platform rules and logical CSS fixed bugs that string swaps never would.*

---

## 7. Plural Categories and Logical CSS in Node

This Node.js 18 script needs no packages because Node ships full ICU by default since version 13. It prints plural categories in five locales and builds a cart message per form. Then it prints English ordinals and converts a style object to logical properties.

```js
const counts = [0, 1, 2, 3, 5, 11, 21];
const locales = ["en", "hi", "ar", "ru", "cy"];

console.log("Plural category per count");
console.log("locale | " + counts.map((n) => String(n).padEnd(5)).join(" "));
for (const loc of locales) {
  const rules = new Intl.PluralRules(loc);
  const row = counts.map((n) => rules.select(n).padEnd(5)).join(" ");
  console.log(loc.padEnd(6) + " | " + row);
}

console.log("");
console.log("Categories each locale uses");
for (const loc of locales) {
  const cats = new Intl.PluralRules(loc).resolvedOptions().pluralCategories;
  console.log(loc.padEnd(3) + " " + cats.join(" "));
}

const cartForms = {
  en: { one: "{n} item in cart", other: "{n} items in cart" },
  ru: { one: "{n} tovar v korzine", few: "{n} tovara v korzine", many: "{n} tovarov v korzine", other: "{n} tovara v korzine" },
};

const cartMessage = (loc, n) => {
  const cat = new Intl.PluralRules(loc).select(n);
  const forms = cartForms[loc];
  const text = forms[cat] ?? forms.other;
  return text.replace("{n}", new Intl.NumberFormat(loc).format(n));
};

console.log("");
console.log("Cart message by plural form");
for (const loc of Object.keys(cartForms)) {
  for (const n of [1, 2, 5, 21]) {
    console.log(loc + " " + String(n).padStart(2) + " -> " + cartMessage(loc, n));
  }
}

const suffix = { one: "st", two: "nd", few: "rd", other: "th" };
const ordinal = new Intl.PluralRules("en", { type: "ordinal" });
console.log("");
console.log("English ordinals");
console.log([1, 2, 3, 4, 11, 12, 13, 21, 22, 23, 101].map((n) => n + suffix[ordinal.select(n)]).join(" "));

const logicalMap = {
  "margin-left": "margin-inline-start",
  "margin-right": "margin-inline-end",
  "padding-left": "padding-inline-start",
  "padding-right": "padding-inline-end",
  "border-left": "border-inline-start",
  left: "inset-inline-start",
  right: "inset-inline-end",
};
const valueMap = { left: "start", right: "end" };

const toLogical = (style) => {
  const out = {};
  for (const [prop, value] of Object.entries(style)) {
    const nextProp = logicalMap[prop] ?? prop;
    const nextValue = (prop === "text-align" || prop === "float") && valueMap[value] ? valueMap[value] : value;
    out[nextProp] = nextValue;
  }
  return out;
};

const badge = {
  position: "absolute",
  left: "8px",
  "margin-right": "12px",
  "padding-left": "16px",
  "border-left": "4px solid #FACC15",
  "text-align": "left",
  color: "#111111",
};

console.log("");
console.log("Physical to logical CSS");
const converted = toLogical(badge);
const before = Object.entries(badge);
const after = Object.entries(converted);
for (let i = 0; i < before.length; i++) {
  const left = (before[i][0] + ": " + before[i][1]).padEnd(32);
  console.log(left + "=> " + after[i][0] + ": " + after[i][1]);
}

const dirLocales = ["en-IN", "hi-IN", "ta-IN", "ar", "ur-IN", "he"];
const rtlLangs = new Set(["ar", "ur", "he", "fa"]);
console.log("");
console.log("Direction per locale");
for (const tag of dirLocales) {
  const loc = new Intl.Locale(tag);
  const dir = rtlLangs.has(loc.language) ? "rtl" : "ltr";
  const name = new Intl.DisplayNames(["en"], { type: "language" }).of(tag);
  console.log(tag.padEnd(6) + " " + dir + "  " + name);
}
```

Save it as plurals.mjs and run `node plurals.mjs` to see this output.

```plaintext
Plural category per count
locale | 0     1     2     3     5     11    21   
en     | other one   other other other other other
hi     | one   one   other other other other other
ar     | zero  one   two   few   few   many  many 
ru     | many  one   few   few   many  many  one  
cy     | zero  one   two   few   other other other

Categories each locale uses
en  one other
hi  one other
ar  zero one two few many other
ru  one few many other
cy  zero one two few many other

Cart message by plural form
en  1 -> 1 item in cart
en  2 -> 2 items in cart
en  5 -> 5 items in cart
en 21 -> 21 items in cart
ru  1 -> 1 tovar v korzine
ru  2 -> 2 tovara v korzine
ru  5 -> 5 tovarov v korzine
ru 21 -> 21 tovar v korzine

English ordinals
1st 2nd 3rd 4th 11th 12th 13th 21st 22nd 23rd 101st

Physical to logical CSS
position: absolute              => position: absolute
left: 8px                       => inset-inline-start: 8px
margin-right: 12px              => margin-inline-end: 12px
padding-left: 16px              => padding-inline-start: 16px
border-left: 4px solid #FACC15  => border-inline-start: 4px solid #FACC15
text-align: left                => text-align: start
color: #111111                  => color: #111111

Direction per locale
en-IN  ltr  English (India)
hi-IN  ltr  Hindi (India)
ta-IN  ltr  Tamil (India)
ar     rtl  Arabic
ur-IN  rtl  Urdu (India)
he     rtl  Hebrew
```

In Russian 21 lands in one while 5 and 11 land in many. Welsh gives 2 its own form. Hindi puts 0 in one where English puts it in other.

---

## 8. Common Mistakes

These show up in most first launches.

- **Plural logic in code.** A check for one breaks Hindi and Arabic and Russian.
- **Left and right in CSS.** Every physical side needs a manual override in RTL.
- **Mirroring everything.** Logos and media controls and numbers must stay as they are.
- **Testing only in English.** A pseudo locale finds clipped and hard coded text in minutes.

---

## 9. Interview Questions

Expect these when a panel asks about launching in more languages.

| Question | Short Answer |
|---|---|
| What is the difference between i18n and l10n? | i18n makes the app ready for any locale. l10n adapts it for one locale. |
| Why not use a ternary for plurals? | Languages have up to six forms. Use `Intl.PluralRules` and a form per category. |
| How do you support RTL? | Set dir on html and use logical properties. Mirror only directional icons. |
| What does the bdi element do? | It isolates a piece of text so the bidi algorithm does not reorder it. |
| How do you test before translations exist? | Use pseudo locales for length and accents and for mirrored layout. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- i18n builds the slots once and l10n fills them per locale.
- Use BCP 47 tags and set lang on html and on mixed language parts.
- Plural categories come from CLDR and differ by language.
- Use `Intl.PluralRules` for counts and its ordinal type for ranks.
- Set dir rtl for Arabic and Urdu and Hebrew and Persian and dir auto for user text.
- Mirror arrows but never logos or media controls.
- Test early with stretched and mirrored pseudo locales.

The next lesson is **Translation Keys and Message Formats**.
