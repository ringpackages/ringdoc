# ringdoc

A documentation generator for Ring packages, written in Ring. It makes a static HTML site (sidebar, search, syntax highlighting, previous/next links) from Markdown pages, and it can show the source and the real output of the Ring programs of a package.

ringdoc is the tool that was used for the documentation of RingDotNet, made general: the project (pages, name, folders) is described in one file, `docproject.ring`.

## Layout and install

The folders of the package are the ones it has in the Ring folder, as for the other RingPM packages:

| In the package | Installed in the Ring folder |
|---|---|
| `bin/ringdoc.exe` | `ring/bin/ringdoc.exe`: the program, made with Ring2EXE (`ring setup.ring --package` makes it again) |
| `tools/ringdoc/` | `ring/tools/ringdoc/`: `ringdoc.ring`, `ringdoclib.ring`, `lib/`, `templates/`, `assets/` |
| `samples/UsingRingDoc/` | `ring/samples/UsingRingDoc/`: the example project `hello` and the test |
| `docs/` | the documentation of ringdoc, made with ringdoc (not installed) |

`ringpm install ringdoc` copies the files (`:ringfolderfiles` of `package.ring`) and runs `setup.ring`, which makes `ringdoc` with Ring2EXE (`locatevc.bat`, then `ring2exe ringdoc.ring -static`) where the package has no program ready (Linux, macOS), or installs a small launcher when there is no C compiler. The program finds its files from its own place (`exefolder()/../tools/ringdoc`) and runs the programs of `{{output:}}` with `ring/bin/ring`. From a source folder, `ring tools/ringdoc/ringdoc.ring ...` uses the files next to the script.

## Use

Create a project:

```
ringdoc new mydocs "My Package"
```

Build the site (run it in the folder of `docproject.ring`, or pass the file):

```
ringdoc build
ringdoc build path/to/docproject.ring --refresh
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
ringdoc pdf [docproject.ring] [--html-only]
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
| `{{gallery:name}}` | the cards of a gallery (`:galleries` in the project file): screenshot, comment, command and source of each sample program |

A comment is the `#` or `//` lines just above a function, class or attribute (a blank line ends it). After the first `class` line every `func` is a method (the order of Ring: statements, functions, classes). Members after `private` and the names in `:hide` are left out.

## Galleries and screenshots

`{{gallery:name}}` shows a card for each program of a folder. `ringdoc shoot [gallery ...] [--missing]` makes the screenshots of their windows (Windows, ring-cffi). See the documentation page "Galleries and screenshots". The 190 cards of the RingDotNet galleries made with ringdoc are identical to the ones made by its own tools.

## Documentation

The documentation of ringdoc is made with ringdoc: `docs/src` (pages) and `docs/docproject.ring`; the built site is `docs/site/index.html` and the PDF `docs/site/pdf/ringdoc-documentation.pdf`. To rebuild: `cd docs; ringdoc build; ringdoc pdf`.

## Example and tests

`samples/UsingRingDoc/hello` is a small project. `ring samples/UsingRingDoc/tests/run.ring` builds it, makes its PDF and checks the pages.
