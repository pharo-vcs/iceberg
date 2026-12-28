"
I test the commands of the merge window that change the code of the image, on two branches in conflict.

Unlike most Iceberg tests, I use the real working copy (IceWorkingCopy) and not a Ring one, since these commands load code in the image. I create my mock package in the image and remove it at the end of each test.
"
Class {
	#name : 'IceTipMergePresenterTest',
	#superclass : 'IceAbstractTestCase',
	#instVars : [
		'class',
		'presenter'
	],
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'running' }
IceTipMergePresenterTest >> checkoutNewBranch: aName from: aCommit [

	self repository createBranch: aName inCommit: aCommit.
	(self repository branchNamed: aName) checkout
]

{ #category : 'running' }
IceTipMergePresenterTest >> commit: aMessage [
	"The repository is not registered, so the system does not tell it that its package changed"

	(self workingCopy packageNamed: self packageName1) beDirty.
	^ self repository commitWithMessage: aMessage
]

{ #category : 'running' }
IceTipMergePresenterTest >> compile: sources [

	sources do: [ :source | class compile: source classified: 'accessing' ]
]

{ #category : 'running' }
IceTipMergePresenterTest >> defineClassWithSlots: slots [

	class := self class classInstaller make: [ :builder |
		         builder
			         name: #IcebergMockMergedClass;
			         slots: slots;
			         package: self packageName1 ]
]

{ #category : 'actions' }
IceTipMergePresenterTest >> execute: aCommandName [
	"A disabled command does nothing when it is executed"

	| command |
	command := presenter changesTreeActions allCommands detect: [ :each | each name = aCommandName ].
	self assert: command canBeExecuted.
	command execute
]

{ #category : 'running' }
IceTipMergePresenterTest >> newFixture [

	^ IceBasicRepositoryFixture inGit
]

{ #category : 'actions' }
IceTipMergePresenterTest >> selectRow: aKey [
	"Select the class or the method with this name in the tree of changes"

	| node |
	node := presenter merger mergeTree
		        firstNodeSuchThat: [ :each | each key = aKey ]
		        ifNone: [ self fail: aKey , ' is not in the tree' ].
	(presenter readSlotNamed: #changesTree) selectItem: node
]

{ #category : 'running' }
IceTipMergePresenterTest >> setUp [
	"The image holds our branch. In both branches, the class has another slot and #changed another source. Only the incoming branch adds #added, and it removes #removed that our branch changed."

	| base incoming |
	super setUp.
	self repository workingCopy: (IceWorkingCopy repository: self repository).
	self defineClassWithSlots: #(  ).
	self compile: #( 'changed ^ 0' 'removed ^ 0' ).
	self workingCopy addPackageNamed: self packageName1.
	base := self commit: 'Base'.

	self checkoutNewBranch: 'incoming' from: base.
	self defineClassWithSlots: #( incoming ).
	self compile: #( 'changed ^ 2' 'added ^ 2' ).
	class removeSelector: #removed.
	incoming := self commit: 'Incoming'.

	self checkoutNewBranch: 'ours' from: base.
	self defineClassWithSlots: #( ours ).
	self compile: #( 'changed ^ 1' 'removed ^ 1' ).
	self commit: 'Ours'.

	presenter := IceTipMergePresenter forMerger: (IceMerge new
		              repository: self repository;
		              mergeCommit: incoming;
		              calculateChanges;
		              yourself)
]

{ #category : 'running' }
IceTipMergePresenterTest >> tearDown [

	self packageOrganizer removePackage: self packageName1.
	super tearDown
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testInstallAndRevertAddedMethod [

	self selectRow: #added.
	self execute: 'Install incoming version'.
	self assert: (class >> #added) sourceCode equals: 'added ^ 2'.

	self execute: 'Revert change'.
	self deny: (class includesSelector: #added)
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testInstallAndRevertChangedClass [
	"The menu offers the install only on methods"

	self selectRow: class name.
	presenter installIncomingVersion.
	self assert: class slotNames equals: #( incoming ).

	self execute: 'Revert change'.
	self assert: class slotNames equals: #( ours )
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testInstallAndRevertChangedMethod [

	self selectRow: #changed.
	self execute: 'Install incoming version'.
	self assert: (class >> #changed) sourceCode equals: 'changed ^ 2'.

	self execute: 'Revert change'.
	self assert: (class >> #changed) sourceCode equals: 'changed ^ 1'
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testInstallAndRevertRemovedMethod [

	self selectRow: #removed.
	self execute: 'Install incoming version'.
	self deny: (class includesSelector: #removed).

	self execute: 'Revert change'.
	self assert: (class >> #removed) sourceCode equals: 'removed ^ 1'
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testRevertAddedMethodThatIsNotLoaded [

	self selectRow: #added.
	self execute: 'Revert change'.
	self deny: (class includesSelector: #added)
]
