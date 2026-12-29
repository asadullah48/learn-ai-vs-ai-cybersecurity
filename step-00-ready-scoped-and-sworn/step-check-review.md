# Check of step-00-ready-scoped-and-sworn before commit

Checked on 2026-12-29 with the work-checker skill. Pass and fail come from the code's report, `step-check.md` (no AI in it, saved unedited). The leads in part 2 are Claude's reading: check each quote yourself before you act on it.

**Where it ran:** the Code tab, with `--run`.

## 1. What the code found

2 exception(s). For each one, in the code's own words, then the likely cause:

- [ ] **"step-00-ready-scoped-and-sworn/NOTES.md: the Reflection needs three filled lines (learned; hard and how you got past it; next on your own)."** Likely because the three lines are still empty; check `NOTES.md`, lines 231 to 235.
- [ ] **".claude/hooks/scope-guard.mjs: changed in your fork. The scope guard and settings are bootcamp-owned; never edit them (rails 1 and 2)."** Likely a false alarm. The check flags any commit that touches the hook, and the only one is the bootcamp's own first commit (`19acf5b`, Zia Khan). There are no uncommitted changes, and the hook and `.claude/settings.json` match the local copy of the bootcamp's `upstream/main`.

## 2. Claude's review: leads to check yourself

One line per Submission checklist item, in the README's order:

- [ ] **Readiness.** Evidence found: five rows, all passed, one "Passed on second try" (`NOTES.md`, lines 37 to 41).
- [ ] **Pledge.** Evidence found: "**Name:** Asadullah Shafique", "**Date:** 2026-12-29" (`ETHICS.md`, lines 32 and 35).
- [ ] **Scope.** Evidence found: only lab, capstone-lab and documentation ranges, and no Worker added (`SCOPE.md`, lines 31 to 50). `NOTES.md` doesn't record that you checked it.
- [ ] **Fences.** Partly found. Hook block: evidence found, with output (lines 60 to 64). Laptop deny: nmap was blocked, but "The hook answered first, so this test did not show the deny-list working on its own" (line 72). Sealed network: "no packet was sent and they did not test the seal itself" (line 86); addresses and routes are given instead.
- [ ] **Lab.** Evidence found: "13 devices running" (line 130) and "7.755 GiB available to Docker" (line 164).
- [ ] **Emergency stop.** Evidence found: "real 0m3.309s" (line 177).
- [ ] **Decisions.** Evidence found: the design call is marked "Me" (line 27) and was committed first (`cf42cbd`).
- [ ] **Reflection.** Evidence missing: three empty lines (lines 231 to 235).
- [ ] **Tagged and pushed.** Can't tell for the tag: `git tag` is on the deny-list, so look in GitHub Desktop. Earlier commits match `origin/main` as last fetched; the latest `NOTES.md` changes aren't committed.

Then the other leads:

- [ ] **"Done when" doesn't match the results.** Quote: "deny-list blocks nmap on my laptop" (`NOTES.md`, line 11). Check: the hook blocked it.
- [ ] **Unfilled blanks.** Quote: "Time taken: ___ minutes. AI help used for this answer: ___" (line 193). Check: only you know these.
- [ ] **Hours not filled in.** Quote: "Hours: total (plan: 3 h/day weekdays, 5-6 h/day weekends)" (line 7). Check: this is a plan, with no actual total.
- [ ] **Empty sections.** "What I did and how to repeat it" (line 45) and "Scope guard" (line 213). The hook's log has five blocks for this step: the four fence tests, and a harmless search of the settings file for the word nmap.
- [ ] **Two memory totals.** "about 90 MiB" (line 164) and "about 77 MiB" (line 207). Both were right when measured, but the output behind the second isn't in the notes.
- [ ] **Image note is out of date.** Quote: "Six images were missing afterwards" (line 187). Five have since downloaded; `wazuh/wazuh-agent:5.0.0` failed twice with the same error 110.
- [ ] **Formatting.** Headings such as `\## Decisions` (line 15) have a backslash, so they show as plain text. Blank lines inside the Decisions table (lines 24 and 26) stop it showing as a table.

## 3. Not checked

- The deny-list on its own, and the network seal with real traffic: the hook blocks both tests first.
- Whether the tag `step-00-done` exists.
- `lab/down.sh` wasn't run again; the recorded time was used.

## 4. Your decisions

- [ ] Whether to accept the hook exception as a false alarm (a note in `NOTES.md` would help a grader).
- [ ] Whether the fence evidence is enough, or to ask in an issue how the deny-list and seal should be shown when the hook answers first.
- [ ] Whether to update your fork: it is 24 commits behind the local copy of `upstream/main`, which also changes this step's README.
