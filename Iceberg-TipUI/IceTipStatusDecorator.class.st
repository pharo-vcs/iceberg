Class {
	#name : 'IceTipStatusDecorator',
	#superclass : 'IceTipTextDecorator',
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'error handling' }
IceTipStatusDecorator class >> error [

	^ IceTipStatusDecoratorError uniqueInstance
]

{ #category : 'accessing' }
IceTipStatusDecorator class >> warning [

	^ IceTipStatusDecoratorWarning uniqueInstance
]
