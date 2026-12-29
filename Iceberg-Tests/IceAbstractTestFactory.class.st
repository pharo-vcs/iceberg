"
I create the repositories and remotes the test fixtures work on, so the same tests run against a git repository on disk or a repository in memory.

My subclasses `IceGitTestFactory` and `IceInMemoryTestFactory` answer the repositories; `IceNotYetClonedRepositoryFixture class>>#inGit` and `IceNotYetClonedRepositoryFixture class>>#inMemory` choose one of them.
"
Class {
	#name : 'IceAbstractTestFactory',
	#superclass : 'Object',
	#category : 'Iceberg-Tests-Common-Fixtures',
	#package : 'Iceberg-Tests',
	#tag : 'Common-Fixtures'
}

{ #category : 'initialization' }
IceAbstractTestFactory class >> setUp [

	^ self new setUp
]

{ #category : 'accessing' }
IceAbstractTestFactory >> ensureRemoteRepository [
	
	self subclassResponsibility
]

{ #category : 'testing' }
IceAbstractTestFactory >> isGit [
	
	self subclassResponsibility
]

{ #category : 'initialization' }
IceAbstractTestFactory >> newRemoteNamed: aName toRepository: aRepository [

	self subclassResponsibility
]

{ #category : 'initialization' }
IceAbstractTestFactory >> newRepositoryNamed: projectName [

	^ self newRepositoryNamed: projectName withSubdirectory: ''
]

{ #category : 'initialization' }
IceAbstractTestFactory >> newRepositoryNamed: projectName withSubdirectory: aSubdirectory [

	self subclassResponsibility
]

{ #category : 'initialization' }
IceAbstractTestFactory >> tearDownWithRepository: aRepository [
		
	self subclassResponsibility
]
