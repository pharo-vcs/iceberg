"
I visit the tree of a merge and collect the paths that the merge writes or deletes on disk, without changing anything. `IceLibgitRepository>>#pathsWrittenBy:` creates me with a new index, which only holds the paths: it is never committed.
"
Class {
	#name : 'IceMergePathsVisitor',
	#superclass : 'IceIndexUpdateVisitor',
	#category : 'Iceberg-Libgit-Commit',
	#package : 'Iceberg-Libgit',
	#tag : 'Commit'
}

{ #category : 'accessing' }
IceMergePathsVisitor >> paths [

	^ index modifiedFilePaths collect: [ :path | path pathString ]
]

{ #category : 'operations' }
IceMergePathsVisitor >> removeFile: anIceFileDefinition [

	index addPath: anIceFileDefinition path
]

{ #category : 'operations' }
IceMergePathsVisitor >> removeFileReferenceInPath: aPath [
	"A removed directory is deleted with all that it holds."

	index addPath: aPath
]

{ #category : 'operations' }
IceMergePathsVisitor >> removePackage: anIcePackageDefinition [

	index addPackage: anIcePackageDefinition
]

{ #category : 'visiting' }
IceMergePathsVisitor >> visitConflictingOperation: anIceConflictingOperation [
	"The conflict can still be unresolved."

	anIceConflictingOperation leftOperation accept: self.
	anIceConflictingOperation rightOperation accept: self
]

{ #category : 'visiting' }
IceMergePathsVisitor >> visitRemoval: anIceRemoval [

	anIceRemoval definition removeFrom: self
]
