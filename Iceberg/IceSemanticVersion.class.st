"
I represent a semantic version (http://semver.org): major, minor and patch numbers, compared in that order.

I am the version of libgit2 (`IceLibgitRepository class>>requiredLibGit2MinimumVersion`), and the version a tag names when its name is strictly vMAJOR.MINOR.PATCH (`IceTag>>semanticVersion`, read with `IceSemanticVersion class>>fromString:`). I know no pre-release nor build metadata.
"
Class {
	#name : 'IceSemanticVersion',
	#superclass : 'Magnitude',
	#instVars : [
		'major',
		'minor',
		'patch'
	],
	#category : 'Iceberg-Core',
	#package : 'Iceberg',
	#tag : 'Core'
}

{ #category : 'instance creation' }
IceSemanticVersion class >> fromArray: anArray [
	^ self 
		major: anArray first 
		minor: anArray second 
		patch: anArray third
]

{ #category : 'instance creation' }
IceSemanticVersion class >> fromString: aString [
	"The version aString writes strictly as MAJOR.MINOR.PATCH (decimal numbers in ASCII digits, without leading zeros), nil for anything else"

	| numbers |
	numbers := (aString splitOn: $.) asArray.
	numbers size = 3 ifFalse: [ ^ nil ].
	(numbers allSatisfy: [ :each | self isVersionNumberString: each ]) ifFalse: [ ^ nil ].
	^ self fromArray: (numbers collect: [ :each | each asNumber ])
]

{ #category : 'private' }
IceSemanticVersion class >> isVersionNumberString: aString [
	"Whether aString writes a number of a version: ASCII digits, and no leading zero"

	aString ifEmpty: [ ^ false ].
	(aString allSatisfy: [ :each | each between: $0 and: $9 ]) ifFalse: [ ^ false ].
	^ aString size = 1 or: [ aString first ~= $0 ]
]

{ #category : 'instance creation' }
IceSemanticVersion class >> major: majorNumber minor: minorNumber patch: patchNumber [
	^ self basicNew 
		initializeMajor: majorNumber 
			minor: minorNumber 
			patch: patchNumber;
		yourself
]

{ #category : 'instance creation' }
IceSemanticVersion class >> new [
	self error: 'Use one of my siblings'
]

{ #category : 'comparing' }
IceSemanticVersion >> < aMagnitude [
	"Answer whether the receiver is less than the argument: by major, then minor, then patch number"

	| version |
	version := aMagnitude iceSemanticVersion.
	self major = version major ifFalse: [ ^ self major < version major ].
	self minor = version minor ifFalse: [ ^ self minor < version minor ].
	^ self patch < version patch
]

{ #category : 'comparing' }
IceSemanticVersion >> = anObject [
	"Answer whether anObject is the same version. A number is the version of that major"

	| version |
	self == anObject ifTrue: [ ^ true ].
	(anObject isNumber or: [ self species = anObject species ]) ifFalse: [ ^ false ].
	version := anObject iceSemanticVersion.
	^ self major = version major and: [ self minor = version minor and: [ self patch = version patch ] ]
]

{ #category : 'converting' }
IceSemanticVersion >> asInteger [
	"this does not works for versions 0.100+.*, but I do not think it will arrive to that"
	^ (self major * 10000) 
		+ (self minor * 100)
		+ self patch
]

{ #category : 'comparing' }
IceSemanticVersion >> hash [
	^ ((self species hash
		bitXor: self major)
		bitXor: self minor)
		bitXor: self patch

]

{ #category : 'converting' }
IceSemanticVersion >> iceSemanticVersion [
	^ self
]

{ #category : 'initialization' }
IceSemanticVersion >> initializeMajor: majorNumber minor: minorNumber patch: patchNumber [
	major := majorNumber.
	minor := minorNumber. 
	patch := patchNumber
]

{ #category : 'accessing' }
IceSemanticVersion >> major [
	^ major
]

{ #category : 'accessing' }
IceSemanticVersion >> minor [
	^ minor
]

{ #category : 'accessing' }
IceSemanticVersion >> patch [
	^ patch
]

{ #category : 'printing' }
IceSemanticVersion >> printOn: stream [ 
	stream 
		<< self major asString 
		<< '.' << self minor asString 
		<< '.' << self patch asString
]
