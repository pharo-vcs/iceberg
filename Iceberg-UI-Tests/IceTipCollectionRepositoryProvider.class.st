"
I provide the repositories of the repositories browser from a collection I am given, so its tests do not list the repositories of the image.

## Variables

### Instance variables

- **collection** (`Collection` of `IceRepository`): the repositories I answer.
"
Class {
	#name : 'IceTipCollectionRepositoryProvider',
	#superclass : 'Object',
	#instVars : [
		'collection'
	],
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'accessing' }
IceTipCollectionRepositoryProvider >> addRepository: aRepository [
	
	collection add: aRepository
]

{ #category : 'accessing' }
IceTipCollectionRepositoryProvider >> collection: anObject [
	collection := anObject
]

{ #category : 'accessing' }
IceTipCollectionRepositoryProvider >> repositories [

	^ collection
]
