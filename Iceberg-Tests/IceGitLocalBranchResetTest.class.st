"
I check resetting a local git branch to another commit (`IceLocalBranch>>#resetToCommit:`) while the repository HEAD is detached on a commit, as when a fixed version is checked out.
"
Class {
	#name : 'IceGitLocalBranchResetTest',
	#superclass : 'TestCase',
	#instVars : [
		'fixture'
	],
	#category : 'Iceberg-Tests-Git',
	#package : 'Iceberg-Tests',
	#tag : 'Git'
}

{ #category : 'running' }
IceGitLocalBranchResetTest >> setUp [

	super setUp.
	fixture := IceSinglePackageFixture inGit.
	fixture setUp
]

{ #category : 'running' }
IceGitLocalBranchResetTest >> tearDown [

	fixture tearDown.
	super tearDown
]

{ #category : 'tests' }
IceGitLocalBranchResetTest >> testResetBranchWhileHeadIsDetached [

	| repository branch parent |
	repository := fixture repository.
	repository workingCopy createClass: 'IceGeneratedClassForTesting' inPackage: fixture packageName1 asSymbol.
	repository commitWithMessage: 'Added IceGeneratedClassForTesting'.
	branch := repository branch.
	parent := branch commit parent.
	branch commit checkout: IceCheckoutAllPackages new.

	branch resetToCommit: parent.

	self assert: branch commit equals: parent
]
