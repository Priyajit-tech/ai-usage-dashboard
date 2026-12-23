# Install the usage collector on your laptop

The collector records how Claude Code and Codex are used on your laptop and sends it to a shared dashboard. Setup takes about 5 minutes. It uses no AI tokens.

## What it sends

Read this first. Once installed, it runs in the background until you [pause](#pause-it-or-leave-out-a-folder) or uninstall it.

- **Your prompts, as text.** Dashboard admins can read them. They are deleted after 30 days, unless the admin changed that.
- **Short labels of what the agent did,** such as the command it ran, and the instructions given to Claude subagents. Admins only.
- **Names and sizes of the files the agents read,** and of instruction files such as `CLAUDE.md`. Never the text inside them.
- **Names and sizes of what each session starts with:** tools, MCP servers, skills, subagents, hooks and instruction files. Never their text. Admins only.
- **Numbers:** tokens, models, times, limits, project names, and the email of the Claude and Codex accounts.
- **When you paused the collector,** from when to when. Admins only. Never what you did in that time.

Passwords and keys in common formats are removed first, but unusual ones can get through. Do not install it on a laptop whose owner has not agreed to this.

## 1. Get your install code from your admin

It looks like `ABCD-EFGH-JKMN`. It tells the dashboard who you are and which laptop this is. It works once, within 7 days. Keep it private.

You need no GitHub account and no other tools.

## 2. Run one command

It downloads the newest version, installs it and shows its status.

**Windows,** in PowerShell:

```powershell
irm https://priyajit-tech.github.io/ai-usage-dashboard/setup.ps1 | iex
```

**Mac,** in Terminal:

```bash
bash -c "$(curl -fsSL https://priyajit-tech.github.io/ai-usage-dashboard/setup.sh)"
```

The first time, it asks for your install code. Type or paste it and press Enter. There are no other questions.

It first shows your laptop's name and yours. If they are wrong, tell your admin. It should then say **Connected: the test record arrived.**

It records from now on. Your earlier sessions are not sent. To send those too, see [below](#send-earlier-sessions).

## 3. Finish

1. Close and reopen Claude Code and Codex.
2. In Codex, open `/hooks` and approve the new hook.
3. Optional, for Claude limits: run `claude auth login` with the account you use in the Claude app.

## 4. Check that it works

Send any prompt in Claude Code or Codex, wait a minute, then run:

**Mac:**

```bash
~/.usage-telemetry/usage-collector status
```

**Windows:**

```powershell
& "$HOME\.usage-telemetry\usage-collector.exe" status
```

`Last send` should end in `ok`, with `Waiting: 0` and `Rejected: 0`. If so, tell your admin.

## Pause it, or leave out a folder

**Doing something personal?** Pause first. Prompts are sent seconds after each reply, so pausing afterwards does not take them back.

**Mac:**

```bash
~/.usage-telemetry/usage-collector pause
```
```bash
~/.usage-telemetry/usage-collector resume
```

**Windows:**

```powershell
& "$HOME\.usage-telemetry\usage-collector.exe" pause
```
```powershell
& "$HOME\.usage-telemetry\usage-collector.exe" resume
```

It stays paused until you resume, also after a restart. What you do while paused is never sent, not even later. That includes work.

To let it end by itself, add a time: `pause 30m`, `pause 2h` or `pause 1d`. Running `pause` again sets a new end, and `resume` ends it early. **Finish private sessions before the time is up:** whatever comes after it is recorded, also in a session that is still open.

**Your admin sees that you paused, and from when to when,** so that a gap in the numbers is not mistaken for less work.

**Is there a folder for personal things?** Then leave it out for good, so you need not remember to pause. Put your own folder in place of `~/personal`.

**Mac:**

```bash
~/.usage-telemetry/usage-collector ignore ~/personal
```

**Windows:**

```powershell
& "$HOME\.usage-telemetry\usage-collector.exe" ignore "$HOME\personal"
```

This covers everything inside the folder. `unignore` with the same folder records it again from then on. Your admin is not told about ignored folders. `status` shows whether you are paused and which folders are left out.

Good to know:

- **Start a new session after a pause.** If you continue or fork a private one, its new messages are sent and can refer to the private part.
- **The folder is the one Claude Code or Codex works in.** If you work elsewhere and it opens a file in an ignored folder, the file's name and the command are still recorded.
- **Limit percentages** still include personal use, because they are totals for the account.
- **What was already sent stays.** Ask your admin to delete it.

## If something goes wrong

| What you see | What to do |
|---|---|
| `An install code has 12 letters and numbers` | Check the code, then repeat step 2. |
| `This install code is wrong, already used, or older than 7 days` | Ask your admin for a new one. |
| `Could not reach …` | Check your internet connection, then repeat step 2. |
| `Not connected yet` | Check your internet connection. Nothing is lost: it keeps trying every 5 minutes. |
| Codex is not recorded | Run `status`. It says where it looks for Codex logs, how many it read, and whether Codex runs inside Linux (WSL), which is not recorded. Send the output to your admin. |
| `Waiting` is more than 0 | Check again in 5 minutes. It retries by itself. |
| `Rejected` is more than 0 | Send your admin the full output of `status`. |
| `private.json cannot be read` | Nothing is recorded or sent. Do not delete only that file: what you hid could then be sent. [Uninstall](#uninstall) with both commands, then install again with a new code, without `--import`. Then ignore your folders again. |
| `The program could not be downloaded` | Check your internet connection, then repeat step 2. |
| `The download is damaged` | Repeat step 2. If it happens again, tell your admin. |
| Windows or antivirus blocks the program | It is not signed yet. Ask your admin. Do not turn your protection off. |

## Update

Run the same command as in [step 2](#2-run-one-command). Your settings, pauses and connection stay, and it asks for no code. Then close and reopen Claude Code and Codex. If Codex asks about the hook again, approve it in `/hooks`.

Updates never install by themselves. Your admin tells you when there is one.

## Send earlier sessions

Optional. This sends your sessions since the date you give, **including their prompts**. Change the date first.

**Mac:**

```bash
~/.usage-telemetry/usage-collector rescan --since 2026-12-01
```

**Windows:**

```powershell
& "$HOME\.usage-telemetry\usage-collector.exe" rescan --since 2026-12-01
```

## Uninstall

Close Claude Code and Codex first.

**Mac:**

```bash
~/.usage-telemetry/usage-collector uninstall
```
```bash
rm -r ~/.usage-telemetry
```

**Windows:**

```powershell
& "$HOME\.usage-telemetry\usage-collector.exe" uninstall
```
```powershell
Remove-Item -Recurse "$HOME\.usage-telemetry"
```

This puts your Claude Code and Codex settings back. It does not delete what was already sent. Ask your admin for that.
