"
I am the dialog that confirms the removal of a package, and asks whether to remove it from the repository and whether to unload it from the image.

## Variables

### Instance variables

- **model** (`Object`): the model the dialog acts on.
- **iconPanel** (`SpImagePresenter`): the question icon.
- **confirmLabel** (`SpLabelPresenter`): the question asked.
- **removeFromRepositoryCheckbox** (`SpCheckBoxPresenter`): whether to remove the package from the repository.
- **unloadFromImageCheckbox** (`SpCheckBoxPresenter`): whether to unload the package from the image.
"
Class {
	#name : 'IceTipRemovePackageDialogPresenter',
	#superclass : 'IceTipDialogPresenter',
	#instVars : [
		'model',
		'iconPanel',
		'confirmLabel',
		'removeFromRepositoryCheckbox',
		'unloadFromImageCheckbox'
	],
	#category : 'Iceberg-TipUI-View-WorkingCopy',
	#package : 'Iceberg-TipUI',
	#tag : 'View-WorkingCopy'
}

{ #category : 'accessing' }
IceTipRemovePackageDialogPresenter class >> defaultPreferredExtent [

	^ (500 @ (self inputTextHeight * 2 + self buttonHeight + 75))
		 
]

{ #category : 'actions' }
IceTipRemovePackageDialogPresenter >> accept [

	self removeFromRepositoryCheckbox state
		ifTrue: [ self model newRemoveAction executeWithContext: self ].
	self unloadFromImageCheckbox state
		ifTrue: [ self model newUnloadAction executeWithContext: self ].
]

{ #category : 'accessing - ui' }
IceTipRemovePackageDialogPresenter >> confirmLabel [

	^ confirmLabel
]

{ #category : 'accessing' }
IceTipRemovePackageDialogPresenter >> confirmMessage [

	^ 'Are you sure to remove package {1}?'
]

{ #category : 'layout' }
IceTipRemovePackageDialogPresenter >> defaultLayout [

	^ SpBoxLayout newLeftToRight
		borderWidth: 5;
		spacing: 10;
		add: iconPanel expand: false;
		add: (SpBoxLayout newTopToBottom
			add: confirmLabel;
			add: unloadFromImageCheckbox expand: false;
			add: removeFromRepositoryCheckbox expand: false;
			yourself);
		yourself
		
]

{ #category : 'accessing - ui' }
IceTipRemovePackageDialogPresenter >> iconPanel [

	^ iconPanel
]

{ #category : 'initialization' }
IceTipRemovePackageDialogPresenter >> initializePresenters [

	iconPanel := self newImage
		image: (self iconNamed: #question);
		yourself.
	confirmLabel := self newLabel 
		label: (self confirmMessage format: { self model name });
		yourself.
	unloadFromImageCheckbox := self newCheckBox
		label: 'Unload from image';
		state: true;
		yourself.
	removeFromRepositoryCheckbox := self newCheckBox
		label: 'Remove from repository';
		state: true;
		yourself
]

{ #category : 'accessing' }
IceTipRemovePackageDialogPresenter >> model [

	^ model
]

{ #category : 'accessing' }
IceTipRemovePackageDialogPresenter >> model: anObject [

	model := anObject
]

{ #category : 'accessing - ui' }
IceTipRemovePackageDialogPresenter >> removeFromRepositoryCheckbox [

	^ removeFromRepositoryCheckbox
]

{ #category : 'accessing - model' }
IceTipRemovePackageDialogPresenter >> setModelBeforeInitialization: anObject [

	model := anObject
]

{ #category : 'accessing' }
IceTipRemovePackageDialogPresenter >> unloadFromImageCheckbox [

	^ unloadFromImageCheckbox
]

{ #category : 'accessing' }
IceTipRemovePackageDialogPresenter >> windowTitle [

	^ 'Remove Package'
]
