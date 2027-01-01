"
I check how `IceTipGitRepositoryPanel` follows the URL that the user types to clone a repository.

The panel parses the URL at each key, so an unfinished URL must not raise an error.
"
Class {
	#name : 'IceTipGitRepositoryPanelTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-UI-Tests-Dialogs',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Dialogs'
}

{ #category : 'tests' }
IceTipGitRepositoryPanelTest >> testTypeUrl [

	| panel url |
	panel := IceTipGitRepositoryPanel new.
	url := 'ssh://git@host:22/owner/project.git'.

	0 to: url size do: [ :size |
		panel remoteInputText text: (url first: size).
		size = 'ssh://' size ifTrue: [ self assert: panel projectLocation location basename equals: 'invalid-url' ] ].

	self assert: panel projectLocation location basename equals: 'project'.
	self assert: panel projectLocation location parent basename equals: 'owner'
]
