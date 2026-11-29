# The example project of ringdoc: a tiny package (hello.ring) with a guide and a reference page made from its source.
#
#     ringdoc build

aDocProject = [
	:name = "Hello",
	:tagline = "an example",
	:logo = "H",
	:description = "A tiny Ring package that shows what ringdoc makes",
	:footer = "Hello - an example of a documentation made with ringdoc.",
	:source = "src",
	:output = "docs",
	:directives = [ ["greeting","greetingHtml"] ],
	:prebuild = "makeGenerated",
	:galleries = [
		[ :name = "samples", :folder = "samples", :prefix = "hello-", :run = "ring samples/{file}" ]
	],
	:pages = [
		["index","Overview","Start"],
		["guide","Guide","Start"],
		["samples","Samples","Start"],
		["reference","Reference","Reference"],
		["generated","A generated page","Extras","hidden"]
	]
]

# {{greeting:Ring}} in a page: the HTML that this function returns
func greetingHtml cText

	return '<p class="greeting">Hello, ' + cText + '!</p>'

# called before the pages are made: writes a page as HTML (a page of the project that is not in the sidebar)
func makeGenerated

	writeText(hereFolder() + "/src/generated.html","<h2 id=" + '"generated"' + ">Made by the project</h2><p>This page was written by the function makeGenerated of docproject.ring.</p>")
