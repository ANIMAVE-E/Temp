# Remove Write Access for Group and Others

**Topic:** Permissions · **Level 2** (Medium) · **Problem #103** · Full Access

Source: https://algorithmxlr8.io/solve-devops/remove-write-for-others

## Task

Files in `~/shared` have many different modes. Remove write permission for the group and for others on every file, without changing any other permission bit.

## Checks

Your answer passes when all of these are true:

- [ ] `a.txt` is `644`
- [ ] `b.txt` is `755`
- [ ] `c.txt` is `644`
- [ ] `d.txt` is still `600`

## Hints

<details><summary>Hint 1</summary>

`chmod go-w` removes only the write bit for group and others.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `shared` · mode `755`
📄 `shared/d.txt` · mode `600` · 2 bytes
📄 `shared/c.txt` · mode `664` · 2 bytes
📄 `shared/a.txt` · mode `666` · 2 bytes
📄 `shared/b.txt` · mode `777` · 2 bytes

## Try it

```bash
./lab.sh start remove-write-for-others
```
