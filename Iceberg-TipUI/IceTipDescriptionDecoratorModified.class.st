"
I decorate the description of an element with changes with a color.
"
Class {
	#name : 'IceTipDescriptionDecoratorModified',
	#superclass : 'IceTipDescriptionDecorator',
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'accessing' }
IceTipDescriptionDecoratorModified >> color [ 

	^ Smalltalk ui theme successTextColor
]
