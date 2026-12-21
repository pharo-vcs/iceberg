"
I check the rule `IceShouldNotReferToMorphic`: it reports references to Morphic classes from Iceberg methods only, and Iceberg has no Morphic reference besides the known ones still to be removed (see issue #1913).
"
Class {
	#name : 'IceShouldNotReferToMorphicTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-ArchitecturalRules',
	#package : 'Iceberg-ArchitecturalRules'
}

{ #category : 'helpers' }
IceShouldNotReferToMorphicTest >> critiquesOf: aMethodNode [

	| rule critiques |
	rule := IceShouldNotReferToMorphic new.
	critiques := OrderedCollection new.
	aMethodNode withAllChildren do: [ :node | rule check: node forCritiquesDo: [ :critique | critiques add: critique ] ].
	^ critiques
]

{ #category : 'tests' }
IceShouldNotReferToMorphicTest >> testIcebergRefersToMorphicOnlyInKnownMethods [
	"These references are still to be removed (issue #1913). When one is removed, remove it from this list too."

	| offenders |
	offenders := (PackageOrganizer default packages select: [ :package | package name beginsWith: 'Iceberg' ]) flatCollect: [
		             :package | package methods select: [ :method | (self critiquesOf: method ast) isNotEmpty ] ].
	self
		assert: (offenders collect: [ :method | method printString ] as: Set)
		equals: #( 'AbstractIceGitCommandLineAction>>#executeUsingWindowsSubProcess:arguments:workingDirectory:onExit:'
			   'IceTipManagePackagesCommand>>#execute' ) asSet
]

{ #category : 'tests' }
IceShouldNotReferToMorphicTest >> testMethodWithoutClassYieldsNoCritiques [

	self assertEmpty: (self critiquesOf: (OCParser parseMethod: 'foo ^ GroupWindowMorph new'))
]

{ #category : 'tests' }
IceShouldNotReferToMorphicTest >> testMorphicClassReferenceInABlockBreaksRule [

	self denyEmpty: (self critiquesOf: (IceRepository compiler parse: 'foo ^ [ GroupWindowMorph new ] value'))
]

{ #category : 'tests' }
IceShouldNotReferToMorphicTest >> testMorphicClassReferenceInIcebergBreaksRule [

	self denyEmpty: (self critiquesOf: (IceRepository compiler parse: 'foo ^ GroupWindowMorph new'))
]

{ #category : 'tests' }
IceShouldNotReferToMorphicTest >> testMorphicClassReferenceOutsideIcebergDoesNotBreakRule [

	self assertEmpty: (self critiquesOf: (Object compiler parse: 'foo ^ GroupWindowMorph new'))
]

{ #category : 'tests' }
IceShouldNotReferToMorphicTest >> testNonMorphicClassReferenceDoesNotBreakRule [

	self assertEmpty: (self critiquesOf: (IceRepository compiler parse: 'foo ^ OrderedCollection new'))
]
