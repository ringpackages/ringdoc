# The PDF of a project: the pages of the built site are put into one HTML file and printed by headless Chrome or Edge.
# The links between pages become links inside the PDF, and the PDF has bookmarks.
# (ported from the tool of RingDotNet; the page list comes from docproject.ring)

aPdfBrowsers = [
	"C:\Program Files\Google\Chrome\Application\chrome.exe",
	"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
	"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
	"C:\Program Files\Microsoft\Edge\Application\msedge.exe",
	"/usr/bin/google-chrome",
	"/usr/bin/chromium",
	"/usr/bin/chromium-browser",
	"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
]
aPdfFolders = []         # the folders of :pdffolders (the names that begin the parts that come from them)

# Makes <output>/pdf/<name>-documentation.html and .pdf. The site is built first when its pages are missing.
# Returns the path of the PDF, or "" when there is no browser (the HTML page is still made).
func dpPdf cProjectFile,lHtmlOnly

	dpLoadProject(cProjectFile)
	cHere = parentFolder(substr(cProjectFile,"\","/"))
	cDocs = cHere + "/" + dpGet(:output,"docs")
	if not fexists(cDocs + "/" + aDocPages[1][1] + ".html")
		dpBuild(cProjectFile,false)
	ok
	cOut = cDocs + "/pdf"
	if not direxists(cOut)
		makeFolder(cOut)
	ok
	cName = dpGet(:name,"Documentation")
	aPages = []
	aKnown = []
	for aPage in aDocPages
		if pageIsHidden(aPage) and not dpGet(:pdfhidden,false)
			loop
		ok
		if fexists(cDocs + "/" + aPage[1] + ".html")
			aPages + aPage
			aKnown + aPage[1]
		ok
	next
	# :pdffolders = [ [folder, heading] ]: the pages of a folder of the output (made by :prebuild, for example) are the last parts of the PDF,
	# named <folder>-<page>
	aPdfFolders = []
	aExtra = []
	aFolderSpecs = dpGet(:pdffolders,[])
	for aSpec in aFolderSpecs
		aNames = []
		if direxists(cDocs + "/" + aSpec[1])
			aFiles = listNames(cDocs + "/" + aSpec[1])
			for cFile in aFiles
				if hasSuffix(cFile,".html")
					aNames + left(cFile,len(cFile) - 5)
				ok
			next
		ok
		aNames = sort(aNames)
		for cExtraName in aNames
			aKnown + (aSpec[1] + "-" + cExtraName)
		next
		aPdfFolders + aSpec[1]
		aExtra + [aSpec[1],aSpec[2],aNames]
	next
	aParts = []
	aToc = []
	cSection = ""
	lFirst = true
	for aPage in aPages
		if aPage[3] != cSection or lFirst
			if lFirst
				aToc + ""
			else
				aToc + "</ol>"
			ok
			aToc + ("<h2>" + escQ(aPage[3]) + "</h2><ol>")
			cSection = aPage[3]
			lFirst = false
		ok
		aToc + ('<li><a href="#p-' + aPage[1] + '">' + escQ(aPage[2]) + "</a></li>")
		cBody = rewriteBody(articleOf(cDocs,aPage[1]),aPage[1],aKnown)
		aParts + ('<section class="part" id="p-' + aPage[1] + '"><article>' + cBody + "</article></section>")
	next
	aToc + "</ol>"
	for aOne in aExtra
		if len(aOne[3]) > 0
			aToc + ("<h2>" + escQ(aOne[2]) + "</h2><ol>")
			for cExtraName in aOne[3]
				cPartName = aOne[1] + "-" + cExtraName
				aToc + ('<li><a href="#p-' + cPartName + '">' + escQ(cExtraName) + "</a></li>")
				aParts + ('<section class="part apipart" id="p-' + cPartName + '"><article>' + rewriteBody(articleOf(cDocs,cPartName),cPartName,aKnown) + "</article></section>")
			next
			aToc + "</ol>"
		ok
	next
	cHome = dpPackageFolder()
	cCss = readText(cHome + "/assets/pdf.css")
	cProjectCss = cHere + "/assets/pdf.css"
	if fexists(cProjectCss)
		cCss += nl + readText(cProjectCss)
	ok
	cTemplate = cHome + "/templates/pdfdoc.template"
	if fexists(cHere + "/pdfdoc.template")
		cTemplate = cHere + "/pdfdoc.template"
	ok
	cDoc = fillTemplate(readText(cTemplate),[["title",escQ(cName)],["css",cCss],["cover",pdfCover(cHere,cName)],["toc",joinList(aToc,"")],["parts",joinList(aParts,"")]])
	cSlug = substr(cName," ","-")
	cPage = cOut + "/" + cSlug + "-documentation.html"
	writeText(cPage,cDoc)
	if lHtmlOnly
		return cPage
	ok
	cPdf = cOut + "/" + cSlug + "-documentation.pdf"
	cBrowser = ""
	for cTry in aPdfBrowsers
		if fexists(cTry)
			cBrowser = cTry
			exit
		ok
	next
	if cBrowser = ""
		return ""
	ok
	if fexists(cPdf)
		remove(cPdf)
	ok
	cCommand = '"' + cBrowser + '" --headless=new --disable-gpu --no-pdf-header-footer --generate-pdf-document-outline --virtual-time-budget=60000 --print-to-pdf="' + cPdf + '" "file:///' + substr(cPage,"\","/") + '"'
	if isWindows()
		system('cmd /c "' + cCommand + ' > nul 2>&1"')
	else
		system(cCommand + " > /dev/null 2>&1")
	ok
	if fexists(cPdf)
		return cPdf
	ok
	return ""

# the folder of :pdffolders that a part belongs to (<folder>-<page>), or "" for a page of the project
func pdfFolderOf cName

	for aPage in aDocPages
		if aPage[1] = cName
			return ""
		ok
	next
	for cFolder in aPdfFolders
		if hasPrefix(cName,cFolder + "-")
			return cFolder
		ok
	next
	return ""

# the cover: the project's cover.svg (the text @NAME@ and @TAGLINE@ are replaced), or a plain one made from the name and the tagline
func pdfCover cHere,cName

	# :pdffiles is the folder (in the project folder) of cover.svg
	cFiles = cHere
	if dpGet(:pdffiles,"") != ""
		cFiles = cHere + "/" + dpGet(:pdffiles,"")
	ok
	if fexists(cFiles + "/cover.svg")
		cSvg = readText(cFiles + "/cover.svg")
		cSvg = substr(cSvg,"@NAME@",escQ(cName))
		cSvg = substr(cSvg,"@TAGLINE@",escQ(dpGet(:tagline,"")))
		# @IMAGE:file.png@ is the image (a file next to cover.svg) written into the SVG
		while true
			nAt = substr(cSvg,"@IMAGE:")
			if nAt = 0
				exit
			ok
			nEnd = findFrom(cSvg,"@",nAt + 7)
			if nEnd = 0
				exit
			ok
			cFile = part(cSvg,nAt + 7,nEnd - 1)
			cSvg = left(cSvg,nAt - 1) + "data:image/png;base64," + base64Encode(read(cFiles + "/" + cFile)) + tail(cSvg,nEnd + 1)
		end
		# the XML declaration is not allowed inside the HTML page
		nAt = substr(cSvg,"<?xml")
		if nAt > 0
			nGt = findFrom(cSvg,">",nAt)
			if nGt > 0 and cSvg[nGt - 1] = "?"
				cSvg = left(cSvg,nAt - 1) + tail(cSvg,nGt + 1)
			ok
		ok
		return cSvg
	ok
	return '<div class="plaincover"><h1>' + escQ(cName) + '</h1><p>' + escQ(dpGet(:tagline,"")) + '</p><small>' + escQ(dpGet(:description,"")) + '</small></div>'

# the part of a page between <article> and </article>
func articleOf cDocs,cName

	cPath = cDocs + "/" + cName + ".html"
	cFolder = pdfFolderOf(cName)
	if cFolder != "" and not fexists(cPath)
		cPath = cDocs + "/" + cFolder + "/" + tail(cName,len(cFolder) + 2) + ".html"
	ok
	cText = readText(cPath)
	nStart = substr(cText,"<article>") + 9
	nEnd = substr(cText,"</article>")
	return part(cText,nStart,nEnd - 1)

# ids get the page name in front, links to other pages become links inside the document
func rewriteBody cBody,cName,aKnown

	cBody = prefixIds(cBody,cName)
	cBody = substr(cBody,' loading="lazy"',"")
	if substr(cBody,'<div class="cards">') > 0
		cBody = cardTables(cBody)
	ok
	if substr(cBody,'<div class="stats">') > 0
		cBody = statTables(cBody)
	ok
	cBody = rewriteLinks(cBody,cName,aKnown)
	# a link to a page that is not in the PDF: only its text stays
	cBody = dropMarkedLinks(cBody)
	# a collapsed <details> prints nothing: the source code of the samples (gallery, {{source:}}) is open in the PDF
	cBody = openDetails(cBody)
	return cBody

# \sid="([^"]+)"  ->  ' id="p-<page>-\1"'
func prefixIds cBody,cName

	if substr(cBody,'id="') = 0
		return cBody
	ok
	aPieces = splitOn(cBody,'id="')
	aOut = []
	cPending = aPieces[1]
	nMax = len(aPieces)
	for nPiece = 2 to nMax
		cPiece = aPieces[nPiece]
		nQuote = substr(cPiece,'"')
		if cPending != "" and isSpaceCh(right(cPending,1)) and nQuote > 1
			aOut + left(cPending,len(cPending) - 1)
			aOut + (' id="p-' + cName + "-" + left(cPiece,nQuote - 1) + '"')
			cPending = tail(cPiece,nQuote + 1)
		else
			cPending += 'id="' + cPiece
		ok
	next
	aOut + cPending
	return joinList(aOut,"")

# a list of cards (icon, title, text) is one table in print: the title (a link) and the text in a row
func cardTables cBody

	aPieces = splitOn(cBody,'<div class="cards">')
	aOut = [aPieces[1]]
	nMax = len(aPieces)
	for nPiece = 2 to nMax
		cPiece = aPieces[nPiece]
		nSize = len(cPiece)
		nAt = 1
		while nAt <= nSize and isSpaceCh(cPiece[nAt])
			nAt++
		end
		nFirst = nAt
		nCards = 0
		while part(cPiece,nAt,nAt + 14) = '<a class="card"'
			nGt = findFrom(cPiece,">",nAt)
			if nGt = 0
				exit
			ok
			nClose = findFrom(cPiece,"</a>",nGt)
			if nClose = 0
				exit
			ok
			nAt = nClose + 4
			while nAt <= nSize and isSpaceCh(cPiece[nAt])
				nAt++
			end
			nCards++
		end
		if nCards > 0 and part(cPiece,nAt,nAt + 5) = "</div>"
			cCards = part(cPiece,nFirst,nAt - 1)
			cTable = cardsTable(cCards)
			if cTable = ""
				aOut + ('<div class="cards">' + cPiece)
			else
				aOut + cTable
				aOut + tail(cPiece,nAt + 6)
			ok
		else
			aOut + ('<div class="cards">' + cPiece)
		ok
	next
	return joinList(aOut,"")

# the table of a list of cards, or "" when a card has no title (the list stays as it is)
func cardsTable cCards

	aRows = []
	aPieces = splitOn(cCards,'<a class="card" href="')
	nMax = len(aPieces)
	for nPiece = 2 to nMax
		cPiece = aPieces[nPiece]
		nQuote = substr(cPiece,'"')
		if nQuote = 0
			loop
		ok
		cHref = left(cPiece,nQuote - 1)
		nGt = findFrom(cPiece,">",nQuote)
		if nGt = 0
			loop
		ok
		nClose = findFrom(cPiece,"</a>",nGt)
		if nClose = 0
			loop
		ok
		cInner = part(cPiece,nGt + 1,nClose - 1)
		nB = substr(cInner,"<b>")
		nBEnd = findFrom(cInner,"</b>",nB)
		if nB = 0 or nBEnd = 0
			return ""
		ok
		cTitle = part(cInner,nB + 3,nBEnd - 1)
		cDesc = ""
		nSpan = substr(cInner,"<span>")
		if nSpan > 0
			nSpanEnd = findFrom(cInner,"</span>",nSpan)
			if nSpanEnd > 0
				cDesc = part(cInner,nSpan + 6,nSpanEnd - 1)
			ok
		ok
		aRows + ('<tr><td class="cardname"><a href="' + cHref + '">' + cTitle + "</a></td><td>" + cDesc + "</td></tr>")
	next
	return '<div class="tablewrap"><table class="cardtable"><thead><tr><th>Topic</th><th>Description</th></tr></thead><tbody>' + joinList(aRows,"") + "</tbody></table></div>"

# the row of numbers (a number and its label in a box) is one table in print
func statTables cBody

	aPieces = splitOn(cBody,'<div class="stats">')
	aOut = [aPieces[1]]
	nMax = len(aPieces)
	for nPiece = 2 to nMax
		cPiece = aPieces[nPiece]
		nAt = 1
		nStats = 0
		aHead = []
		aRow = []
		while part(cPiece,nAt,nAt + 17) = '<div class="stat">'
			nClose = findFrom(cPiece,"</div>",nAt)
			if nClose = 0
				exit
			ok
			cInner = part(cPiece,nAt + 18,nClose - 1)
			if left(cInner,3) = "<b>"
				nBEnd = findFrom(cInner,"</b><span>",1)
				if nBEnd > 0 and right(cInner,7) = "</span>"
					aRow + ("<td><b>" + part(cInner,4,nBEnd - 1) + "</b></td>")
					aHead + ("<th>" + part(cInner,nBEnd + 10,len(cInner) - 7) + "</th>")
				ok
			ok
			nAt = nClose + 6
			nStats++
		end
		if nStats > 0 and part(cPiece,nAt,nAt + 5) = "</div>" and len(aHead) > 0
			aOut + ('<div class="tablewrap"><table class="stattable"><thead><tr>' + joinList(aHead,"") + "</tr></thead><tbody><tr>" + joinList(aRow,"") + "</tr></tbody></table></div>")
			aOut + tail(cPiece,nAt + 6)
		else
			aOut + ('<div class="stats">' + cPiece)
		ok
	next
	return joinList(aOut,"")

# href="..." of a link: a link to another page of the PDF goes to the place inside the document
func rewriteLinks cBody,cName,aKnown

	if substr(cBody,'href="') = 0
		return cBody
	ok
	aPieces = splitOn(cBody,'href="')
	aOut = [aPieces[1]]
	nMax = len(aPieces)
	for nPiece = 2 to nMax
		cPiece = aPieces[nPiece]
		nQuote = substr(cPiece,'"')
		if nQuote = 0
			aOut + ('href="' + cPiece)
			loop
		ok
		aOut + linkText(left(cPiece,nQuote - 1),cName,aKnown)
		aOut + tail(cPiece,nQuote + 1)
	next
	return joinList(aOut,"")

# the href of a link in the PDF: a page of the project becomes #p-<page>, an outside address stays, anything else is marked to lose its link
func linkText cHref,cName,aKnown

	if hasPrefix(cHref,"http://") or hasPrefix(cHref,"https://") or hasPrefix(cHref,"mailto:")
		return 'href="' + cHref + '"'
	ok
	if hasPrefix(cHref,"#")
		return 'href="#p-' + cName + "-" + tail(cHref,2) + '"'
	ok
	cPage = cHref
	cFragment = ""
	nHash = substr(cHref,"#")
	if nHash > 0
		cPage = left(cHref,nHash - 1)
		cFragment = tail(cHref,nHash + 1)
	ok
	cInFolder = pdfFolderOf(cName)
	lFolderLink = false
	for cFolder in aPdfFolders
		if hasPrefix(cPage,cFolder + "/")
			cPage = cFolder + "-" + tail(cPage,len(cFolder) + 2)
			lFolderLink = true
			exit
		ok
	next
	if lFolderLink
		# done
	but cInFolder != "" and not hasPrefix(cPage,"../") and hasSuffix(cPage,".html")
		cPage = cInFolder + "-" + cPage
	but hasPrefix(cPage,"../")
		cPage = tail(cPage,4)
	ok
	if hasSuffix(cPage,".html") and find(aKnown,left(cPage,len(cPage) - 5)) > 0
		cTarget = left(cPage,len(cPage) - 5)
		if cFragment != ""
			return 'href="#p-' + cTarget + "-" + cFragment + '"'
		ok
		return 'href="#p-' + cTarget + '"'
	ok
	return 'data-nolink="1"'

# <a data-nolink="1"...>text</a>  ->  text
func dropMarkedLinks cBody

	if substr(cBody,'<a data-nolink="1"') = 0
		return cBody
	ok
	aPieces = splitOn(cBody,'<a data-nolink="1"')
	aOut = [aPieces[1]]
	nMax = len(aPieces)
	for nPiece = 2 to nMax
		cPiece = aPieces[nPiece]
		nGt = substr(cPiece,">")
		nClose = 0
		if nGt > 0
			nClose = findFrom(cPiece,"</a>",nGt)
		ok
		if nGt > 0 and nClose > 0
			aOut + part(cPiece,nGt + 1,nClose - 1)
			aOut + tail(cPiece,nClose + 4)
		else
			aOut + ('<a data-nolink="1"' + cPiece)
		ok
	next
	return joinList(aOut,"")

# <details ...>  ->  <details open ...>  (when the tag has no open)
func openDetails cBody

	if substr(cBody,"<details") = 0
		return cBody
	ok
	aPieces = splitOn(cBody,"<details")
	aOut = [aPieces[1]]
	nMax = len(aPieces)
	for nPiece = 2 to nMax
		cPiece = aPieces[nPiece]
		nGt = substr(cPiece,">")
		cTag = cPiece
		if nGt > 0
			cTag = left(cPiece,nGt - 1)
		ok
		if hasOpenWord(cTag)
			aOut + ("<details" + cPiece)
		else
			aOut + ("<details open" + cPiece)
		ok
	next
	return joinList(aOut,"")

# is there the word open in the text (\bopen\b)?
func hasOpenWord cTag

	nPos = 1
	nSize = len(cTag)
	while true
		nAt = findFrom(cTag,"open",nPos)
		if nAt = 0
			return false
		ok
		lBefore = nAt = 1 or not isWordCh(cTag[nAt - 1])
		lAfter = nAt + 3 >= nSize or not isWordCh(cTag[nAt + 4])
		if lBefore and lAfter
			return true
		ok
		nPos = nAt + 1
	end
