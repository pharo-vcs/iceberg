"
I am a commit walk without commits, answered for a branch with no commit yet by `IceUnbornBranch>>#newCommitWalk`.
"
Class {
	#name : 'IceNullCommitWalk',
	#superclass : 'Object',
	#category : 'Iceberg-Core',
	#package : 'Iceberg',
	#tag : 'Core'
}

{ #category : 'initialization' }
IceNullCommitWalk >> close [
	"Nothing to do here"

	
]

{ #category : 'accessing' }
IceNullCommitWalk >> commits [
	"A null commit walk has no commits"
	^ #()
]

{ #category : 'accessing' }
IceNullCommitWalk >> commitsDo: aBlock [ 
	"Do nothing. A null commit does not has any commits to walk."
]
