"
I test the dialog on a new repository, without a commit nor a code directory, for example:

```smalltalk
self openOn: (IceBasicProject onRepository: self repository).
self assertSelected: 'src'
```
"
Class {
	#name : 'IceTipEditProjectDialogWithoutPackageInWorkingCopyTest',
	#superclass : 'IceTipEditProjectDialogTest',
	#category : 'Iceberg-UI-Tests-Dialogs',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Dialogs'
}

{ #category : 'running' }
IceTipEditProjectDialogWithoutPackageInWorkingCopyTest >> newFixture [

	^ IceBasicRepositoryFixture inGit
]

{ #category : 'running' }
IceTipEditProjectDialogWithoutPackageInWorkingCopyTest >> setUp [

	super setUp.
	self openOn: (IceBasicProject onRepository: self repository)
]

{ #category : 'tests' }
IceTipEditProjectDialogWithoutPackageInWorkingCopyTest >> testAcceptAnotherDirectoryDoesNotCreateTheProposedOne [

	dialog removeDirectory.
	self assertSelected: ''.
	dialog createNewDirectory: 'code'.
	dialog accept.

	self assertCollection: self directoriesOnDisk hasSameElements: #( 'code' )
]

{ #category : 'tests' }
IceTipEditProjectDialogWithoutPackageInWorkingCopyTest >> testAcceptCreatesTheProposedDirectory [

	dialog accept.

	self assert: (self repository location / 'src') isDirectory.
	self assert: self repository project sourceDirectory equals: 'src'
]

{ #category : 'tests' }
IceTipEditProjectDialogWithoutPackageInWorkingCopyTest >> testCreateDirectoryInTheProposedOne [

	dialog createNewDirectory: 'pharo'.

	self assert: (self repository location / 'src' / 'pharo') isDirectory.
	self assertSelected: 'src/pharo'
]

{ #category : 'tests' }
IceTipEditProjectDialogWithoutPackageInWorkingCopyTest >> testProposesSrcWithoutCreatingIt [

	self assertSelected: 'src'.
	dialog cancel.

	self assertEmpty: self directoriesOnDisk
]
