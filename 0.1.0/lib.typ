#import "@preview/touying:0.6.1": *
#import "@preview/fontawesome:0.6.0"

#import "utils.typ": get-section-pages, page-section-progress
#import "references.typ": slides-reference

#let intersperse(arr, sep) = {
  arr.zip((sep,) * arr.len()).flatten().slice(0, -1)
}

#let section-in-header(
  fill: color,
  style: "bg-progress",
  has-section-page: true,
  header-height: 0.8em,
) = {
  let progress-bar
  let psp = page-section-progress(has-section-page: has-section-page)

  let in-current-section(section) = {
    section == utils.current-heading(depth: 1)
  }
  // let (num, ratio) = psp

  if style == "bg-progress" {  
    progress-bar = (section) => {
      if in-current-section(section) {
        set text(fill: white)
        set rect(inset: (x: 0pt, y: 0pt))
        rect(fill: fill, 
        [#place(left, rect(height: 100%, width: psp.ratio, fill: fill.darken(70%)))
        #place(dx: psp.ratio, curve(fill: fill.darken(70%),
            curve.move((0pt, 0pt)),
            curve.line((3%, 50%)),
            curve.line((0%, 100%)),
            curve.close()))
        #text(size: 0.5em)[#box(width: 0.5em)#utils.short-heading(section)]])
      } else {
        rect(fill:fill.lighten(30%))[#box(width: 0.5em)#text(size: 0.5em, fill: white, utils.short-heading(section))]
      }
    }
  } 
  if style == "berlin" {
    show rect: set par(spacing: 0.2em)
    set rect(inset: (x: 0.5em, y: 5pt))
    progress-bar = (section) => {
      set stack(dir: ttb, spacing: 0.2em)
      if in-current-section(section) {
        rect(fill: fill, stack(
          text(size: 0.5em, fill: white)[#utils.short-heading(section)],
          stack(dir: ltr, spacing: 0.1em, ..(range(psp.num.at(0), psp.num.at(2) + 1)).map(x => {
            if x <= psp.num.at(1) {
              circle(width: 0.2em, stroke: white, fill: white)
            } else {
              circle(width: 0.2em, stroke: white)
            }
          }))
        ))
      } else {
        let plot-circle
        if section.location().page() <= psp.num.at(1) {
            plot-circle = circle(width: 0.2em, fill: fill.lighten(70%))
        } else {
            plot-circle = circle(width: 0.2em, stroke: fill.lighten(70%))
        }
        rect(fill: fill.lighten(30%), stack(
          text(size: 0.5em, fill: fill.lighten(70%))[#utils.short-heading(section)],
          stack(dir: ltr, spacing: 0.1em, ..(range(0, get-section-pages(section, has-section-page: has-section-page))).map((_) => plot-circle))
        ))
      }
    }
   }

   set rect(stroke: none, height: header-height, width: 100%)
   show rect: set std.align(left+horizon)

  context {
    let section-titles = query(heading.where(level: 1)).map(progress-bar)
    grid(columns: section-titles.len(), ..section-titles, column-gutter: 0em)
  }
}


#let slide(
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  align: auto,
  ..bodies,
) = touying-slide-wrapper(self => {
  if align != auto {
    self.store.align = align
  }
  if self.store.header-height == auto {
    if self.store.header-style == "berlin" {
      self.store.header-height = 1.2em
    } else if self.store.header-style == "bg-progress" {
      self.store.header-height = 0.8em
    }
  }

  let header(self) = {
    context {
      set std.align(top)
      stack(
        dir: ttb,
        section-in-header(fill: self.colors.primary, style: self.store.header-style, has-section-page: self.new-section-slide-fn != none, header-height: self.store.header-height),
        rect(
          inset: (x: 0.3em, y: 0.5em), width: 100%,
          stroke: none, fill: self.colors.secondary,
          text(text(fill: white, weight: "bold", size: 1.2em, utils.call-or-display(self, self.store.header)))
        ),
    )
    }
  }

  let bib-body = {
    let data = ((text: "", url: "https://google.com", arxiv: "https://arxiv.org", doi: "https://doi.org"),)
    box(width: 100% + 3em,stack(spacing: 0.3em, 
      line(length: 100%),
      slides-reference(references: data)
    ))
  }

  let footer(self) = {
    components.left-and-right()[][
        #box(width: 0.25em)
        #text(size: 0.5em)[#self.info.title~~ | ~~#self.info.author~~~~]
    ]
  }
  let self = utils.merge-dicts(
    self,
    config-page(
      margin: (top: self.store.header-height + 2.2em, bottom: 1em, x: 2em),
      header: header,
      footer: footer,
    ),
  )
  let new-setting = body => {
    show: std.align.with(self.store.align)
    show: setting
    body
    if self.store.show-bib-on-page {
      place(bottom + left, bib-body, dx: -1.5em)
    }
  }

  touying-slide(self: self, config: config, repeat: repeat, setting: new-setting, composer: composer, ..bodies)
})


/// Title slide for the presentation. You should update the information in the `config-info` function. You can also pass the information directly to the `title-slide` function.
///
/// Example:
///
/// ```typst
/// #show: university-theme.with(
///   config-info(
///     title: [Title],
///     logo: emoji.school,
///   ),
/// )
///
/// #title-slide(subtitle: [Subtitle])
/// ```
/// 
/// - config (dictionary): is the configuration of the slide. Use `config-xxx` to set individual configurations for the slide. To apply multiple configurations, use `utils.merge-dicts` to combine them.
///
/// - extra (string, none): is the extra information for the slide. This can be passed to the `title-slide` function to display additional information on the title slide.
#let title-slide(
  config: (:),
  extra: none,
  ..args,
) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(
    self,
    config,
    config-common(freeze-slide-counter: true),
  )
  let info = self.info + args.named()
  info.authors = {
    let authors = if "authors" in info {
      info.authors
    } else {
      info.author
    }
    if type(authors) == array {
      authors
    } else {
      (authors,)
    }
  }
  let body = {
    if info.logo != none {
      place(right, text(fill: self.colors.primary, info.logo))
    }
    std.align(
      center + horizon,
      {
        block(
          inset: 0em,
          breakable: false,
          {
            text(size: 2em, fill: self.colors.primary, strong(info.title))
            if info.subtitle != none {
              parbreak()
              text(size: 1.2em, fill: self.colors.primary, info.subtitle)
            }
          },
        )
        set text(size: .8em)
        grid(
          columns: (1fr,) * calc.min(info.authors.len(), 3),
          column-gutter: 1em,
          row-gutter: 1em,
          ..info.authors.map(author => text(fill: self.colors.neutral-darkest, author))
        )
        v(1em)
        if info.institution != none {
          parbreak()
          text(size: .9em, info.institution)
        }
        if info.date != none {
          parbreak()
          text(size: .8em, utils.display-info-date(self))
        }
      },
    )
  }
  touying-slide(self: self, body)
})


/// New section slide for the presentation. You can update it by updating the `new-section-slide-fn` argument for `config-common` function.
///
/// Example: `config-common(new-section-slide-fn: new-section-slide.with(numbered: false))`
///
/// - config (dictionary): is the configuration of the slide. Use `config-xxx` to set individual configurations for the slide. To apply multiple configurations, use `utils.merge-dicts` to combine them.
/// 
/// - level (int, none): is the level of the heading.
///
/// - numbered (boolean): is whether the heading is numbered.
///
/// - body (auto): is the body of the section. This will be passed automatically by Touying.
#let new-section-slide(config: (:), level: 1, numbered: true, body) = touying-slide-wrapper(self => {
  let slide-body = {
    set std.align(horizon)
    set text(size: 1.5em, fill: self.colors.primary, weight: "bold")

    utils.display-current-heading(level: level, numbered: numbered)
    place(dy: 10pt, box(components.progress-bar(height: 2pt, self.colors.primary, self.colors.primary-light)))
    body
  }

  let self = utils.merge-dicts(
    self,
    config-page(margin: (top: 0em, x: 15%, bottom: 1em)),
  )

  touying-slide(self: self, config: config, slide-body)
})


/// Focus on some content.
///
/// Example: `#focus-slide[Wake up!]`
/// 
/// - config (dictionary): is the configuration of the slide. Use `config-xxx` to set individual configurations for the slide. To apply multiple configurations, use `utils.merge-dicts` to combine them.
///
/// - background-color (color, none): is the background color of the slide. Default is the primary color.
///
/// - background-img (string, none): is the background image of the slide. Default is none.
#let focus-slide(config: (:), background-color: none, background-img: none, body) = touying-slide-wrapper(self => {
  let background-color = if background-img == none and background-color == none {
    rgb(self.colors.primary)
  } else {
    background-color
  }
  let args = (:)
  if background-color != none {
    args.fill = background-color
  }
  if background-img != none {
    args.background = {
      set image(fit: "stretch", width: 100%, height: 100%)
      background-img
    }
  }
  self = utils.merge-dicts(
    self,
    config-common(freeze-slide-counter: true),
    config-page(margin: 1em, ..args),
  )
  set text(fill: self.colors.neutral-lightest, weight: "bold", size: 2em)
  touying-slide(self: self, std.align(horizon, body))
})


// Create a slide where the provided content blocks are displayed in a grid and coloured in a checkerboard pattern without further decoration. You can configure the grid using the rows and `columns` keyword arguments (both default to none). It is determined in the following way:
///
/// - If `columns` is an integer, create that many columns of width `1fr`.
/// - If `columns` is `none`, create as many columns of width `1fr` as there are content blocks.
/// - Otherwise assume that `columns` is an array of widths already, use that.
/// - If `rows` is an integer, create that many rows of height `1fr`.
/// - If `rows` is `none`, create that many rows of height `1fr` as are needed given the number of co/ -ntent blocks and columns.
/// - Otherwise assume that `rows` is an array of heights already, use that.
/// - Check that there are enough rows and columns to fit in all the content blocks.
///
/// That means that `#matrix-slide[...][...]` stacks horizontally and `#matrix-slide(columns: 1)[...][...]` stacks vertically.
/// 
/// - config (dictionary): is the configuration of the slide. Use `config-xxx` to set individual configurations for the slide. To apply multiple configurations, use `utils.merge-dicts` to combine them.
#let matrix-slide(config: (:), columns: none, rows: none, ..bodies) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(
    self,
    config-common(freeze-slide-counter: true),
    config-page(margin: 0em),
  )
  touying-slide(self: self, config: config, composer: components.checkerboard.with(columns: columns, rows: rows), ..bodies)
})


/// Touying university theme.
///
/// Example:
///
/// ```typst
/// #show: university-theme.with(aspect-ratio: "16-9", config-colors(primary: blue))`
/// ```
///
/// The default colors:
///
/// ```typ
/// config-colors(
///   primary: rgb("#04364A"),
///   secondary: rgb("#176B87"),
///   tertiary: rgb("#448C95"),
///   neutral-lightest: rgb("#ffffff"),
///   neutral-darkest: rgb("#000000"),
/// )
/// ```
///
/// - aspect-ratio (string): is the aspect ratio of the slides. Default is `16-9`.
/// 
/// - align (alignment): is the alignment of the slides. Default is `top`.
///
/// - progress-bar (boolean): is whether to show the progress bar. Default is `true`.
///
/// - header (content, function): is the header of the slides. Default is `utils.display-current-heading(level: 2)`.
///
/// - header-right (content, function): is the right part of the header. Default is `self.info.logo`.
///
/// - footer-columns (tuple): is the columns of the footer. Default is `(25%, 1fr, 25%)`.
///
/// - footer-a (content, function): is the left part of the footer. Default is `self.info.author`.
///
/// - footer-b (content, function): is the middle part of the footer. Default is `self.info.short-title` or `self.info.title`.
///
/// - footer-c (content, function): is the right part of the footer. Default is `self => h(1fr) + utils.display-info-date(self) + h(1fr) + context utils.slide-counter.display() + " / " + utils.last-slide-number + h(1fr)`.
#let pone-theme(
  aspect-ratio: "16-9",
  align: top,
  header-style: "berlin",
  header-height: auto,
  show-bib-on-page: true,
  header: utils.display-current-heading(level: 2, style: auto),
  ..args,
  body,
) = {

  show: touying-slides.with(
    config-page(
      paper: "presentation-" + aspect-ratio,
      header-ascent: 0em,
      footer-descent: 0em,
      margin: (y: 2em, x: 2em),
    ),
    config-common(
      slide-fn: slide,
      new-section-slide-fn: new-section-slide,
    ),
    config-methods(
      init: (self: none, body) => {
        set text(size: 25pt)
        show heading.where(level: 3): set text(fill: self.colors.primary)
        show heading.where(level: 4): set text(fill: self.colors.primary)
        body
      },
      alert: utils.alert-with-primary-color,
    ),
    config-colors(
      primary: rgb("#04364A"),
      secondary: rgb("#176B87"),
      tertiary: rgb("#448C95"),
      neutral-lightest: rgb("#ffffff"),
      neutral-darkest: rgb("#000000"),
    ),
    // save the variables for later use
    config-store(
      align: align,
      header: header,
      header-height: header-height,
      show-bib-on-page: show-bib-on-page,
      header-style: header-style,
    ),
    ..args,
  )

  body
}