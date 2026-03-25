# Stable Releases

This project now has a dedicated stable-cut workflow.

## Development vs stable

- Active development happens on the Git branch `develop`.
- The Git branch `main` is the clean integration branch for verified development states.
- The last known-good promoted release is tracked by the Git branch `stable`.
- A full exported copy of that stable release is stored outside the working files in:
  - `.stable-releases/latest`
- Older stable cuts are kept in:
  - `.stable-releases/history/`

## Create a stable cut

Only create a stable cut from a verified commit that you consider handoff-safe or milestone-stable.

```powershell
.\stable_cut.ps1 -Create -Message "M1 stable Electron baseline"
```

By default this exports `HEAD`.

You can also cut from a specific commit, branch, or tag:

```powershell
.\stable_cut.ps1 -Create -Ref c887e86 -Message "Initial stable baseline"
```

## List stable cuts

```powershell
.\stable_cut.ps1 -List
```

## What the script does

- Exports the selected Git commit into `.stable-releases/history/<release-id>`
- Refreshes `.stable-releases/latest` to match that release
- Writes a `stable-release.json` manifest with timestamp, ref, commit, and message
- Forces the Git branch `stable` to point at the promoted commit

## Important rule

Stable cuts should come from committed code, not from a dirty working tree.

Recommended workflow:

1. Do active work on `develop`.
2. Finish and verify a feature or milestone.
3. Commit it.
4. Move the verified state into `main` when appropriate.
5. Create a stable cut from the verified commit.
6. Continue development on `develop`.
