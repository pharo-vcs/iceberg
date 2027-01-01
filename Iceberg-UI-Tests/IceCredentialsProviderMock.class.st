"
I ask the user for the credentials like my superclass, but I keep them in a store in memory, so that the tests never read or change the credentials of the user.
"
Class {
	#name : 'IceCredentialsProviderMock',
	#superclass : 'IceTipInteractiveCredentialsProvider',
	#classInstVars : [
		'store'
	],
	#category : 'Iceberg-UI-Tests-Dialogs',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Dialogs'
}

{ #category : 'private' }
IceCredentialsProviderMock class >> isDefault [
	"The tests choose this provider explicitly"

	^ false
]

{ #category : 'initialization' }
IceCredentialsProviderMock class >> reset [

	store := nil
]

{ #category : 'accessing' }
IceCredentialsProviderMock class >> store [

	^ store ifNil: [ store := IceCredentialStore new ]
]

{ #category : 'accessing' }
IceCredentialsProviderMock >> credentialStore [

	^ self class store
]
