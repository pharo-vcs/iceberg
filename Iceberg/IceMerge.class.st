"
I implement the merge between two versions. I calculate the diff tree of each version and then calculate a merge tree containing the operations that should be applied to the right target tree to arrive to the left tree.

I am created by doing one of the following:

- IceMerge from: aVersion to: anotherVersion.

- IceMerge new
	sourceVersion: aVersion;
	targetVersion: anotherVersion;
	build;
	yourself
"
Class {
	#name : 'IceMerge',
	#superclass : 'Object',
	#instVars : [
		'mergeTree',
		'repository',
		'mergeCommit',
		'imageCommit',
		'changesToWorkingCopyTree',
		'sourceDiff',
		'targetDiff'
	],
	#category : 'Iceberg-Changes',
	#package : 'Iceberg',
	#tag : 'Changes'
}

{ #category : 'execution' }
IceMerge >> calculateChanges [

	| commonAncestor |
	mergeTree ifNotNil: [ ^ self ].

	commonAncestor := (self leftCommit commonAncestorWith: mergeCommit) ifNil: [ IceNoCommit new ].
	sourceDiff := self sourceVersion diffTo: commonAncestor.
	targetDiff := self targetVersion diffTo: commonAncestor.

	mergeTree := IceTreeMerger new merge: sourceDiff tree into: targetDiff tree.

	changesToWorkingCopyTree := self isInverseMerge
		                            ifTrue: [ IceTreeMerger new merge: targetDiff tree into: sourceDiff tree ]
		                            ifFalse: [ mergeTree ]
]

{ #category : 'private' }
IceMerge >> changedPackages [

	| packages |
	packages := Set new.
	self changedTrees do: [ :tree |
		tree do: [ :operation |
			operation definition isPackageDefinition ifTrue: [ packages add: (IcePackage named: operation definition name repository: repository) ] ] ].
	^ packages
]

{ #category : 'private' }
IceMerge >> changedTrees [
	"The image can come from any of the two versions, so I need the changes of both.
	The tree of the merge is not enough: for a class that the user kept, it no longer has the removals of the methods."

	^ {
		  self changesToWorkingCopyTree.
		  sourceDiff tree }
]

{ #category : 'private' }
IceMerge >> changesFromImageToHeadCommit [
	"Answer the changes that give to the image what the head commit has, for each node that one of the two versions changed.
	I compare with the image and not with its commit, since the user can load other versions while resolving the conflicts."

	| trees |
	trees := self changedTrees.
	^ (IceDiff new
		   sourceVersion: self headCommit;
		   targetVersion: repository workingCopy;
		   buildForPackages: self changedPackages;
		   tree) selectNodes: [ :node |
		  trees anySatisfy: [ :each | each resolve: node path ifPresent: [ :operation | true ] ifAbsent: [ false ] ] ]
]

{ #category : 'accessing' }
IceMerge >> changesToWorkingCopyTree [

	self calculateChanges.
	^ changesToWorkingCopyTree
]

{ #category : 'private' }
IceMerge >> complete: aNode with: sourceNodes [
	"Add the nodes that did not change, and forget the removals that nobody chose.
	A class completes its class side, then its package comes here again: a forgotten removal must not come back."

	sourceNodes do: [ :each |
		(aNode includesKey: each key)
			ifTrue: [
				| child |
				child := aNode / each key.
				(child value isResolved not and: [ child value chosenOperation isRemoval ]) ifTrue: [ aNode removeChild: child ] ]
			ifFalse: [ each value isRemoval ifFalse: [ aNode addNode: (each collect: [ :operation | IceNonConflictingOperation operation: operation ]) ] ] ]
]

{ #category : 'private' }
IceMerge >> completeKeptDefinitionsOf: aNode from: aSourceNode [
	"When one version removed a package, a class, a trait or the extension methods of a class, and the user kept it, keep all of it. What the other version did not change in it is no conflict, so the user could not choose it.
	aSourceNode is the same node in the changes of the source version, with also the definitions that did not change."

	aNode children do: [ :child |
		| sourceChild |
		sourceChild := aSourceNode / child key.
		self completeKeptDefinitionsOf: child from: sourceChild.
		(self isKeptOverRemoval: child value) ifTrue: [
			child definition isPackageDefinition
				ifTrue: [ self complete: child with: (sourceChild children reject: [ :each | self isRemovalChosenFor: each in: child ]) ]
				ifFalse: [
					| keys |
					keys := self keysOfWholeDefinitionOf: child removedBy: child value.
					self complete: child with: sourceChild children.
					self complete: aNode with: (aSourceNode children select: [ :each | keys includes: each key ]) ] ] ]
]

{ #category : 'enumerating' }
IceMerge >> conflictsDo: aBlockClosure [ 
	
	mergeTree do: [ :each |
		each isConflict ifTrue: [ aBlockClosure value: each value ] ]
]

{ #category : 'execution' }
IceMerge >> execute [
	"at begining of this, there is a possibility that imageCommit needs to be 'fixed' to use."

	| commitToAdvance |
	mergeCommit validateCanMerge.
	self isAlreadyMerged ifTrue: [ ^ self ].
	self validateKeepsFileChanges.

	" 1 - Merge changes.
	If the image and merge commit are the same, and the headCommit is their ancestor, we should do nothing.
	Otherwise, we should merge the two commits we have, discerning well which is the left and which is the right commit."
	self resolveConflicts.
	commitToAdvance := self updateHead.

	self updateWorkingCopy.

	^ commitToAdvance
]

{ #category : 'testing' }
IceMerge >> hasConflicts [
	
	self calculateChanges.
	^ mergeTree anySatisfy: [ :e | e isConflict ]
]

{ #category : 'accessing' }
IceMerge >> headCommit [
	^ repository headCommit
]

{ #category : 'accessing' }
IceMerge >> imageCommit [
	
	^ imageCommit ifNil: [ imageCommit := repository workingCopy referenceCommit ]
]

{ #category : 'testing' }
IceMerge >> isAlreadyMerged [
	"The commit is already merged in the image and in the head commit.
	This means the selected commit is already in the history and there is nothing to do about it."

	^ mergeCommit isAncestorOf: self leftCommit
]

{ #category : 'testing' }
IceMerge >> isEmpty [
	
	^ mergeTree isEmpty
]

{ #category : 'testing' }
IceMerge >> isFastForward [
	^ self headCommit isAncestorOf: mergeCommit
]

{ #category : 'testing' }
IceMerge >> isInverseMerge [
	"When the image commit corresponds to the mergeCommit. 
	It means we are in an inverse merge. We want to merge the changes from the image into head commit.
	
	This is false when the image commit corresponds with head. In this other scenario, we want to merge the changes from the merge commit into head commit."
	^ self imageCommit = mergeCommit
]

{ #category : 'private' }
IceMerge >> isKeptOverRemoval: anOperation [

	| definition |
	(anOperation isConflict and: [ anOperation isResolved ]) ifFalse: [ ^ false ].
	definition := anOperation definition.
	(definition isPackageDefinition or: [
		 definition isClassDefinition or: [ definition isTraitDefinition or: [ definition isExtensionDefinition ] ] ]) ifFalse: [
			^ false ].
	^ (anOperation leftOperation isRemoval or: [ anOperation rightOperation isRemoval ]) and: [
		  anOperation chosenOperation isRemoval not ]
]

{ #category : 'testing' }
IceMerge >> isMerged [
	
	^ mergeTree allSatisfy: [ :operation |
		operation isConflict not or: [ operation isResolved ] ]
]

{ #category : 'private' }
IceMerge >> isRemovalChosenFor: aNode in: aPackageNode [

	^ (self keysOfWholeDefinitionOf: aNode removedBy: aPackageNode value) anySatisfy: [ :each |
		  (aPackageNode includesKey: each) and: [
			  | operation |
			  operation := (aPackageNode / each) value.
			  operation isResolved and: [ operation chosenOperation isRemoval ] ] ]
]

{ #category : 'private' }
IceMerge >> keysOfWholeDefinitionOf: aNode removedBy: aConflict [
	"A class has a node for each side, but it is one definition, so they stay or go together.
	The extension methods of a class are one file, so they stay or go together when one version removed the file. When this version removed only the methods of one side, the other side does not depend on this conflict."

	| className keys removingTree |
	className := aNode key withoutSuffix: ' class'.
	keys := {
		        className.
		        (className , ' class') }.
	aNode definition isExtensionDefinition ifFalse: [ ^ keys ].

	removingTree := (aConflict leftOperation isRemoval
		                 ifTrue: [ sourceDiff ]
		                 ifFalse: [ targetDiff ]) tree.
	^ keys select: [ :each |
		  each = aNode key or: [
			  removingTree resolve: aNode parent path / each ifPresent: [ :operation | operation isRemoval ] ifAbsent: [ false ] ] ]
]

{ #category : 'accessing' }
IceMerge >> leftCommit [

	^ self isInverseMerge
		ifTrue: [ self headCommit ]
		ifFalse: [ self imageCommit ].

]

{ #category : 'accessing' }
IceMerge >> mergeCommit: aCommit [ 
	mergeCommit := aCommit
]

{ #category : 'accessing' }
IceMerge >> mergeTree [
	self calculateChanges.
	^ mergeTree
]

{ #category : 'accessing' }
IceMerge >> packageNodeOf: aNode ifNone: aBlock [
	"Answer the node of the package that holds this node of my tree. The files of the repository have none."

	^ aNode withAllParentNodes detect: [ :each | each definition isPackageDefinition ] ifNone: aBlock
]

{ #category : 'accessing' }
IceMerge >> repository [
	
	^ repository
]

{ #category : 'accessing' }
IceMerge >> repository: anIceRepository [ 
	repository := anIceRepository
]

{ #category : 'execution' }
IceMerge >> resolveConflicts [
	self hasConflicts
		ifTrue: [ | resolved |
			"Abort merge and signal for manual merge. 
				Index is not saved and repository will be discarded, 
				so no further action is needed to abort the merge"
			resolved := IceMergeResolutionRequest new
				merger: self;
				signal: 'Merging ' , mergeCommit description , ' into ' , self leftCommit description.
			resolved
				ifFalse: [ IceMergeAborted signal ].
			self completeKeptDefinitionsOf: mergeTree from: sourceDiff mergedTree ]
]

{ #category : 'accessing' }
IceMerge >> sourceDescription [
	^ 'Working Copy version: ' , self repository workingCopy description
]

{ #category : 'accessing' }
IceMerge >> sourceVersion [
	"This is the commit that will provide the changes. 
	In a merge, the commit providing the changes is the merge commit."

	^ mergeCommit
]

{ #category : 'accessing' }
IceMerge >> targetDescription [
	^ 'Merging commit: ' , self sourceVersion description
]

{ #category : 'accessing' }
IceMerge >> targetOperationFor: aNode [
	"Answer the operation that puts back in the image what the target version has for a node of my tree.
	I read it from the target version, since the operations of the tree only know the common ancestor when the target version did not change the node."

	| packageNode tree |
	packageNode := self
		               packageNodeOf: aNode
		               ifNone: [ "Only packages are loaded in the image" ^ IceNoModification definition: aNode definition ].

	tree := IceNode new.
	IceMCPackageImporter new
		package: (IcePackage named: packageNode key repository: repository);
		version: self targetVersion;
		importOn: tree.

	^ tree
		  resolve: (RelativePath withAll: (aNode allPathSegments allButFirst: packageNode allPathSegments size - 1))
		  ifPresent: [ :definition | IceNoModification definition: definition ]
		  ifAbsent: [ IceRemoval definition: aNode definition ]
]

{ #category : 'accessing' }
IceMerge >> targetVersion [
	"This is the commit that will receive the changes. 
	In a merge, the commit receiving the changes is the head of the repository."
	^ self leftCommit
]

{ #category : 'accessing' }
IceMerge >> tree [
	"Returns the tree to merge.
	Polymorphic with an ice Diff"
	^ self mergeTree
]

{ #category : 'accessing' }
IceMerge >> treeToShow [
	"Returns the tree to show in the UI.
	Polymorphic with an ice Diff"
	^ self changesToWorkingCopyTree
]

{ #category : 'private' }
IceMerge >> unloadPackagesRemovedFromHeadCommit [

	self changedPackages do: [ :package | (self headCommit includesPackageNamed: package name) ifFalse: [ repository workingCopy unloadPackage: package ] ]
]

{ #category : 'accessing' }
IceMerge >> unresolvedConflictCount [

	^ mergeTree count: [ :operation |
		operation isConflict and: [ operation isResolved not ] ]
]

{ #category : 'execution' }
IceMerge >> updateHead [
	" 2 - Update HEAD.
	If the merged commits are from diverging branches, generate a merge commit.
	Then, adopt the commit in
	 - the working copy
	 - the current branch"

	self headCommit = mergeCommit ifTrue: [ "Only the image is behind. Moving the branch to its own commit would discard the changes of the files on the disk that are not committed."
		repository workingCopy adoptCommit: mergeCommit.
		^ self ].
	self isFastForward
		ifTrue: [ "There is no need to write the changes on the disk. Advancing the branch checks the commit out."
			repository workingCopy adoptCommit: mergeCommit.
			repository fastForwardTo: mergeCommit ]
		ifFalse: [ "Merge case. The commit advances the branch."
			repository workingCopy setMergeStateBetweenCommits: {
				self leftCommit.
				mergeCommit }.
			repository workingCopy commitChanges: self withMessage: 'Merge ' , mergeCommit id asString force: true.
			repository checkoutFilesWrittenBy: self ]
]

{ #category : 'execution' }
IceMerge >> updateWorkingCopy [
	" 3 - Load changes in the image.
	In case the commit was already in the history, merge is a null object with no changes.
	A new merge commit has the choices of the user, so the image gets the changes from this commit."

	| workingCopy |
	workingCopy := repository workingCopy.
	self headCommit = mergeCommit
		ifTrue: [ workingCopy loadChangesInWorkingCopy: self changesToWorkingCopyTree ]
		ifFalse: [
			| changes |
			self unloadPackagesRemovedFromHeadCommit.
			changes := self changesFromImageToHeadCommit.
			"The loader only warns when the image cannot have a definition, so compare these packages with the commit after the load."
			self changedPackages do: [ :package | package isLoaded ifTrue: [ (workingCopy packageNamed: package name) beDirty ] ].
			workingCopy loadChangesInWorkingCopy: changes ].
	workingCopy refreshDirtyPackages
]

{ #category : 'validation' }
IceMerge >> validateKeepsFileChanges [
	"Signal an error, before anything changes, if I would overwrite changes of the files on the disk that are not committed, or if there is no branch to advance."

	self headCommit = mergeCommit ifTrue: [ "Only the image is behind" ^ self ].
	repository head validateIsBranch.
	self isFastForward
		ifTrue: [ repository validateCanFastForwardTo: mergeCommit ]
		ifFalse: [ repository validateCanWriteMerge: self ]
]
