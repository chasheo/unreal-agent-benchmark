# Published run results

Store each run under `results/<task-id>/<configuration-id>/<run-id>/result.json` and keep all referenced evidence inside the same run directory. Validate before publication:

```powershell
pwsh -NoProfile -File ./scripts/Test-RunResult.ps1 -Path ./results/<task-id>/<configuration-id>/<run-id>/result.json
```

Retain failed and invalid runs. Publish only licensed media. `seele-agent-system` results must contain approved sanitised evidence only; company branding, product links, claims, screenshots, videos, and result details require explicit company approval.
