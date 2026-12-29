"
I check the message `IceTipRepairLocateRepository` shows when the folder chosen to locate a repository is not a git repository.
"
Class {
	#name : 'IceTipRepairLocateRepositoryTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-UI-Tests-Commands',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Commands'
}

{ #category : 'tests' }
IceTipRepairLocateRepositoryTest >> testNotAGitRepositoryMessageNamesTheFolder [

	| folder |
	folder := FileSystem memory / 'some' / 'folder'.
	self
		assert: (IceTipRepairLocateRepository new notAGitRepositoryMessageFor: folder)
		equals: folder fullName , ' is not a git repository'
]
