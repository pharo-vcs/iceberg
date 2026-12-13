"
I am signaled when a tag is created with the name of a tag that already exists.

## Variables

### Instance variables

- **tagName** (`String`): the name of the existing tag.
"
Class {
	#name : 'IceTagAlreadyExists',
	#superclass : 'IceError',
	#instVars : [
		'tagName'
	],
	#category : 'Iceberg-Errors',
	#package : 'Iceberg',
	#tag : 'Errors'
}

{ #category : 'accessing' }
IceTagAlreadyExists >> messageText [

	^ 'Tag {1} already exists' format: { tagName }
]

{ #category : 'accessing' }
IceTagAlreadyExists >> tagName [
	^ tagName
]

{ #category : 'accessing' }
IceTagAlreadyExists >> tagName: anObject [
	tagName := anObject
]
