"
I wrap an error raised by an external operation, such as a git command, so it is handled as an Iceberg error.

## Variables

### Instance variables

- **wrappedException** (`Error`): the original error.
"
Class {
	#name : 'IceGenericError',
	#superclass : 'IceError',
	#instVars : [
		'wrappedException'
	],
	#category : 'Iceberg-Errors',
	#package : 'Iceberg',
	#tag : 'Errors'
}

{ #category : 'accessing' }
IceGenericError >> wrappedException: anError [
	
	wrappedException := anError
]
