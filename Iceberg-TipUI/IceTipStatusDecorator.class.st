"
I am the root of the decorators of the status of a repository in the Iceberg browsers. My class side answers the decorator for an error or a warning.
"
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
