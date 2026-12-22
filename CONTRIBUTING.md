# Contributing

Keep contributions reproducible and independently reviewable. Identify the source and license of third-party material. Keep private product implementations, raw logs, credentials, Unreal Engine binaries and marketplace assets outside this repository.

Changes to task inputs, runners, reporting or judging need behavioral tests and a description of their effect on comparability. Run the repository checks from the root with Python 3.12+ and PowerShell 7.

```powershell
pwsh -NoProfile -File ./scripts/validate_repository.ps1
```

See the [protocol](benchmark/v0.2/README.md) and [publication notice](NOTICE.md).
