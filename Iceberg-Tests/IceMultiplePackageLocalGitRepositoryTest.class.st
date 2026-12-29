Class {
	#name : 'IceMultiplePackageLocalGitRepositoryTest',
	#superclass : 'IceMultiplePackageRepositoryTest',
	#category : 'Iceberg-Tests-Git',
	#package : 'Iceberg-Tests',
	#tag : 'Git'
}

{ #category : 'running' }
IceMultiplePackageLocalGitRepositoryTest >> newFixture [
	^ IceMultiplePackageFixture inGit
]

{ #category : 'tests - checkout' }
IceMultiplePackageLocalGitRepositoryTest >> testCheckoutUnloadsPackageMissingFromClone [
	"Another image or the git command line can move the clone to a commit without a package that the image has."

	| commitWithoutPackage |
	commitWithoutPackage := self repository headCommit.
	self workingCopy addPackageNamed: 'IceMockPackage3'.
	self repository commitWithMessage: 'Add a package'.
	self repository setHead: commitWithoutPackage.

	commitWithoutPackage checkout.

	self denyPackageExists: 'IceMockPackage3'
]

{ #category : 'tests - checkout' }
IceMultiplePackageLocalGitRepositoryTest >> testCheckoutUpdatesPackageMissingFromClone [
	"Another image or the git command line can move the clone to a commit without a package that the image has."

	| commitWithoutPackage commitWithoutClass |
	commitWithoutPackage := self repository headCommit.
	self workingCopy addPackageNamed: 'IceMockPackage3'.
	commitWithoutClass := self repository commitWithMessage: 'Add a package'.
	self workingCopy createClass: 'IceGeneratedClassForTesting' inPackage: #IceMockPackage3.
	self repository commitWithMessage: 'Add a class'.
	self repository setHead: commitWithoutPackage.

	commitWithoutClass checkout.

	self denyClassExists: 'IceGeneratedClassForTesting'
]
