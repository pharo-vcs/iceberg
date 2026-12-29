"
I am a fixture with a repository whose project is not configured yet.
"
Class {
	#name : 'IceUnbornProjectFixture',
	#superclass : 'IceSinglePackageFixture',
	#category : 'Iceberg-Tests-Common-Fixtures',
	#package : 'Iceberg-Tests',
	#tag : 'Common-Fixtures'
}

{ #category : 'testing' }
IceUnbornProjectFixture >> isUnbornProjectFixture [

	^ true
]

{ #category : 'running' }
IceUnbornProjectFixture >> setUp [

	super setUp.
	repository workingCopy project: repository newUnbornProject.
	repository commitWithMessage: 'Remove project file'.
	repository workingCopy refreshProjectFromRepository.
]
