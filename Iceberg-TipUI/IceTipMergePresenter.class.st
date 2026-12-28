"
I am a browser to resolve merge conflicts in Iceberg.

For now I only allow to select incoming or current versions of the conflicting elements. 
In the future it would be nice to add the support to be able to produce a 3rd version of the elements mixing both with a code presenter, but this is not yet supported.
"
Class {
	#name : 'IceTipMergePresenter',
	#superclass : 'StPresenter',
	#instVars : [
		'merger',
		'changesTree',
		'diff',
		'code',
		'toolbar',
		'mergeButton',
		'conflictsButton'
	],
	#category : 'Iceberg-TipUI-View-Merge',
	#package : 'Iceberg-TipUI',
	#tag : 'View-Merge'
}

{ #category : 'accessing' }
IceTipMergePresenter class >> defaultPreferredExtent [

	^ (900 @ 600) scaledByDisplayScaleFactor
]

{ #category : 'instance creation' }
IceTipMergePresenter class >> forMerger: anIceMerge [

	^ self on: anIceMerge
]

{ #category : 'accessing' }
IceTipMergePresenter >> changes [
	"Answer the changes tree roots."

	^ merger mergeTree children
]

{ #category : 'actions' }
IceTipMergePresenter >> changesTreeActions [

	^ SpActionGroup new
		  addGroupWith: [ :aGroup |
			  aGroup
				  beDisplayedAsGroup;
				  addActionWith: [ :action |
					  action
						  name: 'Browse';
						  iconName: #browse;
						  description: 'Browse the selected class or method.';
						  shortcutKey: $b actionModifier;
						  action: [ (Smalltalk tools toolNamed: #browser) openOnClass: self selectedClass selector: self selectedMethodSelector ];
						  actionEnabled: [ self selectedClass isNotNil ] ];
				  addActionWith: [ :action |
					  action
						  name: 'Browse senders';
						  iconName: #search;
						  description: 'Browse the senders of the selected method.';
						  shortcutKey: $n actionModifier;
						  action: [ self systemNavigation browseAllSendersOf: self selectedMethodSelector ];
						  actionEnabled: [ self selectedMethod isNotNil ] ];
				  addActionWith: [ :action |
					  action
						  name: 'Browse implementors';
						  iconName: #search;
						  description: 'Browse the implementors of the selected method.';
						  shortcutKey: $m actionModifier;
						  action: [ self systemNavigation browseAllImplementorsOf: self selectedMethodSelector ];
						  actionEnabled: [ self selectedMethod isNotNil ] ];
				  addActionWith: [ :action |
					  action
						  name: 'Versions';
						  iconName: #history;
						  description: 'Show local method versions.';
						  shortcutKey: $v actionModifier;
						  action: [ (Smalltalk tools toolNamed: #versionBrowser) browseVersionsForClass: self selectedClass selector: self selectedMethodSelector ];
						  actionEnabled: [ self selectedMethod isNotNil ] ];
				  yourself ];
		  addGroupWith: [ :aGroup |
			  aGroup
				  beDisplayedAsGroup;
				  addActionWith: [ :action |
					  action
						  name: 'Install incoming version';
						  iconName: #smallUpdate;
						  description: 'Install the version been merged in the image.';
						  action: [ self installIncomingVersion ];
						  actionEnabled: [ self selectedMethod isNotNil ] ];
				  addActionWith: [ :action |
					  action
						  name: 'Revert change';
						  iconName: #cancel;
						  description: 'Revert the selected change.';
						  action: [ self revertChange ];
						  actionEnabled: [ changesTree selectedItem isNotNil ] ];
				  addActionWith: [ :action |
					  action
						  name: 'Keep current version';
						  iconName: #smallBack;
						  description: 'For this conflict, keep the current version and not the version been merged.';
						  shortcutKey: $c actionModifier;
						  action: [ self chooseLocal ];
						  actionEnabled: [ self selectedItemIsInConflict ] ];
				  addActionWith: [ :action |
					  action
						  name: 'Use incoming version';
						  iconName: #smallForward;
						  description: 'For this conflict, use the incoming version and not the version currently present..';
						  shortcutKey: $g actionModifier;
						  action: [ self chooseRemote ];
						  actionEnabled: [ self selectedItemIsInConflict ] ];
				  addActionWith: [ :action |
					  action
						  name: 'Mark as conflict';
						  iconName: #uncommentedClass;
						  description: 'Mark the item as in conflict.';
						  shortcutKey: $x actionModifier;
						  action: [ self markAsConflict ];
						  actionEnabled: [ self selectedItemIsInConflict ] ];
				  addActionWith: [ :action |
					  action
						  name: 'Select next conflict';
						  action: [ self selectNextConflict ];
						  actionEnabled: [ self selectedItemIsInConflict ] ];
				  yourself ];
		  addGroupWith: [ :aGroup |
			  aGroup
				  beDisplayedAsSubMenu;
				  name: 'Extra';
				  addActionWith: [ :action |
					  action
						  name: 'Inspect';
						  iconName: #inspect;
						  action: [ changesTree selectedItem inspect ];
						  actionEnabled: [ changesTree selectedItem isNotNil ] ] ] yourself
]

{ #category : 'actions' }
IceTipMergePresenter >> chooseAllLocal [

	merger conflictsDo: [ :conflict | conflict selectRight ].
	self updateConflicts
]

{ #category : 'actions' }
IceTipMergePresenter >> chooseAllRemote [

	merger conflictsDo: [ :conflict | conflict selectLeft ].
	self updateConflicts
]

{ #category : 'actions' }
IceTipMergePresenter >> chooseLocal [
	changesTree selectedItem value selectRight.
	self updateConflicts
]

{ #category : 'actions' }
IceTipMergePresenter >> chooseRemote [
	changesTree selectedItem value selectLeft.
	self updateConflicts
]

{ #category : 'accessing' }
IceTipMergePresenter >> conflictCountString [
	"Answer a string describing the number of conflicts."

	| count |
	count := self merger unresolvedConflictCount.
	^ count = 1
		  ifTrue: [ '1 conflict' ]
		  ifFalse: [ '{1} conflicts' format: { count } ]
]

{ #category : 'initialization' }
IceTipMergePresenter >> connectPresenters [

	super connectPresenters.

	changesTree whenSelectionChangedDo: [ :selection |
		selection selectedItem value
			ifNil: [
				diff
					leftText: '';
					rightText: '' ]
			ifNotNil: [ :item |
				diff
					leftText: item rightContents;
					rightText: item leftContents;
					contextClass: item contextClass ] ].

	changesTree transmitTo: code transform: [ :item |
		item
			ifNotNil: [
				'<<<<<<<
' , item value rightContents , '
=======
' , item value leftContents , '
>>>>>>>' ]
			ifNil: [ '' ] ].

	code whenSubmitDo: [ :text |
		self flag: #todo. "Implement feature."
		self inform: 'Feature not supported yet' ]
]

{ #category : 'layout' }
IceTipMergePresenter >> defaultLayout [

	^ SpPanedLayout newTopToBottom
		  positionOfSlider: 60 percent;
		  add: (SpBoxLayout newTopToBottom
				   add: (SpPanedLayout newLeftToRight
						    add: changesTree;
						    add: diff;
						    positionOfSlider: 30 percent;
						    yourself);
				   add: toolbar expand: false;
				   yourself);
		  add: code;
		  yourself
]

{ #category : 'initialization' }
IceTipMergePresenter >> initializeDialogWindow: aDialogWindowPresenter [
	"Used to initialize the model in the case of the use into a dialog window.
	 Override this to set buttons other than the default (Ok, Cancel)."

	aDialogWindowPresenter addButton: 'Cancel' do: [ :presenter |
		presenter triggerCancelAction.
		presenter close ].
	mergeButton := aDialogWindowPresenter addDefaultButton: 'Merge' do: [ :presenter |
		               presenter triggerOkAction.
		               presenter beOk.
		               presenter close ].

	mergeButton disable
]

{ #category : 'initialization' }
IceTipMergePresenter >> initializePresenters [

	super initializePresenters.

	changesTree := self newTree.
	diff := self newDiff.
	code := self newCode.
	toolbar := self newToolbar.
	conflictsButton := self newToolbarButton.

	toolbar
		addItemRight: (self newToolbarButton
				 icon: (self iconNamed: #uncommentedClass);
				 label: 'Clear all conflicts';
				 help: 'Cancel all choices already made on conflicts.';
				 action: [ self markAllAsConflict ]);
		addItemRight: (self newToolbarButton
				 icon: (self iconNamed: #smallForward);
				 label: 'Use all incoming';
				 help: 'This action will resolve all conflict saying to use the incoming versions.';
				 action: [ self chooseAllRemote ]);
		addItemRight: (self newToolbarButton
				 icon: (self iconNamed: #smallBack);
				 label: 'Keep all currents';
				 help: 'This action will resolve all conflict saying to keep the current versions.';
				 action: [ self chooseAllLocal ]);
		addItemRight: conflictsButton.

	conflictsButton
		icon: (self iconNamed: #changeUpdate);
		help: 'Select next conflict to resolve';
		action: [ self selectNextConflict ].

	diff leftLabel: merger sourceDescription.
	diff rightLabel: merger targetDescription.

	changesTree
		display: [ :item | item value description ];
		children: [ :item | item children ];
		displayIcon: [ :item | item value icon ];
		actions: self changesTreeActions.

	self updateConflicts
]

{ #category : 'actions' }
IceTipMergePresenter >> installIncomingVersion [

	self loadOperation: changesTree selectedItem value leftOperation
]

{ #category : 'actions' }
IceTipMergePresenter >> loadOperation: anOperation [
	"Load only this operation, made for the selected item, in the image. The merge loads the others once the conflicts are resolved.
	Like the merge, I skip a package that is not loaded: with only one item of it in the image, the next commit would remove the others."

	| packageNode workingCopy |
	packageNode := merger packageNodeOf: changesTree selectedItem ifNone: [ ^ self ].
	workingCopy := merger repository workingCopy.
	(workingCopy isLoadedPackageNamed: packageNode key) ifFalse: [ ^ self ].
	workingCopy loadChangesInWorkingCopy: (IceNode value: anOperation)
]

{ #category : 'actions' }
IceTipMergePresenter >> markAllAsConflict [

	merger conflictsDo: [ :conflict | conflict clearSelection ].
	self updateConflicts
]

{ #category : 'actions' }
IceTipMergePresenter >> markAsConflict [

	changesTree selectedItem value clearSelection.
	self updateConflicts
]

{ #category : 'accessing' }
IceTipMergePresenter >> merger [
	^ merger
]

{ #category : 'accessing' }
IceTipMergePresenter >> merger: anIceMerger [

	merger := anIceMerger
]

{ #category : 'accessing' }
IceTipMergePresenter >> nextConflict [

	| currentNode |
	currentNode := changesTree selectedItem ifNil: [ merger mergeTree children first ].
	^ currentNode nextNodeSuchThat: [ :item | item value isConflict and: [ item value isResolved not ] ] ifNone: [ nil ]
]

{ #category : 'actions' }
IceTipMergePresenter >> revertChange [
	"Load again our version of the selected item"

	self loadOperation: (merger targetOperationFor: changesTree selectedItem)
]

{ #category : 'actions' }
IceTipMergePresenter >> selectNextConflict [

	^ self nextConflict
		  ifNotNil: [ :change | changesTree selectItem: change ]
		  ifNil: [ self inform: 'No next conflict to resolve.' ]
]

{ #category : 'accessing' }
IceTipMergePresenter >> selectedClass [

	^ changesTree selectedItem value actualClass
]

{ #category : 'testing' }
IceTipMergePresenter >> selectedItemIsInConflict [

	^ changesTree selectedItem
		  ifNotNil: [ :item | item value isConflict ]
		  ifNil: [ false ]
]

{ #category : 'accessing' }
IceTipMergePresenter >> selectedMethod [
	"Return the selected method change if the selected element is one. Else return nil."

	| item |
	item := changesTree selectedItem ifNil: [ ^ nil ].
	(item definition isMethodDefinition and: [ item definition isLoadable ]) ifTrue: [ ^ item ].
	^ nil
]

{ #category : 'accessing' }
IceTipMergePresenter >> selectedMethodSelector [

	^ self selectedMethod ifNotNil: [ :node | node definition selector ]
]

{ #category : 'accessing - model' }
IceTipMergePresenter >> setModelBeforeInitialization: aMerger [

	super setModelBeforeInitialization: aMerger.
	self merger: aMerger
]

{ #category : 'initialization' }
IceTipMergePresenter >> updateConflicts [

	conflictsButton label: self conflictCountString.

	"Changing the roots in order to refresh the tree."
	changesTree
		updateRootsKeepingSelection: self changes;
		expandAll.

	self selectNextConflict.

	mergeButton ifNotNil: [ :button | button enabled: merger isMerged ]
]

{ #category : 'accessing' }
IceTipMergePresenter >> windowTitle [

	^ 'Merge'
]
