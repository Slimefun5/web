# Slimefun5 web design

The single source of visual identity for every Slimefun5 GitHub Pages site (Wiki, Builds,
Javadocs, and the org root page). One green light/dark palette, one header/footer, one card style.

## Files

- `tokens.css` - CSS custom properties (colors light + dark, spacing, radius, shadow, font).
- `site.css` - site chrome under an `.sf-` prefix: `.sf-header`, `.sf-brand`, `.sf-links`,
  `.sf-main`, `.sf-lede`, `.sf-grid`, `.sf-card`, `.sf-footer`.
- `javadoc.css` - the same palette applied over the Java 8 standard doclet (loaded via
  `-stylesheetfile`); hardcoded hexes because the doclet loads it standalone.

## How a site consumes it

Add this repo as a git submodule (`git submodule add https://github.com/Slimefun5/web web`) and, at
build/deploy time, copy `web/tokens.css` and `web/site.css` (and `javadoc.css` for the docs) into
the published output, then link them. GitHub Pages does not resolve submodules, so the files must be
copied into the served tree - do not rely on the submodule path at runtime.

Logo: the org avatar `https://github.com/Slimefun5.png`.
