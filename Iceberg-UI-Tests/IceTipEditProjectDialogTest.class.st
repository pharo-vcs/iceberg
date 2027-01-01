"
I open the dialog that edits a project on a repository on disk. My subclasses say what the repository holds, for example:

```smalltalk
self openOn: self repository project.
self assertSelected: 'src'
```
"
Class {
	#name : 'IceTipEditProjectDialogTest',
	#superclass : 'IceAbstractTestCase',
	#instVars : [
		'dialog'
	],
	#category : 'Iceberg-UI-Tests-Dialogs',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Dialogs'
}

{ #category : 'testing' }
IceTipEditProjectDialogTest class >> isAbstract [
	^ self name = #IceTipEditProjectDialogTest
]

{ #category : 'asserting' }
IceTipEditProjectDialogTest >> assertSelected: aString [
	"The directory is the one to save, and the tree shows it selected"

	self assert: dialog selectedDirectoryPath pathString equals: aString.
	self
		assert: (dialog sourceDirectoryTree selectedItem relativeTo: self repository location) pathString
		equals: aString
]

{ #category : 'accessing' }
IceTipEditProjectDialogTest >> directoriesOnDisk [
	"The code directories, without those of Git"

	^ (self repository location allDirectories collect: [ :each | (each relativeTo: self repository location) pathString ]) reject: [ :each |
		  each isEmpty or: [ each beginsWith: '.git' ] ]
]

{ #category : 'running' }
IceTipEditProjectDialogTest >> openOn: aProject [
	"Build the widgets without opening the window, which the UI process would draw while the test changes the tree"

	dialog := IceTipEditProjectDialogPresenter newApplication: SpApplication new model: aProject.
	dialog asDialogWindow.
	dialog build
]

{ #category : 'running' }
IceTipEditProjectDialogTest >> setUp [

	super setUp.
	IceRepository registerRepository: self repository
]

{ #category : 'running' }
IceTipEditProjectDialogTest >> tearDown [

	fixture ifNotNil: [ IceRepository unregisterRepository: self repository ifAbsent: [  ] ].
	super tearDown
]
