# nt

Read and edit Apple Notes from the command line. Built for coding agents, usable by people. One Objective-C file, golfed.

```
$ nt new Work "Release" "Ship it" "[ ] tag v1" "[x] write notes"
6D762EED
$ nt cat Release
0	0			Release
1	3			Ship it
2	103	0	87C2A0DE	tag v1
3	103	1	6B09F2C6	write notes
$ nt tick Release 87c2
$ nt -e "Ship it" set Release 1 "Ship it Friday"
```

## Set up with a coding agent

Paste this into Claude Code, Codex or another coding agent:

```
Set up nt, a command-line tool for Apple Notes, and its agent skill. Don't create, change or delete any note or folder while you do this.

1. Clone https://github.com/tejadhith/nt into ~/.local/src/nt (create the parent folder if needed) and run ./build in it.
2. Put nt on my PATH without sudo: symlink the built nt into ~/.local/bin, creating that folder if needed. Only if ~/.local/bin isn't on my PATH yet, add it in my shell's startup file, and use the full path to nt for the rest of this setup.
3. Symlink the repo's skills/nt folder into the skills folder of the agent you are (Claude Code: ~/.claude/skills, Codex: ~/.codex/skills, otherwise the folder your agent reads skills from), creating the skills folder if needed. If an nt skill is already there, ask me before replacing it.
4. Run nt ls. If it says it needs Full Disk Access, ask me to grant it to the app you run in, in System Settings › Privacy & Security › Full Disk Access, and to restart that app; you can't grant it yourself. Then run nt ls again. It only reads.
5. Tell me what you installed where.
```

> **Private API.** `nt` drives `NotesShared.framework`, the private framework Notes.app is built on. Apple can change it in any update, and a bad write could damage a note. Back up your notes before you rely on it. Tested on macOS 27.2.

## Build

```
./build
```

This needs the Xcode command line tools. It produces `./nt`; put it on your `PATH`.

## Full Disk Access

Notes keeps its data in `~/Library/Group Containers/group.com.apple.notes`. A process without Full Disk Access gets `EPERM` there, and macOS shows no prompt. Grant it to the app you run `nt` from (Terminal, iTerm, your editor or agent) in **System Settings › Privacy & Security › Full Disk Access**. `nt` inherits it. Without it, `nt` says so and exits.

## Commands

| Command | Does |
|---|---|
| `nt ls` | list accounts and folders: `type id title parent` |
| `nt ls FOLDER` | list notes in a folder: `id title modified` |
| `nt cat NOTE` | print a note, one row per line: `n style done todo text` |
| `nt grep TEXT` | find notes whose text contains TEXT, ignoring case: `id title folder`, live notes first, then those in Recently Deleted |
| `nt new FOLDER TITLE [LINE]...` | create a note and print its id |
| `nt add NOTE LINE...` | append lines |
| `nt set NOTE N LINE` | replace line N |
| `nt tick NOTE N` / `nt untick NOTE N` | tick or untick a checklist item |
| `nt mv NOTE FOLDER` | move a note to another folder in the same account |
| `nt mkdir NAME [PARENT]` | create a folder in On My Mac, or in PARENT (a folder or an account) |
| `nt rm NOTE` | move a note to Recently Deleted |
| `nt rmdir FOLDER` | move a folder's notes to Recently Deleted and delete the empty folder |
| `nt sync` | wait for iCloud uploads still in progress and list any that failed: `id error` |

- **NOTE, FOLDER, PARENT**: an id, a unique prefix of one (4 characters or more, any case), or an exact title. Titles only match live notes and folders, not those in Recently Deleted or deleted; an id or prefix finds a deleted note too. A title or prefix that matches several items is refused, and the matches are listed on stderr. Use ids in scripts.
- **N**: a line number from `cat` (0 is the title), or a checklist item's `todo` id or a unique prefix of it (4 characters or more).
- **Ids**: tab-separated output shortens every id to its first 8 characters, longer only where 8 aren't unique. `-j` prints full ids.
- **LINE**: plain text, `[ ] text` for an open checklist item, or `[x] text` for a ticked one. A newline inside LINE becomes a soft line break (U+2028).
- **`-j`** anywhere on the line prints JSON instead of tab-separated rows.
- **`-e TEXT`** anywhere on the line makes `set`, `tick` and `untick` write only if line N reads TEXT now. Otherwise nothing changes: `nt` prints the line as it is, says `line N has changed` and exits 1. Use it when the note may have changed since you read it.
- `add`, `set`, `tick` and `untick` print the note afterwards. `new`, `mv`, `rm`, `mkdir` and `rmdir` print the id.
- Errors go to stderr with exit status 1.

`style` is Notes' paragraph style: 0 title, 1 heading, 2 subheading, 3 body, 4 monospaced, 100 bulleted, 101 dashed, 102 numbered, 103 checklist. `set` keeps the line's style unless LINE starts with a checklist marker, and keeps a checklist item's id. It replaces the whole line, so inline formatting on that line is lost, and it refuses lines that hold attachments. `add` copies the font of the note's last character.

## Agent skill

`skills/nt/SKILL.md` teaches a coding agent nt's commands and output, and rules for editing safely: ids instead of titles, `cat` before an edit, `-e` on every edit, Recently Deleted only. To install it, copy or symlink `skills/nt` into your agent's skills folder:

```
ln -s "$PWD/skills/nt" ~/.claude/skills/nt
```

Codex reads `~/.codex/skills`; other agents read `~/.agents/skills` or their own folder. Claude Code, Codex, Devin and GitHub Copilot all read this format.

## Limits

- Locked notes can't be read or changed. Shared read-only notes can be read but not changed.
- `nt` never deletes a note for good: `rm` and `rmdir` use Recently Deleted. `rmdir` refuses Recently Deleted and other special folders, an account's default folder and folders with subfolders.
- iCloud: Notes.app uploads new notes and folders on its own, but not changes another process makes to existing ones, and `nt` can't upload itself: that side of `NotesShared` needs the CloudKit entitlement only Notes.app has. So `nt` has Notes.app move each changed iCloud note into the folder it is already in. That edit is Notes.app's own, so Notes.app uploads the note within about 10 seconds, and it leaves the note's text, fonts and checklist ids as they are. This happens in the background: `nt` saves, adds the note to a queue in `~/Library/Caches/nt/`, starts a helper and exits in about 0.1 seconds. The helper (one at a time; later runs only add to its queue) starts Notes.app hidden if it isn't running, waits until the Notes database shows each note as uploaded, and quits Notes.app again if it started it and you haven't opened a Notes window since. `nt sync` waits for the queue to empty and lists what didn't upload, with the reason, exiting 1 if anything is left. A note that failed stays queued and is retried by the next `nt` change or `nt sync`; errors are also written to `~/Library/Caches/nt/log`, which keeps only its newest 32 KB once it passes 64 KB. The app you run `nt` from must be allowed to control Notes.app (macOS asks the first time). Deleting an iCloud folder sends its notes to iCloud's Recently Deleted, but the empty folder can stay on your other devices until Notes.app syncs it. On My Mac notes need none of this.
- Notes.app can stay open; it picks up changes at once.
- Notes' "Auto Sort Checked Items" only acts when you tick in Notes.app. `nt` keeps the stored order.

## Test

```
./test
```

The test runs every command inside a new On My Mac folder named `nt-test-…`, reads each result back with `nt`, with Notes.app's scripting and with a read-only look at the Notes database, then removes the folder; its notes go to Recently Deleted. It also runs every example in the skill, in order, in a second scratch folder, and checks what they leave behind. It checks the log limit on a padded copy of the log and puts the real log back afterwards. It starts Notes.app if it isn't running and quits it afterwards. It needs `jq`, and permission to control Notes.app the first time.

```
./test-icloud
```

`test-icloud` does the same in a new iCloud folder named `nt-icloud-test-…`: it checks that every change returns in under a second, runs `nt sync` after each one, checks that the Notes database marks the note as uploaded and that Notes.app left the text unchanged, and checks that a burst of changes during one upload all arrive. Run it with Notes.app open to test uploads through a running Notes.app, and with Notes.app quit to test that the helper starts it hidden and quits it. It refuses to start while `nt` still has uploads queued. Its scratch folders end up deleted on this Mac; iCloud drops them when Notes.app next syncs them.

## Size

`nt.m` is 14,096 bytes.
