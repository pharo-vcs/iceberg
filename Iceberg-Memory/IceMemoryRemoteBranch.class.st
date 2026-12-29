"
I am a remote tracking branch of an `IceMemoryRepository`.

## Variables

### Instance variables

- **remote** (`IceMemoryRemote`): the remote of the branch.
- **commit** (`IceMemoryCommit`): the commit the branch points to.
"
Class {
	#name : 'IceMemoryRemoteBranch',
	#superclass : 'IceRemoteBranch',
	#instVars : [
		'remote',
		'commit'
	],
	#category : 'Iceberg-Memory-Core',
	#package : 'Iceberg-Memory',
	#tag : 'Core'
}

{ #category : 'accessing' }
IceMemoryRemoteBranch >> commit [
	^ commit
]

{ #category : 'accessing' }
IceMemoryRemoteBranch >> commit: anIceMemoryCommit [ 
	commit := anIceMemoryCommit
]

{ #category : 'accessing' }
IceMemoryRemoteBranch >> remote: anIceMemoryRemote [ 
	
	remote := anIceMemoryRemote
]

{ #category : 'accessing' }
IceMemoryRemoteBranch >> remoteName [
	
	^ remote name
]

{ #category : 'accessing' }
IceMemoryRemoteBranch >> shortname [
	
	^ name
]
