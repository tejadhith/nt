---
name: nt
description: Read, search, create and edit Apple Notes on macOS with the nt command-line tool, including checklists (ticking and unticking items) and folders. Use when asked to read, find, write, change, tick off, move or delete Apple Notes, Notes checklists or Notes folders.
---

# nt: Apple Notes from the shell

## Before you start

- Run `which nt`. If it's missing, tell the user to build nt from its repository (see its README) and put it on `PATH`. Don't fall back to AppleScript.
- If nt says it needs Full Disk Access, ask the user to grant it to the app you run in (System Settings › Privacy & Security › Full Disk Access) and restart that app. You can't grant it yourself.
- Errors go to stderr with exit status 1.

## Output

- One tab-separated row per item. `-j` anywhere on the line prints JSON instead: an array of objects with the same keys, and full ids.
- Ids print as their first 8 characters, longer where 8 aren't unique. Any unique id prefix of 4 or more characters works, in any case. nt refuses an ambiguous prefix or title and lists the matches on stderr; it never guesses.
- `ls`: `type id title parent`. `ls FOLDER`: `id title modified`. `grep`: `id title folder`.
- `cat`: `n style done todo text`. `n` is the line number, 0 being the title. `done` is 0 or 1 on checklist items and empty otherwise; `todo` is the checklist item's id.
- `style`: 0 title, 1 heading, 2 subheading, 3 body, 4 monospaced, 100 bulleted, 101 dashed, 102 numbered, 103 checklist.
- `new`, `mv`, `rm`, `mkdir` and `rmdir` print an id. `add`, `set`, `tick` and `untick` print the whole note.
- A soft line break inside a line prints as U+2028. Write it as a newline in LINE or TEXT.

## Rules

- Pass ids, never titles, to anything that writes. Take them from `ls`, `grep`, `cat` or the output of `new` and `mkdir`. Titles repeat.
- Run `cat` on a note before you edit it, and take line numbers and todo ids from that output.
- Pass `-e TEXT` to every `set`, `tick` and `untick`, with TEXT copied from line N in your last `cat`. If the line has changed, nt writes nothing, prints the line as it is now, says `line N has changed` and exits 1. Run `cat` again and redo the edit against the new text.
- `set` replaces the whole line and drops its inline formatting. It refuses lines that hold attachments.
- `rm` and `rmdir` move notes to Recently Deleted. Never delete a note for good: don't empty Recently Deleted, and don't delete through AppleScript or the database.
- `grep` lists live notes first, then notes in Recently Deleted, whose folder reads `Recently Deleted`. Don't present those as current. Titles only find live notes and folders; an id still finds a deleted note.
- Locked notes can't be read or changed. Shared read-only notes can't be changed.
- iCloud: nt uploads changes to iCloud notes in the background, through Notes.app, which it starts hidden if needed and quits afterwards. Commands return at once; never wait for the upload. Run `nt sync` only when the user wants to know a change reached iCloud: it waits for pending uploads, then lists any that failed as `id error` and exits 1. Tell the user what it lists: those changes are saved on this Mac but not in iCloud yet, and nt retries them on its next change. After `rmdir` on an iCloud folder, its notes reach iCloud's Recently Deleted, but the empty folder can stay on other devices for a while.

## Commands

The examples run in order. `$F` is a folder id from `nt ls`.

```sh
nt ls                                                         # accounts and folders
nt ls "$F"                                                    # notes in folder $F
N=$(nt new "$F" "Groceries" "For the week" "[ ] milk" "[ ] eggs")   # new note; prints its id
nt cat "$N"                                                   # read it
nt -j cat "$N"                                                # read it as JSON, with full ids
nt add "$N" "[ ] bread" "Pay by card"                         # append; "[ ] " open item, "[x] " ticked item
nt -e "For the week" set "$N" 1 "For the weekend"            # replace line 1 if it still reads "For the week"
nt -e "milk" tick "$N" 2                                      # tick line 2
D=$(nt cat "$N" | awk -F'\t' '$5 == "eggs" {print $4}')       # a checklist item's id
nt -e "eggs" tick "$N" "$D"                                   # tick by item id
nt -e "milk" untick "$N" 2                                    # untick line 2
nt -e "eggs" set "$N" "$D" "[ ] 12 eggs"                      # a marker sets the state too; the item keeps its id
nt grep "milk"                                                # notes containing the text, ignoring case
S=$(nt mkdir "Archive" "$F")                                  # subfolder of $F; with no parent, a folder in On My Mac
nt mv "$N" "$S"                                               # move to another folder in the same account
nt rm "$N"                                                    # to Recently Deleted
nt rmdir "$S"                                                 # notes to Recently Deleted, then the folder
```

`rmdir` refuses Recently Deleted, an account's default folder and folders that have subfolders.
