# Copy a Config Template

**Topic:** Files and Directories · **Level 1** (Easy) · **Problem #2**

Source: https://algorithmxlr8.io/solve-devops/copy-config-template

## Task

The Nginx package ships an example config at `~/templates/nginx.conf.example`. Copy it to `~/sites/default.conf` so it can be edited for this server. The `sites` directory does not exist yet.

Keep the original template where it is.

## Checks

Your answer passes when all of these are true:

- [ ] `sites/default.conf` exists
- [ ] `sites/default.conf` matches the template
- [ ] The template is still in `templates/`

## Hints

<details><summary>Hint 1</summary>

Create the directory first with `mkdir`.

</details>

<details><summary>Hint 2</summary>

`cp source destination` copies a file and lets you choose the new name.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `templates` · mode `755`
📄 `templates/nginx.conf.example` · mode `644` · 79 bytes

## Try it

```bash
./lab.sh start copy-config-template
```
