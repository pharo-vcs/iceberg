"
I test how IceLibgitTonelLog finds the definition of a method in a commit.
"
Class {
	#name : 'IceLibgitTonelLogTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-Tests-Git',
	#package : 'Iceberg-Tests',
	#tag : 'Git'
}

{ #category : 'fixtures' }
IceLibgitTonelLogTest class >> classSideMethod [
	"The method whose definitions the tests look for. Its selector has no method on the instance side."

	^ self
]

{ #category : 'helpers' }
IceLibgitTonelLogTest >> definitionOf: aSelector meta: aBoolean [

	^ MCMethodDefinition
		  className: self class name
		  classIsMeta: aBoolean
		  selector: aSelector
		  category: #fixtures
		  timeStamp: nil
		  source: aSelector
]

{ #category : 'helpers' }
IceLibgitTonelLogTest >> log [

	^ IceLibgitTonelLog for: IceLibgitRepository new
]

{ #category : 'helpers' }
IceLibgitTonelLogTest >> method [

	^ self class class >> #classSideMethod
]

{ #category : 'tests' }
IceLibgitTonelLogTest >> testADefinitionOfAnotherSelectorIsNotTheMethod [

	self deny: (self log isDefinition: (self definitionOf: #anotherSelector meta: true) of: self method)
]

{ #category : 'tests' }
IceLibgitTonelLogTest >> testADefinitionOnTheOtherSideThatNoLongerExistsIsNotTheMethod [
	"A commit can hold the selector on the instance side, where the image no longer has it: telling the sides apart must not look it up in the image"

	self deny: (self log isDefinition: (self definitionOf: #classSideMethod meta: false) of: self method)
]

{ #category : 'tests' }
IceLibgitTonelLogTest >> testADefinitionOnTheSameSideIsTheMethod [

	self assert: (self log isDefinition: (self definitionOf: #classSideMethod meta: true) of: self method)
]
