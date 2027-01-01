"
I am a fixture whose repository files were removed from disk after the repository was registered.
"
Class {
	#name : 'IceMissingLocalRepositoryFixture',
	#superclass : 'IceCleanWorkingCopyFixture',
	#category : 'Iceberg-Tests-Common-Fixtures',
	#package : 'Iceberg-Tests',
	#tag : 'Common-Fixtures'
}

{ #category : 'running' }
IceMissingLocalRepositoryFixture >> setUp [

	super setUp.
	repository location: nil.
]
