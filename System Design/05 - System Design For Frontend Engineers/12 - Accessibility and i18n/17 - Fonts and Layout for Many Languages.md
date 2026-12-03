# Fonts and Layout for Many Languages

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/fonts-and-layout-for-many-languages

Translating every string is only half the work. The translated text still has to be drawn correctly and counted correctly and fitted into your layout.

![Four text concerns on the left with what the frontend does for each on the right](../images/fonts-and-layout-for-many-languages/overview.png)

*Text in other scripts breaks layouts in four common ways.*

This lesson moves from words to letters and lines. It covers scripts and shaping and grapheme clusters and font stacks per language and vertical space and line breaking and testing. A Node demo shows how counting text goes wrong.

---

## 1. Understanding the Terms

These words come up whenever text leaves the Latin alphabet.

- **Script:** A writing system. One script can serve many languages.
- **Shaping:** The step where the text engine turns a list of code points into the right glyphs in the right places.
- **Conjunct:** Two or more consonants drawn as one joined shape in Indic scripts.
- **Grapheme cluster:** What a reader sees as one character. It may hold several code points.
- **Tofu:** The empty box a browser draws when no font has the glyph.

> 💡 **Think of It Like This**
> 
> Picture a rubber stamp maker in a small market. A clerk asks for a name stamp in Hindi and a shop owner asks for one in Tamil.
> 
> The maker never cuts loose letters and lines them up. He sets each joined shape as one piece and leaves room above and below for the marks. A Tamil name needs a longer handle than the English one.
> 
> **The stamp maker is the browser text engine. Your job is to give it enough room and never cut the text into pieces yourself.**

---

## 2. Scripts Are Not Languages

Fonts are built for scripts and not for languages.

![Devanagari serves Hindi Marathi and Nepali while Bengali script serves Bengali and Assamese and Urdu uses Nastaliq](../images/fonts-and-layout-for-many-languages/scripts.png)

*One font can cover several languages that share a script.*

A Devanagari font covers Hindi and Marathi and Nepali. Bengali script covers Bengali and Assamese. Tamil and Telugu and Kannada and Malayalam each have their own script. Gujarati and Gurmukhi and Odia do too. Urdu uses the Perso Arabic script in the flowing Nastaliq style and runs right to left. So plan fonts by script and plan copy by language.

---

## 3. Shaping Is the Browser's Job

Indic text is not a row of separate letters.

Consonants join into conjuncts. Some vowel signs are typed after a consonant yet drawn before it or above it. Devanagari letters hang from a headline bar that must stay unbroken. The browser handles all this through OpenType features in the font. Your code should hand it whole strings.

- Never wrap each character in its own `span` for a typing or reveal animation. Joins break and vowel signs float loose.
- Avoid `letter-spacing` on Indic or Arabic text. It cuts the headline bar and the cursive joins.
- Skip `text-transform: uppercase` for these scripts. Most scripts have no case at all.

---

## 4. Count Graphemes and Not Code Units

JavaScript string length counts UTF 16 code units and not what readers see.

A Hindi conjunct with a vowel sign may be five code units but one visible character. An emoji family is eleven units. If you cut a preview with `slice` you can leave a dangling virama or half an emoji. Use `Intl.Segmenter` with grapheme granularity for truncation and character counters and cursor moves.

> **Golden Rule**
> 
> Golden Rule: Measure and cut text by grapheme clusters. Code unit length is for memory and not for people.

---

## 5. Font Stacks per Language

One font file cannot hold every script.

![The browser tries each font in the stack and shapes the glyph or draws a tofu box when none has it](../images/fonts-and-layout-for-many-languages/fallback.png)

*A good stack for each language keeps tofu away.*

Set the `lang` attribute on the page and on mixed content. Then pick fonts per language with `:lang()`. The Noto families cover almost every script and make safe fallbacks. Load only the scripts each locale needs.

```css
:root { font-family: "Inter", system-ui, sans-serif; }
:lang(hi), :lang(mr) { font-family: "Inter", "Noto Sans Devanagari", sans-serif; line-height: 1.7; }
:lang(ta) { font-family: "Noto Sans Tamil", sans-serif; line-height: 1.7; }
:lang(ur) { font-family: "Noto Nastaliq Urdu", serif; line-height: 2.2; }
:lang(ja), :lang(zh) { line-break: strict; }
:lang(de) { hyphens: auto; }
```

---

## 6. Vertical Room and Longer Labels

Many scripts are taller and longer than English.

Indic and Thai marks sit above and below the base letter. A tight line height of 1.2 clips them inside cards and buttons. Nastaliq needs even more height. Labels also grow. German and Tamil labels often run 30 to 50 percent longer than English.

| Habit | Problem | Better choice |
|---|---|---|
| Fixed button width | Long labels overflow | Padding with a min width |
| Fixed card height | Marks get clipped | A min height that can grow |
| One line height for all | Tall scripts look cramped | Line height set per language |
| Native digits ignored | Numbers look foreign | Format with `Intl.NumberFormat` |

Native digits matter too. Some Bengali or Marathi readers expect their own numerals. Let `Intl.NumberFormat` pick them from the locale and never swap digits by hand.

---

## 7. Line Breaking Rules

Each writing system breaks lines in its own way.

![Four writing systems on the left with where each one may break a line on the right](../images/fonts-and-layout-for-many-languages/breaking.png)

*The browser knows these rules when the lang attribute is right.*

Chinese and Japanese may break between characters. Thai has no spaces so the browser uses a dictionary to find word edges. Use `overflow-wrap: anywhere` for long links and codes. Keep `word-break: break-all` away from normal text because it splits words badly. `hyphens: auto` needs `lang` on the element to work.

---

## 8. A Real Story: The News App With Empty Boxes

A small company in Baripada in Odisha runs a local news app in Odia and Santali and Hindi and English.

Frontend lead Kanhu Hembram owned the reader app. Engineer Chinmayee Samantaray built cards and alerts and editor Smrutirekha Murmu ran the Santali desk.

> 💡 **Step by Step**
> 
> - Santali headlines in Ol Chiki showed rows of tofu boxes on most phones.
> - Kanhu added Noto Sans Ol Chiki to the stack for `:lang(sat)` and set `lang` on every story.
> - Odia headlines lost the tops of their vowel signs inside cards with a fixed height.
> - Chinmayee raised the line height for Odia and swapped the fixed height for a min height.
> - Push previews cut letters in half because the alert text was trimmed with `slice`.
> - Smrutirekha checked the new grapheme based previews with real headlines. Reader complaints stopped that month.

![Three text problems in the Baripada news app with what readers saw and what the team changed](../images/fonts-and-layout-for-many-languages/story.png)

*Every fix gave the text engine whole strings and enough room.*

---

## 9. Counting and Cutting Text in Node

This Node.js 18 script needs no packages. It counts samples three ways and truncates them and estimates label growth.

```js
const seg = new Intl.Segmenter("en", { granularity: "grapheme" });
const graphemes = (s) => Array.from(seg.segment(s), (x) => x.segment);

const samples = [
  ["Hindi", "क्षत्रिय"],
  ["Tamil", "தமிழ்நாடு"],
  ["Bengali", "স্বাধীনতা"],
  ["Emoji family", "👨‍👩‍👧‍👦"],
  ["Flag", "🇮🇳"],
];

const pad = (s, n) => String(s).padEnd(n);

console.log("Length check");
console.log(pad("Sample", 14) + pad("length", 8) + pad("codepts", 9) + "graphemes");
for (const [name, text] of samples) {
  console.log(pad(name, 14) + pad(text.length, 8) + pad(Array.from(text).length, 9) + graphemes(text).length);
}

console.log("");
console.log("Truncate to 4 visible characters");
for (const [name, text] of samples) {
  const byUnits = text.slice(0, 4);
  const byGraphemes = graphemes(text).slice(0, 4).join("");
  const broken = byUnits !== byGraphemes ? "broken" : "same";
  console.log(pad(name, 14) + "slice: [" + byUnits + "] segmenter: [" + byGraphemes + "] " + broken);
}

const labels = {
  en: ["Add to cart", "Save changes", "Track order"],
  de: ["In den Warenkorb", "Änderungen speichern", "Bestellung verfolgen"],
  ta: ["கூடையில் சேர்", "மாற்றங்களைச் சேமி", "ஆர்டரைக் கண்காணி"],
  hi: ["कार्ट में डालें", "बदलाव सहेजें", "ऑर्डर ट्रैक करें"],
};

console.log("");
console.log("Label growth against English in code points");
for (const lang of ["de", "ta", "hi"]) {
  const rows = labels[lang].map((label, i) => {
    const base = Array.from(labels.en[i]).length;
    const now = Array.from(label).length;
    return Math.round(((now - base) / base) * 100);
  });
  const avg = Math.round(rows.reduce((a, b) => a + b, 0) / rows.length);
  console.log(pad(lang, 4) + rows.map((r) => pad((r >= 0 ? "+" : "") + r + "%", 7)).join("") + "average " + (avg >= 0 ? "+" : "") + avg + "%");
}
```

Save it as graphemes.mjs and run `node graphemes.mjs` to see this output.

```plaintext
Length check
Sample        length  codepts  graphemes
Hindi         8       8        3
Tamil         9       9        5
Bengali       9       9        4
Emoji family  11      7        1
Flag          4       2        1

Truncate to 4 visible characters
Hindi         slice: [क्षत] segmenter: [क्षत्रिय] broken
Tamil         slice: [தமிழ] segmenter: [தமிழ்நா] broken
Bengali       slice: [স্বা] segmenter: [স্বাধীনতা] broken
Emoji family  slice: [👨‍�] segmenter: [👨‍👩‍👧‍👦] broken
Flag          slice: [🇮🇳] segmenter: [🇮🇳] same

Label growth against English in code points
de  +45%   +67%   +82%   average +65%
ta  +18%   +42%   +45%   average +35%
hi  +36%   +0%    +45%   average +27%
```

Only the flag survives `slice` because its length is exactly four units. The segmenter keeps every cluster whole. German grows the most here and Tamil and Hindi grow too.

---

## 10. Common Mistakes

These show up in most first multilingual layouts.

- **Testing with lorem ipsum.** Use real text in each script from your translators.
- **Splitting strings into characters.** Joins and vowel signs fall apart.
- **One global font.** Missing scripts turn into tofu.
- **Fixed heights and widths.** Tall marks clip and long labels overflow.

---

## 11. Interview Questions

Panels ask these when a product serves many Indian languages.

| Question | Short Answer |
|---|---|
| Why is string length wrong for a character counter? | It counts code units. Use Intl Segmenter to count graphemes. |
| How do you avoid tofu boxes? | Set lang and give each language a font stack with Noto fallbacks. |
| Why not add letter spacing to a Hindi heading? | It breaks the headline bar and conjunct joins. |
| How does Thai break lines without spaces? | The browser finds word edges with a dictionary. |
| How do you plan for longer labels? | Avoid fixed sizes and allow about 50 percent growth. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Fonts follow scripts and one script can serve many languages.
- Let the browser shape Indic text and never split or space it out.
- Count and truncate by grapheme clusters with the segmenter.
- Pick fonts per language with the lang selector and Noto fallbacks.
- Give tall scripts more line height and let boxes grow.
- Set lang so line breaking and hyphens follow the right rules.
- Test every locale with real text and not lorem ipsum.

The next lesson is **Locale Based Bundle Loading**.
