# HOWTO: recreate the back tag for Livy's princess chest

Use this to change the facts or wording and regenerate the tag PDF, QR code, and stick figure. Paste this file into a new Claude session and say what to change.

## Files in this directory

- `tag_treatments.md`: the Facts section (source of truth) and five wording treatments. Treatment 5 is the caption on the tag.
- `tag_caption.html`: the printable page. It holds a copy of the treatment 5 caption, the title, and the QR image.
- `qr_text.md`: the exact text encoded in the QR code.
- `chest_stick_figure.svg`: the stick-figure picture embedded in the QR code. Source for the PNG.
- `qr_with_image.sh`: builds a QR code with an image centered in it, then checks that it decodes to the exact text.
- `princess_chest_tag.pdf`: the printed output.

## Tools needed

- `qrencode` (Homebrew)
- `zbarimg` from `zbar` (Homebrew)
- ImageMagick `magick` (Homebrew)
- `rsvg-convert` from `librsvg` (Homebrew)
- Google Chrome, at `/Applications/Google Chrome.app`

Check them:

```bash
which qrencode zbarimg magick rsvg-convert
ls "/Applications/Google Chrome.app"
```

## Steps

1. Change the facts. Edit the **Facts** section of `tag_treatments.md`. Facts are only what is known: wood source, scrap sources, places, dates, names. Keep them out of wording.

2. Change the caption. Edit treatment 5 in `tag_treatments.md` to match the facts. Then make the same change in the `<div class="caption">` block of `tag_caption.html`. The two must match. Keep each source on its own line, and keep one blank line between groups.

3. Change the QR text if needed. Edit `qr_text.md`. The current text is:

   `Hand made specifically for Livy from [Grampa Steve] on Christmas 2026.`

   The brackets mark a name that is not yet confirmed. Remove them once the name is settled, and change the same name in the QR text only.

4. Change the stick figure if the item changes. Edit `chest_stick_figure.svg`, then render it:

   ```bash
   cd ~/repos/writing/olivia_princess_toy_chest
   rsvg-convert -w 800 -h 800 -b white -o chest_stick_figure.png chest_stick_figure.svg
   ```

5. Rebuild the QR code. It embeds the stick figure and fails if the text does not decode exactly:

   ```bash
   cd ~/repos/writing/olivia_princess_toy_chest
   ./qr_with_image.sh chest_stick_figure.png "Hand made specifically for Livy from [Grampa Steve] on Christmas 2026." qr_livy_chest_stick.png
   ```

   Use the exact sentence from `qr_text.md` as the second argument, in double quotes.

6. Rebuild the PDF. Chrome prints `tag_caption.html` with the QR image beside it:

   ```bash
   cd ~/repos/writing/olivia_princess_toy_chest
   "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless --disable-gpu --no-pdf-header-footer --print-to-pdf="$PWD/princess_chest_tag.pdf" "file://$PWD/tag_caption.html" 2>/dev/null
   ```

7. Check the result. Look at the PDF. Confirm the QR decodes to the exact text:

   ```bash
   cd ~/repos/writing/olivia_princess_toy_chest
   zbarimg --quiet --raw qr_livy_chest_stick.png
   ```

8. Lint the markdown with the repo config:

   ```bash
   cd ~/repos/writing
   markdownlint --fix --config .markdownlint.json olivia_princess_toy_chest/*.md
   ```

9. Commit only when asked. Do not commit or push as part of a regeneration.

## Open items

- Mirror source: unknown. The caption and `tag_caption.html` read `Mirror, [source to add]`. Replace the bracketed text with the source once known.
- Name for Livy: the QR text reads `[Grampa Steve]`. Confirm the name Livy uses.
- Location line: the caption says `Burke, Virginia, Christmas 2026`. Confirm.

## Rules that the facts and wording follow

- Facts go in the Facts section. Wording goes in the treatments. Do not put interpretation in Facts.
- Prose paragraphs are one long line in markdown. Lists and caption lines keep their line breaks.
- Do not add marketing language. The tone is factual and short, in the style of a Goldsworthy caption.
- Do not invent sources. If a source is missing, leave a bracketed placeholder.
