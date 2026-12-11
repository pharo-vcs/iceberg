"
I am the diff panel of a merge or a cherry-pick, where the user checks the changes to apply and chooses, for each one, the left or the right side.

## Variables

### Instance variables

- **codePanel** (`SpCodePresenter`): shows the code of the selected change.
- **checkedIceNodes** (`Set` of `IceNode`): the changes checked.
"
Class {
	#name : 'IceTipMergeSelectingPanel',
	#superclass : 'IceTipDiffPanel',
	#instVars : [
		'codePanel',
		'checkedIceNodes'
	],
	#category : 'Iceberg-TipUI-View-Branch',
	#package : 'Iceberg-TipUI',
	#tag : 'View-Branch'
}

{ #category : 'accessing' }
IceTipMergeSelectingPanel >> basicRefresh [

	super basicRefresh.
	self refreshCodePanel.
]

{ #category : 'initialization' }
IceTipMergeSelectingPanel >> changeListColumn [

	^ SpCompositeTableColumn new
		addColumn:
			(SpCheckBoxTableColumn new
				width: 20;
				evaluated: [ :iceNode | checkedIceNodes includes: iceNode ];
				onActivation: [ :iceNode |
					checkedIceNodes add: iceNode.
					iceNode value selectLeft.
					iceNode isNotEmpty ifTrue: [
						iceNode allChildrenDo: [ :child | checkedIceNodes add: child ].
						self basicRefresh ] ];
				onDeactivation: [ :iceNode |
					checkedIceNodes remove: iceNode.
					iceNode value selectRight.
					iceNode isNotEmpty ifTrue: [
						iceNode allChildrenDo: [ :child |
							checkedIceNodes remove: child ifAbsent: [  ] ].
						self basicRefresh ].
					 ]);
		addColumn:
			(SpImageTableColumn new
				width: 20;
				evaluated: [ :each | each value chosenOperation icon ];
				yourself);
		addColumn: self changeDescriptionColumn;
		yourself
]

{ #category : 'accessing' }
IceTipMergeSelectingPanel >> codePanel [

	^ codePanel
]

{ #category : 'layout' }
IceTipMergeSelectingPanel >> defaultLayout [

	^ SpPanedLayout newLeftToRight
		  positionOfSlider: 25 percent;
		  add: iceNodesTree;
		  add: (SpBoxLayout newTopToBottom
				add: diffPanel;
				add: codePanel;
				yourself);
		  yourself

]

{ #category : 'initialization' }
IceTipMergeSelectingPanel >> initialize [

	super initialize.
	checkedIceNodes := Set new.
	self model treeRoots do: [ :root | 
		root withAllChildrenDo: [ :child | 
			checkedIceNodes add: child.
			child value isConflict ifTrue: [ child value selectLeft ] ] ]
]

{ #category : 'initialization' }
IceTipMergeSelectingPanel >> initializePresenters [

	codePanel := self newCode.

	"Super triggers a selection changed that requires that codePanel is already instantiated."
	super initializePresenters.

]

{ #category : 'accessing' }
IceTipMergeSelectingPanel >> refresh [

	super refresh.
	self model treeRoots do: [ :root |
		root withAllChildrenDo: [ :each | checkedIceNodes add: each ] ].
	self refreshCodePanel 
]

{ #category : 'private' }
IceTipMergeSelectingPanel >> refreshCodePanel [

	| visitor mergeNode |
	visitor := IceNodeCodeDisplayVisitor onCodePresenter: codePanel.
	mergeNode := iceNodesTree selectedItem value.
	mergeNode
		ifNil: [ codePanel text: '' ]
		ifNotNil: [ mergeNode accept: visitor ]
]

{ #category : 'accessing' }
IceTipMergeSelectingPanel >> selectedItems [

	^ checkedIceNodes
]

{ #category : 'event handling' }
IceTipMergeSelectingPanel >> selectionChanged [

	super selectionChanged.
	self refreshCodePanel.
]
