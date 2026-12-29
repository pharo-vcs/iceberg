Extension { #name : 'MCPackageLoader' }

{ #category : '*Iceberg' }
MCPackageLoader >> applyDefinition: anIceDefinition [

	self addDefinition: anIceDefinition asMCDefinition
]

{ #category : '*Iceberg' }
MCPackageLoader >> applyModification: anIceModification [

	self
		modifyDefinition: anIceModification rightDefinition asMCDefinition
		to: anIceModification leftDefinition asMCDefinition
]

{ #category : '*Iceberg' }
MCPackageLoader >> unloadClassesOfAnotherKind [
	"The system cannot redefine a class as a trait, or a trait as a class, so I remove the loaded one first.
	I load again its methods that do not change, since the changes do not have them. They include the extension methods of other packages."

	| replacedClasses changedDefinitions |
	replacedClasses := Set new.
	additions do: [ :each |
		each isClassDefinition ifTrue: [
			self class environment at: each className asSymbol ifPresent: [ :class |
				class isTrait = each isTraitDefinition ifFalse: [ replacedClasses add: class ] ] ] ].
	replacedClasses ifEmpty: [ ^ self ].

	changedDefinitions := additions , removals collect: [ :each | each description ] as: Set.
	replacedClasses do: [ :class |
		class localMethods , class classSide localMethods do: [ :method |
			| definition |
			definition := method asMCMethodDefinition.
			(changedDefinitions includes: definition description) ifFalse: [ self addDefinition: definition ] ].
		class removeFromSystem ]
]
