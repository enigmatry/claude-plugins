---
name: off
description: Switch the Enigmatry status line off and keep it off. Use only when the user types /statusline:off.
disable-model-invocation: true
---

# Switch the status line off

Run this, where `<base directory>` is this skill's base directory, and relay the line it prints:

```sh
pwsh -NoProfile -File "<base directory>/../../scripts/Install-StatusLine.ps1" -Action Off
```

It puts back the status line `settings.json` had before, or removes `statusLine` when there was none, deletes
the installed script and records the choice, so later sessions and plugin updates leave the status line off.
`/statusline:on` switches it on again.
