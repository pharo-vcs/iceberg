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

{ #category : 'helpers' }
IceLibgitTonelLogTest >> definitionOf: aSelector inClassNamed: aString meta: aBoolean [

	^ MCMethodDefinition
		  className: aString
		  classIsMeta: aBoolean
		  selector: aSelector
		  category: #accessing
		  timeStamp: nil
		  source: aSelector
]

{ #category : 'helpers' }
IceLibgitTonelLogTest >> log [

	^ IceLibgitTonelLog for: IceLibgitRepository new
]

{ #category : 'tests' }
IceLibgitTonelLogTest >> testADefinitionOfAnotherSelectorIsNotTheMethod [

	self deny: (self log isDefinition: (self definitionOf: #new inClassNamed: #Object meta: true) of: Object class >> #newFrom:)
]

{ #category : 'tests' }
IceLibgitTonelLogTest >> testADefinitionOnTheOtherSideThatNoLongerExistsIsNotTheMethod [
	"A commit can hold the selector on the instance side, where the image no longer has it (Object has no #newFrom:): telling the sides apart must not look it up in the image"

	self deny:
		(self log isDefinition: (self definitionOf: #newFrom: inClassNamed: #Object meta: false) of: Object class >> #newFrom:)
]

{ #category : 'tests' }
IceLibgitTonelLogTest >> testADefinitionOnTheSameSideIsTheMethod [

	self assert:
		(self log isDefinition: (self definitionOf: #newFrom: inClassNamed: #Object meta: true) of: Object class >> #newFrom:)
]
