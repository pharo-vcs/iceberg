"
I am the command of the credentials store browser that adds a token credential for a host.
"
Class {
	#name : 'IceTipAddTokenCredentialCommand',
	#superclass : 'IceTipAbstractCredentialStoreCommand',
	#category : 'Iceberg-TipUI-Credentials',
	#package : 'Iceberg-TipUI',
	#tag : 'Credentials'
}

{ #category : 'defaults' }
IceTipAddTokenCredentialCommand class >> defaultDescription [

	^ 'Add a new token credential'
]

{ #category : 'defaults' }
IceTipAddTokenCredentialCommand class >> defaultName [
	^ 'Token'
]

{ #category : 'executing' }
IceTipAddTokenCredentialCommand >> execute [

	((IceTipAddTokenCredentialsPresenter newApplication: context application)
		credentialStore: self store;
		tool: self tool;
		asDialogWindow)
			centeredRelativeTo: context window;
			open
]
