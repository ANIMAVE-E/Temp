# Link to a Shared Config File

**Topic:** Files and Directories · **Level 1** (Easy) · **Problem #10** · Full Access

Source: https://algorithmxlr8.io/solve-devops/symlink-to-config-file

## Task

Tools on this server expect the config at `~/app.conf`, but the real file lives at `~/config/app.conf`. Create a symbolic link `~/app.conf` that points to `~/config/app.conf`. Do not copy the file.

## Checks

Your answer passes when all of these are true:

- [ ] `app.conf` is a symbolic link
- [ ] It points to `config/app.conf`

## Hints

<details><summary>Hint 1</summary>

`ln -s TARGET LINK_NAME` creates a symbolic link.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/app.conf` · mode `644` · 25 bytes

## Try it

```bash
./lab.sh start symlink-to-config-file
```
