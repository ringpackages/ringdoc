# The check of a built site: links to pages and to anchors, images and files, directives that nobody knows, pages without a source.
#
#     ringdoc check [docproject.ring]
#
# The site is built first (the outputs of the programs come from the cache of the project; ringdoc build --refresh runs them again). The links to other sites (http, https, mailto) are counted but not followed.

# the problems of the built site of a project, as a list of lines (an empty list when all is well); the second item of the result is the number of links checked
func dpCheck cProjectFile

	dpLoadProject(cProjectFile)
	cHere = parentFolder(substr(cProjectFile,"\","/"))
	cDocs = cHere + "/" + dpGet(:output,"docs")
	cSrc = cHere + "/" + dpGet(:source,"src")
	# the pages are made again (fast: the outputs of the programs come from the cache): the errors in the outputs are found while they are made
	dpBuild(cProjectFile,false)
	aProblems = []
	for cWarning in aDpWarnings
		aProblems + cWarning
	next
	nLinks = 0
	aIds = []
	aNames = []
	for aPage in aDocPages
		cName = aPage[1]
		aNames + cName
		cPath = cDocs + "/" + cName + ".html"
		if not fexists(cPath)
			aProblems + ("the page " + cName + " has no source (src/" + cName + ".md or .html)")
			aIds + []
			loop
		ok
		aIds + checkIds(readText(cPath))
	next
	nPages = len(aDocPages)
	for nPage = 1 to nPages
		cName = aDocPages[nPage][1]
		cPath = cDocs + "/" + cName + ".html"
		if not fexists(cPath)
			loop
		ok
		cText = readText(cPath)
		if substr(cText,"<!-- unknown directive") > 0
			aProblems + (cName + ": a directive is not known (see <!-- unknown directive ... -->)")
		ok
		if substr(cText,"<!-- unknown gallery") > 0
			aProblems + (cName + ": a gallery is not in :galleries of the project")
		ok
		aTargets = checkTargets(cText)
		for aTarget in aTargets
			cKind = aTarget[1]
			cValue = aTarget[2]
			nLinks++
			cProblem = checkTarget(cKind,cValue,cName,cDocs,aNames,aIds)
			if cProblem != ""
				aProblems + (cName + ": " + cProblem)
			ok
		next
	next
	return [aProblems,nLinks]

# the ids of a page
func checkIds cText

	aIds = []
	aPieces = splitOn(cText,' id="')
	nPieces = len(aPieces)
	for nPiece = 2 to nPieces
		cPiece = aPieces[nPiece]
		nQuote = substr(cPiece,'"')
		if nQuote > 1
			aIds + left(cPiece,nQuote - 1)
		ok
	next
	return aIds

# the links and the files of a page: [ ["href", value], ["src", value] ]
func checkTargets cText

	aTargets = []
	aKinds = ["href","src"]
	for cKind in aKinds
		aPieces = splitOn(cText," " + cKind + '="')
		nPieces = len(aPieces)
		for nPiece = 2 to nPieces
			cPiece = aPieces[nPiece]
			nQuote = substr(cPiece,'"')
			# only inside a tag (the text of a page can show href="..." as text)
			if nQuote > 0 and checkInsideTag(aPieces[nPiece - 1])
				aTargets + [cKind,left(cPiece,nQuote - 1)]
			ok
		next
	next
	return aTargets

# is the end of the text inside a tag (the last < comes after the last >)?
func checkInsideTag cText

	for nChar = len(cText) to 1 step -1
		c = cText[nChar]
		if c = "<"
			return true
		but c = ">"
			return false
		ok
	next
	return false

# "" when the link or the file is fine, else the problem
func checkTarget cKind,cValue,cName,cDocs,aNames,aIds

	if cValue = "" or hasPrefix(cValue,"http://") or hasPrefix(cValue,"https://") or hasPrefix(cValue,"mailto:") or hasPrefix(cValue,"data:") or hasPrefix(cValue,"javascript:")
		return ""
	ok
	cPage = cValue
	cFragment = ""
	nHash = substr(cValue,"#")
	if nHash > 0
		cPage = left(cValue,nHash - 1)
		cFragment = tail(cValue,nHash + 1)
	ok
	nQuery = substr(cPage,"?")
	if nQuery > 0
		cPage = left(cPage,nQuery - 1)
	ok
	if cPage = ""
		cTarget = cName
	elseif hasSuffix(cPage,".html")
		cTarget = left(cPage,len(cPage) - 5)
	else
		# a file of the site: an image, a style, a script
		if not fexists(cDocs + "/" + cPage)
			return "the file " + cPage + " does not exist"
		ok
		return ""
	ok
	nAt = find(aNames,cTarget)
	if nAt = 0
		if fexists(cDocs + "/" + cTarget + ".html")
			return ""
		ok
		return "the link " + cValue + " goes to a page that is not in the project"
	ok
	if cFragment != "" and find(aIds[nAt],cFragment) = 0
		return "the link " + cValue + " goes to a heading (#" + cFragment + ") that the page does not have"
	ok
	return ""
