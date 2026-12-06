# shots

A [Claude Code](https://claude.com/claude-code) skill that hands your latest screenshots to Claude with one command.

![Example session: the user types /shots 3, Claude runs the script, reads the three newest screenshots and replies "Loaded 3"](docs/demo.svg)

Take a screenshot, type `/shots`, and Claude is looking at it. No opening the file manager, no hunting for the newest file, no dragging or pasting paths.

```
/shots          the newest screenshot
/shots 3        the 3 newest screenshots
/shots 2 why is the sidebar overlapping the table?
```

## Why

Screenshots are the fastest way to show Claude a broken layout, an error dialog or a chart. Getting them into the conversation is the slow part: every screenshot lands in a folder with a name like `Screenshot from 2026-12-06 08-58-38.png`, and you have to go find it. This skill removes that step. You give a number, Claude reads that many of the newest files.

## Install

Clone the repo into your skills folder under the name `shots`:

```bash
git clone https://github.com/metviz/shots-skill.git ~/.claude/skills/shots
```

That installs it for every project. To install it for one project only, clone into that project's `.claude/skills/shots` instead.

Start a new Claude Code session (or run `/reload-plugins`) and `/shots` is available.

To update later:

```bash
git -C ~/.claude/skills/shots pull
```

### Requirements

- Claude Code
- `bash` with the standard `ls`, `grep` and `sed`. Linux and macOS have these already. On Windows, Claude Code runs commands through Git Bash, which also has them.

## First run

The first time you use it, the skill asks where your screenshots are saved. It lists the likely folders that exist on your machine and you pick one, or type a different path.

```
> /shots

  Which folder are your screenshots saved in?
    1. ~/Pictures/Screenshots
    2. ~/Desktop
    3. ~/Pictures
    4. Other

> 1

  Loaded 1: 09-16-44
```

Your choice is saved to `~/.config/shots/dir` and you are not asked again.

Usual locations, for reference:

| System | Default screenshot folder |
|---|---|
| Linux (GNOME, KDE) | `~/Pictures/Screenshots` |
| macOS | `~/Desktop` |
| Windows | `Pictures\Screenshots`, often inside `OneDrive` |

## Usage

### Load the newest screenshot

```
> /shots

  Loaded 1: 09-16-44
```

With no number, you get the single newest file. With no task, Claude confirms in one line and waits. It does not describe the image or ask what you want, so you can type your real question next.

### Load several

```
> /shots 3

  Loaded 3: 09-16-44, 08-58-38, 08-55-09
```

Files come back newest first.

### Load and ask in one go

Anything after the number is the task, and the screenshots are its input.

```
> /shots 2 the second one is before my change, the first is after. did the spacing get worse?
```

```
> /shots what does this error mean and how do I fix it?
```

```
> /shots 4 turn these wireframes into a React component
```

### Without the slash command

The skill also triggers on plain requests that refer to a screenshot you have not attached:

```
> look at my last screenshot
> check the latest 3 screenshots and tell me which one has the failing test
> i just took a screenshot of the error, what's going on?
```

### Change the folder

```
> /shots use ~/Desktop from now on
```

Or directly:

```bash
bash ~/.claude/skills/shots/scripts/latest.sh --set-dir ~/Desktop
```

## How it works

The skill is two files.

`SKILL.md` tells Claude what to do: work out the number, run the script, read each path it prints, then do the task if there was one.

`scripts/latest.sh` does the file lookup, so the result is the same every time:

```bash
$ bash scripts/latest.sh 2
/home/you/Pictures/Screenshots/Screenshot from 2026-12-06 09-16-44.png
/home/you/Pictures/Screenshots/Screenshot from 2026-12-06 08-58-38.png
```

Details of what it does:

- Sorts by modification time, newest first.
- Looks only at the top level of the folder. Subfolders are ignored.
- Counts `.png`, `.jpg`, `.jpeg` and `.webp` files, in any letter case.
- Handles spaces in file names.
- On Windows, prints `C:/Users/...` style paths.

### Script reference

| Command | Result |
|---|---|
| `latest.sh` | Path of the newest screenshot |
| `latest.sh N` | Paths of the N newest, newest first |
| `latest.sh --set-dir DIR` | Save `DIR` as the screenshot folder |
| `SCREENSHOT_DIR=DIR latest.sh N` | Use `DIR` for this run only, ignoring the saved folder |

| Exit code | Meaning |
|---|---|
| 0 | Paths printed |
| 1 | Folder missing, or no screenshots in it |
| 2 | N is not a positive whole number |
| 3 | No folder saved yet (first run); candidate folders are listed on stderr |

## Good to know

- If the folder holds fewer files than you asked for, you get what is there.
- On macOS the default screenshot folder is the Desktop, so any other image saved to the Desktop counts too. Point macOS at a dedicated folder (Screenshot app, Options, Save to) and set that folder here for cleaner results.
- "Newest" means most recently modified. Editing an old screenshot moves it to the front.
- Screenshots are read from your disk into your Claude conversation, the same as if you had attached them yourself. Check what is on screen before you load a batch.

## Platform status

| System | Status |
|---|---|
| Linux | Tested |
| macOS | Written for the built-in BSD tools, not yet tested on a Mac |
| Windows (Git Bash) | Written for Git Bash, not yet tested on Windows |

If you run it on macOS or Windows, an issue saying whether it worked is welcome.

## Troubleshooting

**`/shots` is not recognised.** Check the folder is named `shots` and contains `SKILL.md` at its top level (`~/.claude/skills/shots/SKILL.md`), then start a new session.

**It loads the wrong images.** The saved folder is probably not where your screenshots go. Run `cat ~/.config/shots/dir` to see it, and change it with `--set-dir`.

**"no screenshots in ..."** The folder exists but has no png, jpg or webp files at its top level.

**It asks for the folder every time.** The config file could not be written. Check that `~/.config/shots/` is writable.

## Uninstall

```bash
rm -rf ~/.claude/skills/shots ~/.config/shots
```

## License

[MIT](LICENSE)
