"
I am the root of the decorators that set the color, bold and italic of a text in the Iceberg browsers. My subclasses are stateless and used through `uniqueInstance`; `none` answers the decorator that changes nothing.
"
Class {
	#name : 'IceTipTextDecorator',
	#superclass : 'Object',
	#classInstVars : [
		'uniqueInstance'
	],
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'instance creation' }
IceTipTextDecorator class >> new [

	self error: 'Use #uniqueInstance'
]

{ #category : 'accessing' }
IceTipTextDecorator class >> none [

	^ IceTipTextDecoratorNone uniqueInstance
]

{ #category : 'instance creation' }
IceTipTextDecorator class >> uniqueInstance [

	self = IceTipTextDecorator ifTrue: [ ^ self error: 'I''m abstract, use one of my children.' ].
	^ uniqueInstance ifNil: [ uniqueInstance := super new ]
]

{ #category : 'deprecated' }
IceTipTextDecorator >> color [

	self deprecated: 'Use #colorRole with IceTipColorPalette>>#colorFor: instead.' on: '2026-12-05' in: #Pharo15.
	^ IceTipColorPalette new colorFor: self colorRole
]

{ #category : 'accessing' }
IceTipTextDecorator >> colorRole [
	"Answer what the decorated state means, as a symbol such as #normal, #danger or #warning. IceTipColorPalette turns it into a color."

	^ #normal
]

{ #category : 'testing' }
IceTipTextDecorator >> isBold [

	^ false
]

{ #category : 'testing' }
IceTipTextDecorator >> isItalic [

	^ false
]
