# The command line of ringdoc.
#
#     ring ringdoc.ring build [docproject.ring] [--refresh]       make the HTML of a project (the project file is docproject.ring in the current folder)
#     ring ringdoc.ring pdf [docproject.ring] [--html-only]       one PDF of all the pages (headless Chrome or Edge); the site is built first when needed
#     ringdoc check [docproject.ring]                               the links, anchors, images and directives of the built site
#     ring ringdoc.ring shoot [docproject.ring] [gallery ...] [--missing]   screenshots of the programs of the galleries (Windows, ring-cffi)
#     ring ringdoc.ring new <folder> [name]                       make the files of a new project in a folder
#     ring ringdoc.ring help

# the arguments of the program (AppArguments works with ring ringdoc.ring and with an executable made by Ring2EXE)
load "stdlibcore.ring"
aCliArgs = AppArguments()

# the library is loaded from the folder of this file (ring ringdoc.ring), or from ring/tools/ringdoc when this is ringdoc.exe in ring/bin,
# so the command works from any folder
cCliFile = filename()
cCliFolder = left(cCliFile,len(cCliFile) - len("ringdoc.ring"))
if lower(right(substr(exefilename(),"\","/"),8)) != "ring.exe" and right(substr(exefilename(),"\","/"),5) != "/ring"
	cCliFolder = exefolder() + "../tools/ringdoc/"
ok
eval('load "' + cCliFolder + 'ringdoclib.ring"')

# the screenshots need the Windows API through ring-cffi: lib/shoot.ring is loaded (at the top level, for its globals) only for this command
if isWindows() and len(aCliArgs) >= 1 and aCliArgs[1] = "shoot"
	eval('load "' + cCliFolder + 'lib/shoot.ring"')
ok

# the project file and the files of its :load are loaded here, at the top level, so the global variables that they set stay global
# (dpLoadProject skips what is loaded)
cPreProject = "docproject.ring"
for nPreArg = 2 to len(aCliArgs)
	if hasSuffix(aCliArgs[nPreArg],".ring")
		cPreProject = aCliArgs[nPreArg]
	ok
next
cPreFull = cPreProject
if not (substr(cPreProject,":") > 0 or left(cPreProject,1) = "/" or left(cPreProject,1) = "\")
	cPreFull = currentdir() + "/" + cPreProject
ok
if len(aCliArgs) >= 1 and find(["build","pdf","check","shoot"],aCliArgs[1]) > 0 and fexists(cPreFull)
	eval('load "' + substr(cPreFull,"\","/") + '"')
	cDpLoaded = cPreFull
	cPreHere = parentFolder(substr(cPreFull,"\","/"))
	for cPreExtra in dpGet(:load,[])
		eval('load "' + cPreHere + "/" + cPreExtra + '"')
		aDpExtraLoaded + cPreExtra
	next
ok

func main

	cCommand = "help"
	if len(aCliArgs) >= 1
		cCommand = aCliArgs[1]
	ok
	switch cCommand
	on "build"
		build()
	on "pdf"
		makePdf()
	on "check"
		checkSite()
	on "shoot"
		shoot()
	on "new"
		newProject()
	other
		help()
	off

func help

	? "ringdoc: the documentation of a Ring package from Markdown pages"
	? ""
	? "    ring ringdoc.ring build [docproject.ring] [--refresh]"
	? "    ring ringdoc.ring pdf [docproject.ring] [--html-only]"
	? "    ring ringdoc.ring check [docproject.ring]"
	? "    ring ringdoc.ring shoot [docproject.ring] [gallery ...] [--missing]"
	? "    ring ringdoc.ring new <folder> [name]"

func build

	cProject = "docproject.ring"
	lRefresh = False
	for nArg = 2 to len(aCliArgs)
		if aCliArgs[nArg] = "--refresh"
			lRefresh = True
		else
			cProject = aCliArgs[nArg]
		ok
	next
	cFull = cProject
	if not (substr(cProject,":") > 0 or left(cProject,1) = "/" or left(cProject,1) = "\")
		cFull = currentdir() + "/" + cProject
	ok
	aResult = dpBuild(cFull,lRefresh)
	? "built " + aResult[1] + " pages, " + aResult[2] + " search entries"
	for cWarning in aDpWarnings
		? "warning: " + cWarning
	next

# The check of the built site: prints the problems and the number of them (Ring cannot set the exit code of a program)
func checkSite

	cProject = "docproject.ring"
	if len(aCliArgs) >= 2
		cProject = aCliArgs[2]
	ok
	cFull = cProject
	if not (substr(cProject,":") > 0 or left(cProject,1) = "/" or left(cProject,1) = "\")
		cFull = currentdir() + "/" + cProject
	ok
	aResult = dpCheck(cFull)
	for cProblem in aResult[1]
		? cProblem
	next
	if len(aResult[1]) = 0
		? "ok: " + aResult[2] + " links and files checked, no problem"
	else
		? "FAILED: " + len(aResult[1]) + " problem(s) in " + aResult[2] + " links and files"
	ok

func makePdf

	cProject = "docproject.ring"
	lHtmlOnly = False
	for nArg = 2 to len(aCliArgs)
		if aCliArgs[nArg] = "--html-only"
			lHtmlOnly = True
		else
			cProject = aCliArgs[nArg]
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

# The screenshots of the galleries: the windows of the sample programs (Windows only, needs ring-cffi)
func shoot

	if not isWindows()
		? "shoot works on Windows only"
		return
	ok
	cProject = "docproject.ring"
	aNames = []
	lMissing = False
	for nArg = 2 to len(aCliArgs)
		cArg = aCliArgs[nArg]
		if cArg = "--missing"
			lMissing = True
		but hasSuffix(cArg,".ring")
			cProject = cArg
		else
			aNames + cArg
		ok
	next
	cFull = cProject
	if not (substr(cProject,":") > 0 or left(cProject,1) = "/" or left(cProject,1) = "\")
		cFull = currentdir() + "/" + cProject
	ok
	aResults = dpShoot(cFull,aNames,lMissing)
	for cLine in aResults
		? cLine
	next

# The files of a new project: the project file and two pages
func newProject

	if len(aCliArgs) < 2
		help()
		return
	ok
	cFolder = aCliArgs[2]
	cName = "My package"
	if len(aCliArgs) >= 3
		cName = aCliArgs[3]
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
	writeText(cFolder + "/docproject.ring",'# The documentation of ' + cName + ': made with ringdoc (ring ringdoc.ring build)' + nl + nl +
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
	? "a new project in " + cFolder + ": ring ringdoc.ring build " + cFolder + "/docproject.ring"
