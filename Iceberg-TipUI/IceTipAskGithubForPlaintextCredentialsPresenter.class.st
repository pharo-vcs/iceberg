"
I am the dialog asking for GitHub credentials. GitHub only accepts a personal access token, so my password field asks for one, and I have a link to create it.

When I get `credentials:` with a user name, GitHub refused them: I say it and I only reuse the user name. I always store the new credentials then, because the refused request is done again with the stored credentials.
"
Class {
	#name : 'IceTipAskGithubForPlaintextCredentialsPresenter',
	#superclass : 'IceTipAskForPlaintextCredentialsPresenter',
	#instVars : [
		'refusalLabel',
		'explanationLabel',
		'tokenLink'
	],
	#category : 'Iceberg-TipUI-Credentials',
	#package : 'Iceberg-TipUI',
	#tag : 'Credentials'
}

{ #category : 'accessing' }
IceTipAskGithubForPlaintextCredentialsPresenter class >> defaultPreferredExtent [

	^ 450 @ 230
]

{ #category : 'layout' }
IceTipAskGithubForPlaintextCredentialsPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  borderWidth: 5;
		  spacing: 5;
		  add: refusalLabel expand: false;
		  add: explanationLabel expand: false;
		  add: tokenLink expand: false;
		  add: super defaultLayout;
		  yourself
]

{ #category : 'initialization' }
IceTipAskGithubForPlaintextCredentialsPresenter >> initializePresenters [

	super initializePresenters.
	refusalLabel := self newLabel
		                hide;
		                yourself.
	explanationLabel := self newLabel label: 'GitHub only accepts a personal access token, not your password.'.
	tokenLink := self newLink
		             url: 'https://github.com/settings/tokens';
		             label: 'Create a token on GitHub';
		             yourself
]

{ #category : 'testing' }
IceTipAskGithubForPlaintextCredentialsPresenter >> isOkEnabled [

	^ self username trim isNotEmpty and: [ self password trim isNotEmpty ]
]

{ #category : 'accessing' }
IceTipAskGithubForPlaintextCredentialsPresenter >> newCredentials [

	^ IcePlaintextCredentials new
		  username: self username trim;
		  password: self password trim;
		  yourself
]

{ #category : 'private' }
IceTipAskGithubForPlaintextCredentialsPresenter >> passwordLabel [

	^ 'Token:'
]

{ #category : 'accessing' }
IceTipAskGithubForPlaintextCredentialsPresenter >> refreshPresenterFromCredentials [

	credentials username ifEmpty: [ ^ self ].

	usernameInput text: credentials username.
	refusalLabel
		label: 'GitHub refused the credentials of the user ' , credentials username , '.';
		show.
	"The new credentials must be stored, so do not ask."
	storeCheckbox
		state: true;
		hide
]

{ #category : 'accessing - ui' }
IceTipAskGithubForPlaintextCredentialsPresenter >> refusalLabel [

	^ refusalLabel
]
