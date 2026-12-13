"
I check that committing the changes selected in a diff (`IceDiff>>#copyWithOnly:`, as the commit browser does with its checked nodes) commits what was selected, and never creates an empty commit.

## Design Rationale

- In a diff tree, the package and class nodes above a changed method carry no change of their own (`IceNoModification`): they only group the method. When the user checks such a container but unchecks everything below it, the selection holds no change, and committing it must signal `IceNothingToCommit` instead of creating a ghost commit.
- My fixture holds a package with a class, and a new method in that class that is not committed yet.
"
Class {
	#name : 'IceCommitSelectedChangesTest',
	#superclass : 'TestCase',
	#instVars : [
		'fixture',
		'diff'
	],
	#category : 'Iceberg-Tests-Changes',
	#package : 'Iceberg-Tests',
	#tag : 'Changes'
}

{ #category : 'accessing' }
IceCommitSelectedChangesTest >> nodeNamed: aName [

	^ diff tree allChildren detect: [ :each | each value definition name = aName ]
]

{ #category : 'accessing' }
IceCommitSelectedChangesTest >> repository [

	^ fixture repository
]

{ #category : 'running' }
IceCommitSelectedChangesTest >> setUp [

	super setUp.
	fixture := IceSinglePackageFixture inGit.
	fixture packageName1: 'IceSelectedChangesPackage'.
	fixture setUp.
	self workingCopy createClass: 'IceSelectedChangesClass' inPackage: #IceSelectedChangesPackage.
	self repository commitWithMessage: 'Add a class'.
	self workingCopy createMethod: 'foo ^ 1' inClass: 'IceSelectedChangesClass'.
	diff := self workingCopy diffToReferenceCommit
]

{ #category : 'running' }
IceCommitSelectedChangesTest >> tearDown [

	fixture tearDown.
	super tearDown
]

{ #category : 'tests' }
IceCommitSelectedChangesTest >> testCommittingASelectedChangeChangedSinceCommitsItsCurrentVersion [
	"The commit browser keeps the nodes the user checked, while the code can change before the commit, for example when fixing critiques. The commit takes a new diff, where the checked changes must still be found."

	| selectedNode |
	selectedNode := self nodeNamed: #foo.
	self workingCopy createMethod: 'foo ^ 2' inClass: 'IceSelectedChangesClass'.

	self workingCopy commitChanges: (self workingCopy diffToReferenceCommit copyWithOnly: { selectedNode }) withMessage: 'Add foo'.

	self assertEmpty: self workingCopy diffToReferenceCommit
]

{ #category : 'tests' }
IceCommitSelectedChangesTest >> testCommittingASelectedChangeCreatesACommit [

	| parent |
	parent := self repository headCommit.

	self workingCopy commitChanges: (diff copyWithOnly: { (self nodeNamed: #foo) }) withMessage: 'Add foo'.

	self deny: self repository headCommit equals: parent
]

{ #category : 'tests' }
IceCommitSelectedChangesTest >> testCommittingASelectedModificationRemovedSinceCommitsTheRemoval [
	"The commit takes the current version of what is checked. An autofix can remove a method, so the removal is what must be committed."

	| selectedNode |
	self repository commitWithMessage: 'Add foo'.
	self workingCopy createMethod: 'foo ^ 2' inClass: 'IceSelectedChangesClass'.
	diff := self workingCopy diffToReferenceCommit.
	selectedNode := self nodeNamed: #foo.
	self workingCopy removeMethod: 'foo' fromClass: 'IceSelectedChangesClass'.

	self workingCopy commitChanges: (self workingCopy diffToReferenceCommit copyWithOnly: { selectedNode }) withMessage: 'Remove foo'.

	diff := self repository headCommit diffToParent.
	self assert: (self nodeNamed: #foo) value isRemoval.
	self assertEmpty: self workingCopy diffToReferenceCommit
]

{ #category : 'tests - errors' }
IceCommitSelectedChangesTest >> testCommittingOnlyContainersRaisesNothingToCommit [

	self
		should: [
			self workingCopy
				commitChanges: (diff copyWithOnly: { (self nodeNamed: #IceSelectedChangesPackage) })
				withMessage: 'Ghost commit' ]
		raise: IceNothingToCommit
]

{ #category : 'tests' }
IceCommitSelectedChangesTest >> testSelectingAChangeKeepsItsContainers [

	| selection |
	selection := diff copyWithOnly: {
		             (self nodeNamed: #IceSelectedChangesPackage).
		             (self nodeNamed: #IceSelectedChangesClass).
		             (self nodeNamed: #foo) }.

	self
		assert: (selection tree allChildren collect: [ :each | each value definition name ] as: Array)
		equals: #( #IceSelectedChangesPackage #IceSelectedChangesClass #foo )
]

{ #category : 'tests' }
IceCommitSelectedChangesTest >> testSelectingOnlyContainersKeepsNoChange [

	| selection |
	selection := diff copyWithOnly: {
		             (self nodeNamed: #IceSelectedChangesPackage).
		             (self nodeNamed: #IceSelectedChangesClass) }.

	self assert: selection isEmpty
]

{ #category : 'accessing' }
IceCommitSelectedChangesTest >> workingCopy [

	^ self repository workingCopy
]
