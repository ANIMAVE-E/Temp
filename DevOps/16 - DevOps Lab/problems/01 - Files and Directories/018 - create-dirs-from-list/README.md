# Create Service Folders from a List

**Topic:** Files and Directories · **Level 2** (Medium) · **Problem #18** · Full Access

Source: https://algorithmxlr8.io/solve-devops/create-dirs-from-list

## Task

`~/services.txt` lists one service name per line. For every name, create `~/services/<name>/` with an empty `.gitkeep` file inside it so the folder can be committed.

## Checks

Your answer passes when all of these are true:

- [ ] `services/auth/.gitkeep` exists and is empty
- [ ] `services/billing/.gitkeep` exists and is empty
- [ ] `services/catalog/.gitkeep` exists and is empty
- [ ] `services/search/.gitkeep` exists and is empty
- [ ] `services/notifier/.gitkeep` exists and is empty
- [ ] `services/gateway/.gitkeep` exists and is empty

## Hints

<details><summary>Hint 1</summary>

`while read name; do ...; done < file` runs a command once per line of a file.

</details>

<details><summary>Hint 2</summary>

Alternatively use `xargs` with `mkdir -p`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `services.txt` · mode `644` · 45 bytes

## Try it

```bash
./lab.sh start create-dirs-from-list
```
