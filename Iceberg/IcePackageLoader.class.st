"
I load changes in the image, also the ones that replace a class by a trait of the same name, or a trait by a class.

The system cannot redefine a class as a trait, or the reverse, so I remove the loaded one first. The classes that depend on it keep the values of their slots until their new definition loads.

I refuse a new definition when the loaded class must stay: when another package has it, or when a class that the changes leave as it is needs it. I also refuse a definition that needs a class or a trait that will not be in the image, since the loaded class would be lost for nothing. Then I warn, and I load nothing of this definition: its methods would go in the loaded class.
"
Class {
	#name : 'IcePackageLoader',
	#superclass : 'MCPackageLoader',
	#instVars : [
		'changedDefinitions',
		'refusedDefinitions',
		'acceptedDefinitions'
	],
	#category : 'Iceberg-Changes',
	#package : 'Iceberg',
	#tag : 'Changes'
}

{ #category : 'testing' }
IcePackageLoader >> canLoadDefinition: aDefinition [

	(self missingRequirementsOf: aDefinition) ifNotEmpty: [ ^ false ].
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
	"Old file formats have a definition for the class side of a trait. It provides nothing by itself and goes with its trait, so I do not answer it."

	^ additions select: [ :each | each isClassDefinition and: [ each provisions isNotEmpty ] ]
]

{ #category : 'accessing' }
IcePackageLoader >> classVariableTypesIn: aClassDefinition [
	"Only a definition with a special variable has its variables as expressions."

	aClassDefinition needsSlotClassDefinition ifFalse: [ ^ #(  ) ].
	^ (aClassDefinition selectVariables: #isClassVariable) flatCollect: [ :each | self variableNamesIn: each ] as: Array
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
	acceptedDefinitions := Dictionary new.
	self classDefinitions do: [ :each | acceptedDefinitions at: each className asSymbol put: each ].
	[
		found := acceptedDefinitions values reject: [ :each | self canLoadDefinition: each ].
		refusedDefinitions addAll: found.
		found do: [ :each | acceptedDefinitions removeKey: each className asSymbol ].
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
	^ (self traitNamesIn: aClassDefinition) includes: aName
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
	"I look for the definitions that I refuse before the validation, since it leaves out the definitions with missing requirements, but not their methods when the image has a class of the same name."

	(self classDefinitions anySatisfy: [ :each | (self loadedClassOfAnotherKindThan: each) isNotNil ]) ifFalse: [ ^ super load ].
	self collectChangedDefinitions.
	self refuseDefinitions.
	self validate.
	self unloadReplacedClasses.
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

{ #category : 'accessing' }
IcePackageLoader >> missingRequirementsOf: aDefinition [
	"Answer the names of the classes and traits that will not be in the image when this definition loads.
	The requirements of a class do not include its traits nor the types of its class variables. A slot can load without its type."

	| traitNames otherNames |
	traitNames := self traitNamesIn: aDefinition.
	otherNames := aDefinition requirements , (self classVariableTypesIn: aDefinition) reject: [ :each | traitNames includes: each ].
	^ (traitNames reject: [ :each | self willHaveClassNamed: each asTrait: true ]) asArray
	  , (otherNames reject: [ :each | self willHaveClassNamed: each asTrait: false ])
]

{ #category : 'private - replacing' }
IcePackageLoader >> refuseDefinitions [

	self collectRefusedDefinitions.
	refusedDefinitions ifEmpty: [ ^ self ].
	self warnAboutRefusedDefinitions.
	self leaveOutRefusedDefinitions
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

{ #category : 'accessing' }
IcePackageLoader >> traitNamesIn: aClassDefinition [
	"The other parts of a composition are selectors and messages, which are not variables."

	^ (self variableNamesIn: aClassDefinition traitCompositionString)
	  , (self variableNamesIn: aClassDefinition classTraitCompositionString)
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
IcePackageLoader >> unloadReplacedClasses [

	| replacedClasses |
	replacedClasses := self classDefinitions collect: [ :each | self loadedClassOfAnotherKindThan: each ] as: Set.
	replacedClasses remove: nil ifAbsent: [ "All the classes change their kind" ].
	replacedClasses do: [ :each | self unloadReplacedClass: each ]
]

{ #category : 'accessing' }
IcePackageLoader >> variableNamesIn: anExpression [

	| names |
	names := Set new.
	(OCParser parseExpression: anExpression) nodesDo: [ :node | node isVariable ifTrue: [ names add: node name ] ].
	^ names
]

{ #category : 'private - replacing' }
IcePackageLoader >> warnAboutRefusedDefinitions [

	self notify: (String streamContents: [ :stream |
		 stream
			 <<
				 'Some changes replace a loaded class by a trait, or a trait by a class. The image cannot load these definitions, because another package has the loaded class, other classes need it, or a class or a trait is missing:';
			 cr.
		 refusedDefinitions do: [ :each |
			 stream
				 space;
				 space;
				 << each summary.
			 (self missingRequirementsOf: each) ifNotEmpty: [ :names |
				 stream << ' (needs '.
				 names do: [ :name | stream << name ] separatedBy: [ stream << ', ' ].
				 stream << ')' ].
			 stream cr ].
		 stream << 'Press Proceed to load the other changes.' ])
]

{ #category : 'testing' }
IcePackageLoader >> willHaveClassNamed: aName asTrait: aBoolean [
	"When I refuse a definition, the image can still have an older version of it."

	^ acceptedDefinitions
		  at: aName asSymbol
		  ifPresent: [ :definition | definition isTraitDefinition = aBoolean ]
		  ifAbsent: [ self class environment at: aName asSymbol ifPresent: [ :class | class isTrait = aBoolean ] ifAbsent: [ false ] ]
]
