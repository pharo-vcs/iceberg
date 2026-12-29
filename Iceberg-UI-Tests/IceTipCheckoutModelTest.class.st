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
	model := IceTipCheckoutModel new
		         commitish: (IceTipCommitModel repositoryModel: (IceTipRepositoryModel on: self repository) on: commit);
		         yourself.

	self assertCollection: (model diff entity packages collect: [ :each | each key ]) hasSameElements: { self packageName1 }.

	model checkout.

	self assertClassExists: 'IceAnotherGeneratedClassForTesting'.
	self assert: (self workingCopy includesPackageNamed: 'IceMockPackage3')
]
