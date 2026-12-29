"
I check the color role each `IceTipTextDecorator` answers: decorators tell what a state means (`#danger`, `#warning`…), and `IceTipColorPalette` turns that into a color.
"
Class {
	#name : 'IceTipTextDecoratorTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-UI-Tests-Model',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
IceTipTextDecoratorTest >> testDecoratorsDoNotReadTheTheme [

	self assertEmpty:
		(IceTipTextDecorator withAllSubclasses flatCollect: [ :class |
			 class methods select: [ :method | method messages includes: #ui ] ])
]

{ #category : 'tests' }
IceTipTextDecoratorTest >> testDeprecatedColorAnswersThePaletteColor [

	| color |
	color := [ IceTipStatusDecoratorError uniqueInstance color ]
		         on: Deprecation
		         do: [ :deprecation | deprecation resume ].
	self assert: color equals: (IceTipColorPalette new colorFor: #danger)
]

{ #category : 'tests' }
IceTipTextDecoratorTest >> testErrorHasDangerRole [

	self assert: IceTipStatusDecoratorError uniqueInstance colorRole equals: #danger
]

{ #category : 'tests' }
IceTipTextDecoratorTest >> testModifiedHasSuccessRole [

	self assert: IceTipDescriptionDecoratorModified uniqueInstance colorRole equals: #success
]

{ #category : 'tests' }
IceTipTextDecoratorTest >> testNoneHasNormalRole [

	self assert: IceTipTextDecorator none colorRole equals: #normal
]

{ #category : 'tests' }
IceTipTextDecoratorTest >> testNotLoadedHasDisabledTextRole [

	self assert: IceTipDescriptionDecoratorNotLoaded uniqueInstance colorRole equals: #disabledText
]

{ #category : 'tests' }
IceTipTextDecoratorTest >> testTagHasDisabledRole [

	self assert: IceTipTagDecorator uniqueInstance colorRole equals: #disabled
]

{ #category : 'tests' }
IceTipTextDecoratorTest >> testWarningHasWarningRole [

	self assert: IceTipStatusDecoratorWarning uniqueInstance colorRole equals: #warning
]
