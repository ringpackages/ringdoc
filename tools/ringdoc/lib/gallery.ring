# Galleries: cards with the screenshot, the description, the command and the source of each sample program of a folder.
#
#     {{gallery:name}}        the gallery called name in :galleries of the project
#
# A gallery is a list in :galleries of docproject.ring:
#
#     :galleries = [
#         [ :name = "forms", :folder = "samples/Forms", :prefix = "forms-", :run = "ring samples/Forms/{file}" ]
#     ]
#
#     :name     the name used by {{gallery:name}}
#     :folder   the folder of the programs, relative to :root of the project
#     :layout   "files" (default: the .ring files of the folder) or "folders" (folder/Name/Name.ring)
#     :skip     names of files (or folders) that are not samples
#     :needs    a program is a sample only when its text has one of these words (for example [ "dnUseDesktop" ])
#     :prefix   the screenshot of a sample is <output>/<shots>/<prefix><name>.png (:shots is "img/shots" by default)
#     :run      the command shown on the card; {file}, {name} and {folder} are replaced
#     :args     [ [ "name", "--draw" ] ]: arguments of a program when it is photographed
#     :delays   [ [ "name", 3500 ] ]: milliseconds to wait for the window (:delay, 3000 by default, for the others)
#
# The screenshots are made by `ring ringdoc.ring shoot` (Windows).

# the value of a key in a list of pairs
func gKey aList,cKey,xDefault

	for aItem in aList
		if aItem[1] = cKey
			return aItem[2]
		ok
	next
	return xDefault

# the gallery of the project with this name, or []
func galleryConfig cName

	aGalleries = dpGet(:galleries,[])
	for aGallery in aGalleries
		if gKey(aGallery,:name,"") = cName
			return aGallery
		ok
	next
	return []

# the pairs [name, value] of :args or :delays for a sample
func gPairValue aPairs,cName,xDefault

	for aPair in aPairs
		if aPair[1] = cName
			return aPair[2]
		ok
	next
	return xDefault

# the samples of a gallery: [title, comment, screenshot file, source, command, work folder, program, arguments, delay]
func galleryItems aGallery

	aItems = []
	cFolder = rootFolder() + "/" + gKey(aGallery,:folder,"")
	cLayout = gKey(aGallery,:layout,"files")
	aSkip = gKey(aGallery,:skip,[])
	aNeeds = gKey(aGallery,:needs,[])
	cPrefix = gKey(aGallery,:prefix,gKey(aGallery,:name,"") + "-")
	cRun = gKey(aGallery,:run,"ring {file}")
	aArgs = gKey(aGallery,:args,[])
	aDelays = gKey(aGallery,:delays,[])
	nDelay = gKey(aGallery,:delay,3000)
	aNames = listNames(cFolder)
	for cEntry in aNames
		if find(aSkip,cEntry) > 0
			loop
		ok
		if cLayout = "folders"
			cWork = cFolder + "/" + cEntry
			cScript = cEntry + ".ring"
			cBase = cEntry
			if not fexists(cWork + "/" + cScript)
				loop
			ok
		else
			if not hasSuffix(cEntry,".ring")
				loop
			ok
			cWork = cFolder
			cScript = cEntry
			cBase = left(cEntry,len(cEntry) - 5)
		ok
		cSrc = readText(cWork + "/" + cScript)
		if len(aNeeds) > 0
			lFound = false
			for cWord in aNeeds
				if substr(cSrc,cWord) > 0
					lFound = true
					exit
				ok
			next
			if not lFound
				loop
			ok
		ok
		cCommand = substr(cRun,"{file}",cScript)
		cCommand = substr(cCommand,"{name}",cBase)
		cCommand = substr(cCommand,"{folder}",cEntry)
		aItems + [prettyName(cBase),firstComment(cSrc),cPrefix + cBase + ".png",cSrc,cCommand,cWork,cScript,gPairValue(aArgs,cBase,""),gPairValue(aDelays,cBase,nDelay)]
	next
	return aItems

# the folder of the screenshots of the project: <output>/<shots>
func shotsFolder

	return docsFolder() + "/" + dpGet(:shots,"img/shots")

func shotTag cName,cAlt

	if fexists(shotsFolder() + "/" + cName)
		return '<img src="' + dpGet(:shots,"img/shots") + "/" + cName + '" alt="' + esc(cAlt) + '" loading="lazy">'
	ok
	return '<div class="pill">no screenshot</div>'

# {{gallery:name}}
func galleryHtml cName

	aGallery = galleryConfig(cName)
	if len(aGallery) = 0
		return "<!-- unknown gallery " + esc(cName) + " -->"
	ok
	aItems = galleryItems(aGallery)
	aCards = []
	for aItem in aItems
		cDesc = "&nbsp;"
		if aItem[2] != ""
			cDesc = esc(aItem[2])
		ok
		aCards + ('<div class="item" id="' + slug(aItem[1]) + '"><div class="pic">' + shotTag(aItem[3],aItem[1]) + '</div><div class="info"><h3>' + esc(aItem[1]) + "</h3><p>" + cDesc + '</p><div class="run"><code>' + esc(aItem[5]) + "</code></div>" + "<details><summary>Source code</summary>" + codeBlock(aItem[4],"ring","Ring") + "</details></div></div>")
	next
	return '<div class="gallery">' + joinList(aCards,"") + "</div>"

# the number of samples of a gallery
func galleryCount cName

	aGallery = galleryConfig(cName)
	if len(aGallery) = 0
		return 0
	ok
	return len(galleryItems(aGallery))

# ---------------------------------------------------------------- descriptions of the samples

func firstComment cSrc

	aLines = []
	aLoop2 = splitLines(cSrc)
	for cLine in aLoop2
		if left(cLine,1) = "#"
			aLines + pyStrip(lstripChar(cLine,"#"))
		but pyStrip(cLine) = "" and len(aLines) = 0
			loop
		else
			exit
		ok
	next
	aKept = []
	for cLine in aLines
		if cLine != ""
			aKept + cLine
		ok
	next
	return joinList(aKept," ")

func prettyName cName

	# ^\d+_ removed
	nDigits = 0
	nSize = len(cName)
	while nDigits < nSize and isDigitCh(cName[nDigits + 1])
		nDigits++
	end
	if nDigits > 0 and nDigits < nSize and cName[nDigits + 1] = "_"
		cName = tail(cName,nDigits + 2)
	ok
	cName = substr(cName,"_"," ")
	cSpaced = ""
	nSize = len(cName)
	for nChar = 1 to nSize
		c = cName[nChar]
		if nChar > 1 and isUpperCh(c) and isLowerCh(cName[nChar - 1])
			cSpaced += " "
		ok
		cSpaced += c
	next
	if cSpaced = ""
		return ""
	ok
	return upper(left(cSpaced,1)) + tail(cSpaced,2)

func isLowerCh c

	n = ascii(c)
	return n >= 97 and n <= 122
