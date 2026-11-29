aPackageInfo = [
	:name = "ringdoc",
	:description = "Documentation generator for Ring packages: HTML site from Markdown, with the source and real output of Ring programs",
	:folder = "ringdoc",
	:developer = "Mahmoud Fayed",
	:email = "msfclipper@yahoo.com",
	:license = "MIT License",
	:version = "1.0.0",
	:ringversion = "1.28",
	:versions = 	[
		[
			:version = "1.0.0",
			:branch = "master"
		]
	],
	:libs = 	[
		[
			:name = "",
			:version = "",
			:providerusername = ""
		]
	],
	:files = 	[
		"README.md",
		"docs/docproject.ring",
		"docs/src/checking.md",
		"docs/src/directives.md",
		"docs/src/extending.md",
		"docs/src/galleries.md",
		"docs/src/getting-started.md",
		"docs/src/index.md",
		"docs/src/markdown.md",
		"docs/src/pdf.md",
		"docs/src/project-file.md",
		"docs/src/reference.md",
		"docs/src/tests.md",
		"docs/src/theming.md",
		"package.ring",
		"setup.ring",
		"uninstall.ring"
	],
	:windowsfiles = 	[
		"bin/ringdoc.exe"
	],
	:linuxfiles = 	[

	],
	:ubuntufiles = 	[

	],
	:fedorafiles = 	[

	],
	:freebsdfiles = 	[

	],
	:macosfiles = 	[

	],
	:ringfolderfiles = 	[
		"samples/UsingRingDoc/hello/demo.ring",
		"samples/UsingRingDoc/hello/docproject.ring",
		"samples/UsingRingDoc/hello/hello.ring",
		"samples/UsingRingDoc/hello/samples/01_hello.ring",
		"samples/UsingRingDoc/hello/samples/02_greeter.ring",
		"samples/UsingRingDoc/hello/src/guide.md",
		"samples/UsingRingDoc/hello/src/index.md",
		"samples/UsingRingDoc/hello/src/reference.md",
		"samples/UsingRingDoc/hello/src/samples.md",
		"samples/UsingRingDoc/tests/run.ring",
		"tools/ringdoc/assets/pdf.css",
		"tools/ringdoc/assets/site.js",
		"tools/ringdoc/assets/style.css",
		"tools/ringdoc/lib/check.ring",
		"tools/ringdoc/lib/gallery.ring",
		"tools/ringdoc/lib/markdown.ring",
		"tools/ringdoc/lib/pdf.ring",
		"tools/ringdoc/lib/reference.ring",
		"tools/ringdoc/lib/shoot.ring",
		"tools/ringdoc/lib/site.ring",
		"tools/ringdoc/lib/util.ring",
		"tools/ringdoc/ringdoc.ring",
		"tools/ringdoc/ringdoclib.ring",
		"tools/ringdoc/templates/page.template",
		"tools/ringdoc/templates/pdfdoc.template"
	],
	:windowsringfolderfiles = 	[
		"bin/ringdoc.exe"
	],
	:linuxringfolderfiles = 	[

	],
	:ubunturingfolderfiles = 	[

	],
	:fedoraringfolderfiles = 	[

	],
	:freebsdringfolderfiles = 	[

	],
	:macosringfolderfiles = 	[

	],
	:run = "ring tools/ringdoc/ringdoc.ring help",
	:setup = "ring setup.ring",
	:remove = "ring uninstall.ring"
]
