# Save the Orders at a Known Recovery Point

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Backup and Restore, Permission Modification, Server Connection, File Copying |
| Lab page | [https://labex.io/labs/postgresql-save-the-orders-at-a-known-recovery-point-737804](https://labex.io/labs/postgresql-save-the-orders-at-a-known-recovery-point-737804) |

> Save a real PostgreSQL custom-format backup and distinguish its recovery point from later shop orders.

## Steps

1. Introduction
2. Record the Order That Belongs in the Backup *(checked)* *(locked)*
3. Save a Consistent Custom-Format Archive *(checked)* *(locked)*
4. Distinguish Later Orders from the Saved Point *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

PAPER & FORM sells paper prints and desk objects. A move to another service is approaching, and the shop owner needs to know exactly which orders a backup can bring back. An existing file is not enough: its contents must include each order and its item details at a clear recovery point.

You will place a small order, save a PostgreSQL custom-format backup, then add another order and see why it is outside that backup. Basic terminal familiarity is enough. The database, tools and website are prepared; you will not write SQL or install software. All customers, prices and orders are synthetic; there is no payment or email service.

Use **Original Shop** for the working store and **Workstation** for commands. **Restored Copy** is an independent empty destination used in the next lab; do not restore into it in this unit. Every unit starts with its own data. Keep the supplied program and `uploads/` unchanged. This is a logical database export exercise, not complete disaster recovery or point-in-time recovery (PITR).

## 2. Record the Order That Belongs in the Backup

*Locked on the site. Needs LabEx Pro.*

## 3. Save a Consistent Custom-Format Archive

*Locked on the site. Needs LabEx Pro.*

## 4. Distinguish Later Orders from the Saved Point

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

