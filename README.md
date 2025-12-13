# Pone typst touying slides theme

## Installation


MacOS:

```shell
mkdir -p ~/Library/Application\ Support/typst/packages/local
git clone https://github.com/Angelpone/touying-pone ~/Library/Application\ Support/typst/packages/local/touying-pone
```

For other platforms: see https://github.com/typst/packages/tree/main

## Usage

```typ
#import "@local/touying-pone:0.1.0": *
#show: pone-theme.with(
    // other args by touying
    header-style: "berlin",
    config-common(
        // other config
        // default is not none
        new-section-slide-fh: none,
        show-bibliography-as-footnote: bibliography("references.bib")
    )
)
```

- header-style
    - `berlin`: section title + circle
    - `bg-progress`: section + background progress bar
- short-headings
    - `= This is a long long header <sec:short-heading>`
- `show-bibliography-as-footnote` show bibliography as footnote on each page.
