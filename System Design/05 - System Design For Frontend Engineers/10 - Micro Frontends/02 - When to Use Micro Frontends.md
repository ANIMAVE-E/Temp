# When to Use Micro Frontends

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/when-to-use-micro-frontends

Knowing what micro frontends are is the easy part. The hard part is saying yes or no for a real company with real teams. Split too early and you pay for tooling you never needed.

![Signals to split include four or more teams and clear domains and legacy migration and acquired products while signals to stay include a small team and an early startup and heavy shared state and a tight phone budget](../images/when-to-use-micro-frontends/overview.png)

*Some signals push you to split and others tell you to stay.*

This lesson is a decision guide. We cover the good signals and the bad ones and the costs nobody puts on the slide. Then the cheaper fixes and a simple scorecard you can use in an interview or at work.

---

## 1. Understanding the Terms

A few words that shape every decision in this lesson.

- **Signal:** A fact about your teams or product that points toward one choice.
- **Platform team:** A team that owns the shell and the shared build tools.
- **Contract test:** A check that one slice still matches what the shell expects.
- **Module boundary rule:** A lint rule that blocks imports into another module's internals.
- **Route app:** A separate app that owns a whole path or subdomain such as /seller.
- **Strangler migration:** Replacing a legacy app one screen at a time.

> 💡 **Think of It Like This**
> 
> A small halt station has one window for tickets and enquiry. One clerk knows everything and the line moves fine.
> 
> A big junction like Itarsi opens separate counters for reserved and unreserved tickets and enquiry. Each counter works at its own pace. Someone still has to run the station and keep the boards and timings the same.
> 
> **Open more counters only when the crowd is real. Each new counter needs staff and a station master.**

---

## 2. Good Signals for Micro Frontends

These are signs that the split will pay for itself.

- **Many teams in one codebase.** Often four or more teams keep stepping on each other's merges and tests.
- **Clear business domains.** Search and cart and account each have an owner and a clean edge.
- **Different release pace.** The offers team ships daily while payments ships once a month.
- **A legacy app to replace.** New slices can take over one route at a time.
- **Acquired products.** Two companies merged and their apps must feel like one site.

One signal alone is rarely enough. Look for three or four that show up together.

---

## 3. Bad Signals That Say Wait

These mean the split will cost more than it saves.

| Signal | Why it hurts |
|---|---|
| One small team | Nobody blocks anybody so there is nothing to fix |
| Early startup | Domains keep changing and slice edges move every month |
| Heavy shared state | Every slice reads the same data and must ship together |
| Low end phone budget | Extra runtime code and duplicate libraries slow the page |
| No platform team | The shell and shared tools rot with no owner |

> **Golden Rule**
> 
> Golden Rule: Split for a team problem you can measure today. Never split for a team shape you hope to have next year.

---

## 4. The Hidden Costs

The proposal slide shows freedom. The bill arrives later.

![Hidden costs are a platform team and design system upkeep and contract testing and observability across apps and slower onboarding](../images/when-to-use-micro-frontends/costs.png)

*Five costs that rarely appear in the first proposal.*

Each cost needs people. A platform team of two or three engineers is normal for a large split. If you cannot fund those seats the split will decay into many apps that look and behave differently.

---

## 5. Cheaper Fixes for the Same Pain

Most pain blamed on the monolith has a smaller fix.

![Each common pain maps to a cheaper fix such as a modular monolith or Nx boundary rules or CODEOWNERS or feature flags or separate route apps](../images/when-to-use-micro-frontends/alternatives.png)

*Match the pain to the smallest fix that removes it.*

Separate route apps deserve a closer look. If the seller area and the buyer area share almost nothing then two apps on two paths need no shell at all.

---

## 6. A Simple Scorecard

Turn the signals into numbers so the debate stays honest.

Give each good signal a positive weight and each bad one a negative weight. Add them up. A low score keeps the modular monolith. A middle score suggests separate route apps. A high score with a funded platform team points to micro frontends.

![Add the weighted signals and keep a modular monolith below 3 and use separate route apps in the middle and adopt micro frontends at 8 or more with a platform team](../images/when-to-use-micro-frontends/scorecard.png)

*The total and the platform team decide the path.*

Revisit the score every six months or after a big hiring push. Team shape changes and the right answer changes with it. A modular monolith with clean boundaries makes a later split much easier.

---

## 7. A Real Story: The Saree Store That Said No

Maheshwar on the Narmada in Madhya Pradesh is known for its handloom sarees. A local startup runs a marketplace where weavers sell directly to buyers across India.

Founder Lalita Jadon had twelve engineers in three teams. A consultant pitched five micro frontends after a slow release. Developer Devansh Kanungo liked the idea but worried about buyers on cheap phones.

> 💡 **Step by Step**
> 
> - Lead Swati Dhakad scored the company on every signal with the team.
> - Three teams and a tight phone budget kept the score at 2.
> - Devansh added Nx boundary lint rules and a CODEOWNERS file.
> - The seller dashboard moved to its own app on a seller subdomain.
> - Feature flags let unfinished work merge without blocking the weekly release.

![The saree marketplace was pitched five slices and a shell but kept one app with module boundaries and moved the seller dashboard to its own subdomain](../images/when-to-use-micro-frontends/story.png)

*Smaller fixes solved the release pain without a shell.*

Swati put the scorecard on the team calendar to run again after the next round of hiring.

---

## 8. Scoring Three Companies in Node

This script holds ten weighted signals and scores three companies. It prints every signal and the total and the recommendation. Node.js 18 is enough with no packages.

```js
const signals = [
  { key: "manyTeams", label: "4 or more teams in one codebase", weight: 3 },
  { key: "clearDomains", label: "Clear business domains", weight: 2 },
  { key: "ownPace", label: "Teams need their own release pace", weight: 2 },
  { key: "legacy", label: "Legacy app to migrate piece by piece", weight: 3 },
  { key: "acquired", label: "Acquired products to stitch together", weight: 2 },
  { key: "platformTeam", label: "Platform team owns shared tooling", weight: 2 },
  { key: "smallTeam", label: "One small team", weight: -3 },
  { key: "findingFit", label: "Still finding product fit", weight: -2 },
  { key: "sharedState", label: "Heavy shared state on every screen", weight: -2 },
  { key: "lowEndPhones", label: "Strict budget on low end phones", weight: -2 },
];

const companies = [
  {
    name: "Startup with 6 engineers",
    has: ["smallTeam", "findingFit", "sharedState", "lowEndPhones"],
  },
  {
    name: "Marketplace with 40 engineers in 5 domain teams",
    has: ["manyTeams", "clearDomains", "ownPace", "lowEndPhones"],
  },
  {
    name: "Bank migrating a legacy app",
    has: ["manyTeams", "clearDomains", "ownPace", "legacy", "platformTeam"],
  },
];

const recommend = (total, has) => {
  if (total >= 8 && has.includes("platformTeam")) return "micro frontends";
  if (total >= 3) return "separate route apps";
  return "modular monolith";
};

const fmt = (n) => (n > 0 ? `+${n}` : `${n}`).padStart(3);

for (const company of companies) {
  console.log(`== ${company.name} ==`);
  let total = 0;
  for (const s of signals) {
    const on = company.has.includes(s.key);
    const points = on ? s.weight : 0;
    total += points;
    console.log(`  ${on ? "yes" : "no "}  ${fmt(points)}  ${s.label}`);
  }
  console.log(`  Total score: ${total}`);
  console.log(`  Recommendation: ${recommend(total, company.has)}`);
  console.log("");
}

console.log("Rule: below 3 is modular monolith, 3 to 7 is separate route apps, 8 or more with a platform team is micro frontends");
```

Run it with `node scorecard.mjs` after saving it as scorecard.mjs.

```plaintext
== Startup with 6 engineers ==
  no     0  4 or more teams in one codebase
  no     0  Clear business domains
  no     0  Teams need their own release pace
  no     0  Legacy app to migrate piece by piece
  no     0  Acquired products to stitch together
  no     0  Platform team owns shared tooling
  yes   -3  One small team
  yes   -2  Still finding product fit
  yes   -2  Heavy shared state on every screen
  yes   -2  Strict budget on low end phones
  Total score: -9
  Recommendation: modular monolith

== Marketplace with 40 engineers in 5 domain teams ==
  yes   +3  4 or more teams in one codebase
  yes   +2  Clear business domains
  yes   +2  Teams need their own release pace
  no     0  Legacy app to migrate piece by piece
  no     0  Acquired products to stitch together
  no     0  Platform team owns shared tooling
  no     0  One small team
  no     0  Still finding product fit
  no     0  Heavy shared state on every screen
  yes   -2  Strict budget on low end phones
  Total score: 5
  Recommendation: separate route apps

== Bank migrating a legacy app ==
  yes   +3  4 or more teams in one codebase
  yes   +2  Clear business domains
  yes   +2  Teams need their own release pace
  yes   +3  Legacy app to migrate piece by piece
  no     0  Acquired products to stitch together
  yes   +2  Platform team owns shared tooling
  no     0  One small team
  no     0  Still finding product fit
  no     0  Heavy shared state on every screen
  no     0  Strict budget on low end phones
  Total score: 12
  Recommendation: micro frontends

Rule: below 3 is modular monolith, 3 to 7 is separate route apps, 8 or more with a platform team is micro frontends
```

The startup lands at minus nine and keeps one app. The marketplace scores five and splits by route because it has no platform team. The bank scores twelve with a platform team and gets micro frontends.

---

## 9. Common Mistakes

These lead to a split that nobody wanted a year later.

- **Copying a big company.** Their team count is not your team count.
- **Splitting before the domains settle.** Slice edges move and every change spans two repos.
- **No owner for shared tools.** The shell breaks and every team waits.
- **Skipping the cheaper fixes.** Lint rules and code owners often solve the real pain.
- **Deciding once and never again.** The score from two years ago no longer fits.

---

## 10. Interview Questions

These come up when an interviewer asks if you would split a frontend.

| Question | Short Answer |
|---|---|
| When do micro frontends make sense? | Many teams with clear domains and their own release pace. |
| When would you avoid them? | Small team or early startup or heavy shared state. |
| What costs are often missed? | Platform team and design system upkeep and contract tests. |
| What would you try first? | Module boundaries with lint rules and CODEOWNERS. |
| How do separate route apps help? | Areas that share little split with no shell at all. |
| How would you decide? | A weighted scorecard reviewed again every six months. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Good signals are many teams and clear domains and different release pace.
- Legacy migration and acquired products also favour a split.
- Small teams and early startups and heavy shared state say wait.
- A tight budget on low end phones and no platform team also say wait.
- Hidden costs include a platform team and testing and observability.
- Try boundaries and code owners and flags and route apps first.
- Score the signals and revisit the score as teams change.

The next lesson **Splitting a Frontend by Domain** shows how to draw the slice lines once the answer is yes.
