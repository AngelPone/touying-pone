#import "@preview/fontawesome:0.6.0": *
// reference on page bottom

#let reference-on-page = counter("reference-on-page")
#let slides-reference(references: array) = {
  let body =  references.map(content => {
    assert(type(content) == dictionary)
    let arxiv_str = ""
    let doi_str = ""
    let url_str = ""
    if content.keys().contains("arxiv") {
      arxiv_str = link(content.arxiv, fa-archive())
    }
    if content.keys().contains("doi") {
      doi_str = link(content.doi, fa-d())
    }
    if content.keys().contains("url") {
      url_str = link(content.url, fa-link())
    }
    context reference-on-page.update(c => c+1)
    text(size: 14pt)[
      [#context reference-on-page.display()]#content.text#arxiv_str#doi_str#url_str
    ]
  })
  
  place(left + bottom)[
    #line(length: 100%)
    #for value in body {value}
  ]
}