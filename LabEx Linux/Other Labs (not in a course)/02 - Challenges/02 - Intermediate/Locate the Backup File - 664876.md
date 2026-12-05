# Locate the Backup File

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Searching, File Copying |
| Lab page | [https://labex.io/labs/linux-locate-the-backup-file-664876](https://labex.io/labs/linux-locate-the-backup-file-664876) |

> Find a named database backup in nested restore shelves and copy it into the restore intake folder.

## Steps

1. Introduction
2. Locate the Requested Backup File *(checked)*
3. Summary

---

## 1. Introduction

A restore operator needs a specific backup file, but the restore shelf has several nested team folders. The operator needs the correct backup copied into the intake folder before they can continue.

Your task is to locate the named backup file in the nested shelves and copy it into the restore intake folder. Keep the shelf copy in place because it remains the archive source.

## 2. Locate the Requested Backup File

You are helping a restore operator prepare the next intake. The requested backup is somewhere inside nested restore shelves, and only that backup should be copied into the restore intake folder.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The nested shelves are in `restore-desk/restore-shelves`, and the intake folder is `restore-desk/restore-intake`.

The requested backup file name is:

```text
northwind-db.backup
```

### Scope

Only these paths are in scope:

- `restore-desk/restore-shelves`
- `restore-desk/restore-intake`

Do not move, rename, or edit files inside `restore-shelves`.

### Your Goal

Place the requested backup in the restore intake folder while preserving the archive copy in the nested shelves.

When you are finished, the intake copy must exist at this exact path:

```text
/home/labex/project/restore-desk/restore-intake/northwind-db.backup
```

Other backup files must not be copied into `restore-intake`, and the original `northwind-db.backup` must remain somewhere under `restore-shelves`.

### Acceptance Criteria

- `restore-desk/restore-intake/northwind-db.backup` exists as a regular file.
- `restore-desk/restore-intake/customer-ledger.backup` does not exist.
- `restore-desk/restore-intake/reporting-cache.backup` does not exist.
- The intake copy of `northwind-db.backup` matches the original shelf file.
- The original `northwind-db.backup` still remains under `restore-desk/restore-shelves`.

### Hints

<details>
<summary>How do I search nested folders by file name?</summary>

Use the command that finds files under a starting folder. Its name-matching option can search for `northwind-db.backup`.

</details>

<details>
<summary>How do I complete the restore intake?</summary>

After the search prints the matching path, copy that file into `restore-desk/restore-intake`. Keep the original shelf file in place.

</details>

*This step is checked by the lab.*

## 3. Summary

You used `find -name` to locate a named backup file inside nested folders, copied the requested backup into the restore intake folder, and preserved the archive source.

