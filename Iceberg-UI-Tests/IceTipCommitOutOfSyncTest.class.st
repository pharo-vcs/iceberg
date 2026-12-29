Class {
	#name : 'IceTipCommitOutOfSyncTest',
	#superclass : 'IceAbstractTestCase',
	#instVars : [
		'presenter',
		'imageCommit',
		'externalCommit',
		'answers',
		'openedDialogs'
	],
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'asserting' }
IceTipCommitOutOfSyncTest >> assertHeadAdds: aCollection [
	"Check the methods that the commits after the one of the image add"

	| classNode |
	classNode := (self repository headCommit diffTo: imageCommit) tree / self packageName1 / self className.
	self assertCollection: (classNode children collect: [ :node | node key asSymbol ]) hasSameElements: aCollection
]

{ #category : 'asserting' }
IceTipCommitOutOfSyncTest >> assertNothingChanged [

	self assert: self repository headCommit equals: externalCommit.
	self assert: self workingCopy referenceCommit equals: imageCommit.
	self assertMethodExists: #local inClass: self className.
	self denyMethodExists: #external inClass: self className
]

{ #category : 'actions' }
IceTipCommitOutOfSyncTest >> choose: aCommandClass [

	answers at: SpSelectDialog put: [ :dialog |
		dialog
			selectItem: aCommandClass;
			accept ]
]

{ #category : 'accessing' }
IceTipCommitOutOfSyncTest >> className [

	^ 'IceGeneratedClassForTesting'
]

{ #category : 'actions' }
IceTipCommitOutOfSyncTest >> commit [
	"Answer the dialogs in place of the user. A dialog without answer is closed."

	SpWindowSimulateOpenModal
		value: [ :window |
			openedDialogs add: window presenter class.
			answers at: window presenter class ifPresent: [ :answer | answer value: window presenter ] ]
		during: [ presenter doCommit ]
]

{ #category : 'actions' }
IceTipCommitOutOfSyncTest >> nameBranch: aString [

	answers at: SpRequestDialog put: [ :dialog |
		dialog
			text: aString;
			accept ]
]

{ #category : 'running' }
IceTipCommitOutOfSyncTest >> newFixture [

	^ IceCleanWorkingCopyFixture inGit
]

{ #category : 'running' }
IceTipCommitOutOfSyncTest >> setUp [
	"The branch gets a commit from outside of the image, while the image holds the previous commit and a local change"

	super setUp.
	self workingCopy
		addPackageNamed: self packageName1;
		createClass: self className inPackage: self packageName1 asSymbol.
	imageCommit := self repository commitWithMessage: 'Commit of the image'.
	self workingCopy createMethod: 'external ^ 1' inClass: self className.
	externalCommit := self repository commitWithMessage: 'External commit'.
	self repository branch
		commit: imageCommit;
		checkout;
		commit: externalCommit.
	self workingCopy createMethod: 'local ^ 2' inClass: self className.

	openedDialogs := OrderedCollection new.
	answers := Dictionary new.
	answers at: SpConfirmDialog put: [ :dialog | dialog accept ].
	presenter := IceTipCommitBrowser onRepository: self repository.
	presenter open.
	presenter commentPanel commentText text: 'Local commit'
]

{ #category : 'running' }
IceTipCommitOutOfSyncTest >> tearDown [

	presenter ifNotNil: [ presenter window close ].
	super tearDown
]

{ #category : 'tests' }
IceTipCommitOutOfSyncTest >> testCancelTheDialogChangesNothing [

	self commit.

	self assertCollection: openedDialogs hasSameElements: { SpSelectDialog }.
	self assertNothingChanged
]

{ #category : 'tests' }
IceTipCommitOutOfSyncTest >> testCancelTheMergeChangesNothing [

	self choose: IceMergeWorkingCopyCommand.
	answers at: SpConfirmDialog put: [ :dialog | dialog cancel ].
	self commit.

	self assertNothingChanged
]

{ #category : 'tests' }
IceTipCommitOutOfSyncTest >> testCreateBranchCommitsAfterTheCommitOfTheImage [

	| originalBranch |
	originalBranch := self repository branch.
	self
		choose: IceCreateBranchCommand;
		nameBranch: 'local-changes';
		commit.

	self assert: self repository branch name equals: 'local-changes'.
	self assert: self repository headCommit parent equals: imageCommit.
	self assert: self workingCopy referenceCommit equals: self repository headCommit.
	self assertHeadAdds: #( #local ).
	self assert: originalBranch commit equals: externalCommit
]

{ #category : 'tests' }
IceTipCommitOutOfSyncTest >> testCreateBranchWithATakenNameChangesNothing [

	self
		choose: IceCreateBranchCommand;
		nameBranch: self repository branch name;
		commit.

	self assert: (openedDialogs includes: IceTipErrorDialogPresenter).
	self assertNothingChanged.
	self assert: presenter commentPanel commitButton isEnabled
]

{ #category : 'tests' }
IceTipCommitOutOfSyncTest >> testCreateBranchWithoutNameChangesNothing [

	self
		choose: IceCreateBranchCommand;
		commit.

	self assert: (openedDialogs includes: SpRequestDialog).
	self assertNothingChanged
]

{ #category : 'tests' }
IceTipCommitOutOfSyncTest >> testMergeCommitsTheLocalChangeAfterTheExternalOne [

	self
		choose: IceMergeWorkingCopyCommand;
		commit.

	self assert: self repository headCommit parent equals: externalCommit.
	self assert: self workingCopy referenceCommit equals: self repository headCommit.
	self assertHeadAdds: #( #external #local )
]

{ #category : 'tests' }
IceTipCommitOutOfSyncTest >> testMergeKeepsTheUncommittedFilesOfTheDisk [

	| file |
	file := self repository location / '.project'.
	file writeStreamDo: [ :stream |
		stream
			setToEnd;
			nextPutAll: 'edited outside' ].
	self
		choose: IceMergeWorkingCopyCommand;
		commit.

	self assert: self repository headCommit parent equals: externalCommit.
	self assert: (file contents endsWith: 'edited outside')
]

{ #category : 'tests' }
IceTipCommitOutOfSyncTest >> testMergeLoadsTheExternalChangeInTheImage [

	self
		choose: IceMergeWorkingCopyCommand;
		commit.

	self assertMethodExists: #external inClass: self className.
	self assertMethodExists: #local inClass: self className
]

{ #category : 'tests' }
IceTipCommitOutOfSyncTest >> testMergeWithABranchBehindTheImageInforms [

	[ externalCommit merge ] on: IceExperimentalFeature do: [ :warning | warning resume ].
	self repository branch commit: imageCommit.
	self
		choose: IceMergeWorkingCopyCommand;
		commit.

	self assert: (openedDialogs includes: SpInformDialog).
	self assert: self repository headCommit equals: imageCommit.
	self assert: self workingCopy referenceCommit equals: externalCommit
]
