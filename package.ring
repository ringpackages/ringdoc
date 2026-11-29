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
		"ringdoc.ring",
		"ringdoclib.ring",
		"setup.ring",
		"uninstall.ring",
		"README.md",
		"lib/util.ring",
		"lib/markdown.ring",
		"lib/site.ring",
		"lib/pdf.ring",
		"lib/reference.ring",
		"lib/gallery.ring",
		"lib/shoot.ring",
		"templates/page.template",
		"templates/pdfdoc.template",
		"assets/style.css",
		"assets/site.js",
		"assets/pdf.css",
		"examples/hello/docproject.ring",
		"examples/hello/hello.ring",
		"examples/hello/demo.ring",
		"examples/hello/src/index.md",
		"examples/hello/src/guide.md",
		"examples/hello/src/reference.md",
		"examples/hello/src/samples.md",
		"examples/hello/samples/01_hello.ring",
		"examples/hello/samples/02_greeter.ring",
		"tests/run.ring",
		"docs/docproject.ring",
		"docs/src/index.md",
		"docs/src/getting-started.md",
		"docs/src/project-file.md",
		"docs/src/markdown.md",
		"docs/src/directives.md",
		"docs/src/galleries.md",
		"docs/src/pdf.md",
		"docs/src/theming.md",
		"docs/src/reference.md",
		"docs/src/tests.md"
	],
	:ringfolderfiles = 	[

	],
	:run = "ring ringdoc.ring help",
	:setup = "ring setup.ring",
	:remove = "ring uninstall.ring"
]
