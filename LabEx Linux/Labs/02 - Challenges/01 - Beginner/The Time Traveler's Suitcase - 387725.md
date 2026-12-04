# The Time Traveler's Suitcase

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Repository Initialization, Staging Changes, Diff Inspection, Index, Directory Creation, File Creation |
| Lab page | [https://labex.io/labs/git-the-time-traveler-s-suitcase-387725](https://labex.io/labs/git-the-time-traveler-s-suitcase-387725) |

> Learn Git staging and reviewing changes in this time-travel themed challenge. Learn to add files to the staging area and use Git diff to review staged changes, essential skills for managing your Git repository.

## Steps

1. Introduction
2. Preparing and Reviewing Your Chrono-Gadget *(checked)*
3. Summary

---

## 1. Introduction

Greetings, chrono-explorer! Before you embark on your next temporal journey, you need to master the art of reviewing your packed items in the staging area. Your mission is to prepare a Python script for your adventure and use Git's staging area to review its contents before committing. Are you ready to inspect your temporal luggage with precision?

## 2. Preparing and Reviewing Your Chrono-Gadget

### Tasks

1. Create a new directory called `time-travel-pack` in the `~/project` folder and initialize it as a Git repository.
2. Create a Python file named `chrono_gadget.py` with the following content:

   ```python
   print("Initializing Chrono-Gadget...")
   print("Warning: Temporal flux detected!")
   print("Calibrating time circuits...")
   print("Ready for time travel!")
   ```

   **Note:** Ensure that all the lines are included in the file. You can use a text editor to add all the lines at once, or use the `echo` command multiple times with the `>>` operator to append each line to the file.

3. Add `chrono_gadget.py` to the staging area.
4. Run `git diff --staged` to view the changes in the staging area.

### Requirements

- All operations must be performed in the `~/project/time-travel-pack` directory.
- You must execute git commands to create the Git repository and add the file to the staging area.
- You must use `git diff --staged` to view the staged changes.

### Example

After completing the challenge, running `git status` should show output similar to this:

```
On branch master

No commits yet

Changes to be committed:
  (use "git rm --cached <file>..." to unstage)
        new file:   chrono_gadget.py
```

*This step is checked by the lab.*

## 3. Summary

Congratulations, master of temporal inspection! You've successfully prepared your chrono-gadget and demonstrated your ability to review its contents in the staging area before embarking on your time-travel adventure. In this challenge, you've shown proficiency in:

1. Initializing a new Git repository for your time travel preparations.
2. Creating a file with essential information for your journey.
3. Using the Git staging area to prepare changes for commit.
4. Employing `git diff --staged` to review changes in the staging area.

This skill of reviewing staged changes is crucial for any serious time traveler. By mastering the `git diff --staged` command, you've gained the ability to carefully inspect your temporal payload before each leap through time. This meticulous approach ensures that you're always aware of exactly what changes you're about to commit to the timeline.

Remember, a well-inspected staging area is the key to successful chrono-exploration. As you continue your journey through the Git-time continuum, this reviewing skill will prove invaluable. It will help you maintain a clean and organized timeline, catch potential temporal anomalies before they cause paradoxes, and always know exactly what changes you're about to cement into the fabric of space-time.

Keep exploring, keep staging, and most importantly, keep reviewing! The future (and past) of code awaits your carefully inspected commits. Safe travels, Chrono-Coder!

