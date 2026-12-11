# Trimaxion Agent

**English** · [Русский](README.ru.md)

An independent third-party tool for trading USDT perpetual futures on BingX. It runs locally on
your own Windows PC with your own API keys (withdrawal rights disabled). This repository is the
shop window: the landing page, the license file, publication and a release with builds. The
trading-core sources are not published; the key checker is open but not required for activation.

**Not affiliated with BingX and not an official exchange product.** Leveraged futures trading is
risky; past results do not guarantee future ones.

## What is where

| File | What it is |
|---|---|
| `index.html` | landing page (GitHub Pages) |
| Releases → `Trimaxion-Agent-Setup.exe` | installer for Windows 10/11 (x64) |
| Releases → `Trimaxion-Agent-portable.zip` | portable build: unzip anywhere and run `TrimaxionAgent.exe` |
| Releases → `trimaxion-checker.zip` | optional key checker: a `.bat` launcher + the open `uid.ps1` (not needed for activation) |
| Releases → `license.bin` | encrypted list of UIDs for activated builds |
| Releases → `results.json` | results from the live account (updated daily) |
| `checker/` | the same checker scripts in plain text (optional) |
| `img/` | screenshots of the app, used by the landing page and this README |
| `SECURITY.md` | SHA-256 of the current files, VirusTotal report links and how to verify |

## What it looks like

| Overview: the closed book, metrics | Charts: dark theme, manual trading |
|---|---|
| ![Overview](img/ui-overview-en.jpg) | ![Charts](img/ui-charts-en.jpg) |

Screenshots from the working account, December 2026, 30-day window. Money amounts in the frames
are hidden — on your account they will be your own.

Two more screens: [Scanner](img/ui-scanner-en.jpg) — the state of 172 symbols and why there is no
entry yet (no latch, ADX below threshold); [Insights](img/ui-insights-en.jpg) — self-diagnostics:
a single order-book writer, BingX bans over 24 hours, a guard check.

## How it works

1. Signing up on BingX via the author's invitation is the only condition for the free build.
2. You create an API key: "read" + "futures trading" permissions, **withdrawal disabled**.
3. At startup the app reads the UID of your API key itself. After signing up via the link,
   install the app and message the owner — they activate your UID. There is no UID to send:
   the app reads it itself. If the app is already running, activation arrives within an hour
   or after a restart. Telegram is only for contact — you do not need a Telegram account for
   the app to work.
4. The build installs into its own folder. If keys are missing, the app shows instructions with
   the exact `.env` path — keys are read only from there, never searched anywhere else.

## The bot is optional

The program is not only auto-trading. The same interface works as a terminal: the Charts tab
offers BUY/SELL with margin, leverage, notional and risk calculated BEFORE sending; SL/TP go to
the exchange with the same click. Manual positions are never closed or managed by the agent
(they are tagged "manual"), so hands and bot do not fight over one position. You can skip the
desks and the scanner entirely — what remains is a terminal on the same account and the same key.

## Security

- The portable zip is for those who prefer not to run an unsigned installer: unzip into your own
  folder and run `TrimaxionAgent.exe`; a `.env` with instructions appears next to it.
- The checker is plain text (`.ps1`, ~130 lines) plus a launcher `.bat`; no executables at all.
  It is optional: activation works without it, the app reads the UID itself.
- No telemetry in the build: keys go only to the BingX API.
- No paid code signature — that is why SmartScreen may warn. File hashes and VirusTotal report
  links by hash are in `SECURITY.md`; you can verify before running.

## Links

- Landing: https://valerymatsiukevich.github.io/TrimaxionAgent/
- Release: https://github.com/ValeryMatsiukevich/TrimaxionAgent/releases/latest
- Contact: support chat https://t.me/TrimaxionAgentChat · author https://t.me/Azvm9999
