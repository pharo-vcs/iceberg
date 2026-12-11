"
I am the dialog that confirms forgetting a repository, and asks whether to delete its files too.

## Variables

### Instance variables

- **model** (`Object`): the model the dialog acts on.
- **iconPanel** (`SpImagePresenter`): the question icon.
- **confirmLabel** (`SpLabelPresenter`): the question asked.
- **removeFileSystemCheckbox** (`SpCheckBoxPresenter`): whether to delete the files of the repository.
"
Class {
	#name : 'IceTipRemoveRepositoryDialogPresenter',
	#superclass : 'IceTipDialogPresenter',
	#instVars : [
		'model',
		'iconPanel',
		'confirmLabel',
		'removeFileSystemCheckbox'
	],
	#category : 'Iceberg-TipUI-View-Repository',
	#package : 'Iceberg-TipUI',
	#tag : 'View-Repository'
}

{ #category : 'accessing' }
IceTipRemoveRepositoryDialogPresenter class >> defaultPreferredExtent [
	^ (500@(
		self  inputTextHeight * 2
		+ self  buttonHeight 
		+ 50 "Yes, a magic number"
		))
]

{ #category : 'actions' }
IceTipRemoveRepositoryDialogPresenter >> accept [

	(self removeFileSystemCheckbox state
		ifTrue: [ self model newDeleteAction  ]
		ifFalse: [ self model newForgetAction ])
		executeWithContext: self
]

{ #category : 'accessing - ui' }
IceTipRemoveRepositoryDialogPresenter >> confirmLabel [

	^ confirmLabel
]

{ #category : 'accessing' }
IceTipRemoveRepositoryDialogPresenter >> confirmMessage [
	^ 'Are you sure to remove your repository {1} from your image?'
]

{ #category : 'layout' }
IceTipRemoveRepositoryDialogPresenter >> defaultLayout [

	^ SpBoxLayout newLeftToRight
		borderWidth: 5;
		spacing: 10;
		add: iconPanel expand: false;
		add: (SpBoxLayout newTopToBottom
			add: confirmLabel;
			add: removeFileSystemCheckbox expand: false;
			yourself);
		yourself
]

{ #category : 'accessing - ui' }
IceTipRemoveRepositoryDialogPresenter >> iconPanel [

	^ iconPanel
]

{ #category : 'initialization' }
IceTipRemoveRepositoryDialogPresenter >> initializePresenters [

	iconPanel := self newImage
		image: (self iconNamed: #question);
		yourself.
	confirmLabel := self newLabel
		label: (self confirmMessage format: {self model name});
		yourself.
	removeFileSystemCheckbox := self newCheckBox
		label: self removeMessage;
		yourself
]

{ #category : 'accessing' }
IceTipRemoveRepositoryDialogPresenter >> model [

	^ model
]

{ #category : 'accessing' }
IceTipRemoveRepositoryDialogPresenter >> model: anObject [

	model := anObject
]

{ #category : 'accessing - ui' }
IceTipRemoveRepositoryDialogPresenter >> removeFileSystemCheckbox [

	^ removeFileSystemCheckbox
]

{ #category : 'accessing' }
IceTipRemoveRepositoryDialogPresenter >> removeMessage [
	^ 'Also remove repository from file system'
]

{ #category : 'accessing - model' }
IceTipRemoveRepositoryDialogPresenter >> setModelBeforeInitialization: anObject [

	model := anObject
]

{ #category : 'accessing' }
IceTipRemoveRepositoryDialogPresenter >> windowTitle [

	^ 'Remove repository'
]
