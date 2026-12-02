# Tests of ringdoc: builds the example project and checks the pages
#
#     ring samples/UsingRingDoc/tests/run.ring

cTestFile = substr(filename(), "\\", "/")
if not (substr(cTestFile, ":") > 0 or left(cTestFile, 1) = "/")
	cTestFile = substr(currentdir(), "\\", "/") + "/" + cTestFile
ok
cTestFolder = left(cTestFile, len(cTestFile) - len("run.ring"))
nFailed = 0
nCount = 0

# the example project, and ringdoc.ring of the package (tools/ringdoc)
cExample = cTestFolder + "../hello/"
cDocs = cExample + "docs/"
cCli = cTestFolder + "../../../tools/ringdoc/ringdoc.ring"
cDir = currentdir()
chdir(cExample)
system("ring " + '"' + cCli + '"' + " build --refresh")
system("ring " + '"' + cCli + '"' + " pdf")
chdir(cDir)

cIndex = readText(cDocs + "index.html")
cGuide = readText(cDocs + "guide.html")
cRef = readText(cDocs + "reference.html")
cSearch = readText(cDocs + "assets/search-index.js")

check(len(cIndex) > 0, "index.html is made")
check(substr(cIndex, "Hello") > 0, "the project name is in the page")
check(substr(cIndex, "guide.html") > 0, "the sidebar links to the guide")
check(substr(cGuide, "Hello, Ring!") > 0, "the output of demo.ring is in the guide")
check(substr(cGuide, "Bonjour, Ring!") > 0, "the output of the class is in the guide")
check(substr(cRef, "greet") > 0, "the reference lists greet")
check(substr(cRef, "The greeter greets in a language") > 0, "the reference has the comment of a method")
check(substr(cSearch, "greeting") > 0, "the search index has the words of the pages")
check(fexists(cDocs + "assets/style.css"), "style.css is copied")
check(fexists(cDocs + "assets/site.js"), "site.js is copied")
check(substr(cRef, 'id="class-Greeter"') > 0, "{{reference:}} has a section for the class")
check(substr(cRef, 'id="m-Greeter-say"') > 0, "{{reference:}} has the methods of the class")
check(substr(cRef, 'id="fn-greet"') > 0, "{{reference:}} has the functions")
check(substr(cRef, 'href="#class-Greeter"') > 0, "{{index:}} links to the entries")
check(substr(cRef, "<td><code>cLanguage</code></td>") > 0, "{{reference:}} lists the attributes of the class")
cGuideExtra = readText(cDocs + "guide.html")
check(substr(cGuideExtra, 'class="greeting">Hello, Ring!') > 0, "a directive of the project (:directives) is run")
check(fexists(cDocs + "generated.html"), "a page written by :prebuild is built from its .html file")
check(substr(cIndex, "generated.html") = 0, "a hidden page is not in the sidebar")
cSamples = readText(cDocs + "samples.html")
check(substr(cSamples, 'class="item"') > 0, "{{gallery:}} has a card for a sample")
check(substr(cSamples, "Says hello to Ring") > 0, "the card has the comment of the program")
check(substr(cSamples, "ring samples/01_hello.ring") > 0, "the card has the command")
check(substr(cSamples, "no screenshot") > 0, "a sample without a screenshot says so")
# ringdoc check: no problem in the example and in the documentation of ringdoc
cCheck = checkOutput(cCli, cExample)
check(left(cCheck, 3) = "ok:", "check finds no problem in the example")
cCheck = checkOutput(cCli, cTestFolder + "../../../docs/")
check(left(cCheck, 3) = "ok:", "check finds no problem in the documentation of ringdoc")

# a project with a broken link, a program with an error and an output that is not the expected one: check finds three problems
cBad = cTestFolder + "bad_project/"
makeFolders(cBad + "src")
write(cBad + "docproject.ring", 'aDocProject = [ :name = "Bad", :pages = [ ["index","Index","Start"] ] ]' + nl)
write(cBad + "src/index.md", "Text and [a link](nowhere.html)." + nl + nl + "{{output:bad.ring}}" + nl + nl + "{{output:ok.ring}}" + nl)
write(cBad + "bad.ring", "? nofunction()" + nl)
write(cBad + "ok.ring", '? "one"' + nl)
write(cBad + "ok.ring.expected", "two")
cCheck = checkOutput(cCli, cBad)
check(substr(cCheck, "FAILED: 3 problem") > 0, "check finds a broken link, an error in an output and an unexpected output")
removeFolder(cBad)

# the hooks of a project: :placeholders, :load (its globals), :errorsok, :directives, the page words nosearch and nopager, :pdffolders
cHooks = cTestFolder + "hooks_project/"
makeFolders(cHooks + "src")
write(cHooks + "docproject.ring", 'aDocProject = [ :name = "Hooks", :load = ["extra.ring"], :placeholders = "holders", :errorsok = ["bad.ring"], :directives = [ ["extra","extraHtml"] ], :prebuild = "makeSub", :pdffolders = [ ["sub","Sub pages"] ], :pages = [ ["index","Index","Start"], ["secret","Secret","Start","nosearch nopager"], ["tail","Tail","Start"] ] ]' + nl)
write(cHooks + "extra.ring", 'cExtraGlobal = "from-load"' + nl + nl + 'func extraHtml cText' + nl + '	return "<p>" + cExtraGlobal + "</p>"' + nl + nl + 'func holders' + nl + '	return [ ["@WHO@","World"] ]' + nl + nl + 'func makeSub' + nl + '	makeFolder(docsFolder() + "/sub")' + nl + '	writeText(docsFolder() + "/sub/one.html","<html><body><article><h2>Sub one</h2></article></body></html>")' + nl)
write(cHooks + "src/index.md", "Hello @WHO@" + nl + nl + "{{extra:x}}" + nl + nl + "{{output:bad.ring}}" + nl)
write(cHooks + "src/secret.md", "zebraword" + nl)
write(cHooks + "src/tail.md", "## Part" + nl + nl + "yakword" + nl)
write(cHooks + "bad.ring", "? nofunction()" + nl)
cDir = currentdir()
chdir(cHooks)
system("ring " + '"' + cCli + '"' + " build > build_output.txt")
system("ring " + '"' + cCli + '"' + " pdf --html-only > pdf_output.txt")
chdir(cDir)
cHooksBuild = readText(cHooks + "build_output.txt")
cHooksIndex = readText(cHooks + "docs/index.html")
cHooksSecret = readText(cHooks + "docs/secret.html")
cHooksSearch = readText(cHooks + "docs/assets/search-index.js")
cHooksPdf = readText(cHooks + "docs/pdf/Hooks-documentation.html")
check(substr(cHooksIndex, "Hello World") > 0, ":placeholders replaces the text of the pages")
check(substr(cHooksIndex, "<p>from-load</p>") > 0, "a global of a :load file stays global (and a directive of the project uses it)")
check(substr(cHooksBuild, "printed an error") = 0, ":errorsok keeps the warning of a program that shows an error on purpose")
check(substr(cHooksSearch, "yakword") > 0, "a normal page is in the search index")
check(substr(cHooksSearch, "zebraword") = 0, "the word nosearch keeps a page out of the search index")
check(substr(cHooksSecret, "<small>Previous</small>") = 0 and substr(cHooksSecret, "<small>Next</small>") = 0, "the word nopager leaves out the previous and next links")
check(substr(cHooksPdf, 'id="p-sub-one"') > 0, ":pdffolders puts the pages of a folder into the pdf page")
check(substr(cHooksPdf, "Sub pages") > 0, ":pdffolders has the heading in the contents")
removeFolder(cHooks)

cPdf = cDocs + "pdf/Hello-documentation.pdf"
cPdfHtml = readText(cDocs + "pdf/Hello-documentation.html")
check(substr(cPdfHtml, 'id="p-guide"') > 0, "the pdf page has the guide")
check(substr(cPdfHtml, 'href="#p-guide"') > 0, "the contents link inside the document")
check(substr(cPdfHtml, "<details open") > 0, "the source blocks are open in the pdf page")
if fexists(cPdf)
	check(len(read(cPdf)) > 10000, "the PDF is written")
else
	? "skip the PDF file: no Chrome or Edge found"
ok

? ""
? "" + (nCount - nFailed) + " of " + nCount + " passed"
if nFailed > 0 bye(1) ok

func check lCondition, cName
	nCount++
	if lCondition
		? "ok   " + cName
	else
		? "FAIL " + cName
		nFailed++
	ok

# the output of ringdoc check in a project folder
func checkOutput cCli,cFolder
	cDir = currentdir()
	chdir(cFolder)
	system("ring " + '"' + cCli + '"' + " check > ringdoc_check_output.txt")
	cText = readText(cFolder + "ringdoc_check_output.txt")
	remove(cFolder + "ringdoc_check_output.txt")
	chdir(cDir)
	return cText

func makeFolders cFolder
	if direxists(cFolder)
		return
	ok
	if isWindows()
		system('mkdir "' + substr(cFolder, "/", "\\") + '"')
	else
		system("mkdir -p '" + cFolder + "'")
	ok

func removeFolder cFolder
	if isWindows()
		system('rmdir /S /Q "' + substr(cFolder, "/", "\\") + '"')
	else
		system("rm -rf '" + cFolder + "'")
	ok

func readText cFile
	if not fexists(cFile) return "" ok
	return read(cFile)
