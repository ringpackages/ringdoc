# Removes ringdoc from the Ring folder: tools/ringdoc, samples/UsingRingDoc, and the program (or the launcher) in bin
# ring uninstall.ring <ring folder> removes it from another Ring folder.

load "stdlibcore.ring"

func main

	cRing = exefolder() + "../"
	aArgs = AppArguments()
	if len(aArgs) >= 1
		cRing = aArgs[1] + "/"
	ok
	cRing = substr(cRing,"\","/")
	? "Removing ringdoc from " + cRing
	aFolders = ["tools/ringdoc","samples/UsingRingDoc"]
	for cFolder in aFolders
		if direxists(cRing + cFolder)
			if isWindows()
				systemSilent('rmdir /S /Q "' + substr(cRing + cFolder,"/","\") + '"')
			else
				systemSilent("rm -rf '" + cRing + cFolder + "'")
			ok
		ok
	next
	remove(cRing + "bin/ringdoc.exe")
	remove(cRing + "bin/ringdoc.bat")
	remove(cRing + "bin/ringdoc")
	? "Done"
