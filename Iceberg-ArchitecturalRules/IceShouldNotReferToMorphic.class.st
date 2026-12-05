"
I report the references to Morphic classes (classes of a `Morphic-*` package, FastTable included) from methods of Iceberg packages.

Iceberg must not depend on Morphic: its model and git backend must work without a Morphic world, and its user interface goes through Spec, which chooses the backend. See issue #1913.

## Design Rationale

- I only check methods of packages whose name starts with `Iceberg`, so I can stay enabled without reporting the rest of the image.
- I check the global variable nodes of the method AST rather than the method literals, because `CompiledMethod>>#literals` does not include the literals of compiled blocks.
- I do not report Spec's Morphic adapters (`Spec2-Adapters-Morphic`): they belong to the Spec backend.
"
Class {
	#name : 'IceShouldNotReferToMorphic',
	#superclass : 'ReAbstractRule',
	#category : 'Iceberg-ArchitecturalRules',
	#package : 'Iceberg-ArchitecturalRules'
}

{ #category : 'testing - interest' }
IceShouldNotReferToMorphic class >> checksNode [

	^ true
]

{ #category : 'accessing' }
IceShouldNotReferToMorphic class >> groupSelector [

	^ #architecturalGroup
]

{ #category : 'accessing' }
IceShouldNotReferToMorphic class >> ruleName [

	^ 'Iceberg should not refer to Morphic classes'
]

{ #category : 'running' }
IceShouldNotReferToMorphic >> check: aNode forCritiquesDo: aBlock [

	((self isIcebergMethod: aNode methodNode) and: [ self isMorphicClassReference: aNode ]) ifTrue: [
		aBlock cull: (self critiqueFor: aNode) ]
]

{ #category : 'testing' }
IceShouldNotReferToMorphic >> isIcebergMethod: aMethodNode [
	"A snippet parsed outside of a class, such as a playground expression, has no method class and is not part of Iceberg."

	| methodClass |
	methodClass := aMethodNode ifNotNil: [ aMethodNode methodClass ].
	methodClass ifNil: [ ^ false ].
	^ methodClass package name beginsWith: 'Iceberg'
]

{ #category : 'testing' }
IceShouldNotReferToMorphic >> isMorphicClassReference: aNode [

	| value |
	(aNode isVariable and: [ aNode isGlobalVariable ]) ifFalse: [ ^ false ].
	value := aNode binding value.
	^ value isClass and: [ value package name beginsWith: 'Morphic' ]
]
