"
I am signaled when a repository has no remote with the name asked, for example by `IceRepository>>#remoteNamed:`.

## Variables

### Instance variables

- **remoteName** (`String`): the name asked.
"
Class {
	#name : 'IceRemoteNotFoundError',
	#superclass : 'IceError',
	#instVars : [
		'remoteName'
	],
	#category : 'Iceberg-Errors',
	#package : 'Iceberg',
	#tag : 'Errors'
}

{ #category : 'accessing' }
IceRemoteNotFoundError >> remoteName [
	^ remoteName
]

{ #category : 'accessing' }
IceRemoteNotFoundError >> remoteName: aString [ 
	remoteName := aString
]
