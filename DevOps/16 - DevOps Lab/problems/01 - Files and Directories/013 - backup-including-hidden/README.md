# Back Up a Directory with Hidden Files

**Topic:** Files and Directories · **Level 2** (Medium) · **Problem #13** · Full Access

Source: https://algorithmxlr8.io/solve-devops/backup-including-hidden

## Task

`~/app` contains a hidden `.env` file and a hidden `.config` directory along with the code. Make a complete copy at `~/app.bak` that includes the hidden files.

## Checks

Your answer passes when all of these are true:

- [ ] `app.bak/.env` exists
- [ ] `app.bak/.config/settings.json` exists
- [ ] `app.bak` is identical to `app`

## Hints

<details><summary>Hint 1</summary>

Copying the directory itself, not `app/*`, keeps hidden files because the shell glob `*` skips names starting with a dot.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `app` · mode `755`
📁 `app/.config` · mode `755`
📄 `app/.config/settings.json` · mode `644` · 19 bytes
📄 `app/routes.js` · mode `644` · 21 bytes
📄 `app/.env` · mode `644` · 19 bytes
📄 `app/server.js` · mode `644` · 21 bytes

## Try it

```bash
./lab.sh start backup-including-hidden
```
