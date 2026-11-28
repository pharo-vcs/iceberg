"
I test the version a tag names (`IceTag>>semanticVersion`, `isVersionTag`): the strict tag names read as versions, the ones refused, and their numeric order.
"
Class {
	#name : 'IceTagTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-Tests-Core',
	#package : 'Iceberg-Tests',
	#tag : 'Core'
}

{ #category : 'helpers' }
IceTagTest >> tagNamed: aName [
	"A tag known by its name only: its version does not need its repository"

	^ IceTag named: aName inRepository: nil
]

{ #category : 'tests' }
IceTagTest >> testIsVersionTag [

	self assert: (self tagNamed: 'v2.0.0') isVersionTag.
	self deny: (self tagNamed: 'v2.0') isVersionTag
]

{ #category : 'tests' }
IceTagTest >> testSemanticVersion [

	| version |
	version := (self tagNamed: 'v1.12.3') semanticVersion.
	self assert: version major equals: 1.
	self assert: version minor equals: 12.
	self assert: version patch equals: 3
]

{ #category : 'tests' }
IceTagTest >> testSemanticVersionAcceptsZero [

	self assert: (self tagNamed: 'v0.10.0') semanticVersion equals: (IceSemanticVersion major: 0 minor: 10 patch: 0)
]

{ #category : 'tests' }
IceTagTest >> testSemanticVersionNeedsAsciiDigits [

	| arabicIndicThree |
	arabicIndicThree := Character value: 16r0663.
	self assert: (self tagNamed: ('v1.{1}.0' format: { arabicIndicThree })) semanticVersion isNil
]

{ #category : 'tests' }
IceTagTest >> testSemanticVersionOfOtherNamesIsNil [

	#( '1.2.3' 'v1.2' 'v1.2.3.4' 'v1.2.3-rc1' 'v1.02.3' 'V1.2.3' 'v1..3' 'release-3' 'v' '' ) do: [ :each |
		self assert: (self tagNamed: each) semanticVersion isNil description: each ]
]

{ #category : 'tests' }
IceTagTest >> testSemanticVersionsCompareNumerically [

	self assert: (self tagNamed: 'v1.9.0') semanticVersion < (self tagNamed: 'v1.10.0') semanticVersion.
	self assert: (self tagNamed: 'v1.10.9') semanticVersion < (self tagNamed: 'v2.0.0') semanticVersion.
	self deny: (self tagNamed: 'v1.0.0') semanticVersion < (self tagNamed: 'v1.0.0') semanticVersion
]
