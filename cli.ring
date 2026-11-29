# The command line of ringdoc.
#
#     ring cli.ring build [docproject.ring] [--refresh]       make the HTML of a project (the project file is docproject.ring in the current folder)
#     ring cli.ring pdf [docproject.ring] [--html-only]       one PDF of all the pages (headless Chrome or Edge); the site is built first when needed
#     ring cli.ring new <folder> [name]                       make the files of a new project in a folder
#     ring cli.ring help

# the library is loaded from the folder of this file, so the command works from any folder
cCliFile = filename()
eval('load "' + left(cCliFile,len(cCliFile) - len("cli.ring")) + 'ringdoc.ring"')

func main

	cCommand = "help"
	if len(sysargv) >= 3
		cCommand = sysargv[3]
	ok
	switch cCommand
	on "build"
		build()
	on "pdf"
		makePdf()
	on "new"
		newProject()
	other
		help()
	off

func help

	? "ringdoc: the documentation of a Ring package from Markdown pages"
	? ""
	? "    ring cli.ring build [docproject.ring] [--refresh]"
	? "    ring cli.ring pdf [docproject.ring] [--html-only]"
	? "    ring cli.ring new <folder> [name]"

func build

	cProject = "docproject.ring"
	lRefresh = False
	for nArg = 4 to len(sysargv)
		if sysargv[nArg] = "--refresh"
			lRefresh = True
		else
			cProject = sysargv[nArg]
		ok
	next
	cFull = cProject
	if not (substr(cProject,":") > 0 or left(cProject,1) = "/" or left(cProject,1) = "\")
		cFull = currentdir() + "/" + cProject
	ok
	aResult = dpBuild(cFull,lRefresh)
	? "built " + aResult[1] + " pages, " + aResult[2] + " search entries"

func makePdf

	cProject = "docproject.ring"
	lHtmlOnly = False
	for nArg = 4 to len(sysargv)
		if sysargv[nArg] = "--html-only"
			lHtmlOnly = True
		else
			cProject = sysargv[nArg]
		ok
	next
	cFull = cProject
	if not (substr(cProject,":") > 0 or left(cProject,1) = "/" or left(cProject,1) = "\")
		cFull = currentdir() + "/" + cProject
	ok
	cResult = dpPdf(cFull,lHtmlOnly)
	if cResult = ""
		? "No PDF: Chrome or Edge was not found (or did not write the file); the page pdf/*-documentation.html can be printed to PDF"
	else
		? "-> " + cResult
	ok

# The files of a new project: the project file and two pages
func newProject

	if len(sysargv) < 4
		help()
		return
	ok
	cFolder = sysargv[4]
	cName = "My package"
	if len(sysargv) >= 5
		cName = sysargv[5]
	ok
	if not direxists(cFolder)
		makeFolder(cFolder)
	ok
	if not direxists(cFolder + "/src")
		makeFolder(cFolder + "/src")
	ok
	if fexists(cFolder + "/docproject.ring")
		? "the folder has a project already"
		return
	ok
	writeText(cFolder + "/docproject.ring",'# The documentation of ' + cName + ': made with ringdoc (ring cli.ring build)' + nl + nl +
		'aDocProject = [' + nl +
		'	:name = "' + cName + '",' + nl +
		'	:tagline = "documentation",' + nl +
		'	:logo = "' + upper(left(cName,1)) + '",' + nl +
		'	:description = "The documentation of ' + cName + '",' + nl +
		'	:footer = "' + cName + ' - documentation made with ringdoc.",' + nl +
		'	:source = "src",' + nl +
		'	:output = "docs",' + nl +
		'	:pages = [' + nl +
		'		["index","Overview","Start"],' + nl +
		'		["guide","Guide","Start"]' + nl +
		'	]' + nl +
		']' + nl)
	writeText(cFolder + "/src/index.md","---" + nl + "title: Overview" + nl + "lead: What " + cName + " is and what it is for." + nl + "---" + nl + nl +
		"## Introduction" + nl + nl + "Write the first page here. A page is a Markdown file with a short header." + nl)
	writeText(cFolder + "/src/guide.md","---" + nl + "title: Guide" + nl + "lead: How to use " + cName + "." + nl + "---" + nl + nl +
		"## A first program" + nl + nl + "```ring" + nl + '? "Hello"' + nl + "```" + nl)
	? "a new project in " + cFolder + ": ring cli.ring build " + cFolder + "/docproject.ring"
