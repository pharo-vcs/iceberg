Class {
	#name : 'IceTipCommitBrowserTest',
	#superclass : 'IceAbstractTestCase',
	#instVars : [
		'presenter',
		'saveMock'
	],
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'testing' }
IceTipCommitBrowserTest class >> isAbstract [
	^ self name = #IceTipCommitBrowserTest
]

{ #category : 'running' }
IceTipCommitBrowserTest >> setUp [

	super setUp.
	
	self repository workingCopy addPackageNamed: self packageName1.
	
	self repository workingCopy
		createClass: 'TestClass2'
		inPackage: self packageName1 asSymbol.
	
	self repository workingCopy
		createMethod: 'm1 ^42'
		inClass: 'TestClass2'.
	
	presenter := IceTipCommitBrowser onRepository: self repository.
	saveMock := IceTipMockSaveImageAction new.
	presenter saveAction: saveMock.
	presenter open.
	presenter commentPanel commentText text: 'my super commit message'
]

{ #category : 'running' }
IceTipCommitBrowserTest >> tearDown [

	presenter ifNotNil: [ presenter window close ].
	super tearDown 
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testAcceptShortcutInCommentBoxTriggersCommit [
	| oldStatus |
	
	oldStatus := presenter commentPanel isSaving.
	presenter commentPanel saveOnCommit: true.
	
	[
		self assert: saveMock timesExecuted equals: 0.
		presenter commentPanel commentText adapter 
			keyDown: $s asciiValue 
			shift: false 
			meta: true
			control: false
			option: false.
		self assert: saveMock timesExecuted equals: 1 ]
	ensure: [
		presenter commentPanel saveOnCommit: oldStatus ]
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testFixesField [
	self
		assert: presenter commentPanel fixesField class
		equals: SpNumberInputFieldPresenter.
	self
		assert: presenter commentPanel message
		equals: 'my super commit message'.
	presenter commentPanel fixesField number: 123456.
	
	self
		assert: presenter commentPanel message
		equals:
			'my super commit message
Fixes #123456'.
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testHasCommentPanelWithSavingSettings [
	| previousState |
	
	self assert: presenter commentPanel class equals: IceTipCommentPanel.
	self
		assert: presenter commentPanel isSaving 
		equals: IceTipCommitSettings saveImageOnCommit.
	previousState := presenter commentPanel isSaving.
	[
		presenter commentPanel saveOnCommit: presenter commentPanel isSaving not.
		self
			assert: previousState
			equals: IceTipCommitSettings saveImageOnCommit not ]
	ensure: [ 
		presenter commentPanel saveOnCommit: previousState ]
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testHasDiffPanel [
	self
		assert: presenter diffPanel class equals: IceTipDiffSelectingPanel 
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testIsAutomaticallySavingWhenChecked [
	| previousState|
	
	previousState := presenter commentPanel isSaving.
	presenter commentPanel saveOnCommit: true.
	[
		presenter doCommit.
		self assert: saveMock timesExecuted equals: 1 ]
	ensure: [
		presenter commentPanel saveOnCommit: previousState ]
	
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testIsCommittingCheckedItems [
	| diffTree |

	presenter doCommit.
	diffTree := self workingCopy repository branch commit diffToParent	tree.
	self assert: (diffTree / self packageName1) children size equals: 2.
	self assert: (diffTree / self packageName1) value isNoModification.
	self
		assert: (diffTree / self packageName1 / 'TestClass2') value isAddition.
	self
		assert:
			(diffTree / self packageName1 / 'TestClass2') value definition
				isClassDefinition.
	self
		assert: (diffTree / self packageName1 / 'TestClass2') children size
		equals: 1.
	self
		assert: (diffTree / self packageName1 / 'TestClass2' / 'm1') value isAddition.
	self
		assert:
			(diffTree / self packageName1 / 'TestClass2' / 'm1') value definition
				isMethodDefinition
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testIsCommittingWithTheRightMessage [
	presenter doCommit.
	self
		assert: self repository branch commit comment
		equals: 'my super commit message'
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testIsNotAutomaticallySavingWhenNotChecked [
	| previousState |
	
	previousState := presenter commentPanel isSaving.
	presenter commentPanel saveOnCommit: false.
	[
		presenter doCommit.
		self assert: saveMock  timesExecuted equals: 0 ]
	ensure: [ 
		presenter commentPanel saveOnCommit: previousState ]
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testIsNotCommittingUncheckedItems [
	| diffTree |
	presenter diffPanel selectedItems
		remove:
			((presenter diffPanel selectedItems asOrderedCollection
				select: [ :node | node value description = #m1 ]) at: 1 ).
	presenter doCommit.
	diffTree := self workingCopy repository branch commit diffToParent
		tree.
	self assert: (diffTree / self packageName1) children size equals: 2.
	self assert: (diffTree / self packageName1) value isNoModification.
	self
		assert: (diffTree / self packageName1 / 'TestClass2') value isAddition.
	self
		assert:
			(diffTree / self packageName1 / 'TestClass2') value definition
				isClassDefinition.
	self
		assert: (diffTree / self packageName1 / 'TestClass2') children size
		equals: 0
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testRefreshKeepingSelectionDoesNotCheckOtherChanges [
	"m1 was unchecked by the user, and m2 was not there when the user selected the changes"

	| panel shownNames |
	panel := presenter diffPanel.
	panel deactivateItem: (panel selectedItems detect: [ :node | node value description = #m1 ]).
	self workingCopy createMethod: 'm2 ^ 1' inClass: 'TestClass2'.

	presenter refreshKeepingSelection.

	shownNames := panel model tree allChildren collect: [ :node | node value description ].
	self assert: (shownNames includesAll: #( m1 m2 )).
	self denyEmpty: panel selectedItems.
	self deny: (panel selectedItems anySatisfy: [ :node | #( m1 m2 ) includes: node value description ])
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testRefreshKeepingSelectionShowsTheCurrentCode [

	| method |
	self workingCopy createMethod: 'm1 ^ 43' inClass: 'TestClass2'.

	presenter refreshKeepingSelection.

	method := presenter diffPanel selectedItems detect: [ :node | node value description = #m1 ].
	self assert: (method value definition sourceCode includesSubstring: '43')
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testRefreshingCritiquesRefreshesTheDiff [

	| refreshed dialog |
	refreshed := false.
	dialog := IceTipCritiquesBeforeCommitBrowser
		          onApplication: presenter application
		          model: presenter diffPanel selectedItems
		          commitModel: presenter model
		          acceptBlock: [ ]
		          cancelBlock: [ ].
	dialog onRefresh: [ refreshed := true ].

	dialog refreshCritiques.

	self assert: refreshed
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testSelectAllSelectsEveryChange [

	| changes |
	changes := Set new.
	presenter diffPanel model treeRoots do: [ :root |
		root withAllChildrenDo: [ :each | changes add: each ] ].
	(IceTipUnselectAllChangesCommand forSpecContext: presenter) execute.

	(IceTipSelectAllChangesCommand forSpecContext: presenter) execute.

	self assert: presenter diffPanel selectedItems asSet equals: changes
]

{ #category : 'tests' }
IceTipCommitBrowserTest >> testUnselectAllLeavesNoChangeSelected [

	self deny: presenter diffPanel selectedItems isEmpty.

	(IceTipUnselectAllChangesCommand forSpecContext: presenter) execute.

	self assert: presenter diffPanel selectedItems isEmpty
]
