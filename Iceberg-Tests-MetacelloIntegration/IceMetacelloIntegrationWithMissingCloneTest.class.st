Class {
	#name : 'IceMetacelloIntegrationWithMissingCloneTest',
	#superclass : 'AbstractIceMetacelloIntegrationTest',
	#category : 'Iceberg-Tests-MetacelloIntegration',
	#package : 'Iceberg-Tests-MetacelloIntegration'
}

{ #category : 'configuring' }
IceMetacelloIntegrationWithMissingCloneTest >> repositoryName [
	
	^ 'test-project-source-properties-tonel'
]

{ #category : 'running' }
IceMetacelloIntegrationWithMissingCloneTest >> setUp [

	super setUp.
	
	Metacello new
		baseline: 'PharoGitTest';
		repository:'github://pharo-vcs/test-project-source-properties-tonel';
		load.
		
	(IceRepository registry select: [ :e | e name = 'test-project-source-properties-tonel' ])
		do: [ :e |
			"Free the handle before deleting the clone, Windows cannot delete the files libgit2 keeps open."
			e free.
			e location ensureDeleteAll ]

	
]

{ #category : 'running' }
IceMetacelloIntegrationWithMissingCloneTest >> tearDown [
	
	(IceRepository registry select: [ :e | e name = 'test-project-with-dep' ]) do: [ :each | each ifNotNil: [ :repo |
		repo unload.
		repo delete ] ].

	"Cleanup Metacello registry to avoid conflicts"
	MetacelloProjectRegistry registrationNamed: 'TestProjectWithDep' ifPresent: [ :registration | registration unregisterProject ].
	
	super tearDown
]

{ #category : 'tests' }
IceMetacelloIntegrationWithMissingCloneTest >> testMissingRepositoryShouldNotFail [

	Metacello new
		baseline: 'PharoGitTest';
		repository:'github://pharo-vcs/test-project-source-properties-tonel';
		load.
			
]
