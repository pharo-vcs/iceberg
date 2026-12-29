"
I decorate a status that is an error, in bold and with a color.
"
Class {
	#name : 'IceTipStatusDecoratorError',
	#superclass : 'IceTipStatusDecorator',
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'accessing' }
IceTipStatusDecoratorError >> color [
self flag: #TODO. "Do not rely on theme, but on settings"
	^ Smalltalk ui theme dangerTextColor
]

{ #category : 'testing' }
IceTipStatusDecoratorError >> isBold [

	^ true
]
