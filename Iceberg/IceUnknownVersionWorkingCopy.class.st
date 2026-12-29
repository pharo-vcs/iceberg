"
I am the state of a working copy whose loaded commit is not in the repository, for example after the history was rewritten.
"
Class {
	#name : 'IceUnknownVersionWorkingCopy',
	#superclass : 'IceWorkingCopyState',
	#category : 'Iceberg-WorkingCopy',
	#package : 'Iceberg',
	#tag : 'WorkingCopy'
}

{ #category : 'displaying' }
IceUnknownVersionWorkingCopy >> description [
	
	^ 'Fetch required. ', self referenceCommit description
]

{ #category : 'testing' }
IceUnknownVersionWorkingCopy >> isDetached [
	
	^ true
]

{ #category : 'testing' }
IceUnknownVersionWorkingCopy >> isUnknownCommitState [
	
	^ true
]
