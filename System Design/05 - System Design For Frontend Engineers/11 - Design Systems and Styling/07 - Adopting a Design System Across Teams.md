# Adopting a Design System Across Teams

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/adopting-a-design-system-across-teams

Your design system is built and versioned. Yet half the product teams still ship their own buttons. A system only pays off when teams choose to use it.

![Run the system like a product and start with a pilot team then migrate old apps screen by screen and measure adoption from imports](../images/adopting-a-design-system-across-teams/overview.png)

*Adoption is a rollout plan and not a single announcement.*

We cover why adoption fails and how to run the system as a product. Then a staged rollout and incremental migration. Last come contribution and escape hatches and champions and how to measure progress.

---

## 1. Understanding the Terms

These words come up whenever teams talk about rollout.

- **Adoption:** The share of product UI built from system components.
- **Pilot team:** The first team that uses the system on a real feature.
- **Early adopters:** A few willing teams that join right after the pilot.
- **Champion:** A developer inside a product team who speaks for the system.
- **Escape hatch:** An allowed local component when the system lacks one.
- **RFC:** A short written proposal for a new component before anyone builds it.

> 💡 **Think of It Like This**
> 
> Think about a new metro line in an Indian city.
> 
> The city cannot force people off their buses. It opens one stretch first and fixes the ticket gates. Then it adds feeder buses and clear maps and staff at every station.
> 
> **Riders switch when the metro is easier than the bus. Teams switch when the system is easier than building alone.**

---

## 2. Why Adoption Fails

Most failures come from how the system team behaves and not from the code.

![Mandates and missing components and slow requests and gatekeeping cause failure while pilots and escape hatches and SLAs and contribution fix them](../images/adopting-a-design-system-across-teams/failures.png)

*Every failure has a people fix.*

A mandate from a director makes teams comply on paper. They import one Button and keep everything else local. When a needed component is missing and requests sit for weeks the team builds its own and never comes back.

> **Golden Rule**
> 
> Golden Rule: Make the system the easiest path. Teams follow ease far more than they follow rules.

---

## 3. Treat It Like a Product

Product teams are your internal customers. Serve them like customers.

| Product habit | What it looks like |
|---|---|
| Public roadmap | A board showing what ships this quarter and why |
| Support channel | One chat channel watched by a rotating person |
| Office hours | A weekly slot where any team can bring a screen |
| Bug SLAs | Blockers fixed in two days and others in two weeks |

---

## 4. Pilot First and Then Widen

Never launch to every team on the same day.

![A pilot team builds one feature and gaps get fixed then early adopters join before a wide rollout with champions](../images/adopting-a-design-system-across-teams/rollout.png)

*Each stage finds problems while they are still cheap.*

Pick a pilot team with a real deadline and a friendly lead. Every gap they hit is one the next twenty teams would have hit.

---

## 5. Incremental Adoption in an Old App

A big bang rewrite of an old app almost never finishes.

![Tokens come first and new screens use the system while touched screens migrate and old components get wrapped](../images/adopting-a-design-system-across-teams/incremental.png)

*Move the old app forward one touch at a time.*

Tokens change colours and spacing everywhere with almost no code. A wrapper keeps the old `AppButton` name but renders the system Button inside. Call sites stay the same.

---

## 6. Contribution and Escape Hatches

A system that only its own team can change will always be behind.

- **Open issues.** Anyone can report a bug or ask for a variant.
- **RFCs for new components.** A one page proposal is cheaper than a wrong component.
- **A contribution guide.** Folder layout and tests and docs and review steps.
- **Pairing.** A system engineer pairs on the first contribution from each team.
- **Recognition.** Name contributors in release notes and demos.

Allow local components when the system lacks one. Keep them in a known folder like `components/local` so a scan can find them. If two teams build the same thing it becomes a candidate to promote. Forks are different. A copied system drifts and never gets fixes.

---

## 7. Champions and Communication

People trust a teammate more than a central team.

A champion in each team answers quick questions and flags gaps early. They join a monthly sync with the system team. Pair that with steady communication.

| Channel | Purpose |
|---|---|
| Release notes | What changed and who it helps |
| Demo sessions | Show a real screen built faster |
| Monthly newsletter | Roadmap and wins and contributors |
| Migration guides | Step by step moves off old components |

---

## 8. Measuring Adoption and Saying No

Opinions about adoption are useless without numbers.

- **Import share.** Scan source files for system imports against local and third party ones.
- **One off count.** Local components used by only one team.
- **Time to build a screen.** Compare a system screen with a custom one.
- **Satisfaction survey.** Ask teams every quarter and read the comments.

Saying no is part of the job. Decline a request when only one team needs it or when it breaks accessibility or brand rules. Explain why and point to the escape hatch.

---

## 9. A Real Story: The Lace Store That Had Three PriceTags

Narsapur in Andhra Pradesh is known for its crochet lace. A store there sells lace runners and tablecloths online through checkout and catalogue and seller apps.

Founder Sujatha Bodapati asked why each app looked slightly different. Developer Appalaraju Gubbala found three separate PriceTag components and requests waiting weeks.

> 💡 **Step by Step**
> 
> - Lead Madhavi Nandigam opened a support channel with a two day SLA for blockers.
> - The checkout team became the pilot and shipped its new address screen on the system.
> - Appalaraju wrapped the old seller buttons so they rendered system Buttons inside.
> - Madhavi ran an import scan every sprint and shared the numbers in a newsletter.
> - Shared widgets like PriceTag were promoted into the system with their authors credited.

![The Narsapur store moved from low adoption and slow requests and three PriceTags to high adoption and quick answers and one PriceTag](../images/adopting-a-design-system-across-teams/story.png)

*Support and measurement did more than any mandate.*

The seller team now asks for components before building them.

---

## 10. An Adoption Scanner in Plain Node

This Node.js 18 script holds source files from three teams in memory. It counts imports from the system package and local folders and third party libraries. Then it lists local components used in two or more teams.

```js
const SYSTEM = "@narsapur/ui";
const THIRD_PARTY = ["antd", "@mui/material", "react-bootstrap"];

const teams = {
  checkout: {
    "CartPage.jsx": `import { Button, Card } from "@narsapur/ui";
import PriceTag from "../components/PriceTag";
import QtyStepper from "../components/QtyStepper";`,
    "Payment.jsx": `import { Button, Input, Modal } from "@narsapur/ui";
import { Steps } from "antd";`,
    "Address.jsx": `import { Input, Select } from "@narsapur/ui";
import PinCodeField from "../components/PinCodeField";`,
  },
  catalogue: {
    "ProductGrid.jsx": `import { Card, Badge } from "@narsapur/ui";
import PriceTag from "../components/PriceTag";
import RatingStars from "../components/RatingStars";`,
    "Filters.jsx": `import { Checkbox } from "@narsapur/ui";
import { Slider, Drawer } from "@mui/material";
import QtyStepper from "../components/QtyStepper";`,
    "ProductPage.jsx": `import { Button, Tabs } from "@narsapur/ui";
import RatingStars from "../components/RatingStars";
import ImageZoom from "../components/ImageZoom";`,
  },
  seller: {
    "Orders.jsx": `import { Table } from "react-bootstrap";
import { Button } from "@narsapur/ui";
import PriceTag from "../components/PriceTag";`,
    "Inventory.jsx": `import { Modal, Form } from "react-bootstrap";
import QtyStepper from "../components/QtyStepper";
import StockChip from "../components/StockChip";`,
    "Payouts.jsx": `import { Card } from "@narsapur/ui";
import { Table } from "react-bootstrap";
import RatingStars from "../components/RatingStars";`,
  },
};

const importRe = /import\s+(?:\{([^}]+)\}|(\w+))\s+from\s+"([^"]+)"/g;

const classify = (source) => {
  if (source === SYSTEM) return "system";
  if (THIRD_PARTY.includes(source)) return "thirdParty";
  if (source.includes("/components/")) return "local";
  return "other";
};

const localUse = {};
const total = { system: 0, local: 0, thirdParty: 0 };

console.log("Adoption by team");
console.log("  team       system  local  3rd party  adoption");
for (const [team, files] of Object.entries(teams)) {
  const count = { system: 0, local: 0, thirdParty: 0 };
  for (const code of Object.values(files)) {
    for (const m of code.matchAll(importRe)) {
      const names = m[1] ? m[1].split(",").map((n) => n.trim()) : [m[2]];
      const kind = classify(m[3]);
      if (kind === "other") continue;
      count[kind] += names.length;
      if (kind === "local") {
        for (const n of names) {
          localUse[n] ??= new Set();
          localUse[n].add(team);
        }
      }
    }
  }
  const all = count.system + count.local + count.thirdParty;
  const pct = Math.round((count.system / all) * 100);
  for (const k of Object.keys(total)) total[k] += count[k];
  console.log(`  ${team.padEnd(10)} ${String(count.system).padStart(6)} ${String(count.local).padStart(6)} ${String(count.thirdParty).padStart(10)} ${String(pct).padStart(8)}%`);
}

const grand = total.system + total.local + total.thirdParty;
console.log(`  ${"overall".padEnd(10)} ${String(total.system).padStart(6)} ${String(total.local).padStart(6)} ${String(total.thirdParty).padStart(10)} ${String(Math.round((total.system / grand) * 100)).padStart(8)}%`);

console.log("");
console.log("Local components used in two or more teams");
const candidates = Object.entries(localUse)
  .filter(([, set]) => set.size >= 2)
  .sort((a, b) => b[1].size - a[1].size || a[0].localeCompare(b[0]));
for (const [name, set] of candidates) {
  console.log(`  ${name.padEnd(12)} ${set.size} teams  (${[...set].sort().join(", ")})  promote to ${SYSTEM}`);
}
const oneOff = Object.values(localUse).filter((s) => s.size === 1).length;
console.log("");
console.log(`One off local components: ${oneOff}`);
```

Save it as scan.mjs and run `node scan.mjs` to see this output.

```plaintext
Adoption by team
  team       system  local  3rd party  adoption
  checkout        7      3          1       64%
  catalogue       5      5          2       42%
  seller          2      4          4       20%
  overall        14     12          7       42%

Local components used in two or more teams
  PriceTag     3 teams  (catalogue, checkout, seller)  promote to @narsapur/ui
  QtyStepper   3 teams  (catalogue, checkout, seller)  promote to @narsapur/ui
  RatingStars  2 teams  (catalogue, seller)  promote to @narsapur/ui

One off local components: 3
```

The seller team leans on react bootstrap. PriceTag and QtyStepper appear in all three teams so they are the first promotions.

---

## 11. Common Mistakes

These quietly kill a rollout.

- **Mandating without support.** Teams comply on paper and drift in practice.
- **Launching to everyone at once.** Every gap hits every team on day one.
- **Blocking all local components.** Teams fork the system instead.
- **Planning a full rewrite.** It stalls and the old app never moves.
- **Tracking nothing.** You cannot tell if adoption is rising.

---

## 12. Interview Questions

These come up when the interviewer asks about design systems at scale.

| Question | Short Answer |
|---|---|
| Why do design systems fail to spread? | Mandates and missing components and slow responses to requests. |
| How would you roll one out? | One pilot team and then early adopters and then everyone. |
| How do you adopt it in a legacy app? | Tokens first and new screens on the system and wrappers for old parts. |
| How do you measure adoption? | Scan imports for system versus local and third party usage. |
| When do you say no to a request? | When only one team needs it or it breaks accessibility rules. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- Adoption fails through mandates and gaps and slow replies.
- Run the system as a product with SLAs and office hours.
- Roll out from a pilot team to early adopters to all.
- Migrate old apps with tokens and wrappers and touched screens.
- Allow local components and promote the shared ones.
- Measure import share and one off counts every sprint.

The next lesson is **CSS Architecture**.
