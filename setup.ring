# Installs ringdoc into the Ring folder:
#
#   ring/tools/ringdoc/      ringdoc.ring, ringdoclib.ring, lib/, templates/, assets/ (the files that ringdoc finds from its own place)
#   ring/bin/ringdoc.bat     (Windows) or ring/bin/ringdoc (Linux, macOS): runs ring/tools/ringdoc/ringdoc.ring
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
	if isWindows()
		write(cRing + "bin/ringdoc.bat","@echo off" + nl + '"%~dp0ring.exe" "%~dp0..\tools\ringdoc\ringdoc.ring" %*' + nl)
	else
		write(cRing + "bin/ringdoc","#!/bin/sh" + nl + 'exec "$(dirname "$0")/ring" "$(dirname "$0")/../tools/ringdoc/ringdoc.ring" "$@"' + nl)
		systemSilent("chmod +x " + cRing + "bin/ringdoc")
	ok
	? "Done: run  ringdoc help"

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
