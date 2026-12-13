Class {
	#name : 'IceTipUnknownCommitRepositoryTest',
	#superclass : 'IceAbstractTestCase',
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'running' }
IceTipUnknownCommitRepositoryTest >> newFixture [

	^ IceWithRemoteAndUnknownCommitFixture inGit
]

{ #category : 'tests' }
IceTipUnknownCommitRepositoryTest >> testRepositoryStatusIsUnknown [

	| model status |
	model := IceTipRepositoryModel on: self repository.
	status := model status.
	
	self assert: (status beginsWith: 'Fetch required. Unknown ').
	self assert: (status endsWith: self repository workingCopy referenceCommit shortId).
]
