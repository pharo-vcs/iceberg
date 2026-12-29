"
I am the dialog asking for a user name, a password and a one-time password, for hosts that use two-factor authentication.

## Variables

### Instance variables

- **tokenLabel** (`SpLabelPresenter`): the label of the one-time password.
- **tokenInput** (`SpTextInputFieldPresenter`): the input of the one-time password.
"
Class {
	#name : 'IceTipAskForPlaintextOtpCredentialsPresenter',
	#superclass : 'IceTipAskForPlaintextCredentialsPresenter',
	#instVars : [
		'tokenLabel',
		'tokenInput'
	],
	#category : 'Iceberg-TipUI-Credentials',
	#package : 'Iceberg-TipUI',
	#tag : 'Credentials'
}

{ #category : 'accessing' }
IceTipAskForPlaintextOtpCredentialsPresenter class >> defaultPreferredExtent [
	^ (350 @ 210)
]

{ #category : 'layout' }
IceTipAskForPlaintextOtpCredentialsPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom 
		borderWidth: 5;
		spacing: 5;
		add: (SpGridLayout new 
			borderWidth: 0;
			beColumnNotHomogeneous;
			column: 2 expand: true;
			build: [ :builder | builder
				add: usernameLabel; add: usernameInput; nextRow;
				add: passwordLabel; add: passwordInput; nextRow;
				add: tokenLabel; add: tokenInput; nextRow ]);
		add: storeCheckbox expand: false;
		yourself
]

{ #category : 'initialization' }
IceTipAskForPlaintextOtpCredentialsPresenter >> initializePresenters [

	super initializePresenters.
	tokenLabel := self newLabel label: 'OTP Token: '.
	tokenInput := self newTextInput
		bePassword;
		whenTextChangedDo: [ self updateOkButton ];
		yourself
]

{ #category : 'accessing' }
IceTipAskForPlaintextOtpCredentialsPresenter >> newCredentials [

	^ IcePlaintextOtpCredentials new
		  username: self username;
		  password: self password;
		  token: self token;
		  yourself
]

{ #category : 'accessing' }
IceTipAskForPlaintextOtpCredentialsPresenter >> token [

	^ tokenInput text
]
