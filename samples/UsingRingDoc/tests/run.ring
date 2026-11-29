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
cSamples = readText(cDocs + "samples.html")
check(substr(cSamples, 'class="item"') > 0, "{{gallery:}} has a card for a sample")
check(substr(cSamples, "Says hello to Ring") > 0, "the card has the comment of the program")
check(substr(cSamples, "ring samples/01_hello.ring") > 0, "the card has the command")
check(substr(cSamples, "no screenshot") > 0, "a sample without a screenshot says so")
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

func readText cFile
	if not fexists(cFile) return "" ok
	return read(cFile)
