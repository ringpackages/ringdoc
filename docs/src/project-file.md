---
title: The project file
lead: docproject.ring is a Ring file with one list, aDocProject.
---

## The keys

| Key | Meaning | Default |
|---|---|---|
| `:name` | the name of the project (title of every page, name of the PDF) | |
| `:tagline` | a few words under the name | |
| `:logo` | the letters in the logo box | |
| `:description` | the sentence used as the description of the pages and on the cover | |
| `:footer` | the text of the footer | |
| `:source` | the folder of the Markdown pages, relative to the project file | `src` |
| `:output` | the folder of the site | `docs` |
| `:root` | the folder that the paths of the directives are relative to | the project folder |
| `:template` | your own `page.template` | the template of ringdoc |
| `:bin` | a folder added to PATH when the programs of `{{output:}}` run | |
| `:hide` | names of functions left out of `{{reference:}}` and `{{functions:}}` | |
| `:pages` | the list of the pages: `[file, title, group]` | |

## The pages

```ring
:pages = [
	["index","Overview","Start"],
	["guide","Guide","Start"],
	["reference","Reference","Reference"]
]
```

`file` is the name of a Markdown file in `:source` without `.md`. The title is used in the sidebar (a `title:` line in the page can replace it for the heading). The order of the list is the order of the pages, and the previous/next links follow it.

## This project

The file of the documentation you are reading:

{{file:docs/docproject.ring}}
