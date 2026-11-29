# Installs ringdoc into the Ring folder:
#
#   ring/tools/ringdoc/      ringdoc.ring, ringdoclib.ring, lib/, templates/, assets/ (the files that ringdoc finds from its own place)
#   ring/bin/ringdoc.exe     (ringdoc on Linux and macOS): the program made with Ring2EXE from ringdoc.ring; if Ring2EXE has no C compiler, a launcher
#
# ringpm runs it in the folder of the package. ring setup.ring <ring folder> installs into another Ring folder (to test it).
# When ringdoc.exe is made with Ring2EXE and put in ring/bin, it finds the same files in ring/tools/ringdoc and the launcher is not needed.

load "stdlibcore.ring"

func main

	cPackage = currentdir()
	cRing = exefolder() + "../"
	aArgs = AppArguments()
	if len(aArgs) >= 1
		cRing = aArgs[1] + "/"
	ok
	cRing = substr(cRing,"\","/")
	cTools = cRing + "tools/ringdoc"
	? "Installing ringdoc: " + cTools
	if not direxists(cRing + "tools")
		rdMakeDir(cRing + "tools")
	ok
	if not direxists(cTools)
		rdMakeDir(cTools)
	ok
	aFolders = ["lib","templates","assets"]
	for cFolder in aFolders
		rdCopyFolder(cPackage + "/" + cFolder,cTools + "/" + cFolder)
	next
	aFiles = ["ringdoc.ring","ringdoclib.ring","README.md"]
	for cFile in aFiles
		rdCopyFile(cPackage + "/" + cFile,cTools + "/" + cFile)
	next
	if not direxists(cRing + "bin")
		rdMakeDir(cRing + "bin")
	ok
	# ringdoc.exe: the program made with Ring2EXE, in ring/bin (it finds the files above from its own place)
	if buildExe(cTools,cRing)
		? "ringdoc.exe is in " + cRing + "bin"
	else
		? "Ring2EXE could not make ringdoc.exe (a C compiler is needed): a launcher is installed instead"
		if isWindows()
			write(cRing + "bin/ringdoc.bat","@echo off" + nl + '"%~dp0ring.exe" "%~dp0..	ools
ingdoc
ingdoc.ring" %*' + nl)
		else
			write(cRing + "bin/ringdoc","#!/bin/sh" + nl + 'exec "$(dirname "$0")/ring" "$(dirname "$0")/../tools/ringdoc/ringdoc.ring" "$@"' + nl)
			systemSilent("chmod +x " + cRing + "bin/ringdoc")
		ok
	ok
	? "Done: run  ringdoc help"

# Makes ring/bin/ringdoc.exe (ringdoc on Linux and macOS) from ringdoc.ring: on Windows locatevc.bat sets the C++ environment, then ring2exe ringdoc.ring -static
# (Ring2EXE is next to the Ring interpreter that runs this setup).
# Without a C compiler Ring2EXE makes a program that needs ring.ringo in the current folder: that one is not kept. Returns true when the program is made.
func buildExe cTools,cRing

	cName = "ringdoc"
	if isWindows()
		cName = "ringdoc.exe"
	ok
	cRing2Exe = exefolder() + "ring2exe"
	cDir = currentdir()
	chdir(cTools)
	remove(cName)
	remove("ring.ringo")
	if isWindows()
		# the Visual C++ environment is set first (locatevc.bat), then Ring2EXE builds the static program
		# (NoDefaultCurrentDirectoryInExePath is cleared: Ring2EXE starts its own batch file by name from the current folder)
		cBat = "ringdoc_buildexe.bat"
		write(cBat,"@echo off" + nl + "set NoDefaultCurrentDirectoryInExePath=" + nl + 'call "' + substr(exefolder(),"/","\") + '..\language\build\locatevc.bat"' + nl + '"' + substr(cRing2Exe,"/","\") + '.exe" ringdoc.ring -static' + nl)
		systemSilent(".\" + cBat)
		remove(cBat)
	else
		systemSilent('"' + cRing2Exe + '" ringdoc.ring -static')
	ok
	lOk = fexists(cName) and not fexists("ring.ringo")
	remove("ring.ringo")
	if lOk
		remove(cRing + "bin/" + cName)
		if isWindows()
			systemSilent('move /Y "' + cName + '" "' + substr(cRing,"/","\") + "bin" + "\" + cName + '" > nul')
		else
			systemSilent("mv '" + cName + "' '" + cRing + "bin/" + cName + "'")
		ok
	else
		remove(cName)
	ok
	chdir(cDir)
	return lOk

func rdMakeDir cPath

	if isWindows()
		systemSilent("mkdir " + substr(cPath,"/","\"))
	else
		systemSilent("mkdir -p '" + cPath + "'")
	ok

# a folder with its sub folders
func rdCopyFolder cFrom,cTo

	if isWindows()
		systemSilent('xcopy "' + substr(cFrom,"/","\") + '" "' + substr(cTo,"/","\") + '\" /E /I /Y /Q')
	else
		systemSilent("mkdir -p '" + cTo + "' && cp -r '" + cFrom + "/.' '" + cTo + "/'")
	ok

func rdCopyFile cFrom,cTo

	if isWindows()
		systemSilent('copy /Y "' + substr(cFrom,"/","\") + '" "' + substr(cTo,"/","\") + '" > nul')
	else
		systemSilent("cp '" + cFrom + "' '" + cTo + "'")
	ok
