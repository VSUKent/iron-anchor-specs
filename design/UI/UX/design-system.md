# Landsome Web Design System

**Status:** Draft for the Nuxt web app  
**Product:** Landsome (Iron Anchor)  
**Last reviewed:** 2026-11-28

## Principles

- Make local property information feel grounded, calm, and trustworthy.
- Keep policy content readable, navigable, and available without authentication.
- Use visible focus states, semantic landmarks, and responsive layouts.
- Build components from the shared CSS tokens in `iron-anchor-web/assets/css/tokens.css`.

## Color tokens

| Token | Value | Use |
| --- | --- | --- |
| `--color-ink` | `#172c2b` | Primary text and dark footer |
| `--color-ink-soft` | `#49615e` | Supporting text |
| `--color-brand` | `#176b5b` | Primary actions and accents |
| `--color-brand-dark` | `#105346` | Hover and link emphasis |
| `--color-brand-wash` | `#e5f2ec` | Secondary actions and callouts |
| `--color-sand` | `#f5f2e9` | Hero and warm surfaces |
| `--color-paper` | `#fffefa` | Main page surface |
| `--color-line` | `#dce4dc` | Borders and dividers |
| `--color-focus` | `#d38431` | Keyboard focus ring |
| `--color-danger` | `#9d3737` | Error and destructive states |

## Spacing and shape

The scale uses quarter-rem steps for compact gaps, then 1.5, 2, 3, and 4 rem for section rhythm. Use `--space-*` tokens rather than one-off spacing values in shared components. Components use small, medium, and large radii (`.5rem`, `1rem`, `1.5rem`); pill geometry is reserved for buttons. The content width is `72rem`.

## Type

Use the system UI sans-serif stack for body text and interface controls. Use Georgia as the display serif for page titles and section headings. Body text defaults to 1rem with 1.65 line height. Use the shared `--text-*` scale; the main title scales with viewport width and remains constrained for readable line lengths.

## Base components

- **Header/navigation:** product mark and Landsome wordmark form one home link. Use a semantic `nav` with an accessible label.
- **Footer:** persistent links to Privacy, Terms, Cookies, and Data Deletion, plus a Manage Cookies action and copyright.
- **Primary button:** brand fill, white text, pill shape, clear hover and focus states.
- **Secondary button:** pale green surface with dark green text.
- **Card:** white surface, quiet border, moderate radius, restrained shadow.
- **Legal document:** centered readable column, effective date/contact metadata, consistent headings, and semantic sections.
- **Cookie notice and dialog:** fixed notice with plain-language choice and Manage action; dialog has an accessible name, modal semantics, and close control.
- **Focus:** keyboard focus uses a 3px amber ring with 3px offset.

## Responsive behavior

Keep page padding fluid through the content container. Feature cards use an auto-fit grid; footer links wrap. At narrow widths, footer content stacks and the cookie notice fits the viewport with compact margins.

## Accessibility checks

Use one `h1` per page, preserve heading order, provide labels for navigation/dialogs, give icon-only actions an accessible name, retain visible focus, and ensure color is not the only signal for meaning. Check keyboard and screen-reader behavior before production sign-off.
