# Slimefun5 web design

The single source of visual identity for every Slimefun5 GitHub Pages site (Wiki, Builds,
Javadocs, and the org root page). One green light/dark palette, one header/footer, one card style.

## Files

- `tokens.css` - CSS custom properties (colors light + dark, spacing, radius, shadow, font).
- `site.css` - site chrome under an `.sf-` prefix: `.sf-header`, `.sf-brand`, `.sf-links`,
  `.sf-main`, `.sf-lede`, `.sf-grid`, `.sf-card`, `.sf-footer`.
- `javadoc.css` - the same palette applied over the Java 8 standard doclet (loaded via
  `-stylesheetfile`); hardcoded hexes because the doclet loads it standalone.
- `header.html` - the shared `<header class="sf-header">` fragment (brand + nav links). Every
  href and the image `src` are absolute `https://` URLs, since the same bytes get spliced into
  sites served from four different base paths.
- `footer.html` - the shared `<footer class="sf-footer">` fragment (licence line + the same nav
  links), same absolute-URL rule.
- `sync-chrome.sh` - the script a consuming site's build pipeline runs to pull the four files
  above and splice the header/footer partials into its own HTML.

## How a site consumes it

Consumption happens at **build time**, not at runtime - the published pages contain plain,
static HTML with no include mechanism of their own.

A consuming site's build pipeline calls `sync-chrome.sh`, which:

1. downloads `tokens.css` and `site.css` into a directory the site chooses (`-d css_dir`, or the
   `SF_WEB_CSS_DIR` environment variable; defaults to the current directory), and
2. splices `header.html` and `footer.html` into every HTML file passed as an argument, replacing
   whatever sits between these marker pairs and leaving the markers themselves in place:

   ```html
   <!-- sf:header -->
   ...
   <!-- sf:header:end -->

   <!-- sf:footer -->
   ...
   <!-- sf:footer:end -->
   ```

Running the script again re-fetches the partials and replaces the marked region again, so it is
safe to run on every build; a file already carrying the current chrome comes out byte-identical.
A file with neither marker pair is reported on stderr and left completely untouched, never
emptied or skipped silently.

`javadoc.css` is consumed separately, unchanged: pass it to the doclet via `-stylesheetfile`.

Logo: the org avatar `https://github.com/Slimefun5.png`.
