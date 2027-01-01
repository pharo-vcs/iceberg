"
I import the changes of a git commit into the tree of an `IceDiff`, creating the nodes of the directories, packages and files the changes touch. `IceChangeImporter>>#visitGitChange:` creates me.

## Variables

### Instance variables

- **path** (`RelativePath`): the path of the file I import.
- **diff** (`IceDiff`): the diff whose tree I fill.
- **version** (`IceCommitish` or `IceWorkingCopy`): the version to import. The changed files are read from its commit, and the code of a working copy from the image.
"
Class {
	#name : 'IceGitChangeImporter',
	#superclass : 'Object',
	#instVars : [
		'path',
		'diff',
		'version'
	],
	#category : 'Iceberg-Libgit-Changes',
	#package : 'Iceberg-Libgit',
	#tag : 'Changes'
}

{ #category : 'accessing' }
IceGitChangeImporter >> diff: anIceDiff [ 
	diff := anIceDiff
]

{ #category : 'building' }
IceGitChangeImporter >> ensureDirectory: aFileReference inParentNode: aNode [
	
	aNode childAt: aFileReference basename ifPresent: [ :node |
		self assert: node value isDirectoryDefinition.
		^ node ].
	^ aNode addChild: (IceDirectoryDefinition named: aFileReference basename path: aNode path / aFileReference basename)
]

{ #category : 'building' }
IceGitChangeImporter >> ensurePackageFromDirectory: aFileReference inParentNode: aParentNode [
	
	| importer packageName package |
	
	packageName := version writerClass packageNameFromDirectory: aFileReference.
	
	"Package already exists"
	(aParentNode includesKey: packageName)
		ifTrue: [ ^ self ].
	
	package := IcePackage
		named: packageName
		repository: self repository.
	
	importer := IceMCPackageImporter new
		package: package;
		version: version;
		yourself.
	^ importer importOn: aParentNode
]

{ #category : 'importing' }
IceGitChangeImporter >> importOn: aNode [

	| currentSegment fileReference filePath |
	currentSegment := path segments first.
	filePath := aNode path / currentSegment.

	"Read the files of the commit and not the ones on the disk: the clone can be on another commit than the image, and miss a package that the image has."
	fileReference := version referenceCommit fileSystem resolve: filePath.

	"Do not import if the file does not exist in git"
	fileReference exists ifFalse: [ ^ self ].

	"If I represent a package, let's do it and do nothing else.
	This could be optimized to add the exact methods and avoid MC diff afterwards"
	((diff isCodeSubdirectory: aNode) and: [ version writerClass isValidPackage: fileReference ]) ifTrue: [ ^ self ensurePackageFromDirectory: fileReference inParentNode: aNode ].

	"If I do not represent a package, I may be a file or a directory that may (recursively) contain a method or a package.
	For now, we only support packages inside the declared subdirectory (or root otherwise).
	All other changes are simple directory/file changes"

	"If path = 1 this means it is not a directory"
	path size = 1 ifTrue: [ | treeEntry |
		"The entry in the tree of the commit tells both whether this is a file and its mode, so look it up only once"
		treeEntry := fileReference fileSystem store nodeAt: fileReference path.
		treeEntry isBlob ifTrue: [
			^ aNode addChild: ((IceFileDefinition named: currentSegment path: filePath fileReference: fileReference)
					   mode: treeEntry fileMode value;
					   yourself) ] ].

	"Otherwise, we recursively create a directory structure.
	If path size = 0 we should stop recursion"
	path size > 1 ifTrue: [ self nextPath importOn: (self ensureDirectory: fileReference inParentNode: aNode) ]
]

{ #category : 'building' }
IceGitChangeImporter >> nextPath [

	^ IceGitChangeImporter new
		path: (RelativePath withAll: path segments allButFirst);
		diff: diff;
		version: version;
		yourself.
]

{ #category : 'accessing' }
IceGitChangeImporter >> path: aRelativePath [ 
	path := aRelativePath
]

{ #category : 'accessing' }
IceGitChangeImporter >> repository [
	
	^ diff repository
]

{ #category : 'accessing' }
IceGitChangeImporter >> version: aVersion [
	
	version := aVersion
]
