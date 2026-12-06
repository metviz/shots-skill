---
name: shots
description: Load the user's N most recent screenshots from their screenshot folder straight into the conversation, so they never have to find and copy the file by hand. Use whenever the user types /shots or /shots N, or refers to a screenshot they just took without attaching it - "look at my last screenshot", "check the latest 3 screenshots", "see the screenshot I just took", "here's a screenshot of the error", "what's wrong in this screen" with no image attached. Also use when a bare number follows a screenshot mention. Do not use for taking new screenshots or capturing web pages.
argument-hint: "[N] [what to do with them]"
---

# shots

The user takes screenshots constantly and they all land in one folder (chosen once,
at first use).
Fetching them by hand is the chore this skill removes: given a number, read that many
of the newest screenshots and carry on with whatever the user wanted them for.

## Steps

1. **Work out N.** It is the number in the arguments or the request ("/shots 3",
   "last two screenshots"). No number means 1 — "the screenshot I just took" is the
   newest one.

2. **Get the paths.** Run the bundled script (`<skill-dir>` is this skill's base
   directory, shown when the skill loads); it prints absolute paths, newest first:

   ```bash
   bash <skill-dir>/scripts/latest.sh N
   ```

   Use the script rather than an ad-hoc `ls`: the filenames contain spaces
   (`Screenshot from 2026-12-06 08-58-38.png`) and the folder has subfolders, both of
   which break naive pipelines.

   **First-time setup.** Exit code 3 with `NOT_CONFIGURED` means no folder has been
   chosen yet. Ask the user which folder their screenshots are saved in — use
   AskUserQuestion, offering the candidate folders the script listed (they can type
   another path via "Other"). Do not pick one for them, even if only one candidate
   exists: where screenshots live differs per machine, and a wrong guess would
   silently load the wrong images forever. Then save it and continue with the
   original request:

   ```bash
   bash <skill-dir>/scripts/latest.sh --set-dir "/chosen/folder"
   ```

   The same command changes the folder later ("/shots use ~/Desktop from now on").

3. **Read every path with the Read tool**, in one parallel batch. Reading is what
   actually puts the image in front of you — listing the paths is not enough. Pass
   each path exactly as printed.

4. **Do the task.** Anything else in the request ("/shots 2 why is this layout
   broken") is the real job; the screenshots are its input. Answer it directly.
   If there was no task, the job is only to get the images into context. Confirm
   with a single short line naming what was loaded (e.g. "Loaded 2: 09-16-44,
   09-12-03") and stop. Do not describe the images and do not ask what to do with
   them — the user will say what they want next, and commentary they did not ask
   for is just noise between them and their next message.

## Notes

- Fewer files than N exist: use what came back and say how many you got.
- Script exits with any other error (folder missing, bad N, folder empty): relay the message;
  do not go hunting through other folders for images.
- The order is by modification time, newest first. When the user says "the first one"
  after `/shots 3`, ask or state your assumption if it matters — it could mean newest
  or oldest.
- A different folder for one run: `SCREENSHOT_DIR=/path bash .../latest.sh N`.
