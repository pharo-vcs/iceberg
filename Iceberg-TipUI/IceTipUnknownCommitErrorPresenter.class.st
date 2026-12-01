"
I am an error dialog that tells the user that a commit is missing from the repository. I offer an OK button that closes the dialog and a Debug button that opens the debugger on the frozen error.
"
Class {
	#name : 'IceTipUnknownCommitErrorPresenter',
	#superclass : 'IceTipErrorDialogPresenter',
	#category : 'Iceberg-TipUI-View',
	#package : 'Iceberg-TipUI',
	#tag : 'View'
}

{ #category : 'initialization' }
IceTipUnknownCommitErrorPresenter >> initializeDialogWindow: aWindow [

	aWindow
		addButton: 'OK' do: [ :presenter | presenter close ];
		addDefaultButton: 'Debug' do: [ :presenter | self accept ]
]
