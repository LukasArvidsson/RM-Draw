# RM-Draw

My personal fork of [FouzR/xovi-extensions](https://github.com/FouzR/xovi-extensions),
used to customise the floating toolbar (`floating.qmd`) on my own reMarkable.
Licensed GPL-3.0 like the original (see `LICENSE`).

## What's different from upstream (3.28/floating.qmd)

- Pen menu "QuickTools" foldout only has the QuickTools item (Cycle Preset,
  Save Preset and Reset FloatBar are gone). QuickTools shows/hides my bar.
- The original floating bar is hidden, and long-pressing tools no longer adds
  them to it.
- Fixed bar: Fountain pen, Fineliner and Highlighter in the bottom-left corner, magenta,
  blue and green dots in the bottom-right corner. Tapping a pen
  (even the active one) resets the colour to black (yellow for the highlighter). No border, no hide handle.
  They're hardcoded in the `RM-Draw` block at the end of the file.
- Paper Pro only: a Pencil after the Highlighter and a white dot after
  green (lines marked `PRO_ONLY`; `deploy.sh` detects the model and strips
  them for the Paper Pro Move, or set `MODEL=move|pro`).
- Paper Pro only: heavy, medium and small line widths stacked top to bottom
  in the top-right corner, in a `PRO_ONLY_BEGIN/END` block.
- Pens stack vertically in the bottom-left corner, top to bottom: Highlighter,
  Shader and Pencil (both Paper Pro only), Fineliner, Fountain (in the corner).
  Tapping the shader resets it to gray.
- The colour dots stack vertically in the bottom-right corner, top to bottom
  in the order listed below. They follow the active tool: pens get magenta, blue and green
  (plus white on the Paper Pro), the highlighter gets yellow, green and pink,
  and the shader gets blue, green and magenta
  (tapping the shader itself resets it to gray).
- Tapping the highlighter turns on snap to text.
- Top-left corner (both tablets), top to bottom: an eye toggle (level with the
  top line-width button) that hides every control except the line widths,
  then page overview, then the selection tool (lasso Select mode).
- All RM-Draw controls hide while the page overview is open (however it was
  opened) and come back when you return to the page. This follows the
  overview's own `pages.visible`, confirmed on the Paper Pro.
- Opening a document switches to the Fineliner, black, medium width.
- The floating layers bar is unchanged.

## If the document view breaks after a deploy

Put the upstream file back and redeploy:

    git show f63bbc5:3.28/floating.qmd > /tmp/floating.qmd
    scp /tmp/floating.qmd root@10.11.99.1:/home/root/xovi/exthome/qt-resource-rebuilder/floating.qmd

then restart xovi.

## Setup on the tablet (once)

1. xovi and `qt-resource-rebuilder` installed (e.g. via Vellum).
2. Remove the Vellum copy so it doesn't clash: `vellum remove floating-toolbar`.

## Edit and deploy

- Edit `3.28/floating.qmd` (my firmware is 3.28).
- Connect the tablet over USB and run `./deploy.sh` (or `./deploy.sh <wifi-ip>`).

## Pulling upstream fixes

    git fetch upstream
    git merge upstream/main

When the tablet updates firmware, start from the new version's folder and set
`FW=<version> ./deploy.sh`.

## If the addon doesn't show up

After the tablet restarts, xovi isn't loaded until its start script runs again,
so no addon loads, whatever version is on the tablet. Run
`ssh root@10.11.99.1 /home/root/xovi/start`. `deploy.sh` now checks for this
and warns you.
