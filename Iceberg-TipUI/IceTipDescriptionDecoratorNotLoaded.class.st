"
I decorate the description of an element not loaded in the image with a color.
"
Class {
	#name : 'IceTipDescriptionDecoratorNotLoaded',
	#superclass : 'IceTipDescriptionDecorator',
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'accessing' }
IceTipDescriptionDecoratorNotLoaded >> color [

	^ Smalltalk ui theme disabledTextColor
]
