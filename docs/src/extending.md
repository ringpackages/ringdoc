---
title: Extending ringdoc
lead: A project can add its own directives, pages that are not in the sidebar, and a step that runs before the pages are made.
---

ringdoc has no knowledge of any one package. What a package needs beyond the standard features stays in the package: the project file `docproject.ring` names Ring functions, and ringdoc calls them.

## Your own directive

```ring
aDocProject = [
	...
	:directives = [ ["stats","statsHtml"] ],
	...
]

func statsHtml cText
	return "<p>" + len(aFiles) + " files</p>"
```

A line `{{stats}}` or `{{stats:some text}}` in a page is replaced by the HTML the function returns. The function gets the text after the colon (an empty string when there is none). The functions can be in `docproject.ring` itself, or in Ring files named by `:load` (relative to the project folder):

```ring
:load = [ "docfunctions.ring" ],
```

## A step before the pages are made

```ring
:prebuild = "makeApiPages",
```

The function is called once, after the assets are copied and before the pages are made. It can write files into the source folder and change the list of pages `aDocPages` (items are `[name, title, group]`). The folder helpers `hereFolder()` (the project), `rootFolder()` and `docsFolder()` (the site) are available.

## A page made of HTML

A page of `:pages` whose source folder has `name.html` and no `name.md` is made from that file: the file is the body of the page, as HTML. This is the way for a function that generates pages, such as a class reference from the data of a library. The file may start with the same `---` block as a Markdown page (`title:`, `lead:`).

## Pages outside the sidebar

A fourth item in a page makes it hidden:

```ring
["api-system","System","API","hidden"]
```

A hidden page is built, searched and can be linked, but it is not in the sidebar and not in the previous/next links. The PDF leaves hidden pages out unless the project has `:pdfhidden = true`.

The word `nosearch` in the fourth item keeps a page out of the search index (an index page of links, for example). The word `nopager` leaves the previous/next links off a page. Words can be joined: `"hidden nosearch"`.

## Placeholders

`:placeholders` is a list of `[text, replacement]` pairs applied to the body of every page after the Markdown, or the name of a function that returns such a list, so the values can be computed.

## The example

`samples/UsingRingDoc/hello/docproject.ring` has a directive (`{{greeting:Ring}}`), a `:prebuild` function that writes a hidden HTML page, and the functions themselves:

{{source:samples/UsingRingDoc/hello/docproject.ring}}

## More keys

| Key | Meaning |
|---|---|
| `:placeholders` | text replaced in every page (see above) |
| `:errorsok` | programs (paths from the root folder) that show Ring errors on purpose: no warning for them |
| `:pdffolders` | `[ [folder, heading] ]`: the pages of a folder of the output (made by `:prebuild`) are the last parts of the PDF |
| `:pdffiles` | the folder of `cover.svg` (an `@IMAGE:logo.png@` in it is replaced by the image, next to the SVG) |
| `:shotlist` | extra screenshots for `ringdoc shoot`: a list, or the name of a function that returns it, of `[group, folder, program, png, delay, marker line, injected code, file to delete]` |

The project file and the files of `:load` are loaded at the top level, so the global variables that they set stay global.
