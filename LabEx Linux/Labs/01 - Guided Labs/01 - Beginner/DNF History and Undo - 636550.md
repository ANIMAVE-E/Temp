# DNF History and Undo

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Package Lifecycle, Package Inspection, Elevated Privileges |
| Lab page | [https://labex.io/labs/dnf-history-and-undo-636550](https://labex.io/labs/dnf-history-and-undo-636550) |

> In this lab, you will learn how to manage package transaction history using DNF. You will install a package, view the transaction history, and perform a rollback to undo the installation.

## Steps

1. Introduction
2. Create a Transaction *(checked)*
3. View History *(checked)*
4. Undo the Transaction *(checked)*
5. Verify the Rollback *(checked)*
6. Summary

---

## 1. Introduction

Ideally, every system change would be perfect. In reality, mistakes happen. Maybe you installed the wrong package, or an update broke a critical application.

The **DNF** package manager keeps a transaction history for installs, updates, and removals. This gives administrators a record of what changed and, in some cases, a way to undo recent package actions.

This is useful because package management is not only about adding software. It is also about change tracking and recovery when a package operation has unwanted effects.

In this lab, you will:

1. **Install** a package to create a history entry.
2. **Inspect** the transaction history log.
3. **Undo** the installation using the history ID.
4. **Verify** the rollback was successful.

## 2. Create a Transaction

To practice undoing an action, we first need to perform one. We will install a simple utility called `zip`.

This lab is really about package transactions, not just one package. DNF treats an install, update, or removal as a recorded event with its own ID, so administrators can reason about change history instead of relying on memory.

Install the package:

```bash
sudo dnf install -y zip
```

Verify that `zip` is installed:

```bash
rpm -q zip
```

You should see the version information, confirming the installation was successful. This action has now been recorded in the DNF history log.

*This step is checked by the lab.*

## 3. View History

Now, let's look at the record of what just happened.

Run the history command:

```bash
sudo dnf history
```

You will see a table listing all past transactions. Look for the row with the highest **ID** (usually the top row).

That transaction view is one of the reasons DNF is safer for operations work. It turns package management into an auditable sequence of changes, which is important when multiple admins or automation systems may have modified the host.

- **ID**: The unique number identifying this specific action.
- **Command Line**: Shows what command was run (e.g., `install -y zip`).
- **Action**: Shows what happened (e.g., `Install`).

**Note the ID number** of your installation transaction. You will need it for the next step.

To see detailed information about that specific transaction (replacing `<ID>` with your number):

```bash
sudo dnf history info <ID>
```

*This step is checked by the lab.*

## 4. Undo the Transaction

We will now revert the changes made in that transaction. Instead of manually removing the package, we tell DNF to "undo" the specific event ID.

Conceptually, this is different from simply running `dnf remove zip`. An undo operation is history-aware: it tries to reverse a particular recorded change rather than just removing one named package in isolation.

Run the undo command:

```bash
sudo dnf history undo <ID> -y
```

**Replace `<ID>` with the actual number you noted in the previous step** (e.g., `sudo dnf history undo 4 -y`).

DNF will calculate the reverse operation. Since you *installed* `zip`, the undo operation will *remove* it.

*This step is checked by the lab.*

## 5. Verify the Rollback

Let's confirm that the system has been returned to its original state.

Check if `zip` is installed:

```bash
rpm -q zip
```

You should see a message saying `package zip is not installed`.

If you check the history again:

That new history entry is important. Even rollback is itself another tracked transaction. In other words, package recovery is not "erasing the past"; it is adding a new, documented corrective action.

```bash
sudo dnf history
```

You will see a new entry at the top representing the "Undo" action you just performed.

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned to manage DNF transaction history. You successfully:

- **Generated a history event** by installing a package.
- **Inspected the log** using `dnf history`.
- **Reverted changes** using `dnf history undo <ID>`.

This feature provides a safety net for system administrators, allowing you to easily recover from accidental changes or bad updates.

