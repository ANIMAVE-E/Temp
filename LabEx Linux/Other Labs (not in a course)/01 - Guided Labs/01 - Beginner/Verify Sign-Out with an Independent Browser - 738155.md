# Verify Sign-Out with an Independent Browser

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 60 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Secure Sessions, Security Ethics, Authentication, Remediation Validation, Security Reporting, Permission Modification, Default Permissions |
| Lab page | [https://labex.io/labs/cybersecurity-verify-sign-out-with-an-independent-browser-738155](https://labex.io/labs/cybersecurity-verify-sign-out-with-an-independent-browser-738155) |

> Assess a corrected sign-out flow with Burp Repeater and two independent browser sessions, preserving the second browser and working fresh sign-in.

## Steps

1. Introduction
2. Establish Browser A's Normal Booking *(checked)* *(locked)*
3. Retain Browser A's Successful Requests *(checked)* *(locked)*
4. Test the Current-Session Boundary *(checked)* *(locked)*
5. Preserve the Accepted Test Evidence *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

The studio team has changed how **Sign out this browser** handles sessions. Ending every session would make the old cookie fail, but it would also interrupt another browser that the member still wants to use. Acceptance must cover both the security result and the promised normal behavior.

You will retain Browser A's original account and booking requests in Burp Repeater, establish a distinct Browser B session for the same member, and test both after signing out A. Your handoff combines private HTTP evidence and a password-free acceptance decision. The environment is independent: no earlier files, sessions or Burp tabs carry over.

Complete **Replay a Booking Request After Sign-Out** first. You should know how to start Burp's temporary project, keep interception off, send history rows to Repeater, read HTTP status and save an XML item. This lab repeats the operational path and adds an independent-session comparison. All accounts and bookings are synthetic. Allow about 60 minutes including reading and ordinary mistakes; this is an author estimate.

## 2. Establish Browser A's Normal Booking

*Locked on the site. Needs LabEx Pro.*

## 3. Retain Browser A's Successful Requests

*Locked on the site. Needs LabEx Pro.*

## 4. Test the Current-Session Boundary

*Locked on the site. Needs LabEx Pro.*

## 5. Preserve the Accepted Test Evidence

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

