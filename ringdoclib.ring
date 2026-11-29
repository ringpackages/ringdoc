# ringdoc: a tool that makes the HTML (and the PDF) documentation of a Ring package from Markdown pages. Plain Ring: no other package is needed.
#
#     load "ringdoclib.ring"
#     dpBuild("path/to/docproject.ring",False)
#
# or from the command line (see ringdoc.ring):
#
#     ring ringdoc.ring build path/to/docproject.ring

cRingDocFile = filename()
cRingDocFolder = left(cRingDocFile,len(cRingDocFile) - len("ringdoclib.ring"))

eval('load "' + cRingDocFolder + 'lib/util.ring"')
eval('load "' + cRingDocFolder + 'lib/markdown.ring"')
eval('load "' + cRingDocFolder + 'lib/site.ring"')
eval('load "' + cRingDocFolder + 'lib/reference.ring"')
eval('load "' + cRingDocFolder + 'lib/gallery.ring"')
eval('load "' + cRingDocFolder + 'lib/pdf.ring"')
cRingDocHome = substr(cRingDocFolder,"\","/")
if right(cRingDocHome,1) = "/"
	cRingDocHome = left(cRingDocHome,len(cRingDocHome) - 1)
ok
