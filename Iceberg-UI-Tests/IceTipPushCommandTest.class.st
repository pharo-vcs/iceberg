"
I check when `IceTipPushCommand` can be executed.

## Design Rationale

- A repository whose metadata was just created has a project but its branch has no commit yet (an unborn branch). There is nothing to push, so the command is disabled instead of opening an empty push window.
"
Class {
	#name : 'IceTipPushCommandTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-UI-Tests-Commands',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Commands'
}

{ #category : 'tests' }
IceTipPushCommandTest >> testCanBeExecutedAfterCommit [

	| fixture command |
	fixture := IceWithRemoteAndLocalCommitFixture inGit.
	fixture setUp.
	[
		command := IceTipPushCommand new.
		command context: (IceTipRepositoryModel on: fixture repository).

		self assert: command canBeExecuted ] ensure: [ fixture tearDown ]
]

{ #category : 'tests' }
IceTipPushCommandTest >> testCannotBeExecutedOnUnbornBranch [

	| fixture command |
	fixture := IceWithRemoteFixture inGit.
	fixture setUp.
	[
		command := IceTipPushCommand new.
		command context: (IceTipRepositoryModel on: fixture repository).

		self assert: (command isRepositoryOperational and: [ command repositoryModel hasRemotes ]).
		self deny: command canBeExecuted ] ensure: [ fixture tearDown ]
]
