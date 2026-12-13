Class {
	#name : 'IceLocalRepositoryMissingTest',
	#superclass : 'IceAbstractTestCase',
	#category : 'Iceberg-Tests-Git',
	#package : 'Iceberg-Tests',
	#tag : 'Git'
}

{ #category : 'running' }
IceLocalRepositoryMissingTest >> newFixture [

	^ IceMissingLocalRepositoryFixture inGit
]

{ #category : 'tests' }
IceLocalRepositoryMissingTest >> testDeleteDoesNothing [

	self shouldnt: [ self repository delete ] raise: Error
]

{ #category : 'tests' }
IceLocalRepositoryMissingTest >> testRepositoryIsMissing [

	self assert: self repository isMissing
]
