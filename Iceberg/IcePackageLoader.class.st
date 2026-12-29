"
I load changes in the image, also the ones that replace a class by a trait of the same name, or a trait by a class.

The system cannot redefine a class as a trait, or the reverse, so I remove the loaded one first. The classes that depend on it keep the values of their slots until their new definition loads.

I refuse a new definition when the loaded class must stay: when another package has it, or when a class that the changes leave as it is needs it. Then I warn, and I load nothing of this definition: its methods would go in the loaded class.
"
Class {
	#name : 'IcePackageLoader',
	#superclass : 'MCPackageLoader',
	#instVars : [
		'changedDefinitions',
		'refusedDefinitions'
	],
	#category : 'Iceberg-Changes',
	#package : 'Iceberg',
	#tag : 'Changes'
}

{ #category : 'testing' }
IcePackageLoader >> canLoadDefinition: aDefinition [

	(refusedDefinitions anySatisfy: [ :each |
		 (self does: aDefinition needClassNamed: each className asTrait: each isTraitDefinition) and: [
			 (self isKindLoadedFor: each) not ] ]) ifTrue: [ ^ false ].
	^ (self loadedClassOfAnotherKindThan: aDefinition)
		  ifNil: [ true ]
		  ifNotNil: [ :class | self canUnload: class toLoad: aDefinition ]
]

{ #category : 'testing' }
IcePackageLoader >> canUnload: aClass toLoad: aDefinition [
	"Only the package that has the class can replace it.
	Removing a class breaks its subclasses, and removing a trait changes its users, so the changes must also remove them or make them independent of it."

	aClass packageName = aDefinition packageName ifFalse: [ ^ false ].
	^ (self classesDependingOn: aClass) allSatisfy: [ :each |
		  changedDefinitions
			  at: each asClassDefinition description
			  ifPresent: [ :definition |
				  (removals includes: definition) or: [
					  ((refusedDefinitions includes: definition) or: [ self does: definition needClassNamed: aClass name asTrait: aClass isTrait ])
						  not ] ]
			  ifAbsent: [ false ] ]
]

{ #category : 'accessing' }
IcePackageLoader >> classDefinitions [

	^ additions select: [ :each | each isClassDefinition ]
]

{ #category : 'accessing' }
IcePackageLoader >> classesDependingOn: aClass [

	aClass isTrait ifFalse: [ ^ aClass subclasses ].
	^ aClass traitUsers , aClass classSide traitUsers collect: [ :each | each instanceSide ] as: Set
]

{ #category : 'private - replacing' }
IcePackageLoader >> collectChangedDefinitions [
	"A removed class is also in the additions, to lose its class side. It must not load again, since its superclass can be the new trait."

	changedDefinitions := Dictionary new.
	additions , removals do: [ :each | changedDefinitions at: each description put: each ].
	additions := additions reject: [ :each |
		             each isClassDefinition and: [
			             | changed |
			             changed := changedDefinitions at: each description.
			             changed packageName = each packageName and: [ removals includes: changed ] ] ]
]

{ #category : 'private - replacing' }
IcePackageLoader >> collectRefusedDefinitions [
	"To refuse a definition can make another one impossible, so I look again until I find no more."

	| found |
	refusedDefinitions := Set new.
	[
		found := self classDefinitions reject: [ :each | (refusedDefinitions includes: each) or: [ self canLoadDefinition: each ] ].
		refusedDefinitions addAll: found.
		found isEmpty ] whileFalse
]

{ #category : 'private - replacing' }
IcePackageLoader >> detach: aDependentClass from: aClass [
	"The slots that come from the replaced class become slots of the dependent class, until its new definition loads. Else its instances, and the class itself, lose their values.
	The dependent class cannot wait with the removed class: it finds its superclass by its name, so it would inherit from the new trait."

	self class classInstaller update: aDependentClass to: [ :builder |
		aClass isTrait
			ifTrue: [
				builder
					traitComposition: (aDependentClass traitComposition copyWithoutTrait: aClass asTraitComposition);
					classTraitComposition: (aDependentClass class traitComposition copyWithoutTrait: aClass class asTraitComposition) ]
			ifFalse: [ builder superclass: aClass superclass ].
		builder
			slots: (self slotsOf: aDependentClass detachedFrom: aClass);
			classSlots: (self slotsOf: aDependentClass class detachedFrom: aClass class) ]
]

{ #category : 'testing' }
IcePackageLoader >> does: aClassDefinition needClassNamed: aName asTrait: aBoolean [
	"A class needs its superclass to be a class, and the traits it uses to be traits."

	aBoolean ifFalse: [ ^ aClassDefinition superclassName = aName ].
	^ {
		  aClassDefinition traitCompositionString.
		  aClassDefinition classTraitCompositionString } anySatisfy: [ :composition |
			  (composition findTokens: ' {}()+-@') includes: aName ]
]

{ #category : 'testing' }
IcePackageLoader >> isKindLoadedFor: aDefinition [
	"Even when I refuse this definition, the image can have an older version of it."

	^ (self class environment includesKey: aDefinition className asSymbol) and: [
		  (self loadedClassOfAnotherKindThan: aDefinition) isNil ]
]

{ #category : 'private - replacing' }
IcePackageLoader >> leaveOutRefusedDefinitions [
	"The methods go with their class: the loaded class of the same name must keep its own ones."

	| names isRefused |
	names := refusedDefinitions collect: [ :each | each className asSymbol ].
	isRefused := [ :each | (each isClassDefinition or: [ each isMethodDefinition ]) and: [ names includes: each className asSymbol ] ].
	additions := additions reject: isRefused.
	removals := removals reject: isRefused
]

{ #category : 'public' }
IcePackageLoader >> load [
	"The validation leaves out the definitions with missing requirements, so it comes before I remove classes for them."

	self validate.
	(self classDefinitions anySatisfy: [ :each | (self loadedClassOfAnotherKindThan: each) isNotNil ]) ifTrue: [
		self replaceClassesOfAnotherKind ].
	self basicLoad
]

{ #category : 'accessing' }
IcePackageLoader >> loadedClassOfAnotherKindThan: aDefinition [
	"Answer the loaded class that the system cannot redefine with this definition, or nil."

	^ self class environment
		  at: aDefinition className asSymbol
		  ifPresent: [ :class | class isTrait = aDefinition isTraitDefinition ifFalse: [ class ] ]
		  ifAbsent: [ nil ]
]

{ #category : 'private - replacing' }
IcePackageLoader >> replaceClassesOfAnotherKind [

	| replacedClasses |
	self collectChangedDefinitions.
	self collectRefusedDefinitions.
	refusedDefinitions ifNotEmpty: [
		self warnAboutRefusedDefinitions.
		self leaveOutRefusedDefinitions ].

	replacedClasses := self classDefinitions collect: [ :each | self loadedClassOfAnotherKindThan: each ] as: Set.
	replacedClasses remove: nil ifAbsent: [ "All the classes change their kind" ].
	replacedClasses do: [ :each | self unloadReplacedClass: each ]
]

{ #category : 'private - replacing' }
IcePackageLoader >> slotsOf: aDependentClass detachedFrom: aClass [
	"The slots of a used trait are already among the ones of the class, and the slots of the superclass are not."

	| slots names |
	slots := aDependentClass slots.
	names := aClass slotNames.
	aDependentClass superclass == aClass ifTrue: [ slots := aClass slots , slots ].
	^ slots select: [ :each | each isDefinedByOwningClass or: [ names includes: each name ] ] thenCollect: [ :each | each copy ]
]

{ #category : 'private - replacing' }
IcePackageLoader >> unloadReplacedClass: aClass [
	"I load again the methods that do not change, since the changes do not have them. They include the extension methods of other packages."

	aClass localMethods , aClass classSide localMethods do: [ :method |
		| definition |
		definition := method asMCMethodDefinition.
		changedDefinitions
			at: definition description
			ifPresent: [ :changed | "The method goes with the class." removals remove: changed ifAbsent: [ ] ]
			ifAbsent: [ self addDefinition: definition ] ].
	(self classesDependingOn: aClass) do: [ :each | self detach: each from: aClass ].
	aClass removeFromSystem
]

{ #category : 'private - replacing' }
IcePackageLoader >> warnAboutRefusedDefinitions [

	self notify: (String streamContents: [ :stream |
		 stream
			 <<
				 'These definitions replace a loaded class by a trait, or a trait by a class, or depend on one that does. The image cannot load them, because another package has the loaded class or other classes need it:';
			 cr.
		 refusedDefinitions do: [ :each |
			 stream
				 space;
				 space;
				 << each summary;
				 cr ].
		 stream << 'Press Proceed to load the other changes.' ])
]
