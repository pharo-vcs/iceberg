"
I am a fixture with a remote, a local commit not pushed, and the branch tracking its remote branch.
"
Class {
	#name : 'IceWithRemoteAndLocalCommitAndUpstreamFixture',
	#superclass : 'IceWithRemoteAndLocalCommitFixture',
	#category : 'Iceberg-Tests-Common-Fixtures',
	#package : 'Iceberg-Tests',
	#tag : 'Common-Fixtures'
}

{ #category : 'running' }
IceWithRemoteAndLocalCommitAndUpstreamFixture >> setUp [
	super setUp.
	repository branch setUpstream: remoteRepository branch.
]
