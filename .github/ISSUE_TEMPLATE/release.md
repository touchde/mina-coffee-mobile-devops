---
name: Release checklist
about: The steps for one app release, from release candidate to full rollout
title: "Release flutter-vX.Y.Z"
labels: release
---

## Before the release pull request is merged

- [ ] All required checks are green on `main`
- [ ] The release candidate (the newest "Android release" build on `main`) was installed and used as a release build
- [ ] Testers' feedback on the candidate is answered: fixed, or written down as known issues
- [ ] Store release notes are written in users' words (`flutter/fastlane/metadata`), and `check_listing` passes
- [ ] The server version the app needs is already deployed
- [ ] Go / no-go: crash-free rate, open bugs, and tester feedback reviewed; decision written here

## After the merge

- [ ] The release job was approved, and the signed files are attached to the GitHub Release
- [ ] Support and staff were told what changed and which version fixes what
- [ ] The staged rollout started at a small percentage
- [ ] Crash and error rates watched for a day before the rollout grows
