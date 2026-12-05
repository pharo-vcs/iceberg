"
I check when `IceTipPushCommand` can be executed.

## Design Rationale

- A repository whose metadata was just created has a project but its branch has no commit yet (an unborn branch). There is nothing to push, so the command is disabled instead of opening an empty push window.
"
Class {
	#name : 'IceTipPushCommandTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory',
		'repository'
	],
	#category : 'Iceberg-UI-Tests',
	#package : 'Iceberg-UI-Tests'
}

{ #category : 'running' }
IceTipPushCommandTest >> setUp [

	super setUp.
	directory := FileLocator temp asFileReference / ('iceberg-push-' , UUID new asString).
	repository := IceRepositoryCreator new
		              location: directory;
		              subdirectory: 'src';
		              createNewRepositoryNamed: 'push-test'.
	repository addRemote: (IceGitRemote name: 'origin' url: 'git@github.com:owner/push-test.git')
]

{ #category : 'running' }
IceTipPushCommandTest >> tearDown [

	directory ensureDeleteAll.
	super tearDown
]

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

	| command |
	command := IceTipPushCommand new.
	command context: (IceTipRepositoryModel on: repository).

	self assert: (command isRepositoryOperational and: [ command repositoryModel hasRemotes ]).
	self deny: command canBeExecuted
]
