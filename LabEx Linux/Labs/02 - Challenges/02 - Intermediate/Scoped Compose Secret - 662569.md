# Scoped Compose Secret

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Compose Services, Environment Configuration, Bind Mounts, Compose Lifecycle, Container Inspection, Terminal File Editing, Password Security, Access Control Models |
| Lab page | [https://labex.io/labs/scoped-compose-secret-662569](https://labex.io/labs/scoped-compose-secret-662569) |

> Limit a Compose API token to the single reporter service that needs it instead of injecting it into every service environment.

## Steps

1. Introduction
2. Scope the API Token *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A Docker Compose app has web, worker, and reporter services. Only the reporter sends data to the external report API, but the current Compose file injects the API token into every service environment.

The secret distribution boundary is too wide: services that do not call the report API can still see the token. In this challenge, you will scope the token to the reporter service by using a mounted token file and verify that the other services no longer receive the secret.

## 2. Scope the API Token

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

