# ringdoc

A documentation generator for Ring packages, written in Ring. It makes a static HTML site (sidebar, search, syntax highlighting, previous/next links) from Markdown pages, and it can show the source and the real output of the Ring programs of a package.

ringdoc is the tool that was used for the documentation of RingDotNet, made general: the project (pages, name, folders) is described in one file, `docproject.ring`.

## Use

Create a project:

```
ring cli.ring new mydocs "My Package"
```

Build the site (run it in the folder of `docproject.ring`, or pass the file):

```
ring cli.ring build
ring cli.ring build path/to/docproject.ring --refresh
```

`--refresh` runs the programs again; without it the outputs kept in the cache folder `.ringdoc-cache` are used.

## The project file

```ring
aDocProject = [
	:name = "Hello",
	:tagline = "an example",
	:logo = "H",
	:description = "What the package does",
	:footer = "Hello - made with ringdoc.",
	:source = "src",        # the Markdown pages
	:output = "docs",       # the site
	:pages = [
		["index","Overview","Start"],    # [file, title, group]; groups make the sidebar
		["guide","Guide","Start"]
	]
]
```

Optional keys: `:root` (the folder the paths of the directives are relative to), `:template` (your own `page.template`), `:bin` (a folder added to PATH when programs run), `:hide`. A folder `assets/` in the project overrides `style.css` and `site.js`.

## PDF

```
ring cli.ring pdf [docproject.ring] [--html-only]
```

One PDF of all the pages (cover, contents, bookmarks, links between pages inside the PDF, source blocks open) in `<output>/pdf/<name>-documentation.pdf`. It is printed by headless Chrome or Edge; without one, the HTML page `...-documentation.html` is made and can be printed to PDF. The cover is plain (name, tagline, description); a `cover.svg` in the project (with `@NAME@` and `@TAGLINE@`), a `pdfdoc.template` or an `assets/pdf.css` replace or extend the defaults.

## Markdown

Headings, lists, tables, quotes, `> [!NOTE]` notes, fenced code with highlighting for Ring, C# and markup, and these directives:

| Directive | Shows |
|---|---|
| `{{file:path}}` | the file as it is |
| `{{source:path}}` | the file in a folded block |
| `{{output:path}}` | the output of running a Ring program (cached) |
| `{{functions:path}}` | a table of the functions and methods of a Ring file with their comments |
| `{{reference:a.ring b.ring}}` | the reference of the source: a table of the functions, a section for each class with its attributes and methods, each with the comment above it |
| `{{index:a.ring b.ring}}` | an alphabetical list of the functions and classes, linked to the entries of `{{reference:}}` on the same page |

A comment is the `#` or `//` lines just above a function, class or attribute (a blank line ends it). After the first `class` line every `func` is a method (the order of Ring: statements, functions, classes). Members after `private` and the names in `:hide` are left out.

## Documentation

The documentation of ringdoc is made with ringdoc: `docs/src` (pages) and `docs/docproject.ring`; the built site is `docs/site/index.html` and the PDF `docs/site/pdf/ringdoc-documentation.pdf`. To rebuild: `cd docs; ring ../cli.ring build; ring ../cli.ring pdf`.

## Example and tests

`examples/hello` is a small project. `ring tests/run.ring` (from this folder) builds it, makes its PDF and checks the pages.

Building the 193 pages of the RingDotNet documentation with ringdoc gives article bodies identical to the pages RingDotNet made with its own tools.

## Not yet

The gallery of screenshots is still in RingDotNet's own tools (`docs/tools`); it is to move here.
