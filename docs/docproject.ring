# The documentation of ringdoc, made with ringdoc:
#
#     ringdoc build        (in this folder)
#     ringdoc pdf

aDocProject = [
	:name = "ringdoc",
	:tagline = "documentation for Ring packages",
	:logo = "rd",
	:description = "A documentation generator for Ring packages, written in Ring",
	:footer = "ringdoc - documentation made with ringdoc.",
	:source = "src",
	:output = "site",
	:root = "..",
	:hide = [ "main", "help", "build", "makePdf", "newProject", "shoot" ],
	:pages = [
		["index","Overview","Start"],
		["getting-started","Getting started","Start"],
		["project-file","The project file","Guide"],
		["markdown","Writing pages","Guide"],
		["directives","Directives","Guide"],
		["galleries","Galleries and screenshots","Guide"],
		["pdf","The PDF","Guide"],
		["theming","Templates and styles","Guide"],
		["reference","Reference","Reference"],
		["tests","Tests and fidelity","Reference"]
	]
]
