# A tiny package: greetings in a few languages

# The greeting of a language: "en", "fr" or "ar"
func greeting cLanguage

	switch cLanguage
	on "fr"
		return "Bonjour"
	on "ar"
		return "Marhaba"
	off
	return "Hello"

# A greeting for a name: greet("Ring") is "Hello, Ring!"
func greet cName

	return greeting("en") + ", " + cName + "!"

class Greeter

	cLanguage = "en"

	# The greeter greets in a language
	func init cNewLanguage
		cLanguage = cNewLanguage

	# The greeting for a name, in the language of the greeter
	func say cName
		return greeting(cLanguage) + ", " + cName + "!"
