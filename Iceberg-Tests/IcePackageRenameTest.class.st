"
I test that a repository follows the packages renamed in the image.

Unlike most Iceberg tests, I do not use a Ring working copy but the real one (IceWorkingCopy), and I register my repository, since I check what a rename in the image does to it. I create my mock packages in the image and remove them at the end of each test.

## Variables

### Instance variables

- **factory** (`IceGitTestFactory`): creates and deletes the git repository.
- **repository** (`IceLibgitRepository`): a registered repository with one commit, holding the package to rename.
"
Class {
	#name : 'IcePackageRenameTest',
	#superclass : 'TestCase',
	#instVars : [
		'factory',
		'repository'
	],
	#category : 'Iceberg-Tests-Changes',
	#package : 'Iceberg-Tests',
	#tag : 'Changes'
}

{ #category : 'helpers' }
IcePackageRenameTest >> commitPackageNotLoaded [
	"Commit a second package, that has the new name and a class of its own, then unload it"

	self class classInstaller make: [ :builder |
		builder
			name: #IcebergMockNotLoadedClass;
			package: self newName ].
	self workingCopy addPackageNamed: self newName.
	repository commitWithMessage: 'Second package'.
	self packageOrganizer removePackage: self newName
]

{ #category : 'accessing' }
IcePackageRenameTest >> newName [

	^ #IcebergMockNewPackage
]

{ #category : 'accessing' }
IcePackageRenameTest >> oldName [

	^ #IcebergMockOldPackage
]

{ #category : 'helpers' }
IcePackageRenameTest >> rename: aName to: anotherName [

	(self packageOrganizer packageNamed: aName) renameTo: anotherName
]

{ #category : 'running' }
IcePackageRenameTest >> setUp [

	super setUp.
	self class classInstaller make: [ :builder |
		builder
			name: #IcebergMockRenamedPackageClass;
			package: self oldName ].
	factory := IceGitTestFactory new.
	repository := factory newRepositoryNamed: 'package-rename' withSubdirectory: 'src'.
	repository workingCopy: (IceWorkingCopy repository: repository).
	self workingCopy addPackageNamed: self oldName.
	repository commitWithMessage: 'Initial commit'.
	IceRepository registerRepository: repository
]

{ #category : 'running' }
IcePackageRenameTest >> tearDown [

	repository ifNotNil: [
		IceRepository unregisterRepository: repository ifAbsent: [  ].
		factory tearDownWithRepository: repository ].
	{ self oldName. self newName. self temporaryName } do: [ :name | self packageOrganizer removePackage: name ].
	super tearDown
]

{ #category : 'accessing' }
IcePackageRenameTest >> temporaryName [

	^ #IcebergMockTemporaryPackage
]

{ #category : 'tests' }
IcePackageRenameTest >> testDiscardChangesDoesNotLoadAPackageRemovedFromTheRepository [

	self commitPackageNotLoaded.
	(self workingCopy packageNamed: self newName) remove.

	repository discardChanges.

	self deny: (self packageOrganizer hasPackage: self newName)
]

{ #category : 'tests' }
IcePackageRenameTest >> testDiscardChangesKeepsAPackageRemovedFromTheRepository [
	"The package can have moved to another repository: its code is no longer a change of this one"

	| class |
	class := self packageOrganizer environment at: #IcebergMockRenamedPackageClass.
	(self workingCopy packageNamed: self oldName) remove.
	class compile: 'newWork' classified: 'accessing'.

	repository discardChanges.

	self assert: (class includesSelector: #newWork)
]

{ #category : 'tests' }
IcePackageRenameTest >> testDiscardChangesKeepsARenameAlreadyCommitted [

	self rename: self oldName to: self newName.
	repository commitWithMessage: 'Rename the package'.

	repository discardChanges.

	self assertCollection: self workingCopy packageNames hasSameElements: { self newName }.
	self assert: (self packageOrganizer hasPackage: self newName).
	self assertEmpty: repository workingCopyDiff
]

{ #category : 'tests' }
IcePackageRenameTest >> testDiscardChangesUndoesSeveralRenames [
	"The first package can take its name back only once the second one has freed it"

	| class |
	class := self packageOrganizer environment at: #IcebergMockRenamedPackageClass.
	self class classInstaller make: [ :builder |
		builder
			name: #IcebergMockOtherClass;
			package: self newName ].
	self workingCopy addPackageNamed: self newName.
	repository commitWithMessage: 'Second package'.
	self rename: self oldName to: self temporaryName.
	self rename: self newName to: self oldName.
	self rename: self temporaryName to: self newName.
	self assert: repository isModified.

	repository discardChanges.

	self assertCollection: self workingCopy packageNames hasSameElements: { self oldName. self newName }.
	self assert: class package name equals: self oldName.
	self assertEmpty: repository workingCopyDiff
]

{ #category : 'tests' }
IcePackageRenameTest >> testDiscardChangesUndoesTheRename [

	| class |
	class := self packageOrganizer environment at: #IcebergMockRenamedPackageClass.
	self rename: self oldName to: self newName.

	repository discardChanges.

	self assertCollection: self workingCopy packageNames hasSameElements: { self oldName }.
	self assert: class package name equals: self oldName.
	self deny: (self packageOrganizer hasPackage: self newName).
	self assertEmpty: repository workingCopyDiff
]

{ #category : 'tests' }
IcePackageRenameTest >> testDiscardChangesUndoesTheRenameToTheNameOfAPackageNotLoaded [

	| class |
	class := self packageOrganizer environment at: #IcebergMockRenamedPackageClass.
	self commitPackageNotLoaded.
	self rename: self oldName to: self newName.

	repository discardChanges.

	self assertCollection: self workingCopy packageNames hasSameElements: { self oldName. self newName }.
	self assert: class package name equals: self oldName.
	self deny: (self packageOrganizer hasPackage: self newName).
	self assertEmpty: repository workingCopyDiff
]

{ #category : 'tests' }
IcePackageRenameTest >> testRenameBackFromTheNameOfAPackageNotLoadedListsBoth [

	self commitPackageNotLoaded.

	self rename: self oldName to: self newName.
	self rename: self newName to: self oldName.

	self assertCollection: self workingCopy packageNames hasSameElements: { self oldName. self newName }.
	self deny: repository isModified.
	self assertEmpty: repository workingCopyDiff
]

{ #category : 'tests' }
IcePackageRenameTest >> testRenameBackInARepositoryThatOnlyListsTheNewName [
	"The repository has a package with the new name, not loaded, and not the renamed one"

	self commitPackageNotLoaded.
	(self workingCopy packageNamed: self oldName) remove.

	self rename: self oldName to: self newName.
	self assert: repository isModified.

	self rename: self newName to: self oldName.
	self assertCollection: self workingCopy packageNames hasSameElements: { self newName }.
	self deny: repository isModified
]

{ #category : 'tests' }
IcePackageRenameTest >> testRenameBackLeavesNoChange [

	self rename: self oldName to: self newName.
	self rename: self newName to: self oldName.

	self assertCollection: self workingCopy packageNames hasSameElements: { self oldName }.
	self deny: repository isModified.
	self assertEmpty: repository workingCopyDiff
]

{ #category : 'tests' }
IcePackageRenameTest >> testRenameInAMissingRepository [
	"Without its folder, the repository cannot tell whether the package changed"

	repository free.
	repository location ensureDeleteAll.

	self rename: self oldName to: self newName.
	self assert: (self workingCopy packageNamed: self newName) isDirty.

	self rename: self newName to: self oldName.
	self assert: (self workingCopy packageNamed: self oldName) isDirty
]

{ #category : 'tests' }
IcePackageRenameTest >> testRenameInTwoRepositories [

	| other |
	other := IceMemoryRepository new.
	other workingCopy: (IceWorkingCopy repository: other).
	other workingCopy addPackageNamed: self oldName.
	IceRepository registerRepository: other.

	[ self rename: self oldName to: self newName ] ensure: [ IceRepository unregisterRepository: other ifAbsent: [  ] ].

	{ repository. other } do: [ :each |
		self assertCollection: each workingCopy packageNames hasSameElements: { self newName }.
		self assert: each isModified ]
]

{ #category : 'tests' }
IcePackageRenameTest >> testRenameIsCommitted [

	self rename: self oldName to: self newName.
	self assertCollection: self workingCopy packageNames hasSameElements: { self newName }.
	self assert: repository isModified.

	repository commitWithMessage: 'Rename the package'.

	self assertCollection: repository head commit packageNames hasSameElements: { self newName }.
	self deny: repository isModified
]

{ #category : 'tests' }
IcePackageRenameTest >> testRenameOfPackageOutOfTheRepositoryChangesNothing [

	self workingCopy basicRemovePackage: (self workingCopy packageNamed: self oldName).

	self rename: self oldName to: self newName.

	self assertEmpty: self workingCopy packageNames
]

{ #category : 'tests' }
IcePackageRenameTest >> testRenameToTheNameOfAPackageNotLoadedTakesItsPlace [

	self commitPackageNotLoaded.

	self rename: self oldName to: self newName.
	self assertCollection: self workingCopy packageNames hasSameElements: { self newName }.
	self assert: repository isModified.

	repository commitWithMessage: 'Rename the package'.

	self deny: (repository location / self oldName) exists.
	self
		assertCollection: (repository location / self newName) fileNames
		hasSameElements: { 'package.st'. 'IcebergMockRenamedPackageClass.class.st' }
]

{ #category : 'accessing' }
IcePackageRenameTest >> workingCopy [

	^ repository workingCopy
]
