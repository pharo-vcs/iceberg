"
I declare the credentials settings of Iceberg in the settings browser, with a button that opens the credentials store browser.
"
Class {
	#name : 'IceTipCredentialsSettings',
	#superclass : 'Object',
	#category : 'Iceberg-TipUI-Credentials',
	#package : 'Iceberg-TipUI',
	#tag : 'Credentials'
}

{ #category : 'settings' }
IceTipCredentialsSettings class >> editButtonAction [

	IceTipCredentialsStoreBrowser new open.
]

{ #category : 'settings' }
IceTipCredentialsSettings class >> editButtonLabel [
	^ 'Edit'
]

{ #category : 'settings' }
IceTipCredentialsSettings class >> editButtonState [
	^ true
]

{ #category : 'settings' }
IceTipCredentialsSettings class >> settingsOn: aBuilder [
	<systemsettings>

	(aBuilder button: #editButtonAction)
		parentName: #icebergCredentials;
		noOrdering;
		target: self;
		label: 'Current list of credentials';
		buttonLabel: self editButtonLabel 
]
