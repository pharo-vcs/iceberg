"
I am signaled when a remote is added with the name of a remote that already exists.

## Variables

### Instance variables

- **remoteName** (`String`): the name of the existing remote.
"
Class {
	#name : 'IceRemoteAlreadyExistsError',
	#superclass : 'IceError',
	#instVars : [
		'remoteName'
	],
	#category : 'Iceberg-Errors',
	#package : 'Iceberg',
	#tag : 'Errors'
}

{ #category : 'visiting' }
IceRemoteAlreadyExistsError >> acceptError: aVisitor [
	aVisitor visitRemoteAlreadyExistError: self
]

{ #category : 'accessing' }
IceRemoteAlreadyExistsError >> remoteName [
	^ remoteName
]

{ #category : 'accessing' }
IceRemoteAlreadyExistsError >> remoteName: aString [ 
	remoteName := aString
]
