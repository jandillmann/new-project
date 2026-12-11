# UI

## Look

@@At the scaffold: "The design proposal (#<n>) fixes the look." After it: the chosen variant with its tokens (colors of both themes, spacing, radii), fonts, components and the rules of the layout.@@

## Rules

- One file of tokens. A component takes its colors from the tokens, never a literal.
- Check every changed page in light and dark, at 390 px, 820 px and 1440 px, in Chromium and WebKit, @@in each language of the UI,@@ with a clean console. Safari breaks layouts that Chromium shows correctly.
- No page is wider than the screen. @@The script that checks it@@.
- @@With a strict CSP: no inline script, no inline style, no `on*` attribute. Test runtime features with the production CSP injected into the dev server.@@
- A new or visibly changed page gets a current picture in `docs/screenshots/` (1440 px, light, from demo data, compressed with `pngquant`), used in `README.md` or the topic file.
