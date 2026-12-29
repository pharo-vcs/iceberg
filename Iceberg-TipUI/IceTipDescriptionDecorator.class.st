"
I am the root of the decorators of the description of a repository or package in the Iceberg browsers. My class side answers the decorator for a HEAD, a modified or a not loaded element.
"
Class {
	#name : 'IceTipDescriptionDecorator',
	#superclass : 'IceTipTextDecorator',
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'accessing' }
IceTipDescriptionDecorator class >> head [

	^ IceTipDescriptionDecoratorHead uniqueInstance
]

{ #category : 'accessing' }
IceTipDescriptionDecorator class >> modified [

	^ IceTipDescriptionDecoratorModified uniqueInstance
]

{ #category : 'accessing' }
IceTipDescriptionDecorator class >> notLoaded [

	^ IceTipDescriptionDecoratorNotLoaded uniqueInstance
]
