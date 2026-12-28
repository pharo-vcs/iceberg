"
I am a modification in a tree. I contain the definition I'm changing (right) and the new (left) version of the definition. I know what is the icon for modification and how to calculate a conflict with other operations.
"
Class {
	#name : 'IceModification',
	#superclass : 'IceOperation',
	#instVars : [
		'oldNode'
	],
	#category : 'Iceberg-Changes',
	#package : 'Iceberg',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
IceModification class >> left: leftDefinition right: rightDefinition [

	^ self new
		leftDefinition: leftDefinition;
		rightDefinition: rightDefinition;
		yourself
]

{ #category : 'comparing' }
IceModification >> = anotherOperation [

	^ super = anotherOperation
		and: [ self rightDefinition = anotherOperation rightDefinition ]
]

{ #category : 'visiting' }
IceModification >> accept: aVisitor [
	
	^ aVisitor visitModification: self
]

{ #category : 'merging' }
IceModification >> changesOnlyMode [

	^ self leftDefinition changesOnlyModeOf: self rightDefinition
]

{ #category : 'operations' }
IceModification >> inverse [
	
	^ IceModification left: self rightDefinition right: self leftDefinition
]

{ #category : 'testing' }
IceModification >> isModification [
	
	^ true
]

{ #category : 'accessing' }
IceModification >> leftContents [
	
	^ definition contents
]

{ #category : 'merging' }
IceModification >> mergeModeOf: anIceModification [

	^ self class
		  left: (self leftDefinition mergeModeOf: anIceModification leftDefinition from: self rightDefinition)
		  right: self rightDefinition
]

{ #category : 'merging' }
IceModification >> mergeWithLeftAddition: anIceAddition [ 
	
	"This should not happen. If I represent a modification of a node, that means that the original definition existed on the base version.
	Thus, the right version can never ADD an already existing version. It can remove it or modify it."
	self shouldNotImplement
]

{ #category : 'merging' }
IceModification >> mergeWithLeftModification: anIceModification [ 

	| left right |
	left := anIceModification mergeModeOf: self.
	right := self mergeModeOf: anIceModification.

	"If the modification is the same, I can just keep any of them. If a side changed only the mode of a file, the other one has that mode now."
	(left leftDefinition = right leftDefinition or: [ right changesOnlyMode ])
		ifTrue: [ ^ IceNonConflictingOperation operation: left ].
	left changesOnlyMode ifTrue: [ ^ IceNonConflictingOperation operation: right ].

	^ IceConflictingOperation left: left right: right
]

{ #category : 'merging' }
IceModification >> mergeWithLeftNoOperation: anIceNoModification [ 
	
	^ IceNonConflictingOperation operation: self
]

{ #category : 'merging' }
IceModification >> mergeWithLeftRemoval: anIceRemoval [ 
	
	^ IceConflictingOperation left: anIceRemoval right: self
]

{ #category : 'merging' }
IceModification >> mergeWithOperation: anOperation [
	
	^ anOperation mergeWithLeftModification: self
]

{ #category : 'accessing' }
IceModification >> oldDefinition [
	
	^ oldNode
]

{ #category : 'accessing' }
IceModification >> oldNode [
	
	^ oldNode
]

{ #category : 'accessing' }
IceModification >> oldNode: aNode [
	
	oldNode := aNode
]

{ #category : 'accessing' }
IceModification >> rightContents [
	
	^ oldNode contents
]

{ #category : 'accessing' }
IceModification >> rightDefinition [
	
	^ oldNode
]

{ #category : 'accessing' }
IceModification >> rightDefinition: aDefinition [
	
	oldNode := aDefinition
]
