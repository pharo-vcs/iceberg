"
I am signaled when a repository has no tag with the name asked, for example by `IceRepository>>#tagNamed:`.

## Variables

### Instance variables

- **tagName** (`String`): the name asked.
"
Class {
	#name : 'IceTagNotFound',
	#superclass : 'IceError',
	#instVars : [
		'tagName'
	],
	#category : 'Iceberg-Core',
	#package : 'Iceberg',
	#tag : 'Core'
}

{ #category : 'accessing' }
IceTagNotFound >> tagName: aString [ 
	tagName := aString
]
