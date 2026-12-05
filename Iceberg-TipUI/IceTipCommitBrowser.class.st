"
I'm a browser to commit changes to a repository.

(self onRepository: IceRepository registry anyOne) openWithSpec
"
Class {
	#name : 'IceTipCommitBrowser',
	#superclass : 'IceTipBrowser',
	#instVars : [
		'diffPanel',
		'commentPanel',
		'saveAction'
	],
	#category : 'Iceberg-TipUI-View-Commit',
	#package : 'Iceberg-TipUI',
	#tag : 'View-Commit'
}

{ #category : 'commands' }
IceTipCommitBrowser class >> buildGeneralCommandGroupWith: presenter for: aCommandGroup [

	{
		IceTipRefreshCommitCommand.
		IceTipSelectAllChangesCommand.
		IceTipUnselectAllChangesCommand }
		do: [ :each | aCommandGroup register: (each forSpecContext: presenter) ]
]

{ #category : 'commands' }
IceTipCommitBrowser class >> buildSelectionCommandGroupWith: presenter for: aCommandGroup [

	{ 	
		IceTipBrowseCommand.
		IceTipRevertChangeCommand.
	} 
	do: [ :each | aCommandGroup register: (each forSpecContext: presenter) ].
	
	aCommandGroup register: ((CmCommandGroup named: 'Edit') asSpecGroup
		beDisplayedAsGroup;
		register: (IceTipTreeExpandCommand forSpecContext: presenter);
		register: (IceTipTreeCollapseCommand forSpecContext: presenter);
		yourself).

]

{ #category : 'accessing' }
IceTipCommitBrowser class >> defaultPreferredExtent [
	^ (800@600)
]

{ #category : 'instance creation' }
IceTipCommitBrowser class >> onRepository: aRepository [

	^ self on: (IceTipWorkingCopyModel on: (IceTipRepositoryModel on: aRepository) workingCopy: aRepository workingCopy)
]

{ #category : 'actions' }
IceTipCommitBrowser >> accept [

	^ self doCommit
]

{ #category : 'accessing' }
IceTipCommitBrowser >> checkModifications: selectedItems ifEmpty: aBlock [

    selectedItems isEmpty ifTrue: [ 
        self inform: 'There is no modifications to commit.'.
        aBlock value ]
]

{ #category : 'accessing - ui' }
IceTipCommitBrowser >> commentPanel [

	^ commentPanel
]

{ #category : 'accessing - ui' }
IceTipCommitBrowser >> commentPanel: aSpPresenter [

	commentPanel := aSpPresenter
]

{ #category : 'layout' }
IceTipCommitBrowser >> defaultLayout [

	^ SpPanedLayout newTopToBottom
		  positionOfSlider: 66 percent;
		  add: diffPanel;
		  add: commentPanel;
		  yourself
]

{ #category : 'accessing - ui' }
IceTipCommitBrowser >> diffPanel [

	^ diffPanel
]

{ #category : 'accessing - ui' }
IceTipCommitBrowser >> diffPanel: aSpPresenter [

	diffPanel := aSpPresenter
]

{ #category : 'private' }
IceTipCommitBrowser >> diffToReferenceCommit [

	^ self workingCopyModel diffToReferenceCommit
]

{ #category : 'actions' }
IceTipCommitBrowser >> doCollapseSelection [

	diffPanel doCollapseSelection
]

{ #category : 'actions' }
IceTipCommitBrowser >> doCommit [

	| selectedItems message isPushing isSaving commitBlock cancelBlock |
	selectedItems := diffPanel selectedItems.
	
	"We can't commit empty modification"
	self checkModifications: selectedItems ifEmpty: [ ^ self ].
	
	message := commentPanel message.
	isPushing := commentPanel isPushing.
	isSaving := commentPanel isSaving.
	commentPanel commitButton enabled: false.
	commitBlock := [
		               self
			               doCommit: selectedItems
			               message: message
			               pushing: isPushing
			               saving: isSaving ].
	cancelBlock := [ self commentPanel commitButton enabled: true ].

	(IceTipCritiquesBeforeCommitBrowser
		 onApplication: self application
		 model: selectedItems
		 commitModel: self model
		 acceptBlock: commitBlock
		 cancelBlock: cancelBlock) openIfCritiques
]

{ #category : 'actions' }
IceTipCommitBrowser >> doCommit: aCollection message: aString pushing: pushingBoolean saving: savingBoolean [

	self workingCopyModel newCommitAction
		diff: self workingCopyModel diffToReferenceCommit;
		items: aCollection;
		message: aString;
		onSuccess: [
				self verifyNeedsRefreshOrClose.
				pushingBoolean ifTrue: [ (IceTipPushAction new repository: self repository) executeWithContext: self ].
				savingBoolean ifTrue: [ saveAction execute ] ];
		executeWithContext: self.
	commentPanel commitButton enabled: true
]

{ #category : 'actions' }
IceTipCommitBrowser >> doExpandSelection [
	
	diffPanel doExpandSelection
]

{ #category : 'initialization' }
IceTipCommitBrowser >> initialize [

	super initialize.
	saveAction := IceTipSaveImageAction new
		context: self;
		yourself
]

{ #category : 'initialization' }
IceTipCommitBrowser >> initializeAcceptShortcut [

	self
		addShortcutWith: [ :action | action 
			shortcutKey: $s actionModifier;
			action: [ self accept ] ].
		
	commentPanel commentText
		addShortcutWith: [ :action | action 
			shortcutKey: $s actionModifier;
			action: [ self accept ] ]
]

{ #category : 'initialization' }
IceTipCommitBrowser >> initializePresenters [

	diffPanel := self instantiate: IceTipDiffSelectingPanel on: self diffToReferenceCommit.
	diffPanel leftLabel: 'Repository'.
	diffPanel rightLabel: 'Working Copy'.
	
	commentPanel := self instantiate: IceTipCommentPanel on: self repositoryModel.
	commentPanel onCommit: [ self doCommit ].
	
	self initializeAcceptShortcut
]

{ #category : 'initialization' }
IceTipCommitBrowser >> initializeWindow: aWindow [

	super initializeWindow: aWindow.	
	aWindow addShortcutWith: [ :action | action 
		shortcutKey: $s actionModifier;
		action: [ self accept ] ].

]

{ #category : 'accessing - ui' }
IceTipCommitBrowser >> mainList [
	"Answer the presenter that is the main list of items of this browser."

	^ diffPanel iceNodesTree
]

{ #category : 'accessing - ui' }
IceTipCommitBrowser >> mainListActions: anActionGroup [
	"Answer the presenter that is the main list of items of this browser."

	^ diffPanel treeActions: anActionGroup
]

{ #category : 'accessing' }
IceTipCommitBrowser >> refresh [

	diffPanel refresh
]

{ #category : 'private' }
IceTipCommitBrowser >> refreshWhenRepository: ann [

	(self repository = ann repository)
		ifFalse: [ ^ self ].
	self model reset.
	self refresh
]

{ #category : 'accessing' }
IceTipCommitBrowser >> repository [
	
	^ self repositoryModel repository
]

{ #category : 'accessing' }
IceTipCommitBrowser >> saveAction: anAction [

	saveAction := anAction
]

{ #category : 'actions' }
IceTipCommitBrowser >> selectAllChanges [

	diffPanel selectAllItems
]

{ #category : 'initialization' }
IceTipCommitBrowser >> subscribeToAnnouncements [

	self announcer
		when: IceTipDiffRefreshed
		send: #refreshWhenRepository:
		to: self
]

{ #category : 'actions' }
IceTipCommitBrowser >> unselectAllChanges [

	diffPanel unselectAllItems
]

{ #category : 'private' }
IceTipCommitBrowser >> verifyNeedsRefreshOrClose [
	"Verifies if there are remaining changes to commit. 
	 In case there are none, close the window."

	self application informUser: 'Refreshing changes' during: [
		self model reset.
		diffPanel model reset ].

	diffPanel model isEmpty ifTrue: [ ^ self closeWindow ].
	self commentPanel clear.
	diffPanel basicRefresh
]

{ #category : 'initialization' }
IceTipCommitBrowser >> windowTitle [

	^ 'Commit on {1} branch {2}' format: { 
			  self repositoryModel name.
			  self repositoryModel branchName }
]

{ #category : 'accessing' }
IceTipCommitBrowser >> workingCopyModel [
	
	^ self model
]
