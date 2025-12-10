#import "@preview/touying:0.6.1": *
#import "@local/touying-pone:0.1.0": *
#import "@preview/cetz:0.3.2"
#import "@preview/numbly:0.1.0": numbly
#import "@preview/theorion:0.3.2": *
#import "@preview/fontawesome:0.6.0": fa-github, fa-check, fa-times, fa-archive, fa-link
#import cosmos.clouds: *
#show: show-theorion


// color scheme
#let moon-white=rgb("#E9E7EF")
#let deep-blue=rgb("#1C2841")
#let osman-yellow=rgb("#FFC773")
#let moon-gray=rgb("#7D8B99")
#let qiu-brown=rgb("#8B4513")
#let qiu-yellow=rgb("#CD853F")
#let qiu-red = rgb("#8B2323")
#let light-blue = rgb("#cce2f2")

// cetz and fletcher bindings for touying
#let cetz-canvas(..args) = align(center, touying-reducer.with(reduce: cetz.canvas, cover: cetz.draw.hide.with(bounds: true))(..args))

#let new-section-slide(config: (:), level: 1, numbered: false, body) = touying-slide-wrapper(self => {
  let slide-body = {
    set std.align(horizon)
    show: pad.with(14%)
    set text(size: 1.5em, fill: self.colors.primary, weight: "bold")
    stack(
      dir: ttb,
      spacing: .65em,
      utils.display-current-heading(level: level, numbered: numbered),
      block(
        height: 2pt,
        width: 100%,
        spacing: 0pt,
        components.progress-bar(height: 2pt, self.colors.primary, self.colors.primary-light),
      ),
    )
    body
  }
  touying-slide(self: self, config: config, slide-body)
})


#show: pone-theme.with(
  aspect-ratio: "16-9",
  header-right: none,
  header-style: "bg-progress",
  config-common(
    frozen-counters: (theorem-counter,),
    // new-section-slide-fn: none,
    // new-section-slide-fn: new-section-slide
    ),  // freeze theorem counter for animation
  config-info(
    title: [Forecast Reconciliation: statistical methods and tools],
    author: [Bohan Zhang],
    date: "2025-12-08",
  ),
  config-colors(
    primary: qiu-brown,
    secondary: qiu-yellow,
    tertiary: deep-blue,
    neutral-lightest: moon-white,
    neutral-dark: deep-blue
)
)

// font
#set text(size: 23pt)

// link

#show link: set text(fill: blue)

#let link(dest, body) = std.link(dest, {
  if type(dest) == str and dest.starts-with("https://github.com") {
    box()[#body #fa-github()]
  } else {
    body
  }
})
// tree
#let tree-draw-edge = (pn, cn, parent, child, ..) => {  
      cetz.draw.get-ctx(ctx => {
        let (ctx, a, b) = cetz.coordinate.resolve(ctx, pn+".south", cn + ".north")
        let e = (a.at(0), (a.at(1) + b.at(1)) / 2)
        let f = (b.at(0), (a.at(1) + b.at(1)) / 2)  
        cetz.draw.line(a, e)
        cetz.draw.line(e, f)
        cetz.draw.line(f, b)
      })
}

// heading
#set heading(numbering: "1.1")
#show heading.where(level: 3): set text(deep-blue, size: 0.8em, style: "italic")
#show heading: it => { it.body }

#show grid: set align(center)
#set grid.cell(align: center+horizon)

// outline
#show outline.entry: set block(above: 2em)
#show outline.entry: it => { 
  show std.link: set text(fill: deep-blue)
  link(
  it.element.location(),
  it.indented(it.prefix(), it.body()),
)
}

#title-slide()
// = Hello <touying:hidden>

== Outline <touying:hidden>

#align(horizon)[
#components.adaptive-columns(outline(title: none, indent: 1em, depth: 1))]

= Forecast reconciliation

== Forecast reconciliation

Post-forecasting process aimed to improve the quality of the base forecasts (however obtained) of a linearly constrained multiple time series by exploiting cross-sectional (e.g., spatial) and/or temporal constraints of the target forecasts.


#grid(columns: 4, column-gutter: 1cm)[
  Target
  $
  bold(upright(U)' y) = bold(0)
  $
][
  #set text(qiu-red)
  Base forecasts
  $
  bold(upright(U)') hat(bold(y)) != 0
  $
][
$->$
][
  #set text(qiu-yellow)
  Reconciled forecasts
  $
  bold(upright(U)') tilde(bold(y)) = bold(0)
  $
]

- *Forecasting examples*: sales, energy demand, economic indicators, etc.

== Representation

Consider:
-  multiple time series with $n$ variables, $bold(y)_t=[y_(1t), y_(2t), ..., y_(n t)]'$. 
- Basis series: $upright(bold(b))_t = [y_(n-m+1,t), y_(n-m+2,t), dots, y_(n t)]'$



#grid(columns: 2, align: center,
rows: 3, row-gutter: 1cm, column-gutter: 1.3cm)[
  #text(qiu-red)[Zero-constrained representation]
][
  #text(qiu-red)[Structural representation]
][
  $
    bold(upright(U)' y)_t = mat(delim: "[",upright(bold(I))_(n-m), -upright(bold(A)))bold(y)_t = bold(0)
  $
][
  $
bold(y)_t = mat( align: #left, delim: "[", upright(bold(A)); upright(bold(I))_m)upright(bold(b))_t
$
][
  #grid.cell(align: left)[
    - $upright(bold(U))'$: constraints matrix `cons_mat`
  ]
][
  #grid.cell(align: left)[
    - $upright(bold(A))$: aggregation matrix `agg_mat`
  ]
]

#place(
  top + left,
  dx: 3%,
  dy: 23%,
  rect(height: 50%, width: 46%, radius: 1em, stroke: deep-blue),
)
#place(
  top + right,
  dx: -3%,
  dy: 23%,
  rect(height: 50%, width: 46%, radius: 1em, stroke: deep-blue),
)



== Cross-sectional hierarchy ~~ `cs`

=== Hierarchical time series
#grid(columns: 2, column-gutter: 1cm, row-gutter: 1cm)[
#cetz-canvas({
  import cetz.draw: *
  import cetz.tree
  let data = ([T], ([A], [AA], [AB]), ([B], [BA], [BB]))
  set-style(content: (padding: .1))
  tree.tree(
    data, grow: 2.5, spread: 3,
    draw-node: (node, ..) => {
      circle((), fill: light-blue, radius: 25pt, stroke: 2pt)
      content((), [#node.content])
    },
    draw-edge: tree-draw-edge
  )
})][
  $"T"&="A"+"B" \ "A"&="AA"+"AB" \ "B"&="BA+BB" \ n&=7, m=4$
][$
      mat(align:#right,
      1, 0, 0, -1, -1, -1, -1; 0, 1, 0, -1, -1, 0, 0; 0, 0, 1, 0, 0, -1, -1;)
$][
$mat(1,1,1,1;1,1,0,0;0,0,1,1)$
]


== Cross-sectional hierarchy ~~ `cs`
=== Grouped time series

#cetz-canvas({
  import cetz.draw: *
  import cetz.tree
  let data = (
    (content: [T], color:silver), 
    ((content: [A], color: light-blue), (content: [AX], color: light-blue), (content: [AY], color: light-blue)), 
    ((content: [B], color: light-blue), (content: [BX], color: light-blue), (content: [BY], color: light-blue)),
    ((content: [X], color: osman-yellow), (content: [AX], color: osman-yellow), (content: [BX], color: osman-yellow)), 
    ((content: [Y], color: osman-yellow), (content: [BY], color: osman-yellow), (content: [AY], color: osman-yellow)))
  set-style(content: (padding: .1))
  tree.tree(
    data, grow: 2.5, spread: 3,
    draw-node: (node, ..) => {
      if type(node.content) == dictionary {
        circle((), fill: node.content.color, radius: 25pt, stroke: 2pt)
        content((), text(node.content.content))
      } else {
        circle((), fill: white, radius: 25pt)
        content((), [#node.content])
      }
    },
    draw-edge: tree-draw-edge
  )
})

#grid(columns: 3, column-gutter: 1cm)[$"T"&= "A"+"B" \ "A"&="A" "X"+"A" "Y" \ "B"&="B" "X" + "B" "Y"$][$"T"&= "X"+"Y" \ "X"&="A" "X"+"B" "X" \ "Y"&="A" "Y" + "B" "Y"$][
  $upright(bold(U))' &= mat(align: #right, 1, 0, 0, 0, 0,-1, -1,-1, -1; 0, 1, 0, 0, 0, -1, -1, 0, 0; 0, 0, 1, 0, 0, 0,0, -1, -1;0,0,0,1,0,-1,0,-1,0;0,0,0,0,1,0,-1,0,-1)$
]


== Cross-sectional hierarchy ~~ `cs`
=== General linearly-constrained multiple time series

#grid(columns: 3, column-gutter: 1cm, row-gutter: 2cm)[
  $"T"&="AA"+"AB" \ "T"&="BA"+"BB" \ n&=5, m=3$
][
#cetz-canvas({
  import cetz.draw: *
  import cetz.tree
  let data = (
    (content: [T], color:silver), 
    (content: [AA], color: light-blue), 
    (content: [AB], color: light-blue),
    (content: [BA], color: osman-yellow),
    (content: [BB], color: osman-yellow))
  set-style(content: (padding: .1))
  tree.tree(
    data, grow: 2.5, spread: 2.5,
    draw-node: (node, ..) => {
      if type(node.content) == dictionary {
        circle((), fill: node.content.color, radius: 25pt, stroke: 2pt)
        content((), text(node.content.content))
      } else {
        circle((), fill: white, radius: 25pt)
        content((), [#node.content])
      }
    },
    draw-edge: tree-draw-edge
  )
})][
  $upright(bold(U))' &= mat(1, 0, 0, -1, -1; 0, 1, 1, -1, -1)\
  upright(bold(A)) &= mat(0, 1, 1; -1, 1, 1)$
]

#align(center)[
  #set text(weight: "bold")
  #set rect(stroke: 2pt) 
  #rect(width: 70%, height: 45%, fill: deep-blue.lighten(80%), stroke: stroke(deep-blue))[#box(height: 1em) #text(deep-blue)[General linearly-constrained time series]
  #place(left + bottom, dx: 2%, dy: -5%)[
    #rect(width: 96%, height: 70%, fill: teal.lighten(70%), stroke: stroke(teal.darken(50%)))[
      #place(left, dx: 0%, dy: 5%)[#grid(gutter: 2.5%, columns: 2, align: left)[
        #rect(height: 90%, width: 95%, fill: yellow.lighten(70%), stroke: yellow.darken(50%))[#text(yellow.darken(50%))[Hierarchical time series]]
      ][#text(fill: teal.darken(50%))[Grouped  \ time series]]
      ]
    ]
  ]
  ] 
]


== Temporal hierarchy  ~~ `te`

#grid(columns: (1.5fr, 2fr), column-gutter: 1%)[
#cetz-canvas({
  import cetz.draw: *
  import cetz.tree
  let tree-spread = 2
  let tree-growth = 2
  tree.tree(
    ((content:[$Y$], color: teal), 
    ((content: [$H_1$], color: qiu-brown), (content: [$Q_1$], color: red), (content: [$Q_2$], color: red)), ((content: [$H_2$], color: qiu-brown), (content: [$Q_3$], color: red), (content: [$Q_4$], color: red))),
    grow: tree-growth, spread: tree-spread, name: "tree",
    draw-edge: tree-draw-edge,
    draw-node: (node, ..) => {
      if type(node.content) == dictionary {
        content((), [#box(width: 1.3cm, height: 1.3cm, stroke: none)[#align(center+horizon, text(node.content.color.darken(30%))[#node.content.content])]], frame: "rect", stroke: (2pt + node.content.color.darken(30%)))
      } else {
        content((), [#box(width: 1.3cm, height: 1.3cm)[#align(center+horizon)[#node.content]]], frame: "rect")
      }
      
    }
  )
})
#align(left)[Quartly hierarchy: #text(teal.darken(30%), [annual]), #text(qiu-brown.darken(30%))[semi-annual] and #text(red.darken(30%), [quartly series]).]
][#grid.cell(align(left)[#text(weight: "bold")[non-overlapping aggregation] of the observations of a time series (y) at regular intervals  ])

$
  y_(j)^([k]) = sum_(t=(j-1)k+1)^(j k) y_t \
  k in cal(K), j in {1,dots, m/k}
$
]

#set list(marker: (box(width: 0.4em, height: 0.4em, stroke: black, fill: black, baseline: 0.65em), "•"))


- `agg_order` $cal(K):={1,dots, m}$ is a #text(qiu-brown, weight: "bold", [subset of factors]) of $m$, the frequency of the time series, e.g., $m = 12$ for monthly time series. 
- Unlike cross-sectional hierarchies (#text(weight: "bold")[$n$ variables at the same time index are considered]), in temporal hierarchies we have one variable observed at different frequencies.

== Cross-Temporal framework  ~~ `ct`

#cetz-canvas({
    import cetz.draw: *
    import cetz.tree
    let tree-spread = 2
    let tree-growth = 2
    let draw-node = (node, ..) => {
        content((), (rel: (1.3, 1.3)), [#box(width: 100%, height: 100%, fill: light-blue.lighten(30%))[#align(center+horizon)[#node.content]]], frame: "rect")
    }
    tree.tree(
      ([$Y$], ([$H_1$], [$Q_1$], [$Q_2$]), ([$H_2$], [$Q_3$], [$Q_4$])),
      grow: tree-growth, spread: tree-spread, name: "tree",
      draw-node: draw-node,
      draw-edge: tree-draw-edge
    )
    content((to: "tree.center", rel: (0, -tree-growth*1.7)), [#text(qiu-brown)[Temporal domain]])
    content((to: "tree.center", rel: (tree-spread*2.5, 0)), [#text(size: 40pt, weight: "bold")[$times$]])

    translate((tree-spread * 5, 0))

    tree.tree(
      ([T], ([A], [AA], [AB]), ([B], [BA], [BB])),
      grow: tree-growth, spread: tree-spread, name: "tree2",
      draw-node: draw-node, draw-edge: tree-draw-edge
    )
    content((to: "tree2.center", rel: (0, -tree-growth*1.7)), [#text(qiu-brown)[Cross-sectional domain]])
  })


- Similar to a #highlight[grouped hierarchy]: one attribute forms a cross-sectional hierarchy, another attribute forms a temporal hierarchy.

== Statistical reconciliation methods

+ Forecast all series at all levels of aggregation → #text(qiu-brown)[base forecasts]
+ Make the base forecasts coherent using least squares → #text(qiu-brown)[reconciled forecasts]


#show stack: set align(center)

#rect(fill: light-blue, width: 100%, height: 72%)[#stack(spacing: 10pt)[][
  #text(weight: "bold")[Two equivalent point forecast reconciliation formulae]][][

  #table(align: center, rows: 1, columns: 2, stroke: none, 
  gutter: 0.1em,
  table.vline(x: 1))[
    #text(qiu-brown, weight: "bold")[Structural approach] \
    `approach = ` #text(red)[`"strc"`] \
    $
    min_(tilde(bold(b))) (upright(bold(S))tilde(bold(b)) - hat(bold(y)))'upright(bold(W))^(-1) (upright(bold(S))tilde(bold(b)) - hat(bold(y))) \ 
    arrow.b.double \
    tilde(bold(y)) = upright(bold(S))(upright(bold(S))'upright(bold(W))^(-1)upright(bold(S)))^(-1)upright(bold(S))'upright(bold(W))^(-1)hat(bold(y))
    $
  ][
    #text(qiu-brown, weight: "bold")[Projection approach]\ `approach = `#text(red)[`"proj"`] \
    $
    min_(tilde(bold(y))) (tilde(bold(y)) - hat(bold(y)))'upright(bold(W))^(-1) (tilde(bold(y)) - hat(bold(y))) "s.t." upright(bold(U))'tilde(bold(y)) = bold(0) \ arrow.b.double \
    tilde(bold(y)) = hat(bold(y)) - upright(bold(W)) upright(bold(U)) (upright(bold(U))'upright(bold(W))upright(bold(U)))^(-1)upright(bold(U))'hat(bold(y))
    $
  ]
]]


== Projection vs structural approach: performance index

=== Cross-sectional wls reconciliation - time in seconds - median of 100 replications

#grid(columns: 2, column-gutter: 5%)[
  // #image("figures/strc_proj2.pdf", height: 90%)
][#grid.cell(align: left + top)[
  Two main factors:
  - dimensions
    - #text(red)[cs:  $n-m$, $m$]
    - `te`: $cal(K)$
    - `ct`: $cal(K)$, $n-m$, $m$
  - computation cost of $upright(bold(W))^(-1)$

  #line(length: 90%)

#align(center)[

  $"PI" = lr(| ("time"_("strc") - "time"_("proj"))/max("time"_("strc"), "time"_("proj"))|)$

  #rect(width: 80%, height: 7%, fill: gradient.linear(rgb("a8c8e7"), white, rgb("ffc403")))[ 
    #place[#line(start: (0%-4pt, 60%), length: 150%, angle: 90deg)]
    #place[#line(start: (50%, 60%), length: 150%, angle: 90deg)]
    #place[#line(start: (100%+4pt, 60%), length: 150%, angle: 90deg)]
    #set text(size: 20pt)
    #place(left, dy: 210%, dx: -20pt)[structural \ is faster]
    #place(center, dy: 200%)[$"PI"=0$]
    #place(right, dy: 210%, dx: 20pt)[projection \ is faster]
  ]
]
]
]

= FoReco: the Python pacakge for forecast reconciliation <sec:foreco>


== `FoReco`


#link("https://github.com/danigiro/FoReco")[`FoReco`] is a R package developed and matained by Dr. #link("https://danigiro.github.io/")[Daniele Girolimetto], including robust set of tools implementing forecast reconciliation with a variety of
approaches accounting for different constraints.


- first release `FoReco v0.1` in Oct, 2020.
- first stable release `FoReco v1.0` in Aug, 2024.
- Current release `FoReco v1.1.0` in June, 2025.

// #image("figures/Commits.png")


== `FoReco`: Reconciliation implementation

- Classical reconciliation
#align(center)[
#table(align: center, columns: (10cm, 6cm, 4cm, 6cm), stroke: none, 
table.hline(),
table.header([Reconciliation], [Cross-sectional], [Temporal], [Cross-temporal]),table.hline(), table.vline(x: 1),
[Top-down #text(blue, `*td()`)], [`cstd()`], [`tetd()`], [`cttd()`],
[Bottom-up #text(blue, `*bu()`)], [`csbu()`], [`tebu()`], [`ctbu()`],
[Middle-out #text(blue, `*mo()`)], [`csmo()`], [`temo()`], [`ctmo()`], table.hline()
)]

- Least-square based reconciliation

#align(center)[
#table(align: center, columns: (10cm, 6cm, 4cm, 6cm), stroke: none, 
table.hline(),
table.hline(), table.vline(x: 1),
[Least-squares #text(blue, `*rec()`)], [`csrec()`], [`terec()`], [`ctrec()`],
[Level-conditional #text(blue, `*lcc()`)], [`cslcc()`], [`telcc()`], [`ctlcc()`], 
[Iterative], [], [], [`iterec()`],
[Heuristic], [], [], [`tcsrec()`],
[], [], [], [`cstrec()`],
table.hline()
)]




== `FoReco`: Covariance matrix $upright(W)$ estimators

#let fa-check = text(fill: green, baseline: -0.3em)[#fa-check(solid: true)]
#let fa-times = text(fill: red, baseline: -0.3em)[#fa-times(solid: true)]

#align(center)[
#table(align: center, columns: 6, stroke: none, row-gutter: -0.1em,
table.hline(),
[Estimator], [Argument], [`cscov`], [`tecov`], [`ctcov`], [`res`],table.hline(), table.vline(x: 2), 
[OLS], [#text(blue)[`comb="ols"`]], [#fa-check], [#fa-check], [#fa-check], [#fa-times], 
[WLS(Structural)], [#text(blue)[`comb="str"`]], [#fa-check], [#fa-check], [#fa-check], [#fa-times], 
[Partial Structural], [#text(blue)[`comb="[te|cs]str"`]], [#fa-times], [#fa-times], [#fa-check], [#fa-times], 
[WLS(Variance)], [#text(blue)[`comb="wls"`]], [#fa-check], [#fa-check], [#fa-check], [#fa-check], 
[Hierarchy Variance], [#text(blue)[`comb="hwls"`]], [#fa-times], [#fa-check], [#fa-check], [#fa-check],
[MinT(Shrinkage)], [#text(blue)[`comb="shr"`]], [#fa-check], [#fa-check], [#fa-check], [#fa-check],
[Series Shrinkage], [#text(blue)[`comb="Sshr"`]], [#fa-times], [#fa-times], [#fa-check], [#fa-check],
[Partial Shrinkage], [#text(blue)[`comb="[bd|hb|b|h]shr"`]], [#fa-times], [#fa-times], [#fa-check], [#fa-check],
[MinT(Sample)], [#text(blue)[`comb="smp"`]], [#fa-check], [#fa-check], [#fa-check], [#fa-check],
[Autocorrelation], [#text(blue)[`comb="acov"`]],[#fa-times], [#fa-check], [#fa-check], [#fa-check],
[Markov Covaraince], [#text(blue)[`comb="[str|s|h]ar1`]],[#fa-times], [#fa-check], [#fa-times], [#fa-check],
[Oracale Shrunk], [#text(blue)[`comb="oasd"`]], [#fa-check], [#fa-times], [#fa-times], [#fa-check],
table.hline()
)]



== `FoReco`: Additional features

- Non-negativity constraints: `nn = NULL|"osqp"|"sntz"`

- Immutability constraints: `immutable = NULL|vector`

- Bound contraints: `bounds = NULL|matrix`

- Multiple solvers: `approach = "proj" | "struc" | "proj_osqp" | "struc_osqp"`

- Probabilistic forecast reconciliation
#align(center)[
#table(align: center, columns: (10cm, 6cm, 4cm, 6cm), stroke: none, 
table.hline(),
table.hline(), table.vline(x: 1),
[Multivariate Normal #text(blue, `*mvn()`)], [`csmvn()`], [`temvn()`], [`ctmvn()`],
[Sample-based #text(blue, `*lcc()`)], [`cslcc()`], [`telcc()`], [`ctlcc()`], table.hline()
)]


#let data = (
  (text: "Ando, S., and Xiao, M. (2023), High-dimensional covariance matrix estimation: shrinkage toward a diagonal target. IMF Working Papers, 2023(257), A001.", url: "https://www.imf.org/en/publications/wp/issues/2023/12/08/high-dimensional-covariance-matrix-estimation-shrinkage-toward-a-diagonal-target-542025"),
)

#slides-reference(references: data)


== `FoReco`: example with Australian labour dataset

#cetz-canvas({
    import cetz.draw: *
    import cetz.tree
    let tree-spread = 3
    let tree-growth = 2
    let draw-node = (node, ..) => {
        content((), (rel: (2.5, 1)), [#box(width: 100%, height: 100%, fill: light-blue.lighten(30%))[#align(center+horizon)[#node.content]]], frame: "rect")
    }
    tree.tree(
      ([AUS], [NSW], [...], [NT]),
      grow: tree-growth, spread: tree-spread, name: "tree",
      draw-node: draw-node,
      draw-edge: tree-draw-edge
    )
    content((to: "tree.center", rel: (0, -tree-growth*1.1)), [#text(qiu-brown)[Location]])
    content((to: "tree.center", rel: (tree-spread*1.75, 0)), [#text(size: 40pt, weight: "bold")[$times$]])

    translate((tree-spread * 3.5, 0))

    tree.tree(
      ([Total], [Full], [Part]),
      grow: tree-growth, spread: tree-spread, name: "tree2",
      draw-node: draw-node, draw-edge: tree-draw-edge
    )
    content((to: "tree2.center", rel: (0, -tree-growth*1.1)), [#text(qiu-brown)[Job time]])
    content((to: "tree2.center", rel: (tree-spread*1.5, 0)), [#text(size: 40pt, weight: "bold")[$times$]])

    translate((tree-spread * 3, 0))
    
    tree.tree(
      ([Total], [Female], [Male]), name: "tree3",
      grow: tree-growth, spread: tree-spread,
      draw-node: draw-node, draw-edge: tree-draw-edge
    )
    content((to: "tree3.center", rel: (0, -tree-growth*1.1)), [#text(qiu-brown)[Gender]])    
  })

- Totally $9 times 3 times 3 = 81$ time series.
- Monthly time series, from 1978-02 to 2025-02.
- `ets` will be used to produce base forecasts.
- Compare different $upright(W)$ estimators




= FoRecopy: the Python Package <sec:forecopy>

== `FoRecopy`

The #link("https://github.com/danigiro/FoRecoPy")[`FoRecoPy`] package is inspired by the `FoReco` and brings similar functionality to Python. It is designed for researchers, practitioners, and data scientists who use Python for time series forecasting and want access to state-of-the-art reconciliation methods.

- Authors: Daniele Girolimetto and Bohan Zhang
- First release `FoRecopy v0.1` in Sep, 2025.

// #image("figures/Commits_py.png", width: 100%)


== `FoRecopy`: Reconciliation implementation


- Point forecast reconciliation

#align(center)[
#table(align: center, columns: (10cm, 6cm, 4cm), stroke: none, 
table.hline(),
table.header([Reconciliation], [Cross-sectional], [Temporal]),table.hline(), table.vline(x: 1),
[Least-squares #text(blue, `*rec()`)], [`csrec()`], [`terec()`],
table.hline()
)]

- Non-negativity: `nn = FALSE|TRUE` (`sntz`)
- Immutability: `immutable = None|jnp.ndarray`
- Approach: `approach= "proj"|"strc"|"proj_tol"|"strc_tol"`
- $upright(bold(W))$ estimator: `comb="ols"|"str"|"wlsv"|"shr"|"smp`

=== Example

Temporal hierarchy on Australia labour dataset.


#empty-slide()[
  #align(center+horizon)[
  #text(size: 50pt)[*Thank you!*]
]
#place(left + bottom, dy: -10%)[
  - FoReco: #link("https://github.com/danigiro/foreco")[https://github.com/danigiro/foreco]
  - FoRecopy: #link("https://github.com/danigiro/forecopy")[https://github.com/danigiro/forecopy]
]
]