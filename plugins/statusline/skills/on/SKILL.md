---
name: on
description: Switch the Enigmatry status line on, also when settings.json has another status line. Use only when the user types /statusline:on.
disable-model-invocation: true
---

# Switch the status line on

Run this, where `<base directory>` is this skill's base directory, and relay the line it prints:

```sh
pwsh -NoProfile -File "<base directory>/../../scripts/Install-StatusLine.ps1" -Action On
```

It installs the status line script in the Claude Code user folder and points `statusLine` in `settings.json`
at it. A status line that was there before is remembered, so `/statusline:off` can put it back.
