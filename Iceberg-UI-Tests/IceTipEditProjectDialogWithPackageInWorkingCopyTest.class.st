"
I test the dialog on a repository with a commit, whose project shows the files of that commit, for example:

```smalltalk
self commitCodeIn: 'code'.
self openOn: self repository project.
self assertSelected: 'code'
```
"
Class {
	#name : 'IceTipEditProjectDialogWithPackageInWorkingCopyTest',
	#superclass : 'IceTipEditProjectDialogTest',
	#category : 'Iceberg-UI-Tests-Dialogs',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Dialogs'
}

{ #category : 'running' }
IceTipEditProjectDialogWithPackageInWorkingCopyTest >> commitCodeIn: aString [

	(self repository location resolve: aString) ensureCreateDirectory.
	self repository subdirectory: aString.
	self repository commitWithMessage: 'Move the code'.
	self workingCopy refreshProjectFromRepository
]

{ #category : 'running' }
IceTipEditProjectDialogWithPackageInWorkingCopyTest >> newFixture [

	^ IceCleanWorkingCopyFixture inGit
]

{ #category : 'tests' }
IceTipEditProjectDialogWithPackageInWorkingCopyTest >> testAcceptSavesTheCreatedDirectory [

	self commitCodeIn: 'code'.
	self openOn: self repository project.
	dialog createNewDirectory: 'other'.
	dialog accept.

	self assert: self repository project sourceDirectory equals: 'code/other'.
	self assert: self repository project isDirty
]

{ #category : 'tests' }
IceTipEditProjectDialogWithPackageInWorkingCopyTest >> testCancelChangesNothingOnDisk [

	| directories |
	self commitCodeIn: 'code'.
	directories := self directoriesOnDisk.
	self openOn: self repository project.
	dialog cancel.

	self assertCollection: self directoriesOnDisk hasSameElements: directories
]

{ #category : 'tests' }
IceTipEditProjectDialogWithPackageInWorkingCopyTest >> testCreateDirectorySelectsIt [

	self openOn: self repository project.
	dialog createNewDirectory: 'other'.

	self assert: (self repository location / 'other') isDirectory.
	self assertSelected: 'other'
]

{ #category : 'tests' }
IceTipEditProjectDialogWithPackageInWorkingCopyTest >> testMissingCodeDirectoryIsStillSelected [

	self commitCodeIn: 'code'.
	(self repository location / 'code') ensureDeleteAll.
	self openOn: self repository project.

	self assertSelected: 'code'.
	self deny: (self repository location / 'code') exists
]

{ #category : 'tests' }
IceTipEditProjectDialogWithPackageInWorkingCopyTest >> testSelectsTheCodeDirectory [

	#( 'src' 'code' 'code/pharo' ) do: [ :each |
		self commitCodeIn: each.
		self openOn: self repository project.
		self assertSelected: each.
		dialog cancel ]
]

{ #category : 'tests' }
IceTipEditProjectDialogWithPackageInWorkingCopyTest >> testSelectsTheRootWhenItHoldsTheCode [

	self openOn: self repository project.

	self assertSelected: ''
]
