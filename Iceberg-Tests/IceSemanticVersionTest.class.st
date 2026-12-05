"
I test `IceSemanticVersion`: reading a version from a string, comparing versions number by number, and equality with numbers and other objects.
"
Class {
	#name : 'IceSemanticVersionTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-Tests-Core',
	#package : 'Iceberg-Tests',
	#tag : 'Core'
}

{ #category : 'tests' }
IceSemanticVersionTest >> testCompareNumbersOver99 [

	self assert: (IceSemanticVersion major: 1 minor: 0 patch: 100) < (IceSemanticVersion major: 1 minor: 1 patch: 0).
	self assert: (IceSemanticVersion major: 0 minor: 100 patch: 0) < (IceSemanticVersion major: 1 minor: 0 patch: 0)
]

{ #category : 'tests' }
IceSemanticVersionTest >> testEqualityOfVersionsThatSumAlike [

	self deny: (IceSemanticVersion major: 1 minor: 0 patch: 100) equals: (IceSemanticVersion major: 1 minor: 1 patch: 0)
]

{ #category : 'tests' }
IceSemanticVersionTest >> testEqualityWithANumber [

	self assert: (IceSemanticVersion major: 3 minor: 0 patch: 0) equals: 3
]

{ #category : 'tests' }
IceSemanticVersionTest >> testEqualityWithAnotherObject [

	| version |
	version := IceSemanticVersion major: 1 minor: 0 patch: 0.
	self assert: version = nil equals: false.
	self assert: version = '1.0.0' equals: false
]

{ #category : 'tests' }
IceSemanticVersionTest >> testFromString [

	self assert: (IceSemanticVersion fromString: '2.10.0') equals: (IceSemanticVersion major: 2 minor: 10 patch: 0)
]

{ #category : 'tests' }
IceSemanticVersionTest >> testFromStringRefusesOtherForms [

	#( '2.10' '2.10.0.1' 'v2.10.0' '2.010.0' '2.10.0-rc1' '' ) do: [ :each |
		self assert: (IceSemanticVersion fromString: each) isNil description: each ]
]
