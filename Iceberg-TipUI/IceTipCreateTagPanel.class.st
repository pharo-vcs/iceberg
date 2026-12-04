"
I am a spec component that manages the creation of a new tag.
I have a form with a label and an input, and the commitish to tag.

I'm done to be embedded in a dialog, so I implement doAccept to execute my action.
"
Class {
	#name : 'IceTipCreateTagPanel',
	#superclass : 'IceTipPresenter',
	#instVars : [
		'callback',
		'tagNameInputText',
		'commitishToTag',
		'currentCommitishLabel',
		'tagNameLabel',
		'existingTagsList',
		'majorButton',
		'minorButton',
		'patchButton'
	],
	#category : 'Iceberg-TipUI-View-Repository',
	#package : 'Iceberg-TipUI',
	#tag : 'View-Repository'
}

{ #category : 'accessing' }
IceTipCreateTagPanel >> accept [

	self validate.
	self doAccept
]

{ #category : 'accessing' }
IceTipCreateTagPanel >> acceptThen: aBlock [

	self accept.
	aBlock value
]

{ #category : 'accessing' }
IceTipCreateTagPanel >> commitish: anIceTipCachedModel [
	
	commitishToTag := anIceTipCachedModel
]

{ #category : 'accessing' }
IceTipCreateTagPanel >> commitishToTag [

	^ commitishToTag
]

{ #category : 'accessing - ui' }
IceTipCreateTagPanel >> currentCommitishLabel [

	^ currentCommitishLabel
]

{ #category : 'layout' }
IceTipCreateTagPanel >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		borderWidth: 5;
		spacing: 5;
		add: currentCommitishLabel expand: false;
		add: (SpBoxLayout newLeftToRight
				spacing: 5;
				add: tagNameLabel expand: false;
				add: tagNameInputText;
				yourself)
			expand: false;
	  	add: (SpBoxLayout newLeftToRight
				spacing: 5;
				add: majorButton;
				add: minorButton;
				add: patchButton;
				yourself)
	  		expand: false;
		add: existingTagsList;
		yourself
]

{ #category : 'actions' }
IceTipCreateTagPanel >> doAccept [

	self validate.
	(commitishToTag newCreateTagAction: self tagName) 
		onSuccess: [ 
			callback ifNotNil: [ 
				callback value: (IceTag 
					named: self tagName
					inRepository: commitishToTag repository) ] ];
		executeWithContext: self
]

{ #category : 'accessing - ui' }
IceTipCreateTagPanel >> existingTagsList [

	^ existingTagsList
]

{ #category : 'initialization' }
IceTipCreateTagPanel >> initializeCurrentBranchLabel [

	currentCommitishLabel := self newLabel
		label: 'Current commit: ', commitishToTag commit shortId;
		yourself

]

{ #category : 'initialization' }
IceTipCreateTagPanel >> initializeDialogWindow: aDialogWindowPresenter [
	"Used to initialize the model in the case of the use into a dialog window.
	 Override this to set buttons other than the default (Ok, Cancel)."
	
	aDialogWindowPresenter
		addButton: 'Cancel' do: [ :presenter |
			presenter triggerCancelAction.
			presenter close ];
		addDefaultButton: 'Create Tag' do: [ :presenter | 
			self acceptThen: [ 
				presenter triggerOkAction.
				presenter close ] ]
]

{ #category : 'initialization' }
IceTipCreateTagPanel >> initializeExistingTagsList [

	existingTagsList := self newList.
	existingTagsList
		items: commitishToTag tagModels;
		display: #name;
		sortingBlock: [ :a :b | self isTagName: a name newerThan: b name ]
]

{ #category : 'initialization' }
IceTipCreateTagPanel >> initializeNextTagPanel [

	| parts prefix nextMajor nextMinor nextPatch toString |
	parts := self latestTagParts.
	prefix := parts first.
	parts := parts allButFirst.
	toString := [ :arr | (arr collect: #asString) joinUsing: '.' ].
	nextMajor := prefix , (toString value: (Array with: parts first + 1 with: 0 with: 0)).
	nextMinor := prefix
		, (toString value: (Array with: parts first with: parts second + 1 with: 0)).
	nextPatch := prefix
		, (toString value: (Array with: parts first with: parts second with: parts third + 1)).
	majorButton := self newButton
		label: 'major (' , nextMajor , ')';
		action: [ tagNameInputText text: nextMajor ].
	minorButton := self newButton
		label: 'minor (' , nextMinor , ')';
		action: [ tagNameInputText text: nextMinor ].
	patchButton := self newButton
		label: 'patch (' , nextPatch , ')';
		action: [ tagNameInputText text: nextPatch ]

]

{ #category : 'initialization' }
IceTipCreateTagPanel >> initializePresenters [

	self initializeCurrentBranchLabel.

	tagNameLabel := self newLabel
		                label: 'New tag';
		                yourself.
	tagNameInputText := self newTextInput
		                    autoAccept: true;
		                    placeholder: 'e.g., v[X].[Y].[Z]';
		                    yourself.

	self initializeNextTagPanel.
	self initializeExistingTagsList
]

{ #category : 'testing' }
IceTipCreateTagPanel >> isNewBranch [
	^ true
]

{ #category : 'private' }
IceTipCreateTagPanel >> isTagName: aTagName newerThan: anotherTagName [
	"Compare version tags numerically, so that v12 is newer than v9. Tags with the 'v' prefix come before unprefixed versions, and tags that are not versions come last, in descending alphabetical order."

	| parts otherParts prefixed otherPrefixed |
	parts := self versionPartsOf: aTagName.
	otherParts := self versionPartsOf: anotherTagName.
	(parts isEmpty or: [ otherParts isEmpty ]) ifTrue: [
		parts isEmpty = otherParts isEmpty ifFalse: [ ^ otherParts isEmpty ].
		^ aTagName >= anotherTagName ].
	prefixed := aTagName beginsWith: 'v'.
	otherPrefixed := anotherTagName beginsWith: 'v'.
	prefixed = otherPrefixed ifFalse: [ ^ prefixed ].
	1 to: (parts size min: otherParts size) do: [ :i |
	(parts at: i) = (otherParts at: i) ifFalse: [ ^ (parts at: i) > (otherParts at: i) ] ].
	parts size = otherParts size ifFalse: [ ^ parts size > otherParts size ].
	^ aTagName >= anotherTagName
]

{ #category : 'accessing' }
IceTipCreateTagPanel >> latestTagParts [

	^ self latestTagPartsIn: (commitishToTag tagModels collect: #name)
]

{ #category : 'accessing' }
IceTipCreateTagPanel >> latestTagPartsIn: tagNames [

	| prefix parts |
	"Find the highest numeric version with optional 'v' prefix, comparing versions numerically. Set any missing parts to 0. For proper comparison (build data, prerelease, etc.), a Semver library is needed."
	parts := #( 'v' 0 0 0 ).
	prefix := 'v'.
	(tagNames select: [ :each | 'v?[0-9]' asRegex matchesPrefix: each ]) ifNotEmpty: [ :tags |
		| latestTag |
		latestTag := (tags asArray sorted: [ :a :b | self isTagName: a newerThan: b ]) first.
		parts := ((latestTag beginsWith: prefix)
			          ifTrue: [ #( 'v' ) ]
			          ifFalse: [ #( '' ) ]) , (self versionPartsOf: latestTag).
		parts := parts , (#( 0 0 0 ) first: 4 - parts size) ].
	^ parts
]

{ #category : 'accessing - ui' }
IceTipCreateTagPanel >> majorButton [
	^ majorButton
]

{ #category : 'accessing - ui' }
IceTipCreateTagPanel >> minorButton [
	^ minorButton
]

{ #category : 'accessing' }
IceTipCreateTagPanel >> openDialog [

	^ self asDialogWindow
		okAction: [ self accept ];
		open
]

{ #category : 'accessing - ui' }
IceTipCreateTagPanel >> patchButton [

	^ patchButton
]

{ #category : 'accessing' }
IceTipCreateTagPanel >> setModelBeforeInitialization: aCommitish [

	self commitish: aCommitish
]

{ #category : 'accessing - ui' }
IceTipCreateTagPanel >> tagName [

	^ self tagNameInputText text asString trimBoth
]

{ #category : 'accessing - ui' }
IceTipCreateTagPanel >> tagNameInputText [

	^ tagNameInputText
]

{ #category : 'accessing - ui' }
IceTipCreateTagPanel >> tagNameLabel [

	^ tagNameLabel
]

{ #category : 'accessing' }
IceTipCreateTagPanel >> validate [

	self 
		assert: self tagName isNotEmpty
		description: 'Please enter your new tag name.'.
	self 
		assert: (self tagName noneSatisfy: #isSeparator)
		description: 'You can''t have spaces in your tag name.'
]

{ #category : 'private' }
IceTipCreateTagPanel >> versionPartsOf: aTagName [
	"Answer the numeric parts of a version tag such as v1.12.3 or 2.0.1-rc1 (#(1 12 3), #(2 0 1)), or an empty array when the tag is not a version."

	('v?[0-9]' asRegex matchesPrefix: aTagName) ifFalse: [ ^ #(  ) ].
	^ (((aTagName withoutPrefix: 'v') copyUpTo: $-) splitOn: '.') collect: [ :each | NumberParser parse: each onError: [ 0 ] ]
]

{ #category : 'initialization' }
IceTipCreateTagPanel >> windowIcon [

	^ self iconNamed: #smallNew
]

{ #category : 'initialization' }
IceTipCreateTagPanel >> windowTitle [

	^ 'New tag of ' , commitishToTag name
]

{ #category : 'callbacks' }
IceTipCreateTagPanel >> withResultDo: aBlockClosure [ 
	
	callback := aBlockClosure
]
