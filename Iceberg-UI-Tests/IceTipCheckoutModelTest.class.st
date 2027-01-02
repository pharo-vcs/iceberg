"
I test the model of the window that previews a checkout.
"
Class {
	#name : 'IceTipCheckoutModelTest',
	#superclass : 'IceAbstractTestCase',
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'utilities' }
IceTipCheckoutModelTest >> modelOn: aCommit [

	^ IceTipCheckoutModel new
		  commitish: (IceTipCommitModel repositoryModel: (IceTipRepositoryModel on: self repository) on: aCommit);
		  yourself
]

{ #category : 'running' }
IceTipCheckoutModelTest >> newFixture [

	^ IceMultiplePackageFixture inGit
]

{ #category : 'tests' }
IceTipCheckoutModelTest >> testAddedPackageIsNotInTheDiff [
	"The checkout keeps it, so the preview does not show it as removed"

	| commit model |
	commit := self repository headCommit.
	self workingCopy createClass: 'IceGeneratedClassForTesting' inPackage: self packageName1 asSymbol.
	self repository commitWithMessage: 'Add a class'.
	self workingCopy addPackageNamed: 'IceMockPackage3'.
	self workingCopy createClass: 'IceAnotherGeneratedClassForTesting' inPackage: #IceMockPackage3.
	model := self modelOn: commit.

	self assertCollection: (model diff entity packages collect: [ :each | each key ]) hasSameElements: { self packageName1 }.

	model checkout.

	self assertClassExists: 'IceAnotherGeneratedClassForTesting'.
	self assert: (self workingCopy includesPackageNamed: 'IceMockPackage3')
]

{ #category : 'tests' }
IceTipCheckoutModelTest >> testCheckoutKeepsAnAddedPackageWhenNoOtherPackageChanges [
	"The diff of the preview has only a file outside the packages, and the checkout filters it again"

	| commit model |
	commit := self repository headCommit.
	self repository location / 'README.md' writeStreamDo: [ :stream | stream << 'Read me' ].
	self repository index addPath: (Path from: 'README.md').
	self repository commitWithMessage: 'Add a file'.
	self workingCopy addPackageNamed: 'IceMockPackage3'.
	self workingCopy createClass: 'IceAnotherGeneratedClassForTesting' inPackage: #IceMockPackage3.
	model := self modelOn: commit.

	self assertEmpty: (model diff entity tree allChildren select: [ :each | each value definition isPackageDefinition ]).

	model checkout.

	self assert: self repository headCommit equals: commit.
	self assertClassExists: 'IceAnotherGeneratedClassForTesting'.
	self assert: (self workingCopy packageNamed: 'IceMockPackage3') isDirty
]

{ #category : 'tests' }
IceTipCheckoutModelTest >> testCheckoutUnknownCommitSignalsUnknownCommitError [

	| unknownCommit model |
	unknownCommit := IceUnknownCommit new
		                 repository: self repository;
		                 id: 'f14261792dfea9ea329468bb717cce9f88610b40';
		                 yourself.
	model := self modelOn: unknownCommit.

	[
		model calculateDiff.
		self fail ]
		on: IceUnknownCommitError
		do: [ :error | self assert: error commitId equals: unknownCommit id ].

	[
		model checkout.
		self fail ]
		on: IceUnknownCommitError
		do: [ :error | self assert: error commitId equals: unknownCommit id ]
]

{ #category : 'tests' }
IceTipCheckoutModelTest >> testResolvedCommitishDoesNotResolveBranch [

	| branch model |
	branch := self repository branch.
	model := IceTipCheckoutModel new
		         commitish: (IceTipBranchModel repositoryModel: (IceTipRepositoryModel on: self repository) on: branch);
		         yourself.

	self deny: branch isUnknownCommit.
	self assert: model resolvedCommitish equals: branch
]
