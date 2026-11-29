# Setup of ringdoc after ringpm copied the files of the package into the Ring folder (:ringfolderfiles of package.ring):
#
#   ring/tools/ringdoc/      ringdoc.ring, ringdoclib.ring, lib/, templates/, assets/ (the files that ringdoc finds from its own place)
#   ring/bin/ringdoc.exe     the program made with Ring2EXE (the package has it ready for Windows)
#
# When ring/bin has no ringdoc program (Linux, macOS), it is made here from ring/tools/ringdoc/ringdoc.ring: on Windows locatevc.bat sets the
# C++ environment and then ring2exe ringdoc.ring -static; elsewhere ring2exe ringdoc.ring -static. Without a C compiler a small launcher is
# installed instead.
#
#     ring setup.ring                  the Ring folder of the Ring that runs this file
#     ring setup.ring <ring folder>    another Ring folder (to test it)
#     ring setup.ring --package        makes bin/ringdoc.exe of this package folder again (the file that ringpm installs on Windows)

load "stdlibcore.ring"

func main

	cRing = exefolder() + "../"
	lPackage = false
	aArgs = AppArguments()
	if len(aArgs) >= 1
		if aArgs[1] = "--package"
			lPackage = true
			cRing = currentdir() + "/"
		else
			cRing = aArgs[1] + "/"
		ok
	ok
	cRing = substr(cRing,"\","/")
	cTools = cRing + "tools/ringdoc"
	cName = programName()
	if not direxists(cTools)
		? "ringdoc: the folder " + cTools + " was not found"
		return
	ok
	if not direxists(cRing + "bin")
		rdMakeDir(cRing + "bin")
	ok
	if fexists(cRing + "bin/" + cName) and not lPackage
		? "ringdoc: " + cRing + "bin/" + cName + " is installed"
		return
	ok
	if buildExe(cTools,cRing)
		? "ringdoc: " + cName + " is made in " + cRing + "bin"
		return
	ok
	if lPackage
		? "ringdoc: Ring2EXE could not make " + cName
		return
	ok
	? "ringdoc: Ring2EXE could not make " + cName + " (a C compiler is needed): a launcher is installed instead"
	if isWindows()
		write(cRing + "bin/ringdoc.bat","@echo off" + nl + '"%~dp0ring.exe" "%~dp0..\tools\ringdoc\ringdoc.ring" %*' + nl)
	else
		write(cRing + "bin/ringdoc","#!/bin/sh" + nl + 'exec "$(dirname "$0")/ring" "$(dirname "$0")/../tools/ringdoc/ringdoc.ring" "$@"' + nl)
		systemSilent("chmod +x " + cRing + "bin/ringdoc")
	ok

func programName

	if isWindows()
		return "ringdoc.exe"
	ok
	return "ringdoc"

# Makes ring/bin/ringdoc.exe (ringdoc on Linux and macOS) from ring/tools/ringdoc/ringdoc.ring: on Windows locatevc.bat sets the C++ environment,
# then ring2exe ringdoc.ring -static (Ring2EXE is next to the Ring interpreter that runs this setup).
# Without a C compiler Ring2EXE makes a program that needs ring.ringo in the current folder: that one is not kept. Returns true when the program is made.
func buildExe cTools,cRing

	cName = programName()
	cRing2Exe = exefolder() + "ring2exe"
	cDir = currentdir()
	chdir(cTools)
	remove(cName)
	remove("ring.ringo")
	if isWindows()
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
