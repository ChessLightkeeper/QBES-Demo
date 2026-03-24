# QBES Checkpoints

This project uses a small in-repo checkpoint system instead of `git`.

Snapshots are stored under `.qbes-checkpoints\snapshots\v0001`, `.qbes-checkpoints\snapshots\v0002`, and so on.

## Create a checkpoint

```powershell
.\checkpoint.ps1 -Create -Message "Finished enemy turn selection"
```

If you omit `-Message`, the checkpoint still gets created.

## List checkpoints

```powershell
.\checkpoint.ps1 -List
```

## Restore a checkpoint

```powershell
.\checkpoint.ps1 -Restore v0002
```

You can also pass just the number:

```powershell
.\checkpoint.ps1 -Restore 2
```

Restore copies files from the selected snapshot back into the project root. It does not delete files that were added after the snapshot was taken.

## What is excluded

The checkpoint store does not copy itself. It also skips common generated folders such as `node_modules`, `dist`, `build`, `out`, and `coverage`.
