# StreamShorts

An application to create short form videos from long form content.

## Install / upgrade

### Windows (PowerShell)

```powershell
irm https://raw.githubusercontent.com/StevanFreeborn/stream-shorts/main/scripts/install.ps1 | iex
```

Or run the script from the repo:

```powershell
./scripts/install.ps1
```

### Linux / macOS

```bash
curl -fsSL https://raw.githubusercontent.com/StevanFreeborn/stream-shorts/main/scripts/install.sh | bash
```

Or run the script from the repo:

```bash
bash ./scripts/install.sh
```

By default the scripts install to `~/stream-shorts/bin` and preserve an existing `appsettings.json` during upgrades. Add that `bin` directory to your `PATH` to run `stream-shorts`.
