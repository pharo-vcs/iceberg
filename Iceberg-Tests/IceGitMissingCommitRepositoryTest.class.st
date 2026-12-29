"
I test a working copy whose reference commit is missing from the local clone, for example because the image comes from a CI or because the clone was rebased.

Reading the project of such a commit fetches it from the remotes. If the remotes do not have it either, the working copy refers to it as an unknown commit, so that Iceberg asks for a fetch instead of failing.
"
Class {
	#name : 'IceGitMissingCommitRepositoryTest',
	#superclass : 'IceAbstractTestCase',
	#category : 'Iceberg-Tests-Git',
	#package : 'Iceberg-Tests',
	#tag : 'Git'
}

{ #category : 'helpers' }
IceGitMissingCommitRepositoryTest >> missingCommitWithId: aCommitId [

	^ IceGitCommit new
		  id: aCommitId;
		  author: 'Test';
		  datetime: DateAndTime now;
		  ancestorIds: #(  );
		  comment: 'Missing commit';
		  repository: self repository;
		  yourself
]

{ #category : 'running' }
IceGitMissingCommitRepositoryTest >> newFixture [

	^ IceWithRemoteFixture inGit
]

{ #category : 'tests' }
IceGitMissingCommitRepositoryTest >> testProjectOfCommitMissingInRemotesMarksItAsUnknown [

	(self missingCommitWithId: '0123456789012345678901234567890123456789') adopt.

	self assert: self repository workingCopy referenceCommit isUnknownCommit.
	self assert: self repository workingCopy workingCopyState isUnknownCommitState.
	self assert: self repository workingCopy project isUnborn
]

{ #category : 'tests' }
IceGitMissingCommitRepositoryTest >> testProjectOfCommitMissingLocallyIsFetched [

	(self missingCommitWithId: fixture remoteRepository headCommit id) adopt.

	self deny: self repository workingCopy referenceCommit isUnknownCommit.
	self assert: self repository workingCopy workingCopyState isSingleCommitState.
	self deny: self repository workingCopy project isUnborn
]
