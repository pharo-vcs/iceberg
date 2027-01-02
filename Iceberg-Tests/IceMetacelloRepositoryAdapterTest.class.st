"
I test when the Metacello adapter of a git repository checks out the version its description names. The repository has one commit with BaselineOfFoo, tagged v1.0.0, on its default branch.
"
Class {
	#name : 'IceMetacelloRepositoryAdapterTest',
	#superclass : 'TestCase',
	#instVars : [
		'fixture',
		'adapter'
	],
	#category : 'Iceberg-Tests',
	#package : 'Iceberg-Tests'
}

{ #category : 'asserting' }
IceMetacelloRepositoryAdapterTest >> assertFindsThePackagesOfTheLocalClone [

	| commit |
	commit := fixture repository headCommit.
	self assert: fixture repository head isDetached.
	fixture repository register.
	[
		adapter := (IceMetacelloRepositoryType for: 'gitlocal://' , fixture repository location resolve fullName) mcRepository.
		self assert: adapter repository identicalTo: fixture repository.
		self assert: (adapter packageNamed: 'BaselineOfFoo') package name equals: 'BaselineOfFoo'.
		self assert: fixture repository headCommit equals: commit ] ensure: [ fixture repository forget ]
]

{ #category : 'running' }
IceMetacelloRepositoryAdapterTest >> setUp [

	super setUp.
	fixture := IceSinglePackageFixture inGit.
	fixture packageName1: 'BaselineOfFoo'.
	fixture setUp.
	fixture repository createTag: 'v1.0.0'.
	adapter := IceMetacelloRepositoryAdapter for: fixture repository withVersion: 'v1.0.0'
]

{ #category : 'running' }
IceMetacelloRepositoryAdapterTest >> tearDown [

	fixture tearDown.
	super tearDown
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testChecksOutItsVersionWhenTheCloneIsElsewhere [

	fixture repository workingCopy addPackageNamed: 'Bar'.
	fixture repository commitWithMessage: 'A commit after v1.0.0'.

	adapter fetchPackageNamed: 'BaselineOfFoo'.
	self assert: fixture repository headCommit equals: (fixture repository commitishNamed: 'v1.0.0') commit
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testFindsThePackagesOfALocalCloneWithADetachedHead [
	"The CI checks out a commit, not a branch"

	fixture repository workingCopy addPackageNamed: 'Bar'.
	fixture repository commitWithMessage: 'A commit without tags'.
	fixture repository headCommit checkout.

	self assertFindsThePackagesOfTheLocalClone
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testFindsThePackagesOfALocalCloneWithADetachedHeadAndTwoTags [

	fixture repository createTag: 'v1.0.1'.
	fixture repository headCommit checkout.

	self assertFindsThePackagesOfTheLocalClone
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testFindsThePackagesWithoutVersionWithADetachedHead [

	fixture repository workingCopy addPackageNamed: 'Bar'.
	fixture repository commitWithMessage: 'A commit without tags'.
	fixture repository headCommit checkout.
	adapter := IceMetacelloRepositoryAdapter for: fixture repository withVersion: ''.

	self assert: (adapter packageNamed: 'BaselineOfFoo') package name equals: 'BaselineOfFoo'
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testLeavesACloneAtItsVersionOnItsBranch [
	"The branch the clone is on points at the commit v1.0.0 tags: nothing needs checking out"

	| branch |
	branch := fixture repository branchName.
	adapter fetchPackageNamed: 'BaselineOfFoo'.
	self assert: fixture repository head isBranch.
	self assert: fixture repository branchName equals: branch
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testRefusesToCheckOutOverUncommittedChanges [

	| branch project |
	branch := fixture repository branchName.
	fixture repository workingCopy addPackageNamed: 'Bar'.
	fixture repository commitWithMessage: 'A commit after v1.0.0'.
	project := fixture repository location / '.project'.
	project writeStreamDo: [ :stream |
		stream
			setToEnd;
			nextPutAll: 'edited' ].

	self should: [ adapter fetchPackageNamed: 'BaselineOfFoo' ] raise: IceCheckoutConflictError.
	self assert: (project contents endsWith: 'edited').
	self assert: fixture repository branchName equals: branch
]
