Class {
	#name : 'IceTipTagDecorator',
	#superclass : 'IceTipTextDecorator',
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'accessing' }
IceTipTagDecorator >> colorRole [

	^ #disabled
]

{ #category : 'testing' }
IceTipTagDecorator >> isItalic [

	^ true
]
