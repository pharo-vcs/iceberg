"
I am a dialog to edit token credentials.
"
Class {
	#name : 'IceTipEditTokenCredentialsPresenter',
	#superclass : 'IceTipAddTokenCredentialsPresenter',
	#category : 'Iceberg-TipUI-Credentials',
	#package : 'Iceberg-TipUI',
	#tag : 'Credentials'
}

{ #category : 'actions' }
IceTipEditTokenCredentialsPresenter >> accept [

	^ self acceptEditAction
]

{ #category : 'accessing' }
IceTipEditTokenCredentialsPresenter >> refreshCredentialsFromPresenter [

	credentials
		username: self usernameFromInput;
		token: self tokenFromInput;
		host: self hostnameFromInput

]

{ #category : 'accessing' }
IceTipEditTokenCredentialsPresenter >> refreshPresenterFromCredentials [

	usernameInput text: credentials username.
	tokenInput text: credentials token.
	hostInput text: credentials host.

]

{ #category : 'accessing' }
IceTipEditTokenCredentialsPresenter >> windowTitle [

	^ 'Edit token credentials'
]
