# cb-museum-theme

A look for [CollectionBuilder-CSV](https://github.com/CollectionBuilder/collectionbuilder-csv) sites, packaged as a Jekyll theme gem: white and navy, sans-serif headings, and the site name, menu and search on one row.

It comes with a light/dark switch and work through Bootstrap 5.3 CSS variables, so CollectionBuilder's own components follow the palette. The gem only adds files. It does not replace CollectionBuilder's templates.

## What the gem contains

| File | What it does |
| --- | --- |
| `_sass/_museum.scss` | base styles: components, spacing and the `--museum-*` variables |
| `_sass/_modern.scss` | the look: palette, dark palette, one-row header, item-page layout |
| `_includes/head/color-mode.html` | sets the look (`data-style="modern"`), light/dark (`data-bs-theme`) and grid/list (`data-view`) before the page is drawn |
| `_includes/color-mode-toggle.html` | the light/dark button in the menu |
| `_includes/museum-header.html` | the top of every page: the menu, then the featured image banner on pages that ask for one. CB-CSV's plain title banner is off by default (the menu shows the site name); set `title-banner: true` in `_data/theme.yml` to draw it |
| `_includes/museum-nav.html` | the theme's menu bar, a copy of CB-CSV's `collection-nav.html` with the site name and the switch, without the small-screen logo |
| `_includes/museum-nav-extra.html` | an empty slot in the menu bar after the search box, for a site's own items |
| `_includes/view-mode-toggle.html` | the grid/list layout switch for Browse and Search pages |
| `_layouts/home-museum.html` | optional home page: large search box, example queries, image grid |

## Install

1. Add the gem to `Gemfile`:

   ```ruby
   gem "cb-museum-theme", git: "https://github.com/nakamura196/cb-museum-theme.git", ref: "<commit>"
   ```

2. Add the theme to `_config.yml`:

   ```yaml
   theme: cb-museum-theme
   ```

3. Load the styles at the end of `_sass/_custom.scss`:

   ```scss
   @use "museum";
   @use "modern";
   ```

4. Choose the display options in `_data/theme.yml`:

   ```yaml
   color-mode-toggle: true   # light/dark switch; follows the OS setting until a visitor picks one
   view-mode-toggle: true    # grid/list switch on Browse and Search pages (default: true)
   default-view: grid        # initial layout for Browse and Search: grid / list (default: grid)
   thumb-fit: contain        # thumbnail sizing: contain (whole image, default) / cover (cropped to 4:3)
   ```

5. Add the small hooks below to CollectionBuilder's templates.

### Hooks in CollectionBuilder's templates

Jekyll uses a site's own file when the site and the theme have files with the same name. Every CollectionBuilder site already has these templates, so the theme cannot change them from the gem. Add these lines by hand instead: a few lines in two files.
CollectionBuilder's menu (`_includes/collection-nav.html`) and banner (`_includes/collection-banner.html`) are not edited; the theme uses its own copy of the menu, `_includes/museum-nav.html`.
To remove the theme, undo these edits and the steps above.

`_includes/head/head.html`, on a new line right after `<meta charset="utf-8">`:

```liquid
{% include head/color-mode.html %}
```

`_layouts/default.html`: draw the top of the page with the theme's header and menu.

Replace:

```liquid
    {% include collection-banner.html %}
    {% include collection-nav.html %}
```

with:

```liquid
    {% include museum-header.html %}
```

If your site is not in English, set `lang: ja` (or your language code) in `_config.yml`, or change `lang="en"` at the top of `_layouts/default.html`. The theme picks its fonts from `<html lang>`.

The menu items still come from `_data/config-nav.csv`, as before.
To add items to the menu bar after the search box (for example a language switch), create `_includes/museum-nav-extra.html` in your site; the theme's copy of that file is empty. You do not need to copy the whole menu for this.
If you have made other changes to `_includes/collection-nav.html` yourself, copy `_includes/museum-nav.html` from this gem into your site and make the same change there; the same applies when a newer CollectionBuilder changes its menu.

## Customize

Try these in order. The earlier ones keep receiving fixes from the gem.

1. **Settings** in `_data/theme.yml`:
   - `color-mode-toggle`: `true` or `false` (light/dark switch)
   - `view-mode-toggle`: `true` (default) or `false` (grid/list switch on Browse and Search; mounted automatically by `head/color-mode.html`, or placed manually via `{% include view-mode-toggle.html %}`)
   - `default-view`: `grid` (default) or `list` (initial layout before a visitor chooses one; stored in `localStorage` as `cb-view-mode`)
   - `thumb-fit`: `contain` (default, shows the whole uncropped image) or `cover` (crops to fill the 4:3 thumbnail box)
   - `font-cdn`: web font stylesheet `<link>` tags
2. **Variables and extra rules** in `_sass/_custom.scss`, after the `@use` lines. For example:

   ```scss
   :root { --museum-accent: #2a4f7a; --museum-accent-rgb: 42, 79, 122; }
   :root[data-bs-theme="dark"] { --museum-accent: #7da8d6; }
   ```

3. **Replace one file**: copy a file from this gem into your site under the same path and edit it. Your copy is used instead of the gem's. It no longer receives fixes from the gem.
4. **Take everything**: copy all files into your site and remove the gem. You are then on your own copy.

## Fonts

No font files ship with the theme. Load web fonts with `font-cdn` in `_data/theme.yml`. The comment at the top of `_sass/_museum.scss` has the line for the Latin defaults (Source Serif 4 / Source Sans 3).

For Japanese sites, load Noto Sans and Noto Serif together with Noto Sans JP and Noto Serif JP. The Japanese stacks put the Latin fonts first, because the JP fonts draw the macron of ā, ī and ū off to the right of the letter. The comment in `_sass/_museum.scss` has the `font-cdn` line.

## Upgrading from 0.1

Version 0.2.0 has one look. The `museum` look (warm paper, serif headings, the title banner above the menu) is gone, and `theme-style` in `_data/theme.yml` is ignored, so you can delete that line.
Sites that used `theme-style: modern` look the same as before. Sites that used `museum` now get the modern look.

## Upgrading to 0.2.1

Version 0.2.1 no longer draws CollectionBuilder's plain title banner (site title, tagline and organization logo) under the menu, because the menu already shows the site name and the footer shows the logo. To keep it, add `title-banner: true` to `_data/theme.yml`. The featured image banner (`banner-featured-image`, the `home-museum` home page) is not affected.

## Copies in other repositories

Two repositories use the theme without the gem, by holding a copy of its files:

- [museum-theme_cb-add-on](https://github.com/CollectionBuilder/museum-theme_cb-add-on): the CollectionBuilder add-on (files at the top of the repository)
- [CB-multilingual](https://github.com/CollectionBuilder/cb-multilingual): the template (files among the site's own `_includes/`, `_layouts/` and `_sass/`; its language switch goes in `_includes/museum-nav-extra.html`)

This gem is the source of truth. Fix the gem, then update each copy from a checkout of this repository:

```sh
ruby script/vendor_copy.rb ../museum-theme_cb-add-on
ruby script/vendor_copy.rb ../museum-theme_cb-add-on --check   # exit 1 if the copy differs
```

The script writes `MUSEUM-THEME.md` (the version and the list of copied files) next to the copy. `_includes/museum-nav-extra.html` is copied only when missing, so a site's own version is kept.

## License

MIT
