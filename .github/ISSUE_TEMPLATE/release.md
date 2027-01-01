---
name: Release checklist
about: Steps to ship an iOS build to TestFlight and the App Store.
title: "Release <version> (build <number>)"
labels: ''
assignees: ''

---

Copy this checklist into a new issue for each App Store submission. Delete anything that doesn't apply.

Why it works this way: [decision 0005](https://github.com/The-Forest-Network/the-forest-network-meta/blob/main/Decisions/0005-release-branches.md). For a hotfix, start `hotfix/<version>` from `main` and use it wherever this says `release/<version>`.

## Before the build

- [ ] Every PR for the release is merged into `develop`.
- [ ] Create `release/<version>` from `develop`. From here on, only fixes for this release go on it; don't merge `develop` into it.
- [ ] Open a `release/<version>` → `main` PR with exactly one `pr-` label (e.g. `pr-misc`). Leave it open until the release is live.
- [ ] On the release branch, `MARKETING_VERSION` in `project.yml` is the new version and `CURRENT_PROJECT_VERSION` is higher than any build already uploaded (bump it, run `xcodegen`, re-record snapshots with the `record-snapshots` label).
- [ ] After the bot's snapshot commit, click "Approve and run workflows" on the PR; checks don't start on their own.
- [ ] Anything the app links to is live: terms, privacy policy, support page, support email (send a test message).
- [ ] The App Review demo account signs in on a fresh device against production, including any identity-confirmation step. Keep its credentials and recovery key out of chat and issues.

## Build

- [ ] Check out the latest commit of the release branch. `git status` is clean, including `Package.resolved`; opening Xcode can modify it, so check again after packages resolve.
- [ ] Archive with the Xcode version the project currently builds with (the newest Xcode may not compile it).
- [ ] Upload to App Store Connect and wait for processing.
- [ ] Answer export compliance for the build. `ITSAppUsesNonExemptEncryption` is deliberately unset, so answer per build as the project's compliance notes say.
- [ ] Tag the archived commit `<version>-<build>` and push only that tag (`git push origin <tag>`, never `--tags`).

## Test the uploaded build

- [ ] Install from TestFlight on a physical device.
- [ ] Sign in and out on a fresh install.
- [ ] Send and receive messages, including in an encrypted room.
- [ ] Safety features App Review expects still work: terms shown before signing in, reporting, blocking, and a reachable contact address.
- [ ] Push notifications, calls and anything else this release touched.

## App Store Connect

- [ ] Select the build on the version.
- [ ] "What's New" text is written.
- [ ] Screenshots meet current size requirements, and more than half show the app in use.
- [ ] App Review Notes: demo credentials, how to reach each feature under review, and a screen recording on a physical device where Apple asked for one.
- [ ] EULA, privacy policy URL, support URL, age rating and App Privacy answers are correct.
- [ ] Territories and any region-specific restrictions are correct.
- [ ] Submit for review.

## While in review

- [ ] Demo account and servers (homeserver, auth service) stay up.
- [ ] Watch the support mailbox and the App Store Connect inbox; reply to reports and Apple's questions promptly.
- [ ] If rejected: fix it on the release branch, bump the build number, re-run this checklist from "Build", and reply in Resolution Center.

## After approval

- [ ] Release the version (or let the scheduled release go out).
- [ ] Once it is live, merge the release PR into `main` with a **merge commit** (not squash or rebase).
- [ ] Publish a GitHub Release from the live build's tag: `gh release create <version>-<build> --verify-tag --title "<version>" --generate-notes --latest`. The notes use the `pr-` labels.
- [ ] Merge `main` into `develop`, also with a merge commit.
- [ ] If another release is being tested, merge `main` into its branch too.
- [ ] Close this issue.
