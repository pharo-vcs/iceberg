"
I am signaled when Metacello loads a project that is already registered, so Iceberg can choose between the loaded and the incoming one. `MCGitBasedNetworkRepository>>#createIcebergRepositoryFor:` signals me.

## Variables

### Instance variables

- **builder** (`Object`): the builder of the repository being created.
"
Class {
	#name : 'IceMetacelloDuplicatedNotification',
	#superclass : 'MetacelloAllowProjectUpgrade',
	#instVars : [
		'builder'
	],
	#category : 'Iceberg-Adapters',
	#package : 'Iceberg',
	#tag : 'Adapters'
}

{ #category : 'accessing' }
IceMetacelloDuplicatedNotification >> builder [
	^ builder
]

{ #category : 'accessing' }
IceMetacelloDuplicatedNotification >> builder: anObject [
	builder := anObject
]

{ #category : 'handling' }
IceMetacelloDuplicatedNotification >> defaultAction [
    "Default for Upgrade is to allow"

	^ self useIncoming
]

{ #category : 'accessing' }
IceMetacelloDuplicatedNotification >> existingProjectRegistration [

	| repository |
	repository := IceLibgitRepository new
		location: builder locationToUse.
	^ IceMetacelloProjectRegistration new
		version: repository head description;
		yourself
]

{ #category : 'accessing' }
IceMetacelloDuplicatedNotification >> newProjectRegistration [

	^ IceMetacelloProjectRegistration new
		version: builder commitishName;
		yourself
]

{ #category : 'accessing' }
IceMetacelloDuplicatedNotification >> projectName [
	
	^ builder locationToUse basename
]

{ #category : 'exception handling' }
IceMetacelloDuplicatedNotification >> useIncoming [
	^ self resume: self builder addLocalRepositoryAndCheckout
]

{ #category : 'exception handling' }
IceMetacelloDuplicatedNotification >> useLoaded [
	^ self resume: self builder addLocalRepository
]
