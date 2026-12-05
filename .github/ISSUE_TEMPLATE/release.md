---
name: App release
about: The steps before and after an app release, one issue per release
title: "Release flutter "
labels: release
---

## Before the release pull request is merged

- [ ] The server version the app needs is released and its image published
- [ ] The release candidate (the newest Android release build on `main`) was installed on a phone or emulator and used against the released server
- [ ] Testers' feedback on the candidate is answered: fixed, or written down below as known issues
- [ ] Store notes for this version are written in customers' words, in every language, and `check_listing` passes
- [ ] Go / no-go: open bugs and tester feedback reviewed; the decision and its reason written below

## After the merge

- [ ] The release job was approved, and the signed files are attached to the GitHub Release
- [ ] Support staff were told what changed, and which version fixes what
- [ ] With a store account: the staged rollout started small, and crash rates were watched before it grew

## Decision and known issues
