Class {
	#name : 'IceGitRepositoryWithSingleRemoteTest',
	#superclass : 'IceRepositoryWithSingleRemoteTest',
	#category : 'Iceberg-Tests-Git',
	#package : 'Iceberg-Tests',
	#tag : 'Git'
}

{ #category : 'running' }
IceGitRepositoryWithSingleRemoteTest >> newFixture [
	^ IceWithRemoteFixture inGit
		remoteBranchName: 'newBranch'
]

{ #category : 'tests' }
IceGitRepositoryWithSingleRemoteTest >> testPullFromUnbornBranchWritesTheFiles [

	self repository pullFrom: self remote.

	self assert: self repository headCommit equals: self remoteRepository headCommit.
	self deny: self repository hasUncommittedFileChanges
]

{ #category : 'tests' }
IceGitRepositoryWithSingleRemoteTest >> testPullKeepsAnAddedPackage [

	self repository pullFrom: self remote.
	self workingCopy addPackageNamed: self packageName2.
	self remoteRepository workingCopy createClass: 'IceGeneratedClassForTesting' inPackage: self packageName1 asSymbol.
	self remoteRepository commitWithMessage: 'Add a class'.

	self repository pullFrom: self remote.

	self assert: self repository headCommit equals: self remoteRepository headCommit.
	self assert: self workingCopy packages size equals: 2.
	self assertCollection: self workingCopy packageNames hasSameElements: {
		self packageName1.
		self packageName2 }.
	self assertCollection: (self workingCopy modifiedPackages collect: #name) hasSameElements: { self packageName2 }
]

{ #category : 'tests' }
IceGitRepositoryWithSingleRemoteTest >> testPushPushesTags [

	"We can only push if the repository is bare"
	(self remoteRepository location / '.git') moveTo: self remoteRepository location , 'git'.
	self remoteRepository location ensureDeleteAll.
	(self remoteRepository location , 'git') moveTo: self remoteRepository location.
	IceGitCommand in: self remoteRepository location execute: { 'config'. '--bool'. 'core.bare'. 'true' }.
	fixture ensureRemoteRepository.
	
	super testPushPushesTags
]
