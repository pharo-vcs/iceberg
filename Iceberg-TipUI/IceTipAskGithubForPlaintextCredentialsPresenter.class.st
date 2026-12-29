"
I am the dialog asking for GitHub credentials, where the password field asks for a token.
"
Class {
	#name : 'IceTipAskGithubForPlaintextCredentialsPresenter',
	#superclass : 'IceTipAskForPlaintextCredentialsPresenter',
	#category : 'Iceberg-TipUI-Credentials',
	#package : 'Iceberg-TipUI',
	#tag : 'Credentials'
}

{ #category : 'private' }
IceTipAskGithubForPlaintextCredentialsPresenter >> passwordLabel [

	^ 'Token:'
]
