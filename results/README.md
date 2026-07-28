# Published run results

Store each run under `results/<task-id>/<configuration-id>/<run-id>/result.json` and keep all referenced evidence inside the same run directory. Validate before publication:

```powershell
pwsh -NoProfile -File ./scripts/Test-RunResult.ps1 -Path ./results/<task-id>/<configuration-id>/<run-id>/result.json
```

Retain failed and invalid outcomes, but publish only allowlisted, sanitised evidence: final screenshots or videos, gameplay acceptance results, compile/PIE/save-reopen/package conclusions, aggregate timing and asset-count statistics, and failure summaries with no private implementation details.

Both configurations receive identical access to a private asset retrieval capability provided by SeeleAI. Its implementation, internal metadata, and operational details are confidential and excluded from this repository. Never publish raw Agent traces, complete terminal logs, Skill-loading records, asset-service responses, internal paths, endpoints, identifiers, download URLs, source code, hashes, or version identifiers belonging to a private company system.

Publish only licensed media. Company branding, product links, claims, screenshots, videos, and result details require explicit company approval.
