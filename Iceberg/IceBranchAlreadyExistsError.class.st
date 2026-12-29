"
I am signaled when a branch is created with the name of a branch that already exists, for example by `IceLibgitRepository>>#createBranch:`.

## Variables

### Instance variables

- **branchName** (`String`): the name of the existing branch, to tell the user which one it is.
"
Class {
	#name : 'IceBranchAlreadyExistsError',
	#superclass : 'IceError',
	#instVars : [
		'branchName'
	],
	#category : 'Iceberg-Errors',
	#package : 'Iceberg',
	#tag : 'Errors'
}

{ #category : 'accessing' }
IceBranchAlreadyExistsError >> branchName [

	^ branchName
]

{ #category : 'accessing' }
IceBranchAlreadyExistsError >> branchName: anObject [

	branchName := anObject
]
