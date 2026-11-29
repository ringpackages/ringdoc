# ringdoc: a tool that makes the HTML (and the PDF) documentation of a Ring package from Markdown pages. Plain Ring: no other package is needed.
#
#     load "ringdoclib.ring"
#     dpBuild("path/to/docproject.ring",False)
#
# or from the command line (see ringdoc.ring):
#
#     ring ringdoc.ring build path/to/docproject.ring

# The folder of the files of ringdoc (lib/, templates/, assets/):
#   - a program made with Ring2EXE (ringdoc.exe in ring/bin): ring/tools/ringdoc, reached from the folder of the executable;
#   - otherwise the folder of this file, as an absolute path (filename() is the path as it was typed, so it can be relative to the current folder).
cRingDocHome = ringdocHomeFolder()
cRingDocFolder = cRingDocHome + "/"

eval('load "' + cRingDocFolder + 'lib/util.ring"')
eval('load "' + cRingDocFolder + 'lib/markdown.ring"')
eval('load "' + cRingDocFolder + 'lib/site.ring"')
eval('load "' + cRingDocFolder + 'lib/reference.ring"')
eval('load "' + cRingDocFolder + 'lib/gallery.ring"')
eval('load "' + cRingDocFolder + 'lib/pdf.ring"')
eval('load "' + cRingDocFolder + 'lib/check.ring"')

# is the running program the Ring interpreter (ring or ring.exe)?
func ringdocUnderRing

	cName = lower(substr(exefilename(),"\","/"))
	nSlash = 0
	nSize = len(cName)
	for nChar = 1 to nSize
		if cName[nChar] = "/"
			nSlash = nChar
		ok
	next
	cName = right(cName,nSize - nSlash)
	return cName = "ring" or cName = "ring.exe"

# the folder (forward slashes, no trailing slash) of the files of ringdoc
func ringdocHomeFolder

	if not ringdocUnderRing()
		return ringdocClean(exefolder() + "../tools/ringdoc")
	ok
	cFile = substr(filename(),"\","/")
	if not (substr(cFile,":") > 0 or left(cFile,1) = "/")
		cFile = substr(currentdir(),"\","/") + "/" + cFile
	ok
	return ringdocClean(left(cFile,len(cFile) - len("/ringdoclib.ring")))

# forward slashes, no trailing slash, and /./ removed
func ringdocClean cPath

	cPath = substr(cPath,"\","/")
	cPath = substr(cPath,"/./","/")
	cPath = substr(cPath,"//","/")
	while right(cPath,1) = "/"
		cPath = left(cPath,len(cPath) - 1)
	end
	return cPath
