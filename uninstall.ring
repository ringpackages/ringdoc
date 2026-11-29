# Removes what setup.ring installed: ring/tools/ringdoc and ringdoc.exe (or the launcher) in ring/bin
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
	cTools = cRing + "tools/ringdoc"
	if direxists(cTools)
		if isWindows()
			systemSilent('rmdir /S /Q "' + substr(cTools,"/","\") + '"')
		else
			systemSilent("rm -rf '" + cTools + "'")
		ok
	ok
	remove(cRing + "bin/ringdoc.exe")
	remove(cRing + "bin/ringdoc.bat")
	remove(cRing + "bin/ringdoc")
	? "Done"
