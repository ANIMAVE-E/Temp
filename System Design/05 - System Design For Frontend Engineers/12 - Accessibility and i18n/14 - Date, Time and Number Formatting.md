# Date, Time and Number Formatting

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/date-time-and-number-formatting

Translated sentences are only half the job. The price and the date inside them still need the reader's own format.

![Four things that change per locale on the left with the built in Intl API that handles each on the right](../images/date-time-and-number-formatting/overview.png)

*The browser already knows the rules for every locale.*

This lesson shows why hand formatting breaks and how the `Intl` family fixes it. We end with parsing and caching and server rendering plus a Node demo.

---

## 1. Understanding the Terms

These words appear in every formatting discussion.

- **Formatting:** Turning a raw value into text for one locale.
- **Grouping:** How digits are split. India writes `1,00,000` and the US writes `100,000`.
- **Decimal mark:** A point in India and the US and a comma in Germany.
- **Numbering system:** The digits used. Latin and Devanagari and Arabic Indic are common.
- **Formatter:** An object such as `Intl.NumberFormat` built once for a locale and options.

> 💡 **Think of It Like This**
> 
> Think about the cabin crew on a flight from Kochi to Dubai. The captain gives them one landing time and one temperature.
> 
> One crew member announces it in Malayalam and another in Arabic. Each uses the clock and digits her listeners expect.
> 
> **The captain's note is your raw number or timestamp. Each announcer is a formatter built for one locale.**

---

## 2. Why Hand Formatting Breaks

Code like `d.getDate() + "/" + (d.getMonth() + 1)` bakes in one country.

The string `03/04` means March 4 to an American and 3 April to an Indian. Germans write `1.234,50` and Delhi reads it as broken. A regex that adds a comma every three digits gets lakh and crore wrong. The browser already ships every one of these rules.

> **Golden Rule**
> 
> Golden Rule: Never build a date or number string by hand. Keep raw values in state and format them at render time with `Intl` and an explicit locale.

---

## 3. Numbers and Money with Intl.NumberFormat

One constructor covers plain numbers and money and percentages and units.

![Four NumberFormat options on the left with the result each one gives for an Indian English user on the right](../images/date-time-and-number-formatting/numbers.png)

*Options pick the style and the locale picks the symbols.*

```js
const rupees = new Intl.NumberFormat("en-IN", {
  style: "currency",
  currency: "INR",
  maximumFractionDigits: 0,
});
rupees.format(149999);

const short = new Intl.NumberFormat("en-IN", { notation: "compact" });
short.format(125000);

const change = new Intl.NumberFormat("en-IN", {
  style: "percent",
  signDisplay: "exceptZero",
  minimumFractionDigits: 1,
});
change.format(0.042);
```

These print `₹1,49,999` and `1.3L` and `+4.2%`. The currency code is always required because the locale never implies one. Use `currencyDisplay` to show the symbol or the code or the full name. The unit style handles `kilometer` and `liter`.

---

## 4. Dates and Times with Intl.DateTimeFormat

Dates need a locale and a time zone every single time.

![A UTC timestamp goes through DateTimeFormat with a locale and time zone then either standard styles or formatToParts](../images/date-time-and-number-formatting/dates.png)

*Use the presets first and reach for parts only for custom layouts.*

The presets `dateStyle` and `timeStyle` take short or medium or long or full. The locale decides the order and the clock so US English shows 2:45 PM and German shows 14:45. Override with `hour12` only when the product needs it.

The tag `hi-IN-u-nu-deva` prints Devanagari digits and a `calendar` option can switch to the Indian national calendar. When a design wants the weekday on its own line call `formatToParts`. It returns typed pieces that you place yourself.

Choosing the zone is the job of the next lesson. Here we always pass `timeZone` so output is stable.

---

## 5. Relative Time and Lists and Names

Feeds and chats need friendly phrases instead of raw dates.

| API | Example output | Tip |
|---|---|---|
| `Intl.RelativeTimeFormat` | 3 days ago and in 2 hours | Pick the unit yourself from the gap |
| `Intl.ListFormat` | Nagaon and Jorhat and Tezpur joined by locale rules | Hindi uses its own word for and |
| `Intl.DisplayNames` | Assamese and Indian Rupee | Shows names in the reader's language |

Relative time does not choose units for you. Compute the gap and pick minutes or hours or days by thresholds. Set `numeric` to auto to get yesterday.

---

## 6. Parsing Is Harder Than Formatting

Reading user input back into a value has no matching built in API.

A German user types `1.500` and means fifteen hundred. Use a date picker instead of free text dates. For amounts read the grouping and decimal marks from `formatToParts` on a sample number and strip them before you convert.

---

## 7. Performance and Server Rendering

Two production problems catch teams after launch.

Building a formatter is far slower than calling it. Cache one per locale and options instead of making one in every list row.

Server rendering adds a second trap. Node may run with another default locale or older ICU data than the browser. React then logs a hydration warning and the text flickers.

![The server and the browser format the same date with different default locales and the text does not match until one locale is passed to both](../images/date-time-and-number-formatting/hydration.png)

*Pass the locale and time zone explicitly on both sides.*

Read the locale from the user setting or the request and send it down with the page. Never trust what the runtime picks. The coming `Temporal` API will add clear types for plain dates and zoned times and will use the same `Intl` formatters.

---

## 8. A Real Story: The Silk Store Goes Abroad

A small online store in Nagaon in Assam sells muga silk. Orders started arriving from Germany.

Frontend lead Bitopan Borgohain owned the checkout. Engineer Jonali Konwar built the order pages and QA lead Pallab Neog tested every locale.

> 💡 **Step by Step**
> 
> - Pallab opened the store in German and saw commas where dots belonged. Jonali had used a regex.
> - Jonali replaced it with one cached currency formatter per locale. German buyers now saw INR in their own style.
> - A buyer in Frankfurt read a delivery date of 03/04 as the third of April. Bitopan switched to `dateStyle` medium so the month showed as a word.
> - Hindi buyers asked for Devanagari digits. Jonali added the `nu` extension behind a setting.
> - The order page flickered after load and logged hydration warnings. The server ran in a US locale.
> - Bitopan sent the buyer locale from the server to the client. The flicker stopped.

![Three problems in the Nagaon silk store with what buyers saw and what the team changed](../images/date-time-and-number-formatting/story.png)

*Built in formatters and an explicit locale fixed every bug.*

---

## 9. Formatting Across Five Locales in Node

This Node.js 18 script needs no packages because Node ships full ICU. It formats one number and one fixed timestamp across five locales with the zone fixed to India. A small cache reuses formatters and a helper strips invisible direction marks so the columns line up.

```js
const locales = ["en-IN", "hi-IN", "en-US", "de-DE", "ar-EG"];
const amount = 12345678.9;
const when = new Date(Date.UTC(2026, 2, 4, 9, 15, 0));
const clean = (s) => s.replace(/[‎‏؜]/g, "").replace(/ | /g, " ");

const cache = new Map();
const fmt = (Ctor, locale, options) => {
  const key = Ctor.name + locale + JSON.stringify(options);
  if (!cache.has(key)) cache.set(key, new Ctor(locale, options));
  return cache.get(key);
};

const table = (title, headers, rows) => {
  const widths = headers.map((h, i) => Math.max(h.length, ...rows.map((r) => r[i].length)));
  const line = (cells) => cells.map((c, i) => c.padEnd(widths[i])).join("  ").trimEnd();
  console.log(title);
  console.log(line(headers));
  console.log(widths.map((w) => "-".repeat(w)).join("  "));
  rows.forEach((r) => console.log(line(r)));
  console.log("");
};

table("Numbers for 12345678.9", ["locale", "decimal", "INR", "compact"], locales.map((l) => [
  l,
  clean(fmt(Intl.NumberFormat, l, {}).format(amount)),
  clean(fmt(Intl.NumberFormat, l, { style: "currency", currency: "INR" }).format(amount)),
  clean(fmt(Intl.NumberFormat, l, { notation: "compact" }).format(amount)),
]));

table("Date 2026-03-04T09:15Z in Asia/Kolkata", ["locale", "dateStyle medium", "timeStyle short"], locales.map((l) => [
  l,
  clean(fmt(Intl.DateTimeFormat, l, { dateStyle: "medium", timeZone: "Asia/Kolkata" }).format(when)),
  clean(fmt(Intl.DateTimeFormat, l, { timeStyle: "short", timeZone: "Asia/Kolkata" }).format(when)),
]));

table("Options in en-IN", ["option", "result"], [
  ["percent 0.256", fmt(Intl.NumberFormat, "en-IN", { style: "percent", maximumFractionDigits: 1 }).format(0.256)],
  ["compact 125000", fmt(Intl.NumberFormat, "en-IN", { notation: "compact" }).format(125000)],
  ["compact long", fmt(Intl.NumberFormat, "en-IN", { notation: "compact", compactDisplay: "long" }).format(amount)],
  ["signDisplay always", fmt(Intl.NumberFormat, "en-IN", { signDisplay: "always" }).format(42)],
  ["unit kilometer", clean(fmt(Intl.NumberFormat, "en-IN", { style: "unit", unit: "kilometer" }).format(12.5))],
  ["currency code", clean(fmt(Intl.NumberFormat, "en-IN", { style: "currency", currency: "INR", currencyDisplay: "code" }).format(499))],
]);

const rtf = fmt(Intl.RelativeTimeFormat, "en-IN", { numeric: "auto" });
const rtfHi = fmt(Intl.RelativeTimeFormat, "hi-IN", { numeric: "auto" });
table("Relative time", ["value", "en-IN", "hi-IN"], [[-3, "day"], [2, "hour"], [-1, "day"], [1, "week"]].map(([v, u]) => [
  `${v} ${u}`,
  rtf.format(v, u),
  rtfHi.format(v, u),
]));

const cities = ["Nagaon", "Jorhat", "Tezpur"];
table("Lists and names", ["call", "result"], [
  ["ListFormat en-IN", fmt(Intl.ListFormat, "en-IN", { type: "conjunction" }).format(cities)],
  ["ListFormat hi-IN", fmt(Intl.ListFormat, "hi-IN", { type: "conjunction" }).format(cities)],
  ["DisplayNames language as", fmt(Intl.DisplayNames, "en-IN", { type: "language" }).of("as")],
  ["DisplayNames currency INR", fmt(Intl.DisplayNames, "en-IN", { type: "currency" }).of("INR")],
  ["hi-IN nu deva", clean(fmt(Intl.NumberFormat, "hi-IN-u-nu-deva", { style: "currency", currency: "INR" }).format(amount))],
]);

const parts = fmt(Intl.DateTimeFormat, "en-IN", { day: "numeric", month: "short", weekday: "short", timeZone: "Asia/Kolkata" }).formatToParts(when);
console.log("formatToParts en-IN");
console.log(parts.filter((p) => p.type !== "literal").map((p) => `${p.type}=${p.value}`).join(" "));
console.log(`formatters created: ${cache.size}`);
```

Save it as formats.mjs and run `node formats.mjs` to see this output.

```plaintext
Numbers for 12345678.9
locale  decimal        INR              compact
------  -------------  ---------------  --------
en-IN   1,23,45,678.9  ₹1,23,45,678.90  1.2Cr
hi-IN   1,23,45,678.9  ₹1,23,45,678.90  1.2 क॰
en-US   12,345,678.9   ₹12,345,678.90   12M
de-DE   12.345.678,9   12.345.678,90 ₹  12 Mio.
ar-EG   ١٢٬٣٤٥٬٦٧٨٫٩   ١٢٬٣٤٥٬٦٧٨٫٩٠ ₹  ١٢ مليون

Date 2026-03-04T09:15Z in Asia/Kolkata
locale  dateStyle medium  timeStyle short
------  ----------------  ---------------
en-IN   4 Mar 2026        2:45 pm
hi-IN   4 मार्च 2026      2:45 pm
en-US   Mar 4, 2026       2:45 PM
de-DE   04.03.2026        14:45
ar-EG   ٠٤/٠٣/٢٠٢٦        ٢:٤٥ م

Options in en-IN
option              result
------------------  ----------
percent 0.256       25.6%
compact 125000      1.3L
compact long        1.2 crore
signDisplay always  +42
unit kilometer      12.5 km
currency code       INR 499.00

Relative time
value   en-IN       hi-IN
------  ----------  -----------
-3 day  3 days ago  3 दिन पहले
2 hour  in 2 hours  2 घंटे में
-1 day  yesterday   कल
1 week  next week   अगला सप्ताह

Lists and names
call                       result
-------------------------  -------------------------
ListFormat en-IN           Nagaon, Jorhat and Tezpur
ListFormat hi-IN           Nagaon, Jorhat, और Tezpur
DisplayNames language as   Assamese
DisplayNames currency INR  Indian Rupee
hi-IN nu deva              ₹१,२३,४५,६७८.९०

formatToParts en-IN
weekday=Wed day=4 month=Mar
formatters created: 38
```

India groups by lakh and crore and Germany swaps the point and the comma. The compact form says `1.2Cr` in India and `12M` in the US for the same value.

---

## 10. Common Mistakes

These show up in most first versions.

- **String building.** Manual dates and regex grouping break outside one country.
- **No explicit locale.** The runtime default differs between server and browser.
- **Free text date fields.** Users type orders your parser never expected.

---

## 11. Interview Questions

Panels ask these when a design shows prices or timestamps.

| Question | Short Answer |
|---|---|
| How do you show rupees for Indian users? | Use `Intl.NumberFormat` with `en-IN` and currency INR for lakh grouping. |
| Why does 03/04 cause bugs? | Day and month order differs by locale. Use `dateStyle` or a month name. |
| How do you build 3 days ago? | Pick the unit from the gap and call `Intl.RelativeTimeFormat`. |
| Why do dates cause hydration warnings? | Server and client use different default locales or ICU data. Pass one locale to both. |
| How do you keep formatting fast? | Cache one formatter per locale and options and reuse it. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Keep raw values in state and format at render time.
- Use `Intl.NumberFormat` for numbers and money and percent and units.
- Always pass a currency code and choose compact notation for dashboards.
- Use `Intl.DateTimeFormat` presets and `formatToParts` for custom layouts.
- Prefer pickers over parsing and cache formatters.
- Give server and client the same locale and zone.

The next lesson is **Time Zones in the UI**.
