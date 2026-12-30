"
I am a diff between two Iceberg Commitish's. I calculate a diff by:

 - Asking to the repository the list of changed files/packages between the two versions. These are obtained, for example, by the Monticello dirty flags and the list of modified files provided by Git.
 - Using that list, the diff calculates two trees of IceDefinition. Those trees are represented as compositions of IceNode.
 - Then, the two trees are diff'd (see #diff:with:), and a tree of differences is obtained. This tree is also a composition of IceNodes, but contains IceOperation objects instead (additions, deletions and modifications).

The diff is calculated from left to right. This means that the resulting operations are the operations to apply on the right tree (the destination) to obtain the same tree as in the left (the source).

I am created by doing one of the following:

- IceDiff from: aVersion to: anotherVersion.

- IceDiff new
	sourceVersion: aVersion;
	targetVersion: anotherVersion;
	build;
	yourself
"
Class {
	#name : 'IceDiff',
	#superclass : 'Object',
	#instVars : [
		'tree',
		'source',
		'target',
		'writerClass',
		'mergedTree'
	],
	#category : 'Iceberg-Changes',
	#package : 'Iceberg',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
IceDiff class >> from: sourceCommitish to: targetCommitish [
	
	^ self new
		sourceVersion: sourceCommitish;
		targetVersion: targetCommitish;
		build;
		yourself
]

{ #category : 'visiting' }
IceDiff >> accept: aVisitor [
	
	^ tree accept: aVisitor
]

{ #category : 'building' }
IceDiff >> build [

	self buildForChanges: (source changesTo: target)
]

{ #category : 'building' }
IceDiff >> buildForAllFiles [

	| files changes |
	files := (source fileSystem childNames, target fileSystem childNames) asSet.
	changes := files collect: [ :each | IceGitChange on: each ].
	
	self buildForChanges: changes
]

{ #category : 'building' }
IceDiff >> buildForChanges: aCollection [

	| leftTree rightTree |
	leftTree := IceNode value: IceRootDefinition new.
	rightTree := IceNode value: IceRootDefinition new.

	aCollection
		do: [ :change |
				change accept: (IceChangeImporter new
						 version: source;
						 diff: self;
						 parentNode: leftTree;
						 yourself).

				change accept: (IceChangeImporter new
						 version: target;
						 diff: self;
						 parentNode: rightTree;
						 yourself) ]
		displayingProgress: [ :change | change displayingProgressString ]
		every: 200.

	mergedTree := self mergedTreeOf: leftTree with: rightTree.
	tree := mergedTree select: [ :operation | operation hasChanges ]
]

{ #category : 'building' }
IceDiff >> buildForPackages: aCollection [

	self buildForChanges: (aCollection collect: [ :package | IceImageChange package: package ])
]

{ #category : 'building' }
IceDiff >> buildFull [

	"Image changes should be processed before commit changes
	to take into account changes in the image"
	self buildForChanges: self imageChanges, (source referenceCommit changesTo: target) asArray
]

{ #category : 'testing' }
IceDiff >> canRevertChanges [
	
	^ source canRevertChanges
]

{ #category : 'accessing' }
IceDiff >> codeSubdirectoryNode [

	^ self codeSubdirectoryNodeIfNone: [ NotFound signalFor: self repository subdirectory ]
]

{ #category : 'accessing' }
IceDiff >> codeSubdirectoryNodeIfNone: aBlock [
	"A diff whose changes are all outside the code subdirectory has no node for it"

	^ self repository subdirectory
		  ifNotEmpty: [ tree firstNodeSuchThat: [ :definition | self isCodeSubdirectory: definition ] ifNone: aBlock ]
		  ifEmpty: [ tree ]
]

{ #category : 'copying' }
IceDiff >> copyWithOnly: aCollection [
	"Answer a copy of me with only the selected nodes that change something.
	A selected node is found by its path, so a change selected in an earlier diff is found again with its current contents, for example after fixing critiques before committing.
	A selected node without change of its own (a package or a class around changed methods) stays only to group a selected change below it, so a selection without change gives an empty diff."

	| selectedPaths treeCopy |
	selectedPaths := aCollection collect: [ :node | node path ] as: Set.
	treeCopy := tree selectNodes: [ :node | node value hasChanges and: [ selectedPaths includes: node path ] ].

	^ self class new
		  sourceVersion: source;
		  targetVersion: target;
		  diffTree: treeCopy;
		  yourself
]

{ #category : 'copying' }
IceDiff >> copyWithoutPackagesNamed: names [

	| copy |
	copy := self class new
		        sourceVersion: source;
		        targetVersion: target;
		        diffTree: (tree select: [ :operation | operation hasChanges ]);
		        yourself.
	(copy packages select: [ :each | names includes: each key ]) do: [ :each | copy codeSubdirectoryNode removeChild: each ].
	"A directory that has no other change goes too"
	^ copy diffTree: (copy tree select: [ :operation | operation hasChanges ])
]

{ #category : 'accessing' }
IceDiff >> description [
	
	^ target description
]

{ #category : 'operations' }
IceDiff >> diff: leftTree with: rightTree [

	^ (self mergedTreeOf: leftTree with: rightTree)
		select: [ :operation | operation hasChanges ]
]

{ #category : 'accessing' }
IceDiff >> diffTree: anIceTreeDiff [

	tree := anIceTreeDiff
]

{ #category : 'building' }
IceDiff >> imageChanges [

	^ self imageChangesForPackages: source loadedPackages
]

{ #category : 'building' }
IceDiff >> imageChangesForPackages: aCollection [

	^ aCollection collect: [ :package | IceImageChange package: package ] as: Array
]

{ #category : 'testing' }
IceDiff >> includesPackageNamed: aString [
	^ self isEmpty not
		and: [ self codeSubdirectoryNode includesKey: aString ]
]

{ #category : 'testing' }
IceDiff >> isCodeSubdirectory: aNode [
	
	| nodeLocation repositorySubdirectoryLocation |
	nodeLocation := self repository location resolve: aNode path.
	repositorySubdirectoryLocation := self repository subdirectoryReference.
	^ nodeLocation pathString = repositorySubdirectoryLocation pathString
]

{ #category : 'testing' }
IceDiff >> isEmpty [
	
	^ tree isEmpty
]

{ #category : 'testing' }
IceDiff >> isValidPackage: aFileReference [
	
	^ self writerClass isValidPackage: aFileReference
]

{ #category : 'accessing' }
IceDiff >> mergedTree [
	^ mergedTree
]

{ #category : 'operations' }
IceDiff >> mergedTreeOf: leftTree with: rightTree [
	
	^ leftTree
		mergeWith: rightTree
		onLeft: [ :definition | IceAddition definition: definition ]
		onRight: [ :definition | IceRemoval definition: definition ]
		onMerge: [ :left :right |
			left = right
				ifTrue: [ IceNoModification definition: left ]
				ifFalse: [ IceModification left: left right: right ] ]
]

{ #category : 'converting' }
IceDiff >> packageNameFromDirectory: aString [ 
	
	^ self writerClass packageNameFromDirectory: aString
]

{ #category : 'accessing' }
IceDiff >> packages [

	tree isEmpty ifTrue: [ ^ #(  ) ].
	^ (self codeSubdirectoryNodeIfNone: [ ^ #(  ) ]) children
]

{ #category : 'accessing' }
IceDiff >> repository [
	
	^ source repository
]

{ #category : 'accessing' }
IceDiff >> sourceVersion [
	
	^ source
]

{ #category : 'accessing' }
IceDiff >> sourceVersion: aCommitish [
	
	source := aCommitish
]

{ #category : 'accessing' }
IceDiff >> targetVersion [
	
	^ target
]

{ #category : 'accessing' }
IceDiff >> targetVersion: aCommitish [
	
	target := aCommitish
]

{ #category : 'accessing' }
IceDiff >> tree [
	^ tree
]

{ #category : 'accessing' }
IceDiff >> treeToShow [
	"Returns the tree to show in the UI.
	For a diff it is always the same tree.
	Polymorphic with an ice merge"
	^ self tree
]

{ #category : 'converting' }
IceDiff >> writerClass [
	
	"I am cached per instance of diff because obtaining the writer class is an expensive operation (600ms per call)"
	^ writerClass ifNil: [ writerClass := self repository writerClass ]
]
