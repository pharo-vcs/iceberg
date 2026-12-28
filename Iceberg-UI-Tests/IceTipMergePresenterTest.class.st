"
I test the commands of the merge window that change the code of the image, on two branches in conflict.

Unlike most Iceberg tests, I use the real working copy (IceWorkingCopy) and not a Ring one, since these commands load code in the image. I create my mock package in the image and remove it at the end of each test.
"
Class {
	#name : 'IceTipMergePresenterTest',
	#superclass : 'IceAbstractTestCase',
	#instVars : [
		'class',
		'presenter',
		'base'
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
	"The repository is not registered, so the system does not tell it that its packages changed"

	self workingCopy packages do: [ :each | each beDirty ].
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

{ #category : 'running' }
IceTipMergePresenterTest >> openMergeOf: incomingBlock into: oursBlock [
	"Each block changes the code of the base commit in its own branch. The image then holds our branch."

	| incoming |
	self checkoutNewBranch: 'incoming' from: base.
	incomingBlock value.
	incoming := self commit: 'Incoming'.

	self checkoutNewBranch: 'ours' from: base.
	oursBlock value.
	self commit: 'Ours'.

	presenter := IceTipMergePresenter forMerger: (IceMerge new
		              repository: self repository;
		              mergeCommit: incoming;
		              calculateChanges;
		              yourself)
]

{ #category : 'running' }
IceTipMergePresenterTest >> openMergeOfPackageThatIsNotLoaded [
	"The incoming branch changes a second package: a method of its class, and its extension of the class of the first package"

	| other |
	other := self class classInstaller make: [ :builder |
		         builder
			         name: #IcebergMockOtherClass;
			         package: self packageName2 ].
	other compile: 'other ^ 0' classified: 'accessing'.
	class compile: 'extension ^ 0' classified: '*' , self packageName2.
	self workingCopy addPackageNamed: self packageName2.
	base := self commit: 'Second package'.

	self
		openMergeOf: [
			other addInstVarNamed: 'incoming'.
			other compile: 'other ^ 2' classified: 'accessing'.
			class compile: 'extension ^ 2' classified: '*' , self packageName2 ]
		into: [ self compile: #( 'changed ^ 1' ) ].
	self workingCopy unloadPackageNamed: self packageName2
]

{ #category : 'running' }
IceTipMergePresenterTest >> openMergeWithConflicts [
	"In both branches, the class has another slot and #changed another source. Only the incoming branch adds #added, and it removes #removed that our branch changed."

	self
		openMergeOf: [
			self defineClassWithSlots: #( incoming ).
			self compile: #( 'changed ^ 2' 'added ^ 2' ).
			class removeSelector: #removed ]
		into: [
			self defineClassWithSlots: #( ours ).
			self compile: #( 'changed ^ 1' 'removed ^ 1' ) ]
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

	super setUp.
	self repository workingCopy: (IceWorkingCopy repository: self repository).
	self defineClassWithSlots: #(  ).
	self compile: #( 'changed ^ 0' 'removed ^ 0' ).
	self workingCopy addPackageNamed: self packageName1.
	base := self commit: 'Base'
]

{ #category : 'running' }
IceTipMergePresenterTest >> tearDown [

	self packageOrganizer removePackage: self packageName2.
	self packageOrganizer removePackage: self packageName1.
	super tearDown
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testInstallAndRevertAddedMethod [

	self openMergeWithConflicts.
	self selectRow: #added.
	self execute: 'Install incoming version'.
	self assert: (class >> #added) sourceCode equals: 'added ^ 2'.

	self execute: 'Revert change'.
	self deny: (class includesSelector: #added)
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testInstallAndRevertChangedClass [
	"The menu offers the install only on methods"

	self openMergeWithConflicts.
	self selectRow: class name.
	presenter installIncomingVersion.
	self assert: class slotNames equals: #( incoming ).

	self execute: 'Revert change'.
	self assert: class slotNames equals: #( ours )
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testInstallAndRevertChangedMethod [

	self openMergeWithConflicts.
	self selectRow: #changed.
	self execute: 'Install incoming version'.
	self assert: (class >> #changed) sourceCode equals: 'changed ^ 2'.

	self execute: 'Revert change'.
	self assert: (class >> #changed) sourceCode equals: 'changed ^ 1'
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testInstallAndRevertRemovedMethod [

	self openMergeWithConflicts.
	self selectRow: #removed.
	self execute: 'Install incoming version'.
	self deny: (class includesSelector: #removed).

	self execute: 'Revert change'.
	self assert: (class >> #removed) sourceCode equals: 'removed ^ 1'
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testInstallInPackageThatIsNotLoaded [
	"Loading one method would make the package look loaded, and the next commit would remove the rest of it"

	self openMergeOfPackageThatIsNotLoaded.
	self selectRow: #extension.
	self execute: 'Install incoming version'.
	self deny: (self workingCopy isLoadedPackageNamed: self packageName2)
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testMenuOfClassThatIsNotLoaded [
	"The menu asks each command whether it is enabled before it opens"

	| browse |
	self openMergeOfPackageThatIsNotLoaded.
	self selectRow: #IcebergMockOtherClass.
	browse := presenter changesTreeActions allCommands detect: [ :each | each name = 'Browse' ].
	self deny: browse canBeExecuted
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testRevertAddedMethodThatIsNotLoaded [

	self openMergeWithConflicts.
	self selectRow: #added.
	self execute: 'Revert change'.
	self deny: (class includesSelector: #added)
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testRevertChangeMadeInBothBranches [

	| change |
	change := [
		          self compile: #( 'changed ^ 1' 'added ^ 1' ).
		          class removeSelector: #removed ].
	self openMergeOf: change into: change.

	#( changed added removed ) do: [ :selector |
		self selectRow: selector.
		self execute: 'Revert change' ].
	self assert: (class >> #changed) sourceCode equals: 'changed ^ 1'.
	self assert: (class >> #added) sourceCode equals: 'added ^ 1'.
	self deny: (class includesSelector: #removed)
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testRevertClassChangedOnlyInOurBranch [

	self openMergeOf: [ self compile: #( 'changed ^ 2' ) ] into: [ self defineClassWithSlots: #( ours ) ].
	self selectRow: class name.
	self execute: 'Revert change'.
	self assert: class slotNames equals: #( ours )
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testRevertClassSideKeepsOurInstanceSide [
	"The class side has no definition of its own: loading it also loads the instance side"

	self openMergeOf: [ class class addInstVarNamed: 'incoming' ] into: [ self defineClassWithSlots: #( ours ) ].
	self selectRow: class class name.
	presenter installIncomingVersion.
	self assert: class class slotNames equals: #( incoming ).

	self execute: 'Revert change'.
	self assertEmpty: class class slotNames.
	self assert: class slotNames equals: #( ours )
]

{ #category : 'tests' }
IceTipMergePresenterTest >> testRevertInPackageThatIsNotLoaded [

	self openMergeOfPackageThatIsNotLoaded.
	{
		#IcebergMockOtherClass.
		#other.
		#extension.
		self packageName2 } do: [ :key |
			self selectRow: key.
			self execute: 'Revert change'.
			self deny: (self workingCopy isLoadedPackageNamed: self packageName2) ]
]
