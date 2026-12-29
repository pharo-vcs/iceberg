Class {
	#name : 'IceAbstractTestCase',
	#superclass : 'IceParameterizedTestCase',
	#instVars : [
		'fixture'
	],
	#category : 'Iceberg-Tests-Base',
	#package : 'Iceberg-Tests',
	#tag : 'Base'
}

{ #category : 'asserting' }
IceAbstractTestCase >> assertClassExists: aString [ 
	
	self assert: (self repository workingCopy environment ask includesClassNamed: aString)
]

{ #category : 'asserting' }
IceAbstractTestCase >> assertMethodExists: aMethodName inClass: aClassName [ 

	self assert: ((self repository workingCopy environment ask classNamed: aClassName) includesSelector: aMethodName)
		
]

{ #category : 'asserting' }
IceAbstractTestCase >> assertPackageExists: aString [ 
	
	self assert: (self repository workingCopy environment ask includesPackageNamed: aString)
]

{ #category : 'running' }
IceAbstractTestCase >> avoidSymbolicLinksOnWindows [
	"On Windows, Pharo takes a symbolic link to a missing file for a directory, and fails to delete it in the tearDown. Git then writes the links as text files, and still commits them as links."

	OSPlatform current isWindows ifTrue: [
		self repository repositoryHandle config setBoolean: 'core.symlinks' to: false ]
]

{ #category : 'asserting' }
IceAbstractTestCase >> denyClassExists: aString [ 
	
	self deny: (self repository workingCopy environment ask includesClassNamed: aString)
]

{ #category : 'asserting' }
IceAbstractTestCase >> denyMethodExists: aMethodName inClass: aClassName [ 
	self deny: ((self repository workingCopy environment ask classNamed: aClassName) includesSelector: aMethodName)

]

{ #category : 'asserting' }
IceAbstractTestCase >> denyPackageExists: aString [ 
	
	self deny: (self repository workingCopy environment ask includesPackageNamed: aString)
]

{ #category : 'running' }
IceAbstractTestCase >> newFixture [

	self subclassResponsibility
]

{ #category : 'factory' }
IceAbstractTestCase >> newRemoteNamed: aString [ 
	
	^ fixture newRemoteNamed: aString
]

{ #category : 'accessing' }
IceAbstractTestCase >> packageName1 [
	
	^ fixture packageName1
]

{ #category : 'accessing' }
IceAbstractTestCase >> packageName2 [
	
	^ fixture packageName2
]

{ #category : 'accessing' }
IceAbstractTestCase >> remote [
	^ fixture remote
]

{ #category : 'accessing' }
IceAbstractTestCase >> remoteBranchName [
	
	^ fixture remoteBranchName
]

{ #category : 'accessing' }
IceAbstractTestCase >> remoteRepository [
	
	^ fixture remoteRepository
]

{ #category : 'accessing' }
IceAbstractTestCase >> repository [

	^ fixture repository
]

{ #category : 'running' }
IceAbstractTestCase >> setUp [
	super setUp.
	fixture := self newFixture.
	fixture setUp
]

{ #category : 'running' }
IceAbstractTestCase >> tearDown [

	fixture ifNotNil: [ fixture tearDown ].
	super tearDown.
]

{ #category : 'accessing' }
IceAbstractTestCase >> workingCopy [
	
	^ self repository workingCopy
]
