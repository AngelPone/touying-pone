#import "utils.typ": *
// reference on page bottom

#let icon-url = (
  "acm.org": fai("acm"),
  "sciencedirect.com": fai("elsevier"),
  "ieeexplore.ieee.org": fai("ieee")
)


#let reference-on-page = counter("reference-on-page")
#let slides-reference(references: array) = {
  let body =  references.map(content => {
    assert(type(content) == dictionary)
    let arxiv_str = ""
    let doi_str = ""
    let url_str = ""
    if content.keys().contains("arxiv") {
      arxiv_str = link(content.arxiv, fai("arxiv"))
    }
    if content.keys().contains("doi") {
      doi_str = link(content.doi, fai("doi"))
    }
    if content.keys().contains("url") {
      url_str = link(content.url, [#fa("link")])
      for key in icon-url.keys() {
        if content.url.contains(key) {
          url_str = link(content.url, icon-url.at(key))
        }
      }
    }
    context reference-on-page.update(c => c+1)
    text(size: 14pt)[
      [#context reference-on-page.display()]#content.text#arxiv_str#doi_str#url_str\
    ]
  })
  
  set par(leading: 0.25em)
  for value in body {
    value
  }
  
}