#import "@preview/touying:0.6.1": utils
#import "@preview/fontawesome:0.6.0": fa-icon
#import "@preview/use-academicons:0.1.0": ai-icon

#let fa(name) = {
  text(size: 0.66em, baseline: -0.1em)[~#fa-icon(name)~]
}

#let fai(name) = {
  text(size: 0.7em, baseline: 0em)[~#ai-icon(name)~]
}


#let get-section-pages(section-heading, has-section-page: true) = {
  let next-siblings = query(heading.where(level: section-heading.level).after(section-heading.location(), inclusive: false))
  let next-sibling-page
  if next-siblings.len() > 0 {
    next-sibling-page = next-siblings.first().location().page()
  } else {
    next-sibling-page = query(heading).last().location().page() + 1
  }
  let current-page = section-heading.location().page()
  if has-section-page {
    next-sibling-page - current-page - 1
  } else {
    next-sibling-page - current-page
  }
}


#let page-section-progress(has-section-page: true) = {
    if utils.current-heading(depth: 1) == none {
      return (ratio: 0%, num: (1, 1, 1))
    }
    let section-page = utils.current-heading(depth: 1).location()
    let slides-page = here().page()
    let all-sections = query(selector(heading).after(utils.current-heading(depth: 2).location(), inclusive: false))
    let next-section-page = 1
    if all-sections.filter(x => x.level == 1).len() > 0 {
      next-section-page = all-sections.filter(x => x.level == 1).first().location().page() - 1
    } else if all-sections.len() > 0 {
      next-section-page = all-sections.last().location().page()
    } else {
      next-section-page = here().page()
    }
    section-page = section-page.page()
    if has-section-page {
      section-page = section-page + 1
    }
    (
      ratio: (slides-page - section-page + 1)/(next-section-page - section-page + 1 ) * 100%,
      num: (section-page, slides-page, next-section-page),
    )
  }