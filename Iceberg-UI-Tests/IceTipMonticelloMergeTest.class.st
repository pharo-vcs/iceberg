"
I test the merge window on a merge of Monticello.

I create a small package in the image, and an incoming version of it. The merge asks the user with an `MCMergeResolutionRequest`, whose window is not shown: a block of the test answers it. For example, this merges the only conflict with the code of the incoming version:

	self mergeDoing: [
		self execute: 'Use incoming version'.
		mergeButton click ]

Each version is kept in memory, and the package is removed at the end of each test.
"
Class {
	#name : 'IceTipMonticelloMergeTest',
	#superclass : 'TestCase',
	#instVars : [
		'class',
		'workingCopy',
		'incoming',
		'presenter',
		'mergeButton'
	],
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'running' }
IceTipMonticelloMergeTest >> compile: sources [

	sources do: [ :source | class compile: source classified: 'accessing' ]
]

{ #category : 'running' }
IceTipMonticelloMergeTest >> defineClassWithSlots: slots [

	class := self class classInstaller make: [ :builder |
		         builder
			         name: #IcebergMockMonticelloClass;
			         slots: slots;
			         package: self packageName ]
]

{ #category : 'actions' }
IceTipMonticelloMergeTest >> execute: aCommandName [
	"A disabled command does nothing when it is executed"

	| command |
	command := presenter changesTreeActions allCommands detect: [ :each | each name = aCommandName ].
	self assert: command canBeExecuted.
	command execute
]

{ #category : 'actions' }
IceTipMonticelloMergeTest >> mergeDoing: aBlock [
	"Merge the incoming version, and evaluate aBlock instead of showing the window. Answer whether the code was merged."

	^ SpWindowSimulateOpenModal
		  value: [ :window |
			  presenter := window presenter.
			  mergeButton := window defaultButton.
			  aBlock value ]
		  during: [
			  MCVersionMerger new
				  addVersion: incoming;
				  merge ]
]

{ #category : 'accessing' }
IceTipMonticelloMergeTest >> packageName [

	^ 'IcebergMockMonticelloPackage'
]

{ #category : 'running' }
IceTipMonticelloMergeTest >> prepareMergeOf: incomingBlock into: currentBlock [
	"Each block changes the code of the same version. The image then holds the current code."

	| base |
	base := self saveVersion.
	incomingBlock value.
	incoming := self saveVersion.
	base load.
	currentBlock value
]

{ #category : 'running' }
IceTipMonticelloMergeTest >> prepareMergeWithOneConflict [
	"Only #changed is in conflict. The incoming version also adds #added and removes #removed."

	self
		prepareMergeOf: [
			self compile: #( 'changed ^ 2' 'added ^ 2' ).
			class removeSelector: #removed ]
		into: [ self compile: #( 'changed ^ 1' ) ]
]

{ #category : 'running' }
IceTipMonticelloMergeTest >> runCase [
	"Loading a version adds it to the cache, which is a directory of the disk"

	MCCacheRepository uniqueInstance useDirectory: FileSystem memory / 'test' during: [ super runCase ]
]

{ #category : 'running' }
IceTipMonticelloMergeTest >> saveVersion [
	"The merge looks for the common ancestor of both versions in the repository"

	| repository version |
	repository := workingCopy repositoryGroup repositories first.
	version := workingCopy newVersionWithName: (workingCopy uniqueVersionNameIn: repository) message: '' in: repository.
	repository storeVersion: version.
	^ version
]

{ #category : 'actions' }
IceTipMonticelloMergeTest >> selectRow: aDescription [

	| node |
	node := presenter changes detect: [ :each | each description = aDescription ].
	(presenter readSlotNamed: #changesTree) selectItem: node
]

{ #category : 'running' }
IceTipMonticelloMergeTest >> setUp [

	super setUp.
	self defineClassWithSlots: #(  ).
	self compile: #( 'changed ^ 0' 'removed ^ 0' ).
	workingCopy := MCWorkingCopy ensureForPackage: (MCPackage named: self packageName).
	workingCopy repositoryGroup: (MCRepositoryGroup new
		 disableCache;
		 addRepository: MCDictionaryRepository new;
		 yourself)
]

{ #category : 'running' }
IceTipMonticelloMergeTest >> tearDown [

	workingCopy unregister.
	self packageOrganizer removePackage: self packageName.
	super tearDown
]

{ #category : 'tests' }
IceTipMonticelloMergeTest >> testCancelKeepsTheImage [

	| merged |
	self prepareMergeWithOneConflict.
	merged := self mergeDoing: [ self execute: 'Use incoming version' ].

	self deny: merged.
	self assert: (class >> #changed) sourceCode equals: 'changed ^ 1'.
	self deny: (class includesSelector: #added).
	self assert: (class >> #removed) sourceCode equals: 'removed ^ 0'
]

{ #category : 'tests' }
IceTipMonticelloMergeTest >> testInstallAndRevertChanges [

	self prepareMergeWithOneConflict.
	self mergeDoing: [
		self selectRow: 'IcebergMockMonticelloClass>>changed'.
		self execute: 'Install incoming version'.
		self assert: (class >> #changed) sourceCode equals: 'changed ^ 2'.
		self execute: 'Revert change'.
		self assert: (class >> #changed) sourceCode equals: 'changed ^ 1'.

		self selectRow: 'IcebergMockMonticelloClass>>added'.
		self execute: 'Install incoming version'.
		self assert: (class >> #added) sourceCode equals: 'added ^ 2'.
		self execute: 'Revert change'.
		self deny: (class includesSelector: #added).

		self selectRow: 'IcebergMockMonticelloClass>>removed'.
		self execute: 'Install incoming version'.
		self deny: (class includesSelector: #removed).
		self execute: 'Revert change'.
		self assert: (class >> #removed) sourceCode equals: 'removed ^ 0' ]
]

{ #category : 'tests' }
IceTipMonticelloMergeTest >> testMarkAsConflict [

	self prepareMergeWithOneConflict.
	self mergeDoing: [
		self execute: 'Use incoming version'.
		self assert: mergeButton isEnabled.
		self execute: 'Mark as conflict'.
		self assert: presenter merger unresolvedConflictCount equals: 1.
		self deny: mergeButton isEnabled ]
]

{ #category : 'tests' }
IceTipMonticelloMergeTest >> testMergeWithClassConflict [

	| operation |
	self prepareMergeOf: [ self defineClassWithSlots: #( incoming ) ] into: [ self defineClassWithSlots: #( current ) ].
	self mergeDoing: [
		operation := (presenter changes detect: [ :each | each description = 'IcebergMockMonticelloClass' ]) value.
		self assert: (operation leftContents includesSubstring: 'incoming').
		self assert: (operation rightContents includesSubstring: 'current').
		self execute: 'Use incoming version'.
		mergeButton click ].

	self assert: class slotNames equals: #( incoming )
]

{ #category : 'tests' }
IceTipMonticelloMergeTest >> testMergeWithCurrentVersion [

	| merged |
	self prepareMergeWithOneConflict.
	merged := self mergeDoing: [
		          self execute: 'Keep current version'.
		          self assert: presenter merger unresolvedConflictCount equals: 0.
		          mergeButton click ].

	self assert: merged.
	self assert: (class >> #changed) sourceCode equals: 'changed ^ 1'.
	self assert: (class >> #added) sourceCode equals: 'added ^ 2'.
	self deny: (class includesSelector: #removed)
]

{ #category : 'tests' }
IceTipMonticelloMergeTest >> testMergeWithIncomingVersion [

	| merged |
	self prepareMergeWithOneConflict.
	merged := self mergeDoing: [
		          self assert: presenter merger unresolvedConflictCount equals: 1.
		          self deny: mergeButton isEnabled.
		          "The window opens on the first conflict"
		          self execute: 'Use incoming version'.
		          self assert: presenter merger unresolvedConflictCount equals: 0.
		          mergeButton click ].

	self assert: merged.
	self assert: (class >> #changed) sourceCode equals: 'changed ^ 2'.
	self assert: (class >> #added) sourceCode equals: 'added ^ 2'.
	self deny: (class includesSelector: #removed)
]

{ #category : 'tests' }
IceTipMonticelloMergeTest >> testMergeWithoutConflicts [
	"Monticello asks the user for these merges too"

	self prepareMergeOf: [ self compile: #( 'changed ^ 2' ) ] into: [ self compile: #( 'added ^ 1' ) ].
	self assert: (self mergeDoing: [ mergeButton click ]).

	self assert: (class >> #changed) sourceCode equals: 'changed ^ 2'.
	self assert: (class >> #added) sourceCode equals: 'added ^ 1'
]

{ #category : 'tests' }
IceTipMonticelloMergeTest >> testShowClassTraitOfOldVersion [
	"An old version keeps the class side of a trait in a definition of its own"

	| definition |
	definition := (MCClassTraitDefinition baseTraitName: 'TIcebergMockMonticelloTrait')
		              classTraitComposition: 'TIcebergMockOtherTrait classTrait';
		              yourself.
	self prepareMergeWithOneConflict.
	incoming := MCVersion
		            package: incoming package
		            info: incoming info
		            snapshot: (MCSnapshot fromDefinitions: (incoming snapshot definitions copyWith: definition)).
	self mergeDoing: [
		self selectRow: 'TIcebergMockMonticelloTrait classTrait'.
		self assert: (presenter readSlotNamed: #changesTree) selectedItem value leftContents equals: definition definitionString ]
]
