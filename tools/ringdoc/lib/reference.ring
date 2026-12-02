# The reference of the source of a Ring package: the functions, classes, attributes and methods with the comments above them.
#
#     {{reference:file.ring other.ring}}      the full reference of the files (a table of functions, a section for each class)
#     {{package:package.ring}}                the facts of a RingPM package: name, version, developer, license, Ring version, dependencies, install command
#     {{package:package.ring files}}          the same and the list of the files of the package
#     {{index:file.ring other.ring}}          an alphabetical list of the names, linked to the entries of {{reference:}} on the same page
#
# A comment is the lines that start with # or //, or a block comment /* ... */, just above a function, a class or an attribute (a blank line ends it).
# After the first class line every func is a method of the class (the order of Ring: statements, functions, classes).
# The members after the word private are left out, and so are the names listed in :hide of the project.

# The items of the source of a file: [kind, name, class, text, comment, from]
#   kind "func":   text is the parameters
#   kind "class":  text is the name of the parent class ("" when there is none)
#   kind "method": class is the class, text is the parameters
#   kind "attr":   class is the class, text is the value
func refParse cText

	aItems = []
	aComment = []
	cClass = ""
	lPrivate = false
	lMethods = false
	lBlock = false
	aLines = splitLines(cText)
	for cLine in aLines
		cS = pyStrip(cLine)
		# a block comment /* ... */ just above a function is a comment too (the lines between are its text)
		if lBlock or left(cS,2) = "/*"
			if not lBlock
				aComment = []
				cS = pyStrip(tail(cS,3))
			ok
			lBlock = true
			lEnd = false
			nEnd = substr(cS,"*/")
			if nEnd > 0
				cS = pyStrip(left(cS,nEnd - 1))
				lEnd = true
			ok
			if cS != ""
				aComment + cS
			ok
			if lEnd
				lBlock = false
			ok
			loop
		ok
		if cS = ""
			aComment = []
			loop
		ok
		if (left(cS,1) = "#" and left(cS,5) != "# ---") or left(cS,2) = "//"
			if left(cS,2) = "//"
				aComment + pyStrip(tail(cS,3))
			else
				aComment + pyStrip(lstripChar(cS,"#"))
			ok
			loop
		ok
		cName = wordAfterKeyword(cLine,"class",0)
		if cName != ""
			aFrom = words(tail(cLine,substr(lower(cLine),cName) + len(cName)))
			cParent = ""
			if len(aFrom) >= 2 and (lower(aFrom[1]) = "from" or lower(aFrom[1]) = "extends")
				cParent = aFrom[2]
			ok
			aItems + ["class",cName,"",cParent,joinList(aComment," "),""]
			cClass = cName
			lPrivate = false
			lMethods = false
			aComment = []
			loop
		ok
		aFunc = refFuncLine(cLine)
		if len(aFunc) > 0
			cName = aFunc[1]
			cArgs = dropPrefixes(substr(aFunc[2],"  "," "))
			if find(aInternalFunctions,cName) = 0 and not lPrivate
				if cClass = ""
					aItems + ["func",cName,"",cArgs,joinList(aComment," "),""]
				else
					aItems + ["method",cName,cClass,cArgs,joinList(aComment," "),""]
				ok
			ok
			if cClass != ""
				lMethods = true
			ok
			aComment = []
			loop
		ok
		if cClass != "" and lower(cS) = "private"
			lPrivate = true
			aComment = []
			loop
		ok
		if cClass != "" and not lMethods and not lPrivate and (left(cLine,1) = char(9) or left(cLine,4) = "    ")
			nEq = substr(cS,"=")
			if nEq > 1
				cAttr = pyStrip(left(cS,nEq - 1))
				if refIsName(cAttr) and part(cS,nEq + 1,nEq + 1) != "="
					aItems + ["attr",cAttr,cClass,pyStrip(tail(cS,nEq + 1)),joinList(aComment," "),""]
				ok
			elseif refIsName(cS)
				aItems + ["attr",cS,cClass,"",joinList(aComment," "),""]
			ok
		ok
		aComment = []
	next
	return aItems

# is the text a name (letters, digits, _) that starts with a letter or _?
func refIsName cText

	nSize = len(cText)
	if nSize = 0 or isDigitCh(cText[1])
		return false
	ok
	for nChar = 1 to nSize
		if not isWordCh(cText[nChar])
			return false
		ok
	next
	return true

# [name, parameters] of a line func name params (any indentation), or []
func refFuncLine cLine

	nTabs = 0
	nSize = len(cLine)
	while nTabs < nSize and (cLine[nTabs + 1] = char(9) or cLine[nTabs + 1] = " ")
		nTabs++
	end
	cName = wordAfterKeyword(cLine,"func",nTabs)
	if cName = ""
		return []
	ok
	nStart = nTabs + 5
	while nStart <= nSize and isSpaceCh(cLine[nStart])
		nStart++
	end
	nAfter = nStart + len(cName)
	while nAfter <= nSize and isSpaceCh(cLine[nAfter])
		nAfter++
	end
	return [cName,tail(cLine,nAfter)]

# the text of the parameters as a call: "a, b" becomes "(a, b)"
func refSignature cName,cArgs

	return cName + "(" + pyStrip(cArgs) + ")"

# the items of the files of the directive (the paths are separated by spaces)
func refItems cPaths

	aAll = []
	aFiles = words(cPaths)
	for cFile in aFiles
		aItems = refParse(readText(rootFolder() + "/" + cFile))
		aAll + [cFile,aItems]
	next
	return aAll

# the id of an entry on the page: class-<name>, fn-<name> or m-<class>-<name>
func refId cKind,cName,cClass

	if cKind = "class"
		return "class-" + cName
	ok
	if cKind = "func"
		return "fn-" + cName
	ok
	return "m-" + cClass + "-" + cName

# a comment as HTML (inline Markdown), or "" when there is none
func refComment cText

	if cText = ""
		return ""
	ok
	return inlineMd(cText)

# {{reference:files}}
func referenceHtml cPaths

	aFiles = refItems(cPaths)
	cOut = ""
	for aFile in aFiles
		aItems = aFile[2]
		if len(aFiles) > 1
			cOut += "<h3>" + esc(aFile[1]) + "</h3>"
		ok
		cRows = ""
		for aItem in aItems
			if aItem[1] = "func"
				cRows += '<tr id="' + refId("func",aItem[2],"") + '"><td><code>' + esc(refSignature(aItem[2],aItem[4])) + "</code></td><td>" + refComment(aItem[5]) + "</td></tr>"
			ok
		next
		if cRows != ""
			cOut += '<div class="tablewrap"><table><thead><tr><th>Function</th><th>Description</th></tr></thead><tbody>' + cRows + "</tbody></table></div>"
		ok
		for aItem in aItems
			if aItem[1] = "class"
				cOut += refClassHtml(aItem,aItems)
			ok
		next
	next
	return cOut

# the section of a class: the parent, the comment, the table of attributes and the table of methods
func refClassHtml aClass,aItems

	cName = aClass[2]
	cOut = '<h3 id="' + refId("class",cName,"") + '"><code>' + esc(cName) + "</code></h3>"
	if aClass[4] != ""
		cOut += "<p>Derived from <code>" + esc(aClass[4]) + "</code>.</p>"
	ok
	if aClass[5] != ""
		cOut += "<p>" + refComment(aClass[5]) + "</p>"
	ok
	cAttrs = ""
	cMethods = ""
	for aItem in aItems
		if aItem[3] != cName
			loop
		ok
		if aItem[1] = "attr"
			cValue = ""
			if aItem[4] != ""
				cValue = "<code>" + esc(aItem[4]) + "</code>"
			ok
			cAttrs += "<tr><td><code>" + esc(aItem[2]) + "</code></td><td>" + cValue + "</td><td>" + refComment(aItem[5]) + "</td></tr>"
		but aItem[1] = "method"
			cMethods += '<tr id="' + refId("method",aItem[2],cName) + '"><td><code>' + esc(refSignature(aItem[2],aItem[4])) + "</code></td><td>" + refComment(aItem[5]) + "</td></tr>"
		ok
	next
	if cAttrs != ""
		cOut += '<div class="tablewrap"><table><thead><tr><th>Attribute</th><th>Value</th><th>Description</th></tr></thead><tbody>' + cAttrs + "</tbody></table></div>"
	ok
	if cMethods != ""
		cOut += '<div class="tablewrap"><table><thead><tr><th>Method</th><th>Description</th></tr></thead><tbody>' + cMethods + "</tbody></table></div>"
	ok
	return cOut

# {{index:files}}
func indexHtml cPaths

	aFiles = refItems(cPaths)
	aKeys = []
	for aFile in aFiles
		for aItem in aFile[2]
			if aItem[1] = "func" or aItem[1] = "class"
				aKeys + (lower(aItem[2]) + "|" + aItem[1] + "|" + aItem[2])
			ok
		next
	next
	aKeys = sort(aKeys)
	aLinks = []
	for cKey in aKeys
		aPieces = splitOn(cKey,"|")
		cKind = aPieces[2]
		cName = aPieces[3]
		aLinks + ('<a href="#' + refId(cKind,cName,"") + '"><code>' + esc(cName) + "</code></a>")
	next
	return '<p class="refindex">' + joinList(aLinks," &middot; ") + "</p>"

# {{package:path}} or {{package:path files}}: a table made from the package.ring of a RingPM package (aPackageInfo)
func packageHtml cArgs

	aWords = words(cArgs)
	if len(aWords) = 0
		return "<!-- package: the path of package.ring is missing -->"
	ok
	cPath = rootFolder() + "/" + aWords[1]
	if not fexists(cPath)
		return "<!-- package: " + esc(aWords[1]) + " was not found -->"
	ok
	aPackageInfo = []
	eval('load "' + cPath + '"')
	cOut = '<div class="tablewrap"><table><thead><tr><th>Package</th><th></th></tr></thead><tbody>'
	aRows = [["Name",:name],["Description",:description],["Version",:version],["Developer",:developer],["License",:license],["Ring version",:ringversion]]
	for aRow in aRows
		cValue = gKey(aPackageInfo,aRow[2],"")
		if cValue != ""
			cOut += "<tr><td>" + aRow[1] + "</td><td>" + inlineMd(cValue) + "</td></tr>"
		ok
	next
	aLibs = gKey(aPackageInfo,:libs,[])
	cLibs = ""
	for aLib in aLibs
		if gKey(aLib,:name,"") != ""
			cLibs += "<code>" + esc(gKey(aLib,:name,"")) + "</code> "
		ok
	next
	if cLibs != ""
		cOut += "<tr><td>Needs</td><td>" + cLibs + "</td></tr>"
	ok
	cOut += "<tr><td>Install</td><td><code>ringpm install " + esc(gKey(aPackageInfo,:name,"")) + " from ringpackages</code></td></tr>"
	cOut += "</tbody></table></div>"
	if len(aWords) >= 2 and aWords[2] = "files"
		aFiles = gKey(aPackageInfo,:files,[])
		cList = ""
		for cFile in aFiles
			cList += "<li><code>" + esc(cFile) + "</code></li>"
		next
		aRingFiles = gKey(aPackageInfo,:ringfolderfiles,[])
		cRingList = ""
		for cFile in aRingFiles
			cRingList += "<li><code>" + esc(cFile) + "</code></li>"
		next
		cOut += "<h3>Files of the package</h3><ul>" + cList + "</ul>"
		if cRingList != ""
			cOut += "<h3>Copied into the Ring folder</h3><ul>" + cRingList + "</ul>"
		ok
	ok
	return cOut
