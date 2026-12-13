"
I am a fixture with a repository created by the test factory, in the subdirectory I am given. My subclasses set up its working copy and history for their tests.

## Variables

### Instance variables

- **repository** (`IceRepository`): the repository created in `setUp`.
- **subdirectory** (`String`): the code subdirectory of the repository.
"
Class {
	#name : 'IceBasicRepositoryFixture',
	#superclass : 'IceNotYetClonedRepositoryFixture',
	#instVars : [
		'repository',
		'subdirectory'
	],
	#category : 'Iceberg-Tests-Common-Fixtures',
	#package : 'Iceberg-Tests',
	#tag : 'Common-Fixtures'
}

{ #category : 'private' }
IceBasicRepositoryFixture >> deleteAllForcingClose [
	
	self repository free. 
	super deleteAllForcingClose
]

{ #category : 'initialization' }
IceBasicRepositoryFixture >> initialize [
	super initialize.
	subdirectory := ''.
]

{ #category : 'initialization' }
IceBasicRepositoryFixture >> newRemoteNamed: aName [

	^ factory newRemoteNamed: aName toRepository: repository
]

{ #category : 'accessing' }
IceBasicRepositoryFixture >> repository [
	^ repository
]

{ #category : 'running' }
IceBasicRepositoryFixture >> setUp [

	super setUp.
	repository := factory newRepositoryNamed: projectName withSubdirectory: self subdirectory
]

{ #category : 'running' }
IceBasicRepositoryFixture >> subdirectory [
	
	^ subdirectory
]

{ #category : 'running' }
IceBasicRepositoryFixture >> subdirectory: aSubdirectory [
	
	subdirectory := aSubdirectory
]

{ #category : 'running' }
IceBasicRepositoryFixture >> tearDown [

	factory tearDownWithRepository: repository.
	super tearDown
]
