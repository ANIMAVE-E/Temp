# Update an Environment Variable

**Topic:** Config Files · **Level 1** (Easy) · **Problem #218** · Full Access

Source: https://algorithmxlr8.io/solve-devops/update-env-variable

## Task

Too many logs. In `~/app/.env`, change `LOG_LEVEL=info` to `LOG_LEVEL=warn`.

## Checks

Your answer passes when all of these are true:

- [ ] `LOG_LEVEL=warn` and nothing else changed

## Hints

<details><summary>Hint 1</summary>

Hidden files like `.env` are edited the same way as any other file.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `app` · mode `755`
📄 `app/.env` · mode `644` · 54 bytes

## Try it

```bash
./lab.sh start update-env-variable
```
