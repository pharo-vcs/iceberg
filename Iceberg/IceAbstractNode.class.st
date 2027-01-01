"
My subclasses implement a tree used for diffing and merging.
"
Class {
	#name : 'IceAbstractNode',
	#superclass : 'Object',
	#category : 'Iceberg-Changes',
	#package : 'Iceberg',
	#tag : 'Changes'
}

{ #category : 'testing' }
IceAbstractNode class >> isAbstract [

	^ self == IceAbstractNode
]

{ #category : 'visiting' }
IceAbstractNode >> accept: aVisitor [

	^ self subclassResponsibility
]

{ #category : 'adding' }
IceAbstractNode >> addTo: anotherNode [

	^ self subclassResponsibility
]

{ #category : 'accessing - children' }
IceAbstractNode >> allChildren [
	
	| children |
	children := OrderedCollection new.
	self allChildrenDo: [ :each | children add: each ].
	^ children
]

{ #category : 'enumerating' }
IceAbstractNode >> allChildrenDo: aBlockClosure [
	"Evaluate aBlockClosure with my direct and indirect children."
	
	self childrenDo: [ :each |
		aBlockClosure value: each.
		each allChildrenDo: aBlockClosure ]
]

{ #category : 'enumerating' }
IceAbstractNode >> anySatisfy: aBlockClosure [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
IceAbstractNode >> children [
	"Answer the (direct) children of this node."

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
IceAbstractNode >> childrenDo: aBlockClosure [ 
	
	self children do: aBlockClosure
]

{ #category : 'enumerating' }
IceAbstractNode >> collect: aBlockClosure [
	"Collect the results of aBlockClosure on my value and the values of my children."

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
IceAbstractNode >> collectWithPath: aBlockClosure [

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
IceAbstractNode >> do: aBlockClosure [
	"Evaluate aBlockClosure on my value and the values of my children."

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
IceAbstractNode >> firstNodeSuchThat: conditionBlock [ 
	
	^ self firstNodeSuchThat: conditionBlock ifNone: [ NotFound signalFor: conditionBlock ]
]

{ #category : 'enumerating' }
IceAbstractNode >> firstNodeSuchThat: foundBlock ifNone: noneBlock [

	^ self subclassResponsibility
]

{ #category : 'testing' }
IceAbstractNode >> hasChanges [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
IceAbstractNode >> includesKey: anObject [

	^ self subclassResponsibility
]

{ #category : 'testing' }
IceAbstractNode >> isEmpty [

	^ self subclassResponsibility
]

{ #category : 'testing' }
IceAbstractNode >> isEmptyNode [

	^ self subclassResponsibility
]

{ #category : 'testing' }
IceAbstractNode >> isNotEmpty [

	^ self isEmpty not
]

{ #category : 'merging' }
IceAbstractNode >> mergeWith: anotherNode onLeft: leftBlock onRight: rightBlock onMerge: mergeBlock [

	^ self subclassResponsibility
]

{ #category : 'testing' }
IceAbstractNode >> notEmpty [
	self deprecated: 'Use isNotEmpty' in: #Pharo15 transformWith: '`@rec notEmpty' ->  '`@rec isNotEmpty'.
	^ self isNotEmpty
]

{ #category : 'accessing' }
IceAbstractNode >> path [
	"Answer a RelativePath to the top parent."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
IceAbstractNode >> resolve: aRelativePath ifPresent: presentBlock ifAbsent: absentBlock [

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
IceAbstractNode >> select: aBlock [
	"Answer a copy of me with the nodes whose value satisfies aBlock, and the nodes above them"

	^ self selectNodes: [ :node | aBlock value: node value ]
]

{ #category : 'enumerating' }
IceAbstractNode >> selectNodes: aBlock [
	"Answer a copy of me with the nodes that satisfy aBlock, and the nodes above them. Unlike in #select:, aBlock receives the node and not its value, so it can use its path"

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
IceAbstractNode >> withAllChildrenDo: aBlockClosure [

	aBlockClosure value: self.
	self allChildrenDo: aBlockClosure
]
