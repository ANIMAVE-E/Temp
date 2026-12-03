# Maintainability

*Master High Level Design › Core System Design Concepts*

Source: https://algorithmxlr8.io/hld/maintainability

In 2019 a team of four in Indore built a bus ticket booking app in three months. Features shipped every week. Everyone knew every line of the code and a bug reported in the morning was fixed by lunch.

By 2023 the team had grown to thirty people and the app sold tickets in nine states. Then the GST rate for one ticket type changed. A change that sounded like one line took two weeks. The tax logic had been copied into nine places and three of the copies were slightly different. Two refund bugs reached users before anyone found the last copy.

Nothing was down. The servers were fine and the app was fast. The system had simply become hard to change. New engineers needed two months before they dared to touch the booking code. That slow and painful feeling has a name in system design.

![A maintainable system rests on operability and simplicity and evolvability](../images/maintainability/overview.png)

*The three pillars of maintainability*

This topic covers **maintainability**. It explains why maintainability decides the real cost of a system and what each of its three pillars means. It shows the design habits that keep a codebase easy to run and understand and change for years and the numbers teams use to track it.

---

## 1. What Is Maintainability?

Maintainability is how easily the people working on a system can understand it and fix it and run it and change it over its whole life.

Most of the cost of a system comes after the first release. Bugs get fixed and features get added and the team changes and traffic grows. A system that was quick to build but painful to change gets more expensive every month. A system that is easy to change keeps getting cheaper to improve.

This is why senior engineers think about maintainability during design and not after launch. Choices such as where a business rule lives or how two services talk are cheap to get right on day one and very expensive to fix in year three.

> 💡 **Think of a Switchboard**
> 
> Picture two houses with the same wiring. In the first house every switch on the main board is labelled and the wires are neatly bundled by room.
> 
> In the second house the switches have no labels and the wires cross each other. When a fan stops working the electrician spends an hour just finding the right wire and might cut the wrong one by mistake.
> 
> **Both houses have power. Only one of them is cheap and safe to repair. That difference is maintainability.**

### 1.1 How It Differs From Other Qualities

Maintainability sits next to the qualities you already know but it answers a different question.

| Quality | The Question It Answers |
|---|---|
| Scalability | Can the system handle ten times the load? |
| Reliability | Does it keep giving correct results? |
| Availability | Is it up when users need it? |
| Maintainability | Can the team still change it safely next year? |

A system can be fast and reliable today and still be a trap. If every change is risky the team slows down and the business loses to competitors who ship faster.

### 1.2 Who Feels It

Poor maintainability hurts different people in different ways.

| Person | What They Feel When It Is Poor |
|---|---|
| New engineer | Months before they can make a safe change |
| On call engineer | Long nights guessing what broke and why |
| Product manager | Small features take weeks |
| Business | Higher cost for every change and slower response to competitors |

---

## 2. The Three Pillars

A widely used way to think about maintainability splits it into three parts. Each part helps a different person on the team and each one can be designed for on purpose.

### 2.1 Operability

Operability means the system is easy to run in production. The people on call should be able to see what is happening and act quickly without guessing or reading code at 3 am.

- **Good visibility:** dashboards and logs and traces show the health of every part. The **Three Pillars of Observability** topic covers these tools.
- **Safe deploys:** releases can be rolled out slowly and rolled back in minutes.
- **Runbooks:** common problems have written steps so a sleepy engineer can fix them.
- **Sensible defaults:** services start with safe settings and do not need hand tuning on every machine.
- **No hero knowledge:** no single person is the only one who understands a critical part.

### 2.2 Simplicity

Simplicity means a new engineer can understand the system without months of tribal knowledge. Simple does not mean small. It means the system has no more complexity than the problem truly needs.

Every system has some **essential complexity** that comes from the problem itself. Booking a seat with GST and refunds and partner buses and cancellation rules is truly complex. The enemy is **accidental complexity**. It comes from our own choices and it can be removed.

| Accidental Complexity | Simpler Alternative |
|---|---|
| Three different ways to call the same service | One shared client library |
| Clever one line code that only its author can read | Plain code with clear names |
| Many layers of abstraction for one use case | Direct code until a second use case appears |
| Each team logging in its own format | One logging standard for all services |

Good abstractions hide the hard parts behind a small and clear surface that is easy to use. A good tax module lets callers ask for the tax on a ticket without knowing the rules inside.

### 2.3 Evolvability

Evolvability means the system is easy to change when requirements change. Requirements always change so this pillar matters most for a growing product.

- **Clear boundaries:** each module or service owns one job and its own data.
- **Loose coupling:** modules talk through stable interfaces so a change inside one does not break the others.
- **High cohesion:** code that changes together lives together.
- **Good tests:** automated tests let the team change code with confidence.
- **Versioned contracts:** APIs between services change through new versions so old callers keep working.

---

## 3. Design Habits That Keep Systems Maintainable

Maintainability is mostly the sum of many small habits. These are the ones that matter most at the system level.

1. **One home for every business rule:** tax and pricing and eligibility rules live in one module or service and everything else calls it.
2. **Clear ownership:** every service and database has one owning team.
3. **Standard building blocks:** teams use the same logging and metrics and retry libraries so every service looks familiar.
4. **Configuration instead of code:** values that change such as rates and limits and feature switches live in configuration.
5. **Written decisions:** short architecture decision records explain why a choice was made so future engineers do not undo it blindly.
6. **Small and frequent releases:** small changes are easier to review and test and roll back.

---

## 4. What Makes a System Hard to Maintain

Maintainability rarely disappears in one day. It erodes slowly through small shortcuts that each looked harmless at the time.

- **Copy paste logic:** the same rule lives in many places and the copies drift apart.
- **Tight coupling:** services read each other's tables directly so one schema change breaks five teams.
- **Big ball of mud:** no clear structure and every part calls every other part.
- **Missing tests:** nobody dares to touch old code because nothing tells them when it breaks.
- **Snowflake servers:** machines were set up by hand and nobody knows how to rebuild them.
- **Inconsistent patterns:** every team logs and handles errors in its own way.

Here is the first problem from the opening story. Every service carried its own copy of the tax rule.

![A GST change forces four services to edit their own copy of the tax code](../images/maintainability/copies.png)

*Copied logic means one change becomes many edits*

Four teams had to find and edit their own copy and one of them missed a detail. Now compare the same change when the rule lives in one shared module.

![A GST change is made once in the tax module and every service gets it](../images/maintainability/module.png)

*One shared module means one edit*

With one tax module the rate changes in one place. One set of tests checks it. Every service gets the fix at the same moment.

---

## 5. Technical Debt

Technical debt is the extra future work created by a shortcut taken today. The name comes from finance. A loan lets you buy something now but you pay interest until you repay it.

Some debt is a smart choice. A startup racing to launch may hard code a rule to ship a week earlier. The trouble starts when the debt is invisible or never repaid. Every later change then pays interest in the form of extra time and extra bugs.

| Kind of Debt | Example | How to Handle It |
|---|---|---|
| Deliberate and tracked | Hard coded GST rate to launch on time | Write it down and plan the fix |
| Deliberate and hidden | A quick hack nobody records | Make it visible in a debt list |
| Accidental | A design that no longer fits the business | Refactor step by step |
| Outdated dependencies | Libraries five versions behind | Upgrade a little every sprint |

Healthy teams keep a visible list of debt and spend a steady share of every sprint paying it down. A common rule is to leave each piece of code a little cleaner than you found it.

---

## 6. A Worked Example

Let us replay the GST change in both versions of the booking app and compare what the team goes through.

> 💡 **Dry Run**
> 
> - **Find the code:** the tangled app means a search across nine services. The modular app has one tax module with an owner.
> - **Make the change:** that same app needs nine edits by four teams. The modular app needs one edit and a config value.
> - **Test it:** the tangled app has no tests around tax so testers check by hand. The modular app runs its tax tests in two minutes.
> - **Release it:** the tangled app needs a joint release of nine services. The modular app ships one service behind a feature flag.
> - **Watch it:** the modular app has a dashboard of tax totals per hour so any odd jump shows up at once.

| Step | Tangled App | Maintainable App |
|---|---|---|
| Places to edit | 9 | 1 |
| Teams involved | 4 | 1 |
| Testing | Manual and slow | Automated in minutes |
| Time to ship | About two weeks | About one day |
| Bugs that reached users | 2 | 0 |

The rate change was the same in both apps. The only difference was how the code had been organised years earlier. That is why maintainability is a design decision and not a cleanup task for later.

---

## 7. Fixing a System That Is Hard to Maintain

Most teams inherit a tangled system rather than designing one from scratch. Rewriting everything at once is risky and usually fails. A safer path improves the system one piece at a time while it keeps running.

1. **Pick the most painful area:** start where changes are frequent and bugs are common such as the tax logic in the booking app.
2. **Add tests around it first:** write tests that capture what the code does today even if the behaviour looks odd. These tests catch accidental changes during the cleanup.
3. **Create the new home:** build one tax module that callers reach through a few clear functions.
4. **Move callers one at a time:** switch the checkout service to the new module and release it. Then switch invoices and then refunds.
5. **Delete the old copies:** once every caller uses the module remove the old code so nobody uses it by mistake.
6. **Add monitoring:** watch tax totals and errors so any difference between old and new behaviour shows up quickly.

This step by step approach is the same idea as the **Strangler Fig Pattern**. The new structure grows around the old one until the old one can be removed safely.

---

## 8. Documentation That Helps

Documentation is part of maintainability but long documents that nobody updates do more harm than good. A few small and living documents work best.

| Document | What It Holds | Who Uses It |
|---|---|---|
| Service README | What the service does and how to run it locally | New engineers |
| Runbook | Steps to handle known alerts and failures | On call engineers |
| Architecture decision record | Why a design choice was made and what was rejected | Future engineers changing the design |
| API reference | Endpoints and fields and error codes | Teams that call the service |
| Diagrams in the repository | How the parts connect | Everyone during design reviews |

Keep these files next to the code in the same repository. Then a code change and its documentation change can go through the same review.

---

## 9. Measuring Maintainability

Maintainability feels fuzzy but teams can still track it. The four DORA metrics are a common starting point for how well a team can change its system.

| Metric | What It Shows |
|---|---|
| Deployment frequency | How often the team can safely ship changes |
| Lead time for changes | How long a commit takes to reach production |
| Change failure rate | What share of releases cause a problem |
| Time to restore service | How fast the team recovers when a release goes wrong |

Teams also watch signals inside the code and the team.

- **Onboarding time:** how long a new joiner takes to make a first real change.
- **Bus factor:** how many people must leave before a part of the system has nobody who understands it.
- **Change coupling:** files or services that always change together are a hint that a boundary is in the wrong place.
- **Complexity hot spots:** large functions that change often are where bugs gather.

---

## 10. Maintainability in System Design

In a system design discussion maintainability shows up in the big structural choices.

- **Service boundaries:** split by business capability so each service has one reason to change.
- **Monolith or microservices:** a well structured monolith is often easier to maintain for a small team. The **Modular Monolith** topic explains this middle path.
- **Shared data:** each service owns its data and others reach it through APIs. Shared tables couple teams tightly.
- **Contracts:** versioned APIs and schemas let services change at their own pace.
- **Observability from day one:** logs and metrics and traces are part of the design and not an add on.

---

## 11. Real Examples

Large companies have shaped how the industry thinks about maintainable systems.

- **Amazon:** organised around small teams that own their services end to end so each team can change its part without waiting for others.
- **Shopify:** chose to keep a large modular monolith with strict boundaries inside it instead of splitting into many services.
- **Google:** uses shared tooling and strong code review culture so code from any team looks and builds the same way.

---

## 12. Common Mistakes

Teams often damage maintainability while trying to improve it.

- **Building for imaginary needs:** plugin systems and layers of abstraction for features nobody asked for make the code harder to read.
- **Splitting into microservices too early:** a small team with twenty services spends its time on deploys and network calls instead of features.
- **Ignoring technical debt:** shortcuts are fine when they are tracked and paid back. Hidden shortcuts grow interest every month.
- **Clever code:** a smart one line trick saves a minute today and costs an hour every time someone reads it.
- **No ownership:** code that belongs to everybody slowly decays because nobody feels responsible for it.

---

## 13. Questions Interviewers Ask

Maintainability questions are often hidden inside a design discussion. These answers cover the usual follow ups.

- **How would you make this design easy to change later?** Clear service boundaries by business capability and versioned APIs and each service owning its data.
- **Would you start with microservices?** Usually a modular monolith first and split only when a part needs to scale or deploy on its own.
- **How do you keep many teams consistent?** Shared libraries and standards for logging and metrics and errors plus code review.
- **How do you deal with technical debt?** Keep it visible and spend a steady share of each sprint paying it down.
- **How would you know maintainability is getting worse?** Lead time and change failure rate rise and onboarding takes longer.

> **Golden Rule**
> 
> Write code and draw systems for the engineer who joins next year. If that person can change it safely in a week the design is maintainable.

---

## 14. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Definition | How easily people can understand and run and change a system over its life |
| Why it matters | Most cost comes after launch |
| Pillar one | Operability means easy to run |
| Pillar two | Simplicity means no accidental complexity |
| Pillar three | Evolvability means easy to change |
| Key habit | One home for every business rule |
| Technical debt | Fine when tracked and repaid and harmful when hidden |
| Measure | DORA metrics plus onboarding time and bus factor |
| Design level | Clear boundaries and owned data and versioned contracts |
| Avoid | Copy paste logic and premature microservices and clever code |
