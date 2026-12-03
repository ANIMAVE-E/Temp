# Remove Spaces from File Names

**Topic:** Files and Directories · **Level 3** (Hard) · **Problem #24** · Full Access

Source: https://algorithmxlr8.io/solve-devops/replace-spaces-in-names

## Task

Files with spaces in their names keep breaking a backup script. Rename every file in `~/photos` so each space is replaced by an underscore, for example `Team Lunch.jpg` becomes `Team_Lunch.jpg`. Files that have no spaces stay as they are.

## Checks

Your answer passes when all of these are true:

- [ ] `Team_Lunch.jpg`, `Office_Party_2026.jpg` and `New_Desk_Setup.png` exist
- [ ] No file name in `photos` contains a space
- [ ] `logo.png` is unchanged
- [ ] There are still exactly 4 files

## Hints

<details><summary>Hint 1</summary>

Always quote file names that contain spaces: `"$f"`.

</details>

<details><summary>Hint 2</summary>

`${var// /_}` replaces every space in a variable with an underscore.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `photos` · mode `755`
📄 `photos/Team Lunch.jpg` · mode `644` · 2 bytes
📄 `photos/New Desk Setup.png` · mode `644` · 2 bytes
📄 `photos/Office Party 2026.jpg` · mode `644` · 2 bytes
📄 `photos/logo.png` · mode `644` · 2 bytes

## Try it

```bash
./lab.sh start replace-spaces-in-names
```
