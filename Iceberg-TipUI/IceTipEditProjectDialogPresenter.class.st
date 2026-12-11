"
I am the dialog that edits the project of a repository: its source directory and its file format.

## Variables

### Instance variables

- **nameInput** (`SpLabelPresenter`): shows the name of the project.
- **model** (`Object`): the project model to edit.
- **acceptCallback** (`BlockClosure`): evaluated when the user accepts.
- **sourceDirectoryTree** (`SpTreeTablePresenter`): the directories of the repository, to choose the source directory.
- **selectedDirectoryPath** (`RelativePath`): the source directory chosen.
- **formatList** (`SpDropListPresenter`): the file formats to choose.
- **formats** (`Collection` of `Class`): the file formats, sorted by description.
- **defaultFormat** (`Class`): the format selected when the project has none.
- **messageIcon** (`SpImagePresenter`): the icon of the message.
- **messageText** (`SpLabelPresenter`): a message about the selection.
- **removeButton** (`SpButtonPresenter`): removes the selected directory.
- **addButton** (`SpButtonPresenter`): adds a directory.
- **tabList** (`SpDropListPresenter`): chooses the page of the dialog.
- **addTabButton** (`SpButtonPresenter`): adds a page.
"
Class {
	#name : 'IceTipEditProjectDialogPresenter',
	#superclass : 'IceTipDialogPresenter',
	#instVars : [
		'nameInput',
		'model',
		'acceptCallback',
		'sourceDirectoryTree',
		'selectedDirectoryPath',
		'formatList',
		'formats',
		'defaultFormat',
		'messageIcon',
		'messageText',
		'removeButton',
		'addButton',
		'tabList',
		'addTabButton'
	],
	#category : 'Iceberg-TipUI-View-Repository',
	#package : 'Iceberg-TipUI',
	#tag : 'View-Repository'
}

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter class >> defaultPreferredExtent [

	^ (475 @ 525)
]

{ #category : 'actions' }
IceTipEditProjectDialogPresenter >> accept [

	| newTagValue |
	newTagValue := self tabList selectedItem group.
	model repository project properties at: #tags put: { newTagValue asSymbol }.
	IceTipStandardAction new
		repository: model repository;
		message: 'Setting up project';
		onSuccessRepositoryModified;
		action: [ "Update the project"
				model sourceDirectory: self selectedDirectoryPath pathString.
				model fileFormat: self selectedFileFormat.
				model repositoryProperties fileFormat = self selectedFileFormat ifFalse: [ self error: 'Selected file format is incorrect.' ]. "Set the project in the repository"
				model repository workingCopy project: model ];
		executeWithContext: self.

	self closeWindow.
	acceptCallback ifNotNil: [ acceptCallback value ]
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> acceptCallback [

	^ acceptCallback
]

{ #category : 'actions' }
IceTipEditProjectDialogPresenter >> addDirectory [

	| newDirectoryName |
	
	newDirectoryName := self application newRequest
		title: 'Create a directory';
		label: 'Enter the new Directory name';
		openModalWithParent: self window.
	newDirectoryName ifNil: [ ^ self ].
	self createNewDirectory: newDirectoryName .
	
]

{ #category : 'initialization' }
IceTipEditProjectDialogPresenter >> connectPresenters [

	| presenter |
	super connectPresenters.

	removeButton action: [ self removeDirectory ].
	addButton action: [ self addDirectory ].
	addTabButton action: [
			presenter := SpRequestDialog new
				             title: 'Add new repository group';
				             label: 'What is the name of your group?';
				             text: '';
				             acceptLabel: 'Confirm';
				             cancelLabel: 'Cancel';
				             onAccept: [ :dialog |
						             model repository project properties at: #tags put: { dialog presenter text asSymbol }.
						             IceTipRepositoriesBrowser allInstancesDo: [ :instance | instance updatePresenter ] ];
				             openDialog.
			self closeWindow.
			acceptCallback ifNotNil: [ acceptCallback value ] ].

	self formatList
		items: self formats;
		display: [ :each | each description ];
		selectItem: (self guessFormatFromDirectory: model sourceDirectoryReference).

	self tabList
		items: IceTipRepositoriesBrowser new model repositoryGroups asSet asArray;
		display: [ :each | each group capitalized ifEmpty: 'Projects' ].
	self createNewDirectory: 'src'.
	self expandAndSelect: (RelativePath with: 'src')
]

{ #category : 'creation' }
IceTipEditProjectDialogPresenter >> createNewDirectory: aString [

	| newDirectory previousSelection |
	previousSelection := selectedDirectoryPath.
	newDirectory := previousSelection / aString asResolvedBy: self model fileSystem.
	newDirectory ifExists: [ ^ self ].
	newDirectory createDirectory.
	sourceDirectoryTree roots: { self model fileSystem }.
	self expandAndSelect: previousSelection
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> defaultFormat [

	^ defaultFormat
]

{ #category : 'layout' }
IceTipEditProjectDialogPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 5;
		  spacing: 5;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   vAlignCenter;
				   add: 'Project name' expand: false;
				   add: nameInput;
				   add: addButton expand: false;
				   add: removeButton expand: false;
				   yourself)
		  expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   add: 'Code directory' expand: false;
				   add: sourceDirectoryTree;
				   yourself);
		  add: (SpBoxLayout newLeftToRight
				   vAlignCenter;
				   spacing: 5;
				   add: 'Format' expand: false;
				   add: formatList;
				   yourself)
		  expand: false;
		  add: (SpBoxLayout newLeftToRight
				   vAlignCenter;
				   spacing: 5;
				   add: 'Group' expand: false;
				   add: tabList;
				   add: addTabButton expand: false;
				   yourself)
		  expand: false;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   add: messageIcon expand: false;
				   add: messageText;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'utilities' }
IceTipEditProjectDialogPresenter >> expandAndSelect: aRelativePath [

	| path aPathForSpec currentNode |
	path := aRelativePath segments asOrderedCollection.

	aPathForSpec := OrderedCollection new.
	aPathForSpec add: 1.

	currentNode := self model fileSystem.

	path do: [ :aPart |
			| found |
			found := currentNode directories detect: [ :e | e basename = aPart ] ifNone: [ ^ self ].
			aPathForSpec add: (currentNode directories indexOf: found) - 1. "because we ignore the .git directory"
			currentNode := found ].

	sourceDirectoryTree expandPath: aPathForSpec.

	sourceDirectoryTree withAdapterPerformOrDefer: [ :anAdapter | sourceDirectoryTree selectPaths: { aPathForSpec } ]
]

{ #category : 'accessing - ui' }
IceTipEditProjectDialogPresenter >> formatList [

	^ formatList
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> formats [

	^ formats
]

{ #category : 'format-management' }
IceTipEditProjectDialogPresenter >> guessFormatFromDirectory: aFileReference [ 
	
	"We take as guinea pig a sub-directory to guess what format it is on.
	In case the current directory has no children directories, we just select the default format"
	| guineaPig |
	aFileReference exists ifFalse: [ ^ defaultFormat ].
	
	guineaPig := aFileReference children detect: [ :any | any isDirectory ] ifNone: [ ^ defaultFormat ].
	
	"Filetree must have precedence as it has the most restrictive name convention (directories ending with .package)"
	((formats includes: IceLibgitFiletreeWriter)
		and: [ IceLibgitFiletreeWriter isValidPackage: guineaPig ])
			ifTrue: [ ^ IceLibgitFiletreeWriter ].
	
	"Otherwise go with the entire list"
	^ formats
		detect: [ :each | each isValidPackage: guineaPig ]
		ifNone: [ ^ defaultFormat ].
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> hasToShowWarning [

	^ model repository workingCopy packages isNotEmpty
]

{ #category : 'initialization' }
IceTipEditProjectDialogPresenter >> initialize [

	selectedDirectoryPath := RelativePath new.
	formats := TIceRepositoryWriter users sorted: [ :a :b | a description < b description ].
	defaultFormat := IceLibgitRepository defaultFileFormat.
	
	super initialize.
]

{ #category : 'initialization' }
IceTipEditProjectDialogPresenter >> initializeDirectoryTree [

	sourceDirectoryTree
		addColumn: (SpCompositeTableColumn new
				 addColumn: (SpImageTableColumn new
						  width: 20;
						  evaluated: [ self iconNamed: #package ];
						  yourself);
				 addColumn: (SpStringTableColumn new
						  evaluated: #basename;
						  yourself));
		roots: { self model fileSystem };
		children: [ :each | each directories reject: [ :dir | dir basename = '.git' ] ];
		whenSelectionChangedDo: [ :announcement | self sourceDirectorySelectionChanged: announcement selectedPaths ]
]

{ #category : 'initialization' }
IceTipEditProjectDialogPresenter >> initializeMessagePanel [

	| icon |

	self hasToShowWarning ifTrue: [ 
		icon := self iconNamed: #warning.
		icon := icon scaledToSize: (icon extent * 2).

		messageIcon image: icon .
		messageText label: self warningMessage ]
]

{ #category : 'initialization' }
IceTipEditProjectDialogPresenter >> initializePresenters [

	nameInput := self newLabel
		             label: self model name;
		             yourself.
	sourceDirectoryTree := self newTreeTable
		                       hideColumnHeaders;
		                       yourself.
	formatList := self newDropList.
	tabList := self newDropList.
	messageIcon := self newImage.
	messageText := self newLabel
		               beWrap;
		               yourself.

	removeButton := self newButton
		                addStyle: 'small';
		                icon: (self iconNamed: #remove);
		                yourself.
	addButton := self newButton
		             addStyle: 'small';
		             icon: (self iconNamed: #add);
		             yourself.
	addTabButton := self newButton
		                addStyle: 'small';
		                icon: (self iconNamed: #add);
		                yourself.
	self initializeMessagePanel.
	self initializeDirectoryTree
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> messageIcon [

	^ messageIcon
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> messageText [ 

	^ messageText 
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> model [

	^ model
]

{ #category : 'accessing - ui' }
IceTipEditProjectDialogPresenter >> nameInput [

	^ nameInput
]

{ #category : 'events' }
IceTipEditProjectDialogPresenter >> onAccept: aBlockClosure [ 
	
	acceptCallback := aBlockClosure
]

{ #category : 'actions' }
IceTipEditProjectDialogPresenter >> removeDirectory [

	| toRemove newSelection |
	newSelection := selectedDirectoryPath parent.
	toRemove := selectedDirectoryPath asResolvedBy: self model fileSystem.

	toRemove exists ifTrue: [
		(self application newConfirm
			 title: 'Remove directory';
			 label: ('Are you sure to delete ''{1}''?' format: { toRemove basename });
			 openModal) ifFalse: [ ^ self ].
		toRemove ensureDelete ].

	sourceDirectoryTree roots: { self model fileSystem }.
	self expandAndSelect: newSelection
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> selectedDirectoryPath [

	^ selectedDirectoryPath
]

{ #category : 'actions' }
IceTipEditProjectDialogPresenter >> selectedFileFormat [
	
	^ formatList selectedItem
]

{ #category : 'accessing - model' }
IceTipEditProjectDialogPresenter >> setModelBeforeInitialization: anObject [

	model := anObject
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> sourceDirectorySelectionChanged: selectedPaths [

	| selection |

	selectedPaths
		ifEmpty:
			[ "If the user does not select any directory, we choose the root and we use the default format"
			selectedDirectoryPath := RelativePath new.
			selection := self sourceDirectoryTree roots first ]
		ifNotEmpty: [ selection := self sourceDirectoryTree
				itemAtPath: selectedPaths first. ].
	formatList selectItem: (self guessFormatFromDirectory: selection).
	selectedDirectoryPath := selection relativeTo: self model fileSystem. 
]

{ #category : 'accessing - ui' }
IceTipEditProjectDialogPresenter >> sourceDirectoryTree [

	^ sourceDirectoryTree
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> tabList [

	^ tabList
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> username [

	^ self nameInput text trimBoth
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> warningMessage [

	^ 'Be careful. You should choose the actual format of the current repository.
Changing the format in here will not migrate your code to another format.

If you want to migrate your code from Filetree to Tonel, use the migration option in the context menu (Extra >> Convert repository sources to Tonel).'
]

{ #category : 'accessing' }
IceTipEditProjectDialogPresenter >> windowTitle [

	^ 'Edit Project'
]
