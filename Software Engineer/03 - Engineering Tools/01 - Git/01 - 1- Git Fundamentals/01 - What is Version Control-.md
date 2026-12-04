# What is Version Control?

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-version-control

You have almost certainly done this before. You finish a document, save it as **report.doc**, then make a few edits and save **report_final.doc**. Then your manager sends notes, so now there is **report_final_v2.doc**. A week later the folder has nine files and nobody remembers which one is real.

That folder is a version control system. A bad one, but a real one. You were trying to answer three questions: what did this look like before, what changed, and can I get the old one back?

Version control is the proper tool for that job, and this topic is about what it actually is before we touch a single Git command.

![Files named report_final and report_final_v2 with no way to tell which is current](../images/what-is-version-control/1785477404322-477110140.png)

---

## 1. What Version Control Really Means

A version control system, usually shortened to **VCS**, is software that records changes to a set of files over time so you can recall any earlier version later.

The important word there is **records**. You are not saving copies yourself. You work on your files normally, and at moments you choose, you tell the system "save the state of everything right now." The system stores that state along with who saved it, when, and a short note explaining why.

Do that a hundred times over a year and you end up with something far more useful than a folder of copies. You get a timeline you can walk backwards through.

![A project history as a timeline of saved states you can walk back through](../images/what-is-version-control/1785477404324-823416830.png)

---

## 2. A Real-Life Analogy

Think about how a video game saves your progress.

You play for an hour, and the game keeps checkpoints. You walk into a boss fight unprepared and lose everything you were carrying. That is annoying, but it is not permanent, because you reload the checkpoint from before the fight and try a different approach.

Now imagine the game had no checkpoints at all. One bad decision and you start the entire game over. Nobody would play that game. But that is exactly how people write code without version control.

> **Definition**
> 
> Version control is a system that records changes to files over time so that any previous state can be recovered compared and understood. Each recorded state is called a commit and the full set of them is the project's history.

---

## 3. The Three Questions It Answers

Every version control system exists to answer the same three questions, and it is worth being precise about them because the rest of this course is built on top of them.

- **What changed?** Not just "the file is different" but exactly which lines were added, removed, or edited.
- **Who changed it?** Every recorded change carries the name and email of the person who made it.
- **Why did it change?** Each change carries a message written by that person, explaining the intent behind it.

That third one is the part people underestimate. Six months from now, the code will tell you *what* it does. Only the history will tell you *why* someone made it do that.

![A repository answering what changed who changed it when and why](../images/what-is-version-control/1785477404324-307451475.png)

---

## 4. What Gets Stored

A version control system does not just watch one file. It watches a whole **project**: a folder, everything inside it, and every subfolder.

When you record a change, you are recording the state of the project as a whole, not of a single file. This matters more than it first appears. A real change is rarely confined to one file: adding a login screen might touch the page, the styling, the server route, and a config file. Those four edits belong together, and version control keeps them together as one unit.

| What you save | What you actually get back |
|---|---|
| A copy of one file | That file with no idea what the rest of the project looked like |
| A commit | The whole project exactly as it was plus who when and why |

---

## 5. Version Control Is Not a Backup

This confuses people early on, so let us settle it now.

A backup answers one question: "can I get my files back if my laptop dies?" It is a copy of your current state. Yesterday's backup usually overwrites the day before's.

Version control answers a much larger set of questions. It keeps *every* state you ever recorded, side by side, forever, with an explanation attached to each one. You can compare any two of them. You can go back to the version from four months ago, look at it, and come back to today without losing anything.

A backup protects you from losing files. Version control protects you from losing **understanding**.

---

## 6. Where This Course Goes Next

Everything above describes version control in general, as an idea. Git is one particular implementation of that idea, and it happens to be the one nearly every software team on earth uses.

But before Git, it is worth understanding why teams reached for this kind of tool in the first place, and what the different designs look like. That is the next two topics.

---

