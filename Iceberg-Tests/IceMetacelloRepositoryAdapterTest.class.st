"
I test the Metacello adapter of a git repository: how it reads a baseline at a ref without checking anything out, and when it checks out the version its description names. The repository has one commit with BaselineOfFoo, tagged v1.0.0, on its default branch.
"
Class {
	#name : 'IceMetacelloRepositoryAdapterTest',
	#superclass : 'TestCase',
	#instVars : [
		'fixture',
		'adapter'
	],
	#category : 'Iceberg-Tests-Metacello',
	#package : 'Iceberg-Tests',
	#tag : 'Metacello'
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
IceMetacelloRepositoryAdapterTest >> testARefThatNamesNothingIsNotFound [

	self should: [ adapter baselineOf: 'Foo' atVersion: 'nothing' ] raise: NotFound
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testAnswersNilForABaselineTheCommitDoesNotHave [

	self assert: (adapter baselineOf: 'Bar' atVersion: 'v1.0.0') isNil
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testAnswersTheFileFormatAtARef [

	self assert: (adapter fileFormatAt: 'v1.0.0') equals: fixture repository properties fileFormat id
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
IceMetacelloRepositoryAdapterTest >> testFlushingForAScriptGetFetches [
	"Metacello's get asks for a fresh copy of a project's baseline: the clone fetches what its remote got since"

	| remoteFixture local remote |
	remoteFixture := IceWithRemoteFixture inGit.
	remoteFixture packageName1: 'BaselineOfFoo'.
	remoteFixture setUp.
	[
		local := remoteFixture repository.
		remote := remoteFixture remoteRepository.
		remote workingCopy addPackageNamed: 'Bar'.
		remote commitWithMessage: 'A commit after the clone'.
		remote createTag: 'v2.0.0'.
		(IceMetacelloRepositoryAdapter for: local withVersion: 'v2.0.0') flushForScriptGet.
		self assert: (local tags anySatisfy: [ :each | each name = 'v2.0.0' ]) ] ensure: [ remoteFixture tearDown ]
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
IceMetacelloRepositoryAdapterTest >> testLivesWhereTheDescriptionThatMadeItSays [

	adapter type: (IceMetacelloRepositoryType for: 'github://owner/name:v1.0.0/src').
	self assert: adapter projectUrl equals: 'github://owner/name'
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testReadsABaselineAtABranch [

	self assert: (adapter baselineOf: 'Foo' atVersion: fixture repository branchName) isNotNil
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testReadsABaselineAtABranchOnlyTheRemoteHas [
	"A clone made for Metacello has a local branch for its default one only: another branch is the remote's"

	| remoteFixture local remote |
	remoteFixture := IceWithRemoteFixture inGit.
	remoteFixture packageName1: 'BaselineOfFoo'.
	remoteFixture setUp.
	[
		local := remoteFixture repository.
		remote := remoteFixture remoteRepository.
		remote createBranch: 'dev' inCommit: remote headCommit.
		local fetch.
		self deny: (local localBranches anySatisfy: [ :each | each name = 'dev' ]).
		self assert: ((IceMetacelloRepositoryAdapter for: local withVersion: 'dev') baselineOf: 'Foo' atVersion: 'dev') isNotNil ]
		ensure: [ remoteFixture tearDown ]
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testReadsABaselineAtACommit [

	| id |
	id := fixture repository headCommit id.
	self assert: (adapter baselineOf: 'Foo' atVersion: id) isNotNil.
	self assert: (adapter baselineOf: 'Foo' atVersion: (id first: 7)) isNotNil
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testReadsABaselineAtATag [

	self assert: (adapter baselineOf: 'Foo' atVersion: 'v1.0.0') isNotNil
]

{ #category : 'tests' }
IceMetacelloRepositoryAdapterTest >> testReadsTheBaselineAtTheRefItsDescriptionNames [

	self assert: (adapter baselineOf: 'Foo') isNotNil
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
