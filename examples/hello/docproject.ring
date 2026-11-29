# The example project of ringdoc: a tiny package (hello.ring) with a guide and a reference page made from its source.
#
#     ring ../../ringdoc.ring build

aDocProject = [
	:name = "Hello",
	:tagline = "an example",
	:logo = "H",
	:description = "A tiny Ring package that shows what ringdoc makes",
	:footer = "Hello - an example of a documentation made with ringdoc.",
	:source = "src",
	:output = "docs",
	:galleries = [
		[ :name = "samples", :folder = "samples", :prefix = "hello-", :run = "ring samples/{file}" ]
	],
	:pages = [
		["index","Overview","Start"],
		["guide","Guide","Start"],
		["samples","Samples","Start"],
		["reference","Reference","Reference"]
	]
]
