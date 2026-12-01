"
I am signalled when a commit id is not in the repository, even after fetching its remotes. My commitId is the missing id. The image may refer to a commit that is no longer on the remote, so the user has to repair the repository.
"
Class {
	#name : 'IceUnknownCommitError',
	#superclass : 'IceError',
	#instVars : [
		'commitId'
	],
	#category : 'Iceberg-Errors',
	#package : 'Iceberg',
	#tag : 'Errors'
}

{ #category : 'visiting' }
IceUnknownCommitError >> acceptError: aVisitor [

	aVisitor visitUnknownCommitError: self
]

{ #category : 'accessing' }
IceUnknownCommitError >> commitId [

	^ commitId
]

{ #category : 'accessing' }
IceUnknownCommitError >> commitId: anObject [

	commitId := anObject
]

{ #category : 'accessing' }
IceUnknownCommitError >> messageText [

	^ 'The commit {1} is not in the repository, even after fetching its remotes. The image may refer to a commit that is no longer on the remote.' format: { self commitId }
]
