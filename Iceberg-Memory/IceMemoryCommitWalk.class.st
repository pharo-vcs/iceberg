"
I walk the history of an `IceMemoryRepository`, from a commit, branch or tag to its ancestors. `IceMemoryRepository>>#newCommitWalk` creates me.

## Variables

### Instance variables

- **queue** (`OrderedCollection` of `IceCommit`): the commits still to visit.
- **hiddenCommits** (`OrderedCollection` of `IceCommit`): the commits not to answer, set by `uptoCommit:`.
"
Class {
	#name : 'IceMemoryCommitWalk',
	#superclass : 'IceAbstractCommitWalk',
	#instVars : [
		'queue',
		'hiddenCommits'
	],
	#category : 'Iceberg-Memory-Core',
	#package : 'Iceberg-Memory',
	#tag : 'Core'
}

{ #category : 'initialization' }
IceMemoryCommitWalk >> close [
	"Nothing to do in memory"

	
]

{ #category : 'walking' }
IceMemoryCommitWalk >> commitsDo: aBlock [ 
	self rawResultsDo: aBlock
]

{ #category : 'instance creation' }
IceMemoryCommitWalk >> fromBranch: aBranch [
	
	self fromCommit: aBranch commit
]

{ #category : 'walk definition' }
IceMemoryCommitWalk >> fromCommit: anIceMemoryCommit [ 
	
	queue add: anIceMemoryCommit
]

{ #category : 'walk definition' }
IceMemoryCommitWalk >> fromTag: anIceTag [ 
	self shouldBeImplemented.
]

{ #category : 'initialization' }
IceMemoryCommitWalk >> initialize [

	super initialize.
	queue := OrderedCollection new.
	hiddenCommits := OrderedCollection new
]

{ #category : 'walk definition' }
IceMemoryCommitWalk >> rawResultsDo: aBlockClosure [

	| current |
	[ queue isNotEmpty ] whileTrue: [
			current := queue removeFirst.
			(hiddenCommits includes: current) ifFalse: [
					queue addAllLast: current ancestors.
					aBlockClosure value: current ] ]
]

{ #category : 'walk definition' }
IceMemoryCommitWalk >> uptoCommit: aCommit [
	"Stop at aCommit and at everything reachable from it"

	| pending |
	pending := OrderedCollection with: aCommit.
	[ pending isNotEmpty ] whileTrue: [
			| current |
			current := pending removeFirst.
			(hiddenCommits includes: current) ifFalse: [
					hiddenCommits add: current.
					pending addAll: current ancestors ] ]
]
