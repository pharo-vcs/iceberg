Class {
	#name : 'IceUnknownCommitRepositoryTest',
	#superclass : 'IceAbstractTestCase',
	#category : 'Iceberg-Tests-Common',
	#package : 'Iceberg-Tests',
	#tag : 'Common'
}

{ #category : 'testing' }
IceUnknownCommitRepositoryTest class >> isAbstract [

	^ self == IceUnknownCommitRepositoryTest
]

{ #category : 'tests' }
IceUnknownCommitRepositoryTest >> testFetchFixesUnknownCommit [

	self repository fetch.
	self deny: self repository workingCopy referenceCommit isUnknownCommit.
	self assert: self repository workingCopy workingCopyState isSingleCommitState
]

{ #category : 'tests' }
IceUnknownCommitRepositoryTest >> testReferenceCommitIsUnknown [

	self assert: self repository workingCopy referenceCommit isUnknownCommit
]

{ #category : 'tests' }
IceUnknownCommitRepositoryTest >> testWorkingCopyIsUnknownVersionWorkingCopy [

	self assert: self repository workingCopy workingCopyState isUnknownCommitState
]
