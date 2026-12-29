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
MCPackageLoader >> canUnload: aClass toLoad: aDefinition among: changedDefinitions [
	"Only the package that has the class can replace it.
	Removing a class breaks its subclasses, and removing a trait changes its users, so the changes must also remove them or make them independent of it."

	aClass packageName = aDefinition packageName ifFalse: [ ^ false ].
	^ (self classesDependingOn: aClass) allSatisfy: [ :each |
		  changedDefinitions
			  at: each asClassDefinition description
			  ifPresent: [ :definition |
				  (removals includes: definition) or: [
					  (self does: definition needKindOf: aClass) not and: [
						  each isTrait = definition isTraitDefinition or: [ self canUnload: each toLoad: definition among: changedDefinitions ] ] ] ]
			  ifAbsent: [ false ] ]
]

{ #category : '*Iceberg' }
MCPackageLoader >> classesDependingOn: aClass [

	aClass isTrait ifFalse: [ ^ aClass subclasses ].
	^ aClass traitUsers , aClass classSide traitUsers collect: [ :each | each instanceSide ] as: Set
]

{ #category : '*Iceberg' }
MCPackageLoader >> does: aClassDefinition needKindOf: aClass [
	"A class needs its superclass to be a class, and the traits it uses to be traits."

	aClass isTrait ifFalse: [ ^ aClassDefinition superclassName = aClass name ].
	^ {
		  aClassDefinition traitCompositionString.
		  aClassDefinition classTraitCompositionString } anySatisfy: [ :composition |
			  (composition findTokens: ' {}()+-@') includes: aClass name ]
]

{ #category : '*Iceberg' }
MCPackageLoader >> loadedClassOfAnotherKindThan: aDefinition among: changedDefinitions [
	"Answer the class to remove before the load of this definition, or nil."

	^ self class environment
		  at: aDefinition className asSymbol
		  ifPresent: [ :class |
			  (class isTrait ~= aDefinition isTraitDefinition and: [ self canUnload: class toLoad: aDefinition among: changedDefinitions ])
				  ifTrue: [ class ] ]
		  ifAbsent: [ nil ]
]

{ #category : '*Iceberg' }
MCPackageLoader >> unloadClassesOfAnotherKind [
	"The system cannot redefine a class as a trait, or a trait as a class, so I remove the loaded one first.
	A class that I cannot remove stays, and the load warns about its new definition."

	| changedDefinitions replacedClasses |
	changedDefinitions := Dictionary new.
	additions , removals do: [ :each | changedDefinitions at: each description put: each ].
	replacedClasses := (additions select: [ :each | each isClassDefinition ])
		                   collect: [ :each | self loadedClassOfAnotherKindThan: each among: changedDefinitions ]
		                   as: Set.
	replacedClasses remove: nil ifAbsent: [ "All the classes change their kind" ].
	replacedClasses ifEmpty: [ ^ self ].

	"A removed class is also here to lose its class side. It must not load again, since its superclass can be the new trait."
	additions := additions reject: [ :each |
		             each isClassDefinition and: [ removals includes: (changedDefinitions at: each description) ] ].
	replacedClasses do: [ :each | self unloadReplacedClass: each among: changedDefinitions ]
]

{ #category : '*Iceberg' }
MCPackageLoader >> unloadReplacedClass: aClass among: changedDefinitions [
	"I load again the methods that do not change, since the changes do not have them. They include the extension methods of other packages.
	The subclasses find their superclass by its name, so they would inherit from the new trait until they change or go too."

	aClass localMethods , aClass classSide localMethods do: [ :method |
		| definition |
		definition := method asMCMethodDefinition.
		changedDefinitions
			at: definition description
			ifPresent: [ :changed | "The method goes with the class." removals remove: changed ifAbsent: [ ] ]
			ifAbsent: [ self addDefinition: definition ] ].
	aClass isTrait ifFalse: [ aClass subclasses do: [ :each | each superclass: aClass superclass ] ].
	aClass removeFromSystem
]
